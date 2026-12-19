--========== 02-May-2016 ============
UPDATE ContractStatus 
SET
	StatusName = 'Terminated' 
where StatusName = 'Terminate' 

ALTER TABLE Position
ADD CONSTRAINT FK_Position_SportsType
FOREIGN KEY (SportsId)
REFERENCES SportsType(SportsId)

--============ 04-MAY-2016 =============
ALTER TABLE PPNStatType ADD LookupName VARCHAR(100)

INSERT INTO PPNStatType
(SportsId, StatTypeName, ShortName, DisplayOrder, IsActive, CreatedDate, LookupName)
VALUES
((SELECT SportsId FROM SportsType WHERE DefSportsId = 'soccer'),'GoalKeeper Statistics','GK Stat', 1,1, GETUTCDATE(), 'keeperstat'),
((SELECT SportsId FROM SportsType WHERE DefSportsId = 'soccer'),'General Statistics','General', 1,1, GETUTCDATE(), 'playergeneralstat'),
((SELECT SportsId FROM SportsType WHERE DefSportsId = 'soccer'),'Team Statistics','Team Stat', 1,1, GETUTCDATE(), 'teamStat');

ALTER TABLE GameStatistics ADD LookupName VARCHAR(100);
ALTER TABLE PPNStatType ADD IsTeamStat BIT;


CREATE TABLE PlayerStatValues
(
	PlayerStatValuesId		INT IDENTITY
	,GameRosterId			BIGINT
	,PlayerId				INT
	,GameStatisticsId		INT
	,StatValue				NUMERIC(6,2)
	,CreatedBy				INT
	,CreatedDate			DATETIME
	,UpdatedBy				INT
	,UpdatedDate			DATETIME
	,DeletedBy				INT
	,DeletedDate			DATETIME
);


--============= 05-May-2016 ==============
update PPNStatType
SET IsTeamStat = 1
where LookupName = 'TeamStat';


INSERT INTO GameStatistics
(StatTypeId, StatName, ShortName, DisplayOrder, IsActive, CreatedDate, LookupName)
VALUES
((SELECT StatTypeId FROM PPNStatType WHERE LookupName = 'keeperstat'), 'Goal Saves', 'S', 1,1,GETUTCDATE(), 'goalsaves'),
((SELECT StatTypeId FROM PPNStatType WHERE LookupName = 'keeperstat'), 'Penalty Saves', 'PS', 1,1,GETUTCDATE(), 'penaltysaves'),
((SELECT StatTypeId FROM PPNStatType WHERE LookupName = 'keeperstat'), 'Save Percentage', 'S%', 1,1,GETUTCDATE(), 'savepercentage'),
((SELECT StatTypeId FROM PPNStatType WHERE LookupName = 'playergeneralstat'), 'Game Started', 'GS', 1,1,GETUTCDATE(), 'gamestarted'),
((SELECT StatTypeId FROM PPNStatType WHERE LookupName = 'playergeneralstat'), 'Minutes Played', 'MP', 1,1,GETUTCDATE(), 'minutesplayed'),
((SELECT StatTypeId FROM PPNStatType WHERE LookupName = 'playergeneralstat'), 'Goals', 'G', 1,1,GETUTCDATE(), 'goals'),
((SELECT StatTypeId FROM PPNStatType WHERE LookupName = 'playergeneralstat'), 'Assists', 'A', 1,1,GETUTCDATE(), 'assists'),
((SELECT StatTypeId FROM PPNStatType WHERE LookupName = 'playergeneralstat'), 'Penalty Missed', 'PM', 1,1,GETUTCDATE(), 'penaltymissed'),
((SELECT StatTypeId FROM PPNStatType WHERE LookupName = 'playergeneralstat'), 'Yellow Cards', 'YC', 1,1,GETUTCDATE(), 'yellowcards'),
((SELECT StatTypeId FROM PPNStatType WHERE LookupName = 'playergeneralstat'), 'Red Cards', 'RC', 1,1,GETUTCDATE(), 'redcards'),
((SELECT StatTypeId FROM PPNStatType WHERE LookupName = 'playergeneralstat'), 'Shots on Goal', 'SOG', 1,1,GETUTCDATE(), 'shotsongoal'),
((SELECT StatTypeId FROM PPNStatType WHERE LookupName = 'playergeneralstat'), 'Fouls Committed', 'FC', 1,1,GETUTCDATE(), 'foulscommitted'),
((SELECT StatTypeId FROM PPNStatType WHERE LookupName = 'playergeneralstat'), 'Own Goal', 'OG', 1,1,GETUTCDATE(), 'owngoal'),
((SELECT StatTypeId FROM PPNStatType WHERE LookupName = 'teamstat'), 'Game Played', 'GP', 1,1,GETUTCDATE(), 'gameplayed'),
((SELECT StatTypeId FROM PPNStatType WHERE LookupName = 'teamstat'), 'Wins', 'W', 1,1,GETUTCDATE(), 'wins'),
((SELECT StatTypeId FROM PPNStatType WHERE LookupName = 'teamstat'), 'Losses', 'L', 1,1,GETUTCDATE(), 'losses'),
((SELECT StatTypeId FROM PPNStatType WHERE LookupName = 'teamstat'), 'Ties', 'T', 1,1,GETUTCDATE(), 'ties'),
((SELECT StatTypeId FROM PPNStatType WHERE LookupName = 'teamstat'), 'Goals Against', 'GA', 1,1,GETUTCDATE(), 'goalsagainst'),
((SELECT StatTypeId FROM PPNStatType WHERE LookupName = 'teamstat'), 'Goals For', 'GF', 1,1,GETUTCDATE(), 'goalsfor');

