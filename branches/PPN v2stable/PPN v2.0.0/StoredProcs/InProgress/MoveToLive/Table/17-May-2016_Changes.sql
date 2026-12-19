
Create Table GMSoccerPlayerStat
(
	SoccerPlayerStatId INT IDENTITY,
	GameRosterId BIGINT,
	PlayerId INT,
	GameStarted INT,
	MinutesPlayed INT,
	Goals INT,
	Assists INT,
	PenaltyMissed INT,
	YellowCards INT,
	RedCards INT,
	ShotsOnGoal INT,
	FoulsCommitted INT,
	OwnGoal INT,
	GamePlayed INT,
	GoalSaves INT,
	PenaltySaves INT,
	SavePercentage DECIMAL(5,2),
	Comments VARCHAR(512),
	CreatedBy INT,
	CreatedDate DATETIME,
	UpdatedBy INT,
	UpdatedDate DATETIME,
	DeletedBy INT,
	DeletedDate DATETIME,
)

ALTER TABLE [dbo].[GMSoccerPlayerStat] ADD CONSTRAINT Pk_GMSoccerPlayerStat PRIMARY KEY (SoccerPlayerStatId)

ALTER TABLE [dbo].[GMSoccerPlayerStat]  WITH CHECK ADD  CONSTRAINT [Fk_GMSoccerPlayerStat_UserInfo1] FOREIGN KEY([CreatedBy])
REFERENCES [dbo].[UserInfo] ([UserId])

ALTER TABLE [dbo].[GMSoccerPlayerStat]  WITH CHECK ADD  CONSTRAINT [Fk_GMSoccerPlayerStat_UserInfo2] FOREIGN KEY([UpdatedBy])
REFERENCES [dbo].[UserInfo] ([UserId])

ALTER TABLE [dbo].[GMSoccerPlayerStat]  WITH CHECK ADD  CONSTRAINT [Fk_GMSoccerPlayerStat_UserInfo3] FOREIGN KEY([DeletedBy])
REFERENCES [dbo].[UserInfo] ([UserId])

ALTER TABLE [dbo].[GMSoccerPlayerStat]  WITH CHECK ADD  CONSTRAINT [PK_GMSoccerPlayerStat_GameRoster] FOREIGN KEY([GameRosterId])
REFERENCES [dbo].[GameRoster] ([GameRosterId])

ALTER TABLE [dbo].[GMSoccerPlayerStat]  WITH CHECK ADD  CONSTRAINT [PK_GMSoccerPlayerStat_OrgPlayer] FOREIGN KEY([PlayerId])
REFERENCES [dbo].[OrgPlayer] ([PlayerId])


--============ 18-May-2016 ==========
/*
-- drop table LCLicenseMaster
CREATE TABLE LicenseType
(
	LicenseTypeId		INT IDENTITY
	,EditionCategoryId	INT
	,LicenseTypeName	VARCHAR(60)
	,LookupName			VARCHAR(60)
	,LicenseDescription	VARCHAR(1000)
	,CssClass			VARCHAR(50)
	,IsFree				BIT
	,IsActive			BIT
	,CreatedDate		DATETIME
	,UpdatedDate		DATETIME
)
ALTER TABLE LicenseType ADD CONSTRAINT Pk_LicenseType PRIMARY KEY (LicenseTypeId);
ALTER TABLE LicenseType ADD CONSTRAINT Fk_LicenseType_EditionCategory FOREIGN KEY (EditionCategoryId)
	REFERENCES EditionCategory(EditionCategoryId);

-- drop table LCLicensePrice
-- drop table LCLicenseTrialDays
CREATE TABLE LicenseTypeDtl
(
	LicenseTypeDtlId		INT IDENTITY
	,LicenseTypeId			INT
	,BasePrice				Money
	,IsDiscountPercent		BIT
	,DiscountValue			NUMERIC(12,4)
	,IsTrialAllowed			BIT
	,TrialDays				INT
	,DataStorage			INT
	,EffectiveDate			DATETIME
	,CreatedDate			DATETIME
	,UpdatedDate			DATETIME
);

ALTER TABLE LCLicenseTypeDtl ADD CONSTRAINT PK_LCLicenseTypeDtl PRIMARY KEY (LicenseTypeDtlId);
ALTER TABLE LCLicenseTypeDtl ADD CONSTRAINT FK_LCLicenseTypeDtl_LCLicenseType FOREIGN KEY (LicenseTypeDtlId)
	REFERENCES LCLicenseType(LicenseTypeId);
*/	

