--========== 23-Nov-2015 ===========
ALTER TABLE EventMeta ADD ArrivalTime INT; ---- ArrivalTime in minute

CREATE TABLE GMGameStat
(
	GameRosterId 	BIGINT NOT NULL
	,GameTypeId			INT
	,SeasonTeamId		INT
	,OpponentTeamName	VARCHAR(100)
	,IsHomeGame			BIT
	,TeamScore			INT
	,OpponentScore		INT
	,ShortNotes		VARCHAR(25)
	,Notes			VARCHAR(250)
	,CreatedBy		INT
	,CreatedDate		DATETIME
	,UpdatedBy		INT
	,UpdatedDate	DATETIME
	,DeletedBy		INT
	,DeletedDate	DATETIME
);
ALTER TABLE GMGameStat ADD CONSTRAINT Pk_GMGameStat PRIMARY KEY (GameRosterId);
ALTER TABLE GMGameStat ADD CONSTRAINT Fk_GMGameStat_GameRoster FOREIGN KEY (GameRosterId) 
	REFERENCES GameRoster (GameRosterId);
ALTER TABLE GMGameStat ADD CONSTRAINT Fk_GMGameStat_GameType FOREIGN KEY (GameTypeId)
	REFERENCES GameType (GameId);
ALTER TABLE GMGameStat ADD CONSTRAINT Fk_GMGameStat_OrgSeasonTeam FOREIGN KEY (SeasonTeamId)
	REFERENCES OrgSeasonTeam (SeasonTeamId);
ALTER TABLE GMGameStat ADD CONSTRAINT Fk_GMGameStat_UserInfo1 FOREIGN KEY (CreatedBy)
	REFERENCES UserInfo(UserId)
ALTER TABLE GMGameStat ADD CONSTRAINT Fk_GMGameStat_UserInfo2 FOREIGN KEY (UpdatedBy)
	REFERENCES UserInfo(UserId)
ALTER TABLE GMGameStat ADD CONSTRAINT Fk_GMGameStat_UserInfo3 FOREIGN KEY (DeletedBy)
	REFERENCES UserInfo(UserId);
	
	
	
--=============
CREATE TABLE GMPlayerGameStat
(
	PlayerGameStatId	INT IDENTITY
	,GameRosterId		BIGINT
	,PlayerId			INT
	,OrgStatTypeId		INT
	,GameStatisticsId	INT
	,StatScore			NUMERIC(10,2)
	,CreatedBy		INT
	,CreatedDate		DATETIME
	,UpdatedBy		INT
	,UpdatedDate	DATETIME
	,DeletedBy		INT
	,DeletedDate	DATETIME
);
ALTER TABLE GMPlayerGameStat ADD CONSTRAINT Pk_GMPlayerGameStat PRIMARY KEY (PlayerGameStatId);
ALTER TABLE GMPlayerGameStat ADD CONSTRAINT Fk_GMPlayerGameStat_GameRoster FOREIGN KEY (GameRosterId) 
	REFERENCES GameRoster (GameRosterId);
ALTER TABLE GMPlayerGameStat ADD CONSTRAINT Fk_GMPlayerGameStat_OrgPlayer FOREIGN KEY (PlayerId)
	REFERENCES OrgPlayer (PlayerId);
ALTER TABLE GMPlayerGameStat ADD CONSTRAINT Fk_GMPlayerGameStat_OrgStatType FOREIGN KEY (OrgStatTypeId)
	REFERENCES OrgStatType (OrgStatTypeId);
ALTER TABLE GMPlayerGameStat ADD CONSTRAINT Fk_GMPlayerGameStat_GameStatistics FOREIGN KEY (GameStatisticsId)
	REFERENCES GameStatistics (GameStatisticsId);
ALTER TABLE GMPlayerGameStat ADD CONSTRAINT Fk_GMPlayerGameStat_UserInfo1 FOREIGN KEY (CreatedBy)
	REFERENCES UserInfo(UserId)