Insert into NotificationTemplate(Code, TriggerCondition, Title, Text, TextMobile, SendIN, Sender)
Values
	 ('RST0013','Game Roster Approved', 'Game Roster Created', 'You have been added in Game Roster for Event %EVENTNAME% scheduled from %FROMDATE% to %TODATE%','You have been added in Game Roster for Event %EVENTNAME% scheduled from %FROMDATE% to %TODATE%', 'web','Player')
	

Insert into NotificationTemplate(Code, TriggerCondition, Title, Text, TextMobile, SendIN, Sender)
Values
	 ('RST0014','Game Roster Approved', 'Coach assigned to Game Roster', 'You have been assigned to Game Roster for Event %EVENTNAME% scheduled from %FROMDATE% to %TODATE%','You have been assigned to Game Roster for Event %EVENTNAME% scheduled from %FROMDATE% to %TODATE%', 'web','Coach')

Insert into NotificationTemplate(Code, TriggerCondition, Title, Text, TextMobile, SendIN, Sender)
Values
	 ('RST0015','Game Roster submitted for approval', 'Important Notification - Game Roster has been submitted for approval', 'Game Roster for Event %EVENTNAME% has been submitted for approval by %USERNAME%','Game Roster for Event %EVENTNAME% has been submitted for approval by %USERNAME%', 'web','Coach')

Insert Into NotificationTemplateRecipients(NotificationTemplateId, Recipients)
Values
	((Select NotificationTemplateId from NotificationTemplate Where Code = 'RST0015'), 'OA'),
	((Select NotificationTemplateId from NotificationTemplate Where Code = 'RST0015'), 'RC')

--======== 06-May-2010 ============




/*
SELECT * FROM [dbo].[view_GameRosterAvailablePlayer]
WHERE LastSeasonTeamId = 111
*/