--============ 19-May-2016 ==========

ALTER TABLE [dbo].[GMSoccerPlayerStat]
DROP COLUMN GamePlayed
ALTER TABLE [dbo].[GMSoccerPlayerStat]
ALTER COLUMN GameStarted BIT
ALTER TABLE [dbo].[GMSoccerPlayerStat]
ADD Shots INT, FoulsSuffered INT, OpponentShotsOnGoal INT, Tackles INT

INSERT INTO GameStatistics (StatTypeId, StatName, ShortName, LookupName, DisplayOrder, IsActive, CreatedDate )
VALUES
	((SELECT StatTypeId FROM PPNStatType WHERE LookupName = 'playergeneralstat'), 'Shots', 'SH', 'shots', 1, 1, GETUTCDATE()),
	((SELECT StatTypeId FROM PPNStatType WHERE LookupName = 'playergeneralstat'), 'FoulsSuffered', 'FS', 'foulssuffered', 1, 1, GETUTCDATE()),
	((SELECT StatTypeId FROM PPNStatType WHERE LookupName = 'keeperstat'), 'OpponentShotsOnGoal', 'OSG', 'opponentshotsongoal', 1, 1, GETUTCDATE()),
	((SELECT StatTypeId FROM PPNStatType WHERE LookupName = 'playergeneralstat'), 'Tackles', 'T', 'tackles', 1, 1, GETUTCDATE())

	
Insert into NotificationTemplate(Code, TriggerCondition, Title, Text, TextMobile, SendIN, Sender)
Values
	 ('ORG0010','Player assigned to team', 'Notification - Player assigned to team', 'Congratulations! You have been assigned to team %TEAMNAME% %TEAMSKILLLEVEL%', 'Congratulations! You have been assigned to team %TEAMNAME% %TEAMSKILLLEVEL%', 'web','Player')
/*
CREATE TABLE PlayerLicense
(
	PlayerLicenseId		INT IDENTITY
	,LicenseTypeId		INT
	,UserId				INT
	,CreatedDate		DATETIME
	,UpdatedDate		DATETIME
);
ALTER TABLE PlayerLicense ADD CONSTRAINT PK_PlayerLicense PRIMARY KEY (PlayerLicenseId);
ALTER TABLE PlayerLicense ADD CONSTRAINT FK_PlayerLicense_LicenseType FOREIGN KEY (LicenseTypeDtlId)
	REFERENCES LicenseType(LicenseTypeId);
ALTER TABLE PlayerLicense ADD CONSTRAINT FK_PlayerLicense_UserInfo FOREIGN KEY (UserId)
	REFERENCES UserInfo(UserId);


CREATE TABLE PlayerLicenseDtl
(
	PlayerLicenseDtlId		INT IDENTITY
	,PlayerLicenseId		INT
	,LicensePrice			MONEY
	,CutoffDays				INT
	,EffectiveFromDate		DATETIME
	,EffectiveToDate		DATETIME
	,CreatedDate			DATETIME
	,UpdatedDate			DATETIME
);
ALTER TABLE PlayerLicenseDtl ADD CONSTRAINT PK_PlayerLicenseDtl PRIMARY KEY (PlayerLicenseId);
ALTER TABLE PlayerLicenseDtl ADD CONSTRAINT FK_PlayerLicenseDtl_PlayerLicense FOREIGN KEY (PlayerLicenseId)
	REFERENCES PlayerLicense(PlayerLicenseId);


CREATE TABLE PlayerLicenseForOrg
(
	PlayerLicenseForOrg		INT IDENTITY
	,PlayerLicenseId		INT
	,OrganizationId			INT
	,EffectiveFromDate		DATETIME
	,EffectiveToDate		DATETIME
	,CreatedDate			DATETIME
	,UpdatedDate			DATETIME
);
ALTER TABLE PlayerLicenseForOrg ADD CONSTRAINT PK_PlayerLicenseForOrg PRIMARY KEY (PlayerLicenseId);
ALTER TABLE PlayerLicenseForOrg ADD CONSTRAINT FK_PlayerLicenseForOrg_PlayerLicense FOREIGN KEY (PlayerLicenseId)
	REFERENCES PlayerLicense(PlayerLicenseId);	
ALTER TABLE PlayerLicenseForOrg ADD CONSTRAINT FK_PlayerLicenseForOrg_OrganizationInfo FOREIGN KEY (OrganizationId)
	REFERENCES OrganizationInfo(OrganizationId);

*/
--========= 23-May-2016 =========
ALTER TABLE PBActivity ADD UseinKPM BIT, AllowPlayertoUseinKPM BIT;