ALTER TABLE GMPlayerGameStat ADD CONSTRAINT Fk_GMPlayerGameStat_UserInfo2 FOREIGN KEY (UpdatedBy)
	REFERENCES UserInfo(UserId)
ALTER TABLE GMPlayerGameStat ADD CONSTRAINT Fk_GMPlayerGameStat_UserInfo3 FOREIGN KEY (DeletedBy)
	REFERENCES UserInfo(UserId);
	
DROP TABLE GMPlayerGameStat;
DROP PROCEDURE [GM.GMPlayerGameStat.Get];
DROP PROCEDURE [GM.GMPlayerGameStat.Update];

DROP TABLE[GMPlayerGameStatComments]


-- THIS TABLE IS USED TO PUT comments of player for game statistics	
CREATE TABLE GMPlayerGameStatComments
(
	PlayerGameStatCommentId		INT IDENTITY
	,GameRosterId			BIGINT
	,PlayerId				INT
	,Comments				VARCHAR(5000)
	,CreatedBy		INT
	,CreatedDate		DATETIME
	,UpdatedBy		INT
	,UpdatedDate	DATETIME
	,DeletedBy		INT
	,DeletedDate	DATETIME
);
ALTER TABLE GMPlayerGameStatComments ADD CONSTRAINT Pk_GMPlayerGameStatComments PRIMARY KEY (PlayerGameStatCommentId);
ALTER TABLE GMPlayerGameStatComments ADD CONSTRAINT Fk_GMPlayerGameStatComments_GameRoster FOREIGN KEY (GameRosterId) 
	REFERENCES GameRoster (GameRosterId);
ALTER TABLE GMPlayerGameStatComments ADD CONSTRAINT Fk_GMPlayerGameStatComments_OrgPlayer FOREIGN KEY (PlayerId) 
	REFERENCES OrgPlayer (PlayerId);
ALTER TABLE GMPlayerGameStatComments ADD CONSTRAINT Fk_GMPlayerGameStatComments_UserInfo1 FOREIGN KEY (CreatedBy)
	REFERENCES UserInfo(UserId)
ALTER TABLE GMPlayerGameStatComments ADD CONSTRAINT Fk_GMPlayerGameStatComments_UserInfo2 FOREIGN KEY (UpdatedBy)
	REFERENCES UserInfo(UserId)
ALTER TABLE GMPlayerGameStatComments ADD CONSTRAINT Fk_GMPlayerGameStatComments_UserInfo3 FOREIGN KEY (DeletedBy)
	REFERENCES UserInfo(UserId);
	
--===============
/*
CREATE TABLE GamePitchingLineUp
(
	GamePitchingLineUpId	INT IDENTITY
	,LineUpNumber 			INT
	,GameRosterId			BIGINT
	,GameRosterPlayerId		INT
	,PositionId				INT
	,IsSubstitute			BIT
	,CreatedBy				INT
	,CreatedDate			DATETIME
	,UpdatedBy				INT
	,UpdatedDate			DATETIME
	,DeletedBy				INT
	,DeletedDate			DATETIME
);
ALTER TABLE GamePitchingLineUp ADD CONSTRAINT Pk_GamePitchingLineUp PRIMARY KEY (GamePitchingLineUpId);
ALTER TABLE GamePitchingLineUp ADD CONSTRAINT Pk_GamePitchingLineUp 
ALTER TABLE GamePitchingLineUp ADD CONSTRAINT Pk_GamePitchingLineUp 
ALTER TABLE GamePitchingLineUp ADD CONSTRAINT Pk_GamePitchingLineUp 
*/

--============== BY VIVEK ===========
Create Table BHAG
(
BHAGId INT IDENTITY,
BHAGName VARCHAR(255),
CompletionYearTarget TINYINT,
Status VARCHAR(20),
CreatedDate DATETIME,
UpdatedDate DATETIME,
DeletedDate DATETIME
);

ALTER TABLE BhagMilestone ADD DisplayOrder int

--=================== by sundar =======