ALTER VIEW [dbo].[view_GameRosterAvailablePlayer]
AS
 SELECT
	
	A.PlayerId, 
	ISNULL((UI.FirstName +' '+ UI.LastName),UI.FirstName) AS UserFullName, 
	(SELECT [dbo].[fn_UserDisplayName] (UI.UserId)) AS DisplayName,
	CASE WHEN UP.[UserProfileImage] IS NOT NULL THEN UP.[UserProfileImage] ELSE '' END AS UserProfileImage, 
	OST.SeasonTeamId AS LastSeasonTeamId, 
	SeasonTeamName AS LastSeasonTeamName, 
	(SELECT [dbo].[FN_UserGraduation](0,UI.UserId)) AS GraduationYear,
	[dbo].[Fn.UserAge](OP.UserId, 1) AS PlayerAge,
	ISNULL(AV.AvailState, 'Available') AS AvailableState,
	ISNULL(CSV.DominantJSON, '') AS DominantJSON,
	ISNULL(PHT.HitterTypeName, '') AS PlayerHitterType,
	ISNULL(PP.PositionName, '') AS PlayerPosition,
	'' AS LastPosition,
	A.JerseyNumber
 FROM
	(
	SELECT PlayerId, SeasonTeamId, JerseyNumber 
	FROM
		(SELECT PlayerId, SeasonTeamId, JerseyNumber 
			FROM  OrgSeasonTeamRoster OSTR 
			WHERE DeletedDate IS NULL 
		UNION ALL
		SELECT PlayerId, EligibleSeasonTeamId, NULL JerseyNumber 
			FROM PlayerSeasonalEligibleTeam PET
			WHERE DeletedDate IS NULL) AS A
	) A
	JOIN OrgSeasonTeam OST ON a.SeasonTeamId = OST.SeasonTeamId
	JOIN OrgPlayer OP ON a.PlayerId = OP.PlayerId
	JOIN UserInfo UI ON OP.UserId = UI.UserId
	JOIN UserProfile UP ON UI.UserId = UP.UserId
	LEFT JOIN
		[dbo].[UserUnavailableNote] UN WITH (NOLOCK)
		ON UP.UserId = UN.UserId
		AND GETUTCDATE() BETWEEN FromDate AND ToDate
	LEFT JOIN	
		[dbo].[AvailableState] AV WITH (NOLOCK) 
		ON UN.AvailableId = AV.AvailableId
	LEFT JOIN 
		(		
		SELECT 
			PDS_A.UserId,
			DominantJSON = '[' +
			STUFF((SELECT ', ' + '{"DominantPlaceId":' + '"' + CAST(PDS_B.DominantPlaceId AS VARCHAR(4)) 
							   +'",' + '"DominantType":' + '"' + PDS_B.DominantType 
							   +'",' + '"ShortName":' + '"' + SDP_B.ShortName 
							   + '",' + + '"DominantPlaceName":' + '"' + SDP_B.DominantPlaceName +  '"}'
				   FROM 
						[dbo].[PlayerDominantSide] PDS_B WITH(NOLOCK)
					INNER JOIN 
						[dbo].[SportsDominantPlace] SDP_B WITH(NOLOCK) ON PDS_B.[DominantPlaceId] = SDP_B.[DominantPlaceId]
					WHERE PDS_B.UserId= PDS_A.UserId
					AND PDS_B.DeletedDate IS NULL
					AND SDP_B.DeletedDate IS NULL
				  FOR XML PATH('')), 1, 2, '')
			+ ']'
		FROM 
			[dbo].[PlayerDominantSide] PDS_A WITH(NOLOCK)
		WHERE PDS_A.DeletedDate Is NULL
		GROUP BY PDS_A.UserId
		) CSV
	ON UI.UserId = CSV.UserId
	LEFT JOIN 
		(
		
		SELECT 
			PH_A.UserId
			,HitterTypeName= 
			STUFF((SELECT ', ' + H.[HitterTypeName]
				   FROM 
						[dbo].[PlayerHitterType] PH_B WITH(NOLOCK)
					INNER JOIN 
						[dbo].[HitterType] H WITH(NOLOCK) ON PH_B.HitterTypeId= H.HitterTypeId
					WHERE 
						PH_B.UserId= PH_A.UserId
						AND PH_B.DeletedDate IS NULL
						AND H.DeletedDate IS NULL
					FOR XML PATH('')), 1, 2, '')
		FROM 
			[dbo].[PlayerHitterType] PH_A WITH(NOLOCK)
		WHERE PH_A.DeletedDate Is NULL
		GROUP BY PH_A.UserId
		) PHT
	ON UI.UserId = PHT.UserId
	LEFT JOIN 
		(		
		SELECT 
			PP_A.UserId
			,PositionName = 
			STUFF((SELECT ', ' + P.PositionName
				   FROM 
						[dbo].[PlayerPosition] PP_B WITH(NOLOCK)
					INNER JOIN 
						[dbo].[Position] P WITH(NOLOCK) ON PP_B.PositionId = P.PositionId
					WHERE PP_B.UserId= PP_A.UserId
					AND PP_B.SportsId = 1
					AND PP_B.DeletedDate IS NULL
					AND P.DeletedDate IS NULL
					--GROUP BY PP_B.PositionId
				  FOR XML PATH('')), 1, 2, '')
		FROM 
			[dbo].[PlayerPosition] PP_A WITH(NOLOCK)
		WHERE PP_A.DeletedDate Is NULL
		GROUP BY PP_A.UserId
		) PP
	ON UI.UserId = PP.UserId