CREATE TABLE Location
(
	LocationId bigint identity(1,1) Primary Key,
	OrganizationId int Foreign Key references OrganizationInfo(OrganizationId),
	LocationName nvarchar(2000),
	Latitude decimal(9,6),
	Longitude decimal(9,6),
	Notes varchar(2000),
	Links nvarchar(2048),
	CreatedBy int constraint Fk_Location_UserInfo1 Foreign Key references UserInfo(UserId),
	CreatedDate datetime,
	UpdatedBy int constraint Fk_Location_UserInfo2 Foreign Key references UserInfo(UserId),
	UpdatedDate datetime,
	DeletedBy int constraint Fk_Location_UserInfo3 Foreign Key references UserInfo(UserId),
	DeletedDate datetime
)


Create Table EventMetaLocation
(
	EventMetaLocationId bigint identity(1,1) Primary Key,
	EventMetaId bigint Foreign Key references EventMeta(EventMetaId),
	LocationId bigint Foreign Key references Location(LocationId),
	CreatedBy int constraint Fk_EventMetaLocation_UserInfo1 Foreign Key references UserInfo(UserId),
	CreatedDate datetime,
	UpdatedBy int constraint Fk_EventMetaLocation_UserInfo2 Foreign Key references UserInfo(UserId),
	UpdatedDate datetime,
	DeletedBy int constraint Fk_EventMetaLocation_UserInfo3 Foreign Key references UserInfo(UserId),
	DeletedDate datetime
)

--=== 25-May-2016 =========
drop table PlayerStatValues

-- This column is added to map the game stat with the column name used in PlayerStat
ALTER TABLE GameStatistics ADD MappedColumnName VARCHAR(50);


-- updating mappedcolumn for baseball
UPDATE GameStatistics
SET
	MappedColumnName = 'AtBat'
WHERE
	ShortName = 'AB';

UPDATE GameStatistics
SET
	MappedColumnName = 'BatHits'
WHERE
	ShortName = 'H'
	AND StatTypeId = 1


UPDATE GameStatistics
SET
	MappedColumnName = 'QABs'
WHERE
	ShortName = 'QAB''s'


UPDATE GameStatistics
SET
	MappedColumnName = 'PitchHits'
WHERE
	ShortName = 'HBP'

UPDATE GameStatistics
SET
	MappedColumnName = 'PitchCount'
WHERE
	ShortName = 'PIT'

UPDATE GameStatistics
SET
	MappedColumnName = 'BB'
WHERE
	ShortName = 'BB'
	AND StatTypeId = 1

UPDATE GameStatistics
SET
	MappedColumnName = 'K'
WHERE
	ShortName = 'K'
	AND StatTypeId = 3

UPDATE GameStatistics
SET
	MappedColumnName = 'Runs'
WHERE
	ShortName = 'R'
	AND StatTypeId = 2

UPDATE GameStatistics
SET
	MappedColumnName = 'Innings'