CREATE TABLE BiometricInformation
(
BiometricInfoId INT IDENTITY PRIMARY KEY,
MeasurementDate DATETIME,
BodyWeight DECIMAL,
WieghtUnitId INT,
Height INT,
HeartRate DECIMAL,
BloodPressureSystolic DECIMAL,
BloodPressureDiastolic DECIMAL,
UserId INT,
CreatedBy INT,
CreatedDate DATETIME,
UpdatedDate DATETIME,
DeletedDate DATETIME,
)

ALTER TABLE  BiometricInformation ADD BodyFatPercentage DECIMAL 

--===========
/****** Object:  Table [dbo].[BioMeasurement]    Script Date: 12/21/2015 5:24:20 PM ******/
--DROP TABLE BiometricInformation;

CREATE TABLE [dbo].[BioMeasurement](
	[BioMeasurementId] [int] IDENTITY(1,1) NOT NULL,
	[MeasurementDate] [datetime] NULL,
	[UserId] [int] NULL,
	[CreatedBy] [int] NULL,
	[CreatedDate] [datetime] NULL,
	[UpdatedDate] [datetime] NULL,
	[DeletedDate] [datetime] NULL,
 CONSTRAINT [PK_BioMeasurement] PRIMARY KEY CLUSTERED 
(
	[BioMeasurementId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

ALTER TABLE BioMeasurement ADD UpdatedBy INT, DeletedBy INT;

ALTER TABLE BioMeasurement ADD CONSTRAINT Fk_BioMeasurement_UserInfo0 FOREIGN KEY (UserId)
	REFERENCES UserInfo (UserId);
ALTER TABLE BioMeasurement ADD CONSTRAINT Fk_BioMeasurement_UserInfo1 FOREIGN KEY (CreatedBy)
	REFERENCES UserInfo (UserId);
ALTER TABLE BioMeasurement ADD CONSTRAINT Fk_BioMeasurement_UserInfo2 FOREIGN KEY (UpdatedBy)
	REFERENCES UserInfo (UserId);
ALTER TABLE BioMeasurement ADD CONSTRAINT Fk_BioMeasurement_UserInfo3 FOREIGN KEY (DeletedBy)
	REFERENCES UserInfo (UserId);

/****** Object:  Table [dbo].[BioMeasurementDetails]    Script Date: 12/21/2015 5:24:39 PM ******/

CREATE TABLE [dbo].[BioMeasurementDetails](
	[BioMeasurementDetailId] [int] IDENTITY(1,1) NOT NULL,
	[BioMeasurementId] [int] NULL,
	[BioCategoryId] [int] NOT NULL,
	[MeasurementValue] [decimal](18, 0) NULL,
	[MeasurementUnitId] [int] NULL,
PRIMARY KEY CLUSTERED 
(
	[BioMeasurementDetailId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
--update BioMeasurementDetails set MeasurementUnitId = null where MeasurementUnitId = 0;

ALTER TABLE BioMeasurementDetails ADD CONSTRAINT Fk_BioMeasurementDetails_BioMeasurement FOREIGN KEY (BioMeasurementId)
	REFERENCES BioMeasurement (BioMeasurementId);
ALTER TABLE BioMeasurementDetails ADD CONSTRAINT Fk_BioMeasurementDetails_BioCategory FOREIGN KEY (BioCategoryId)
	REFERENCES BioCategory (BioCategoryId);
ALTER TABLE BioMeasurementDetails ADD CONSTRAINT Fk_BioMeasurementDetails_MeasurementUnit FOREIGN KEY (MeasurementUnitId)
	REFERENCES MeasurementUnit (MeasurementId);
	


ALTER TABLE BioCategory ADD DisplayOrder INT;


Insert into BioCategory 
(CategoryName, ShortName, IsActive, CreatedDate, LookupName, DisplayOrder)
Values
('Body Fat Percentage', 'BFP', 1, GetUTCDate(), 'bodyfatpercentage', 2)
,('Height','Height, 1, getutcdate(), 'height, 3)
,('Heart Rate','HR', 1, getutcdate(), 'heartrate', 4);


delete from Orgbiosettings where biocategoryId in (select biocategoryId from BioCategory where 

categoryName in ('BMI', 'Sleep'));
delete from Playerbiosettings where biocategoryId in (select biocategoryId from BioCategory where 

categoryName in ('BMI', 'Sleep'));
delete from biomeasurementMap where biocategoryId in (select biocategoryId from BioCategory where 

categoryName in ('BMI', 'Sleep'));
delete from BioCategory where categoryName in ('BMI', 'Sleep');

update BioCategory 
set 
ShortName = 'Wt'
,DisplayOrder = 1
where CategoryName = 'Body Weight';

update BioCategory 
set 
ShortName = 'BP'
,DisplayOrder = 7
where CategoryName = 'Blood Pressure';

update BioCategory 
set 
ShortName = null
,DisplayOrder = 8
where CategoryName = 'Systolic';

update BioCategory 
set 
ShortName = null
,DisplayOrder = 9
where CategoryName = 'Diastolic';

--============== 18-Dec-2015 ===========
--==== PLAYER STAT FOR BASEBALL
CREATE TABLE GMBaseballPlayerStat
(
	BaseballPlayerStatId	INT IDENTITY
	,GameRosterId	BIGINT
	,PlayerId		INT
	,AtBat			INT
	,BatHits		INT
	,QABs			INT
	,Average		NUMERIC(6,4)
	,PitchCount		INT
	,PitchHits		INT
	,BB				INT
	,K				INT
	,Runs			INT
	,Innings		NUMERIC(4,2)
	,Errors			INT
	,Assists		INT
	,TotalChances	INT
	,CreatedBy		INT
	,CreatedDate		DATETIME
	,UpdatedBy		INT
	,UpdatedDate	DATETIME
	,DeletedBy		INT
	,DeletedDate	DATETIME
);
ALTER TABLE GMBaseballPlayerStat ADD Comments VARCHAR(5000);

ALTER TABLE GMBaseballPlayerStat ADD CONSTRAINT PK_GMBaseballPlayerStat PRIMARY KEY (BaseballPlayerStatId)
ALTER TABLE GMBaseballPlayerStat ADD CONSTRAINT PK_GMBaseballPlayerStat_GameRoster FOREIGN KEY (GameRosterId)
	REFERENCES GameRoster(GameRosterId);
ALTER TABLE GMBaseballPlayerStat ADD CONSTRAINT PK_GMBaseballPlayerStat_OrgPlayer FOREIGN KEY (PlayerId)
	REFERENCES OrgPlayer(PlayerId);
ALTER TABLE GMBaseballPlayerStat ADD CONSTRAINT Fk_GMBaseballPlayerStat_UserInfo1 FOREIGN KEY (CreatedBy)
	REFERENCES UserInfo(UserId)
ALTER TABLE GMBaseballPlayerStat ADD CONSTRAINT Fk_GMBaseballPlayerStat_UserInfo2 FOREIGN KEY (UpdatedBy)
	REFERENCES UserInfo(UserId)
ALTER TABLE GMBaseballPlayerStat ADD CONSTRAINT Fk_GMBaseballPlayerStat_UserInfo3 FOREIGN KEY (DeletedBy)
	REFERENCES UserInfo(UserId);
	
ALTER TABLE GMBaseballPlayerStat DROP COLUMN Average;
	
	
--=========== 22-Dec-2015 ==========
ALTER TABLE GMBaseballPlayerStat DROP COLUMN Average;
-- Exercise, Drill, Bio-metrics, Stats
CREATE TABLE KpmType
(
	KpmTypeId	INT IDENTITY
	,KpmTypeName	VARCHAR(60)
	,LookupName		VARCHAR(60)
	,IsActive		BIT
	,CreatedDate 	DATETIME
	,UpdatedDate	DATETIME
	,DeletedDate	DATETIME
);
ALTER TABLE KpmType ADD CONSTRAINT PK_KpmType PRIMARY KEY (KpmTypeId);

INSERT INTO KpmType
(KpmTypeName, LookupName, IsActive, CreatedDate)
VALUES
('Exercise','exercise', 1, GETUTCDATE()),
('Drill','drill', 1, GETUTCDATE()),
('Biometrics','biometrics', 1, GETUTCDATE()),
('Stats','stats', 1, GETUTCDATE());

/*
CREATE TABLE KpmCategory
(
	KpmCategoryId		INT IDENTITY
	,KpmCategoryName	VARCHAR(60)
	,SportsId			INT
	,KpmTypeId			INT
	,PBActivityCategoryId INT	-- ONLY IF KpmType is Exercise and Drill
	,StatTypeId			INT 	-- ONLY IF KpmType is Stat
	,PBActivityId		INT		-- ONLY IF KpmType is Exercise and Drill
	,GameStatisticsId	INT		-- ONLY IF KpmType is Stat
	,BioCategoryId		INT 	-- ONLY IF KpmTyhpe is Biometrics
	,IsActive			BIT
	,CreatedBy			INT
	,CreatedDate 	DATETIME
	,UpdatedBy		INT
	,UpdatedDate	DATETIME
	,DeletedBy		INT
	,DeletedDate	DATETIME
);
ALTER TABLE KpmCategory ADD CONSTRAINT Pk_KpmCategory PRIMARY KEY (KpmCategoryId);
ALTER TABLE KpmCategory ADD CONSTRAINT Fk_KpmCategory_SportsType FOREIGN KEY (SportsId)
	REFERENCES SportsType (SportsId);
ALTER TABLE KpmCategory ADD CONSTRAINT Fk_KpmCategory_KpmType FOREIGN KEY (KpmTypeId)
	REFERENCES KpmType (KpmTypeId);
ALTER TABLE KpmCategory ADD CONSTRAINT Fk_KpmCategory_PBActivityCategory FOREIGN KEY (PBActivityCategoryId)
	REFERENCES PBActivityCategory (PBActivityCategoryId);
ALTER TABLE KpmCategory ADD CONSTRAINT Fk_KpmCategory_PPNStatType FOREIGN KEY (StatTypeId)
	REFERENCES PPNStatType (StatTypeId);
ALTER TABLE KpmCategory ADD CONSTRAINT Fk_KpmCategory_PBActivity FOREIGN KEY (PBActivityId)
	REFERENCES PBActivity (PBActivityId);
ALTER TABLE KpmCategory ADD CONSTRAINT Fk_KpmCategory_GameStatistics FOREIGN KEY (GameStatisticsId)
	REFERENCES GameStatistics (GameStatisticsId);
ALTER TABLE KpmCategory ADD CONSTRAINT Fk_KpmCategory_BioCategory FOREIGN KEY (BioCategoryId)
	REFERENCES BioCategory (BioCategoryId);
ALTER TABLE KpmCategory ADD CONSTRAINT Fk_KpmCategory_UserInfo1 FOREIGN KEY (CreatedBy)
	REFERENCES UserInfo(UserId)
ALTER TABLE KpmCategory ADD CONSTRAINT Fk_KpmCategory_UserInfo2 FOREIGN KEY (UpdatedBy)
	REFERENCES UserInfo(UserId)
ALTER TABLE KpmCategory ADD CONSTRAINT Fk_KpmCategory_UserInfo3 FOREIGN KEY (DeletedBy)
	REFERENCES UserInfo(UserId);
*/
DROP TABLE KpmCategory;
-- this is map of KMP for which type of activity
CREATE TABLE Kpm
(
	KpmId		INT IDENTITY
	,KpmName	VARCHAR(60)
	,OwnerOrganizationId		INT		-- IF KPM is set by Organization coach
	,OwnerUserId		INT
	,SportsId			INT
	,KpmTypeId			INT			-- Exercise, Drill, Bio-metrics, Stats
	,KpmSubTypeId		INT			--PBActivityCategoryId (for Exercise and Drill),StatTypeId (For Stat) and NULL (For Bio-metrics)
	,KpmOf				INT			--PBActivityId (for Exercise and Drill),GameStatisticsId (For Stat) and BioCategoryId (For Bio-metrics)
	,IsActive			BIT
	,CreatedBy			INT
	,CreatedDate 	DATETIME
	,UpdatedBy		INT
	,UpdatedDate	DATETIME
	,DeletedBy		INT
	,DeletedDate	DATETIME
);
ALTER TABLE Kpm ADD CONSTRAINT Pk_Kpm PRIMARY KEY (KpmId);
ALTER TABLE Kpm ADD CONSTRAINT Fk_Kpm_SportsType FOREIGN KEY (SportsId)
	REFERENCES SportsType (SportsId);
ALTER TABLE Kpm ADD CONSTRAINT Fk_Kpm_KpmType FOREIGN KEY (KpmTypeId)
	REFERENCES KpmType (KpmTypeId);
ALTER TABLE Kpm ADD CONSTRAINT Fk_Kpm_OrganizationInfo FOREIGN KEY (OwnerOrganizationId)
	REFERENCES OrganizationInfo (OrganizationId);
ALTER TABLE Kpm ADD CONSTRAINT Fk_Kpm_UserInfo0 FOREIGN KEY (OwnerUserId)
	REFERENCES UserInfo (UserId);
ALTER TABLE Kpm ADD CONSTRAINT Fk_Kpm_UserInfo1 FOREIGN KEY (CreatedBy)
	REFERENCES UserInfo(UserId)
ALTER TABLE Kpm ADD CONSTRAINT Fk_Kpm_UserInfo2 FOREIGN KEY (UpdatedBy)
	REFERENCES UserInfo(UserId)
ALTER TABLE Kpm ADD CONSTRAINT Fk_Kpm_UserInfo3 FOREIGN KEY (DeletedBy)
	REFERENCES UserInfo(UserId);
	
--=========
ALTER TABLE PBTemplate ADD IsActive BIT, InactivatedBy INT;
update pbTemplate set isActive = 1;

ALTER TABLE PBActivity ADD IsActive BIT, InactivatedBy INT;
update PBActivity set isActive = 1;

--======= 30-Dec-2015 ============
UPDATE EventMeta SET ProgramTypeCode = 'TRAINING' WHERE ProgramTypeCode = 'PROGRAM'

UPDATE ProgramType
SET ProgramTypeCode = 'TRAINING'
, ProgramTypeName = 'Training Plan'
WHERE ProgramTypeCode = 'PROGRAM';

ALTER TABLE ProgramType ADD IsForPlayer BIT, IsForCoach BIT;


Update ProgramType SET IsForPlayer = 1 where ProgramTypecode NOT IN ('TRYOUT');

Update ProgramType SET IsForCoach = 1 where ProgramTypecode NOT IN ('SELFEVAL');

Update ProgramType SET IsForPlayer = 0 where ProgramTypecode ='TRYOUT';

--=
UPDATE EventType set IsActive = 0 where EventTypeName In ('Practice','Event','Personal');
UPDATE EventType set EventTypeName = 'Camp' WHERE EventTypeName = 'Workout';
ALTER TABLE EventType ADD IsForPlayer BIT, IsForCoach BIT;
Update EventType SET IsForCoach = 1 where EventTypeName NOT In ('Practice','Event','Personal');
Update EventType SET IsForPlayer = 1 where EventTypeName  In ('Class','Meeting','Program','Other');

--====
-- RENAME TABLE NAME kpmcategory to kpm
exec sp_rename 'KpmCategory','Kpm'
-- TO RENAME COLUMN 
exec sp_rename 'Kpm.KpmCategoryId','KpmId','COLUMN'
exec sp_rename 'Kpm.KpmCategoryName','KpmName','COLUMN'


ALTER TABLE Kpm DROP CONSTRAINT Fk_KpmCategory_SportsType 
ALTER TABLE Kpm DROP CONSTRAINT Fk_KpmCategory_KpmType 
ALTER TABLE Kpm DROP CONSTRAINT Fk_KpmCategory_OrganizationInfo 
ALTER TABLE Kpm DROP CONSTRAINT Fk_KpmCategory_UserInfo0 
ALTER TABLE Kpm DROP CONSTRAINT Fk_KpmCategory_UserInfo1 
ALTER TABLE Kpm DROP CONSTRAINT Fk_KpmCategory_UserInfo2 
ALTER TABLE Kpm DROP CONSTRAINT Fk_KpmCategory_UserInfo3
	
ALTER TABLE Kpm drop CONSTRAINT Pk_KpmCategory

--==
ALTER TABLE Kpm ADD CONSTRAINT Pk_Kpm PRIMARY KEY (KpmId);
ALTER TABLE Kpm ADD CONSTRAINT Fk_Kpm_SportsType FOREIGN KEY (SportsId)
	REFERENCES SportsType (SportsId);
ALTER TABLE Kpm ADD CONSTRAINT Fk_Kpm_KpmType FOREIGN KEY (KpmTypeId)
	REFERENCES KpmType (KpmTypeId);
ALTER TABLE Kpm ADD CONSTRAINT Fk_Kpm_OrganizationInfo FOREIGN KEY (OwnerOrganizationId)
	REFERENCES OrganizationInfo (OrganizationId);
ALTER TABLE Kpm ADD CONSTRAINT Fk_Kpm_UserInfo0 FOREIGN KEY (OwnerUserId)
	REFERENCES UserInfo (UserId);
ALTER TABLE Kpm ADD CONSTRAINT Fk_Kpm_UserInfo1 FOREIGN KEY (CreatedBy)
	REFERENCES UserInfo(UserId)
ALTER TABLE Kpm ADD CONSTRAINT Fk_Kpm_UserInfo2 FOREIGN KEY (UpdatedBy)
	REFERENCES UserInfo(UserId)
ALTER TABLE Kpm ADD CONSTRAINT Fk_Kpm_UserInfo3 FOREIGN KEY (DeletedBy)
	REFERENCES UserInfo(UserId);
	
---==========
DROP PROCEDURE [dbo].[Kpm.KpmCategory.Get] -- changed to [dbo].[Kpm.Kpm.Get]


DROP PROCEDURE [dbo].[Kpm.KpmCategory.Update] -- changed to [dbo].[Kpm.Kpm.Update]

--=============
INSERT INTO ProgramType 
(EventTypeId, ProgramTypeCode, ProgramTypeName, IsEvaluationRequired, CreatedDate, IsForPlayer ,IsForCoach)
Values
((SELECT EventTypeId FROM EventType where EventTypeName = 'Program'), 'CAMP', 'Camp', 1, GETUTCDATE(), 0, 1);


INSERT INTO PBActivityCategory
(PBActivityTypeId, LookupName, ActivityCategoryName, DisplayOrder, IsActive,CreatedDate,SportsId)
Values
((Select PBActivityTypeId FROM PBActivityType WHERE LookupName = 'Drill'), 'pitching', 'Pitching',1,1, GETUTCDATE(), 
	(select SportsId FROM SportsType Where DefSportsId = 'baseball'));
	
--=============
update programType SET IsForCoach = 0 WHERE ProgramTypeCode = 'SELFEVAL'
	
INSERT INTO Position 
(PositionName, IsActive, CreatedDate, ShortName, DisplayOrder,SportsId)
Values
('Goal Keeper', 1, GETUTCDATE(), 'GK', 1, (SELECT SportsId FROM SportsType Where DefSportsId = 'football')),
('Defender' , 1, GETUTCDATE(), 'DEF', 1, (SELECT SportsId FROM SportsType Where DefSportsId = 'football')),
('Mid Fielder' , 1, GETUTCDATE(), 'MF', 1, (SELECT SportsId FROM SportsType Where DefSportsId = 'football')),
('Striker' , 1, GETUTCDATE(), 'STK', 1, (SELECT SportsId FROM SportsType Where DefSportsId = 'football'));	