--======= 10-May-2016 ==============

ALTER TABLE TryoutContract ADD OfferedOrganizatonId INT, OfferedSeasonId INT;

ALTER TABLE TryoutContract ADD OfferedSeasonTeamId INT;


--======= 11-May-2016 =============
ALTER TABLE TryoutContract drop column OfferedSeasonTeamId, OfferedOrganizatonId, OfferedSeasonId

CREATE TABLE TryoutEvent
(
	TryoutEventId			BIGINT NOT NULL
	,OfferedSeasonId		INT
	,OfferedSeasonTeamId	INT
	,CreatedDate			DATETIME
	,UpdatedDate			DATETIME
);
ALTER TABLE TryoutEvent ADD CONSTRAINT Pk_TryoutEvent PRIMARY KEY (TryoutEventId);
ALTER TABLE TryoutEvent ADD CONSTRAINT Fk_TryoutEvent_OrgSeason FOREIGN KEY (OfferedSeasonId)
	REFERENCES OrgSeason(SeasonId)
ALTER TABLE TryoutEvent ADD CONSTRAINT Fk_TryoutEvent_OrgSeasonTeam FOREIGN KEY (OfferedSeasonTeamId)
	REFERENCES OrgSeasonTeam(SeasonTeamId)
	
USE [TSqlToolbox]
ALTER TABLE [DateTimeUtil].[Timezone] ADD  DisplayOrder INT;
-- to display central time zone in first order 
update [DateTimeUtil].[Timezone] set DisplayOrder = 1 where id = 10
update [DateTimeUtil].[Timezone] set DisplayOrder = 2 where id = 15
update [DateTimeUtil].[Timezone] set DisplayOrder = 3 where id = 9
update [DateTimeUtil].[Timezone] set DisplayOrder = 4 where id = 6
update [DateTimeUtil].[Timezone] set DisplayOrder = 5 where id = 3
update [DateTimeUtil].[Timezone] set DisplayOrder = 6 where id = 4
update [DateTimeUtil].[Timezone] set DisplayOrder = 10 where UseInPPN = 1 and displayOrder IS NULL

	
--========= 13-May-2016 =============

ALTER TABLE GameStatistics ADD IsDerived BIT;


CREATE TABLE DerivedBaseStatMap
(
	DerivedBaseStatMapId	INT IDENTITY
	,DerivedstatId			INT
	,BaseStatId				INT
);
ALTER TABLE DerivedBaseStatMap ADD CONSTRAINT Pk_DerivedBaseStatMap PRIMARY KEY (DerivedBaseStatMapId);
ALTER TABLE DerivedBaseStatMap ADD CONSTRAINT Fk_DerivedBaseStatMap_GameStatistics1 FOREIGN KEY (DerivedStatId)
	REFERENCES GameStatistics (GameStatisticsId);
ALTER TABLE DerivedBaseStatMap ADD CONSTRAINT Fk_DerivedBaseStatMap_GameStatistics2 FOREIGN KEY (BaseStatId)
	REFERENCES GameStatistics (GameStatisticsId);
	
--to make global survey
Update Survey 
Set OrganizationId = null
	
--=======23rd May, 2016===

CREATE TABLE Location
(
	LocationId bigint identity(1,1) Primary Key,
	OrganizationId int Foreign Key references OrganizationInfo(OrganizationId),
	LocationName nvarchar(2000),
	Latitude decimal(9,6),
	Longitude decimal(9,6),
	Notes varchar(1000),
	Links nvarchar(Max),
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