WHERE
	ShortName = 'INN'

UPDATE GameStatistics
SET
	MappedColumnName = 'Assists'
WHERE
	ShortName = 'A'
	AND StatTypeId = 4

	UPDATE GameStatistics
SET
	MappedColumnName = 'TotalChances'
WHERE
	ShortName = 'TC'

	UPDATE GameStatistics
SET
	MappedColumnName = 'Errors'
WHERE
	ShortName = 'E'
	
-- updating MappedColumn for soccer


UPDATE GameStatistics
SET
	MappedColumnName = 'GameStarted'
WHERE
	StatName = 'Game Started';

UPDATE GameStatistics
SET
	MappedColumnName = 'MinutesPlayed'
WHERE
	StatName = 'Minutes Played'
	AND StatTypeId = 7


UPDATE GameStatistics
SET
	MappedColumnName = 'Goals'
WHERE
	StatName = 'Goals'


UPDATE GameStatistics
SET
	MappedColumnName = 'Assists'
WHERE
	StatName = 'Assists'
	AND StatTypeId = 7

UPDATE GameStatistics
SET
	MappedColumnName = 'PenaltyMissed'
WHERE
	StatName = 'Penalty Missed'

UPDATE GameStatistics
SET
	MappedColumnName = 'YellowCards'
WHERE
	StatName = 'Yellow Cards'
	AND StatTypeId = 7

UPDATE GameStatistics
SET
	MappedColumnName = 'RedCards'
WHERE
	StatName = 'Red Cards'
	AND StatTypeId = 7

UPDATE GameStatistics
SET
	MappedColumnName = 'ShotsOnGoal'
WHERE
	StatName = 'Shots On Goal'
	AND StatTypeId = 7

UPDATE GameStatistics
SET
	MappedColumnName = 'FoulsCommitted'
WHERE
	StatName = 'Fouls Committed'
	AND StatTypeId = 7

UPDATE GameStatistics
SET
	MappedColumnName = 'OwnGoal'
WHERE
	StatName = 'Own Goal'
	AND StatTypeId = 7

	UPDATE GameStatistics
SET
	MappedColumnName = 'GoalSaves'
WHERE
	StatName = 'Goal Saves'
	AND StatTypeId = 6

	UPDATE GameStatistics
SET
	MappedColumnName = 'PenaltySaves'
WHERE
	StatName = 'Penalty Saves'
	AND StatTypeId = 6
--======

UPDATE GameStatistics
SET
	MappedColumnName = 'Shots'
WHERE
	StatName = 'Shots'
	AND StatTypeId = 7

UPDATE GameStatistics
SET
	MappedColumnName = 'FoulsSuffered'
WHERE
	StatName = 'FoulsSuffered'
	AND StatTypeId = 7

	UPDATE GameStatistics
SET
	MappedColumnName = 'Tackles'
WHERE
	StatName = 'Tackles'
	AND StatTypeId = 7

	UPDATE GameStatistics
SET
	MappedColumnName = 'OpponentShotsOnGoal'
WHERE
	StatName = 'OpponentShotsOnGoal'
	AND StatTypeId = 6

UPDATE GameStatistics
SET
	MappedColumnName = 'SavePercentage'
WHERE
	StatName = 'Save Percentage'
	AND StatTypeId = 6
	
--============ TO CHECK SP PARAMETER SUPPLIED ===
CREATE TABLE SPParameterLog
(
	ParameterLogId	INT IDENTITY
	,SPName			VARCHAR(200)
	,ParameterName	varchar(200)
	,ParameterValue	VARCHAR(MAX)
	,CreatedDate	DATETIME
);


--===30th May, 2016==

--Changes in Location Table

Select * into #Location From Location
Select * From Location

Alter table Location Drop Column Latitude

Alter table Location Drop Column Longitude

Select * From Location

ALTER TABLE Location ADD Street1 varchar(300) 

ALTER TABLE Location ADD Street2 varchar(300)

ALTER TABLE Location ADD City varchar(100)

ALTER TABLE Location ADD StateId int  Constraint Fk_Location_StateProvince Foreign Key (StateId) References StateProvince(StateId)

ALTER TABLE Location ADD CountryId int Constraint Fk_Location_Country Foreign Key (CountryId) References Country(CountryId)

ALTER TABLE Location ADD ZipCode varchar(10)


sp_RENAME 'Location.Links' , 'Url', 'COLUMN'


--============ 28-May-2016 ===============

Create Table Guardian
(
	GuardianId INT IDENTITY CONSTRAINT Pk_Guardian PRIMARY KEY,
	GuardianEmail VARCHAR(300),
	UserId INT CONSTRAINT Fk_Guardian_UserInfo FOREIGN KEY REFERENCES UserInfo(UserId),
	RelationId INT CONSTRAINT Fk_Guardian_Relation FOREIGN KEY REFERENCES Relation(RelationId),
	ReceiveNotification BIT
)

Alter Table Guardian
Add GuardianName VARCHAR(200)
Alter Table Guardian
Alter Column GuardianName VARCHAR(200) NOT NULL

Update NotificationTemplate Set Text = 'Event %EVENTNAME% has been %EVENTSTATUS%', TextMobile = 'Event %EVENTNAME% has been %EVENTSTATUS%' Where Code = 'CAL0002'
Update MessageTemplate Set Body = '<p>Do not reply to this message. Your message will not be received.</p><p>Hi,</p>

<p>Event %EVENTNAME% has been %EVENTSTATUS%</p>

<p>%ORGNAME%</p>
<br/><br/><p>Don''t want to receive email from us? <a href="%WEBURL%/Unsubscribe?id=%UnsubEmail%">Unsubscribe</a></p>' Where Name = 'EventStatusChangedNotifyMail'


--=============7th June, 2016===
CREATE TABLE EventReminderLog
(
	ReminderLogId bigint primary key identity(1,1),
	EventMetaId bigint constraint FK_ReminderLog_EventMeta Foreign key references EventMeta(EventMetaId) not null,
	ReminderDate datetime not null,
	Status varchar(1)
)


--Insert data into NotificationTemplate

Insert Into NotificationTemplate
(
	Code,
	TriggerCondition,
	Title,
	Text,
	SelfText,
	SendIN,
	Sender,
	ActionRequired,
	CreatedDate,
	TextMobile,
	Module,
	Action
)
Values
(
	'CAL0018',
	'EventReminder',
	
	'Event Reminder',
	'%EVENTNAME% starts in %REMINDERTIME% minutes. <p>StartDate: %STARTDATE%</p>',
	null,
	'web',
	'System',
	'0',
	GETUTCDATE(),
	'%EVENTNAME% starts in %REMINDERTIME% minutes. <p>StartDate: %STARTDATE%</p>',
	'',
	''
)

--============= 13th June, 2016 ==========

Update NotificationTemplate Set Text = '%EVENTSTATUSCHANGEDNOTE% %COACHNAME%  has changed event %INFORMATION%. <p>Title : %EVENTNAME% </p><p>Datetime : from %FROMDATE% to %TODATE%</p><p>Location : %EVENTLOCATION%</p>' Where Code = 'CAL0010'

Update MessageTemplate Set Subject = 'Event "%EVENTNAME%" %EVENTSTATUS%' Where Name = 'EventStatusChangedNotifyMail'
Update MessageTemplate Set Body = '<p>Do not reply to this message. Your message will not be received.</p><p>Hi,</p>%EVENTSTATUSCHANGEDNOTE%<p>%COACHNAME% has changed Event "%EVENTPREVIOUSNAME%" %INFORMATION%.<p> <p>Title : %EVENTNAME% </p><p>Datetime : from %FROMDATE% to %TODATE%</p><p>Location : %EVENTLOCATION%</p> %CUSTOMMESSAGE% <br/><br/><p>Don''t want to receive email from us? <a href="%WEBURL%/Unsubscribe?id=%UnsubEmail%">Unsubscribe</a></p>' Where Name = 'EventChangedNotifyMail'
