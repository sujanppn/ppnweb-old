Update MessageTemplate Set Body = '<p>Do not reply to this message. Your message will not be received.</p><p>Hi,</p> <p>Event "%EVENTNAME%" has been removed.<p><br/><br/><p>Don''t want to receive email from us? <a href="%WEBURL%/Unsubscribe?id=%UnsubEmail%">Unsubscribe</a></p>' where Name = 'EventDeletedNotifyMail'

--==== 08-MAR-2016 ===========
 INSERT INTO ContractStatus
(StatusName, IsActive, CreatedDate, UseFor, LookupName)
Values
('Released',1, GETUTCDATE(), 'contract', 'ReleasedContract');

UPDATE ContractStatus
SET
	StatusName = 'Terminate'
WHERE LookUpName = 'releasedUserstatus'

--== DELETING INTERVIEWED USER STATUS 
UPDATE OrganizationCoach
SET		ContractStatusId = 1
WHERE ContractStatusId = 4

UPDATE OrgSeasonTeamRoster
SET		ContractStatusId = 1
WHERE ContractStatusId = 4

UPDATE OrgUserStatus
SET		UserStatusId = 1
WHERE UserStatusId = 4

Delete FROM ContractStatus WHERE LookupName = 'intervieweduserstatus'

--=== Deleting New User Status

UPDATE OrgUserStatus
SET		UserStatusId = 1
WHERE UserStatusId = 15

Delete FROM ContractStatus WHERE LookupName = 'Newuserstatus'

---====
ALTER TABLE OrgUserStatus ADD Remarks VARCHAR(1000);

ALTER VIEW [dbo].[VWOrgUserLatestStatus]
AS
WITH PS AS (
SELECT Row_Number() OVER (partition by OrganizationId, UserId order by EffectiveDate Desc) AS RowNumber,
OrgUserStatusId, OrganizationId, UserId, UserStatusId, EffectiveDate
,CreatedBy, CreatedDate, UpdatedBy, UpdatedDate, DeletedBy, DeletedDate,Remarks
FROM OrgUserStatus
WHERE DeletedDate IS NULL)
SELECT RowNumber,
OrgUserStatusId, OrganizationId, UserId, UserStatusId, EffectiveDate
,CreatedBy, CreatedDate, UpdatedBy, UpdatedDate, DeletedBy, DeletedDate, Remarks
FROM PS
WHERE RowNumber = 1;

--===


/*This view is used to get player's current Seasons and associated season teams
*/
ALTER VIEW [dbo].[VWUserCurrentSeason] AS
SELECT OP.UserId, OP.PlayerId, OS.SeasonId, OST.SeasonTeamId, OST.SeasonTeamName
FROM
	[dbo].[OrgSeason] OS WITH (NOLOCK)
INNER JOIN
	[dbo].[OrgSeasonTeam] OST WITH (NOLOCK)
	ON OS.SeasonId = OST.SeasonId
INNER JOIN
	[dbo].[OrgSeasonTeamRoster] OSTR WITH (NOLOCK)
	ON OST.SeasonTeamId = OSTR.SeasonTeamId
INNER JOIN
	[dbo].[OrgPlayer] OP WITH (NOLOCK)
	ON OSTR.PlayerId = OP.PlayerId
INNER JOIN
	VWOrgUserLatestStatus VUL
	ON OP.OrganizationId = VUL.OrganizationId
	AND OP.UserId = VUL.UserId
WHERE VUL.UserStatusId NOT IN (Select StatusId FROM [dbo].[ContractStatus]
								WHERE UseFor ='userstatus' 
								AND LookupName = 'releasedUserstatus')
	AND CAST(GETUTCDATE() AS DATE) BETWEEN OS.SeasonStartDate AND OS.SeasonEndDate
	AND OS.DeletedDate IS NULL
	AND OST.DeletedDate IS NULL
	AND OSTR.DeletedDate IS NULL
	AND OP.DeletedDate IS NULL


/* Terminated user status user only*/
ALTER VIEW VWTerminatedUser
AS 
SELECT VUL.OrgUserStatusId, VUL.OrganizationId, VUL.UserId, VUL.UserStatusId, VUL.EffectiveDate, VUL.CreatedBy,VUL.CreatedDate, VUL.Remarks 
FROM 
	VWOrgUserLatestStatus VUL
INNER JOIN 
	[dbo].[ContractStatus] CS 
	ON VUL.UserStatusId = CS.StatusId
WHERE
	CS.DeletedDate IS NULL
	AND CS.LookupName = 'releasedUserstatus'

--========= 10-MAR-2016 ==============
/* THIS VIEW IS USED TO CALCULATE USER AGE IN YEAR, MONTH AND DAY BASED ON CURRENT UTC DATE*/
ALTER VIEW VWUserAge
AS
SELECT UserId, (CASE WHEN DAY(BirthDate) <= DAY(GETUTCDATE()) 
	THEN (CASE WHEN  MONTH(BirthDate) <= MONTH(GETUTCDATE()) THEN YEAR(GETUTCDATE()) - YEAR(BirthDate) ELSE YEAR(GETUTCDATE()) - YEAR(BirthDate) - 1 END)
	ELSE (CASE WHEN  MONTH(BirthDate) <= (MONTH(GETUTCDATE() - 1)) THEN YEAR(GETUTCDATE()) - YEAR(BirthDate) ELSE YEAR(GETUTCDATE()) - YEAR(BirthDate) - 1 END) END) AgeYear
	,(CASE WHEN DAY(BirthDate) <= DAY(GETUTCDATE()) 
	THEN (CASE WHEN  MONTH(BirthDate) <= MONTH(GETUTCDATE()) THEN MONTH(GETUTCDATE()) - MONTH(BirthDate) ELSE (MONTH(GETUTCDATE())+ 12) - MONTH(BirthDate) END)
	ELSE (CASE WHEN  MONTH(BirthDate) <= (MONTH(GETUTCDATE() - 1)) THEN  MONTH(GETUTCDATE()) - 1 - MONTH(BirthDate) ELSE (MONTH(GETUTCDATE())- 1 + 12) - MONTH(BirthDate) END) END) AgeMonth
	,(CASE WHEN DAY(BirthDate) <= DAY(GETUTCDATE()) 
	THEN DAY(GETUTCDATE()) - DAY(BirthDate)
	ELSE DAY(GETUTCDATE()) + 30 - DAY(BirthDate) END) AgeDay
	,BirthDate
FROM 
	[dbo].[UserProfile] WITH (NOLOCK)
WHERE
	DeletedDate IS NULL
	
---============= 11-Mar-2016 ===========

CREATE VIEW VWPlayerJersey
AS
SELECT OP.PlayerId, ISNULL(LV.JerSeyNumber, PD.PreferredJerseyNumber) AS JerseyNumber
FROM 
	[dbo].[OrgPlayer] OP WITH (NOLOCK)
INNER JOIN
	[dbo].[OrganizationInfo] OI WITH (NOLOCK)
	ON OP.OrganizationId = OI.OrganizationId
LEFT JOIN
	(SELECT 
		OP1.PlayerId
		,LastTeam.JerseyNumber
	FROM 
		[dbo].[OrgPlayer] OP1 WITH (NOLOCK)
	CROSS APPLY
		(SELECT
			TOP 1 ISNULL(LOST.[SeasonTeamName],'') AS SeasonTeamName
				, (CASE WHEN LSTR.JerseyNumber = 0 THEN NULL ELSE LSTR.JerseyNumber END ) AS JerSeyNumber
		FROM 
			[dbo].[OrgSeasonTeamRoster] LSTR WITH(NOLOCK) 

		INNER JOIN 
			[dbo].[OrgSeasonTeam] LOST WITH(NOLOCk) ON LSTR.SeasonTeamId = LOST.SeasonTeamId
		INNER JOIN 
			[dbo].[OrgSeason] LOS WITH(NOLOCK) ON LOS.SeasonId = LOST.SeasonId
		WHERE LSTR.PlayerId = OP1.PlayerId
		AND LOST.DeletedDate IS NULL
		AND LOS.DeletedDate IS NULL
		AND LSTR.DeletedDate IS NULL
		ORDER BY LOS.[SeasonStartDate] DESC
		) AS LastTeam
	) LV
	ON OP.PlayerId = LV.PlayerId
LEFT JOIN
	[dbo].[PlayerDraft] PD WITH (NOLOCK)
	ON OP.UserId = PD.UserId
	AND OI.DefaultSportsId = PD.SportsId
	AND PD.DeletedDate IS NULL
WHERE
	OP.DeletedDate IS NULL
	AND OI.DeletedDate IS NULL
	
--====
DROP Function [dbo].[Fn.JerseyNumber.Get]

--===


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
		SELECT PlayerId, SeasonTeamId, NULL JerseyNumber 
			FROM PlayerEligibleTeam PET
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


--========================15-Mar-2016==============================

Insert into NotificationTemplate(Code, TriggerCondition, Title, Text, TextMobile, SendIN, Sender)
Values
	 ('ORG0009','Coach assigned to team', 'Notification - Coach assigned to team', 'Congratulations! You have been assigned to team %TEAMNAME% %TEAMSKILLLEVEL%', 'Congratulations! You have been assigned to team %TEAMNAME% %TEAMSKILLLEVEL%', 'web','Coach')

Create Table Version
(
	VersionId INT IDENTITY,
	VersionName VARCHAR(100),
	VersionNumber VARCHAR(10),
	Platform VARCHAR(20),
	StartDate DATETIME,
	EndDate DATETIME
)

ALTER TABLE Version ADD PRIMARY KEY (VersionId)

--============ 16-Mar-2016 ============
Update MeasurementUnit
SET 
	ShortName = 'kph'
WHERE LookUpName = 'kilometersperhour';

update 
	Measurementtype
	set DeletedDate = GETUTCDATE()
	,IsActive = 0
where  LookUpName in ('reps','sets','accuracy');

--=== for soccer

INSERT INTO PBActivityCategory
(PBActivityTypeId, LookupName, ActivityCategoryName, DisplayOrder, IsActive, CreatedDate, SportsId)
Values
((SELECT PBActivityTYpeId FROM PBActivityType WHERE	LookupName = 'Drill'),'dribbling','Dribbling',1,1, GETUTCDATE(), (SELECT SportsId FROM SportsType where DefSportsId = 'soccer')),
((SELECT PBActivityTYpeId FROM PBActivityType WHERE	LookupName = 'Drill'),'passing','Passing',1,1, GETUTCDATE(), (SELECT SportsId FROM SportsType where DefSportsId = 'soccer')),
((SELECT PBActivityTYpeId FROM PBActivityType WHERE	LookupName = 'Drill'),'receiving','Receiving',1,1, GETUTCDATE(), (SELECT SportsId FROM SportsType where DefSportsId = 'soccer')),
((SELECT PBActivityTYpeId FROM PBActivityType WHERE	LookupName = 'Drill'),'heading','Heading',1,1, GETUTCDATE(), (SELECT SportsId FROM SportsType where DefSportsId = 'soccer')),
((SELECT PBActivityTYpeId FROM PBActivityType WHERE	LookupName = 'Drill'),'crossing','Crossing',1,1, GETUTCDATE(), (SELECT SportsId FROM SportsType where DefSportsId = 'soccer')),
((SELECT PBActivityTYpeId FROM PBActivityType WHERE	LookupName = 'Drill'),'possession','Possession',1,1, GETUTCDATE(), (SELECT SportsId FROM SportsType where DefSportsId = 'soccer')),
((SELECT PBActivityTYpeId FROM PBActivityType WHERE	LookupName = 'Drill'),'defending','Defending',1,1, GETUTCDATE(), (SELECT SportsId FROM SportsType where DefSportsId = 'soccer')),
((SELECT PBActivityTYpeId FROM PBActivityType WHERE	LookupName = 'Drill'),'attacking','Attacking',1,1, GETUTCDATE(), (SELECT SportsId FROM SportsType where DefSportsId = 'soccer')),
((SELECT PBActivityTYpeId FROM PBActivityType WHERE	LookupName = 'Drill'),'shooting','Shooting',1,1, GETUTCDATE(), (SELECT SportsId FROM SportsType where DefSportsId = 'soccer')),
((SELECT PBActivityTYpeId FROM PBActivityType WHERE	LookupName = 'Drill'),'goalkeeping','Goal Keeping',1,1, GETUTCDATE(), (SELECT SportsId FROM SportsType where DefSportsId = 'soccer')),
((SELECT PBActivityTYpeId FROM PBActivityType WHERE	LookupName = 'Drill'),'warmup','Warm-up',1,1, GETUTCDATE(), (SELECT SportsId FROM SportsType where DefSportsId = 'soccer')),
((SELECT PBActivityTYpeId FROM PBActivityType WHERE	LookupName = 'Drill'),'fun','Fun',1,1, GETUTCDATE(), (SELECT SportsId FROM SportsType where DefSportsId = 'soccer')),
((SELECT PBActivityTYpeId FROM PBActivityType WHERE	LookupName = 'Drill'),'offense','Offense',1,1, GETUTCDATE(), (SELECT SportsId FROM SportsType where DefSportsId = 'soccer')),
((SELECT PBActivityTYpeId FROM PBActivityType WHERE	LookupName = 'Drill'),'stretching','Stretching',1,1, GETUTCDATE(), (SELECT SportsId FROM SportsType where DefSportsId = 'soccer')),
((SELECT PBActivityTYpeId FROM PBActivityType WHERE	LookupName = 'Drill'),'situation','Situation',1,1, GETUTCDATE(), (SELECT SportsId FROM SportsType where DefSportsId = 'soccer')),
((SELECT PBActivityTYpeId FROM PBActivityType WHERE	LookupName = 'Drill'),'indoor','Indoor',1,1, GETUTCDATE(), (SELECT SportsId FROM SportsType where DefSportsId = 'soccer'));

--=======

INSERT INTO PBActivityTypeCategory
(PBTemplateCategoryId, SportsId, PBActivityTypeId,PBActivityCategoryId, CreatedDate)
VALUES
((SELECT PBTemplateCategoryId FROM PBTemplateCategory where LookupName = 'sports'),(select SportsId from sportsType where DefSportsId = 'soccer'),
	(SELECT PbActivityTypeId FROM PBActivityType WHERE LookupName = 'drill'),
	(SELECT PBActivityCategoryId FROM PBActivityCategory where LookupName = 'dribbling' and sportsId = (select SportsId from sportsType where DefSportsId = 'soccer')),
	GETUTCDATE()),
((SELECT PBTemplateCategoryId FROM PBTemplateCategory where LookupName = 'sports'),(select SportsId from sportsType where DefSportsId = 'soccer'),
	(SELECT PbActivityTypeId FROM PBActivityType WHERE LookupName = 'drill'),
	(SELECT PBActivityCategoryId FROM PBActivityCategory where LookupName = 'passing' and sportsId = (select SportsId from sportsType where DefSportsId = 'soccer')),
	GETUTCDATE()),
((SELECT PBTemplateCategoryId FROM PBTemplateCategory where LookupName = 'sports'),(select SportsId from sportsType where DefSportsId = 'soccer'),
	(SELECT PbActivityTypeId FROM PBActivityType WHERE LookupName = 'drill'),
	(SELECT PBActivityCategoryId FROM PBActivityCategory where LookupName = 'receiving' and sportsId = (select SportsId from sportsType where DefSportsId = 'soccer')),
	GETUTCDATE()),
((SELECT PBTemplateCategoryId FROM PBTemplateCategory where LookupName = 'sports'),(select SportsId from sportsType where DefSportsId = 'soccer'),
	(SELECT PbActivityTypeId FROM PBActivityType WHERE LookupName = 'drill'),
	(SELECT PBActivityCategoryId FROM PBActivityCategory where LookupName = 'heading' and sportsId = (select SportsId from sportsType where DefSportsId = 'soccer')),
	GETUTCDATE()),
((SELECT PBTemplateCategoryId FROM PBTemplateCategory where LookupName = 'sports'),(select SportsId from sportsType where DefSportsId = 'soccer'),
	(SELECT PbActivityTypeId FROM PBActivityType WHERE LookupName = 'drill'),
	(SELECT PBActivityCategoryId FROM PBActivityCategory where LookupName = 'crossing' and sportsId = (select SportsId from sportsType where DefSportsId = 'soccer')),
	GETUTCDATE()),
((SELECT PBTemplateCategoryId FROM PBTemplateCategory where LookupName = 'sports'),(select SportsId from sportsType where DefSportsId = 'soccer'),
	(SELECT PbActivityTypeId FROM PBActivityType WHERE LookupName = 'drill'),
	(SELECT PBActivityCategoryId FROM PBActivityCategory where LookupName = 'possession' and sportsId = (select SportsId from sportsType where DefSportsId = 'soccer')),
	GETUTCDATE()),
((SELECT PBTemplateCategoryId FROM PBTemplateCategory where LookupName = 'sports'),(select SportsId from sportsType where DefSportsId = 'soccer'),
	(SELECT PbActivityTypeId FROM PBActivityType WHERE LookupName = 'drill'),
	(SELECT PBActivityCategoryId FROM PBActivityCategory where LookupName = 'defending' and sportsId = (select SportsId from sportsType where DefSportsId = 'soccer')),
	GETUTCDATE()),
((SELECT PBTemplateCategoryId FROM PBTemplateCategory where LookupName = 'sports'),(select SportsId from sportsType where DefSportsId = 'soccer'),
	(SELECT PbActivityTypeId FROM PBActivityType WHERE LookupName = 'drill'),
	(SELECT PBActivityCategoryId FROM PBActivityCategory where LookupName = 'attacking' and sportsId = (select SportsId from sportsType where DefSportsId = 'soccer')),
	GETUTCDATE()),
((SELECT PBTemplateCategoryId FROM PBTemplateCategory where LookupName = 'sports'),(select SportsId from sportsType where DefSportsId = 'soccer'),
	(SELECT PbActivityTypeId FROM PBActivityType WHERE LookupName = 'drill'),
	(SELECT PBActivityCategoryId FROM PBActivityCategory where LookupName = 'shooting' and sportsId = (select SportsId from sportsType where DefSportsId = 'soccer')),
	GETUTCDATE()),
((SELECT PBTemplateCategoryId FROM PBTemplateCategory where LookupName = 'sports'),(select SportsId from sportsType where DefSportsId = 'soccer'),
	(SELECT PbActivityTypeId FROM PBActivityType WHERE LookupName = 'drill'),
	(SELECT PBActivityCategoryId FROM PBActivityCategory where LookupName = 'goalkeeping' and sportsId = (select SportsId from sportsType where DefSportsId = 'soccer')),
	GETUTCDATE()),
((SELECT PBTemplateCategoryId FROM PBTemplateCategory where LookupName = 'sports'),(select SportsId from sportsType where DefSportsId = 'soccer'),
	(SELECT PbActivityTypeId FROM PBActivityType WHERE LookupName = 'drill'),
	(SELECT PBActivityCategoryId FROM PBActivityCategory where LookupName = 'warmup' and sportsId = (select SportsId from sportsType where DefSportsId = 'soccer')),
	GETUTCDATE()),
((SELECT PBTemplateCategoryId FROM PBTemplateCategory where LookupName = 'sports'),(select SportsId from sportsType where DefSportsId = 'soccer'),
	(SELECT PbActivityTypeId FROM PBActivityType WHERE LookupName = 'drill'),
	(SELECT PBActivityCategoryId FROM PBActivityCategory where LookupName = 'fun' and sportsId = (select SportsId from sportsType where DefSportsId = 'soccer')),
	GETUTCDATE()),
((SELECT PBTemplateCategoryId FROM PBTemplateCategory where LookupName = 'sports'),(select SportsId from sportsType where DefSportsId = 'soccer'),
	(SELECT PbActivityTypeId FROM PBActivityType WHERE LookupName = 'drill'),
	(SELECT PBActivityCategoryId FROM PBActivityCategory where LookupName = 'offense' and sportsId = (select SportsId from sportsType where DefSportsId = 'soccer')),
	GETUTCDATE()),
((SELECT PBTemplateCategoryId FROM PBTemplateCategory where LookupName = 'sports'),(select SportsId from sportsType where DefSportsId = 'soccer'),
	(SELECT PbActivityTypeId FROM PBActivityType WHERE LookupName = 'drill'),
	(SELECT PBActivityCategoryId FROM PBActivityCategory where LookupName = 'stretching' and sportsId = (select SportsId from sportsType where DefSportsId = 'soccer')),
	GETUTCDATE()),
((SELECT PBTemplateCategoryId FROM PBTemplateCategory where LookupName = 'sports'),(select SportsId from sportsType where DefSportsId = 'soccer'),
	(SELECT PbActivityTypeId FROM PBActivityType WHERE LookupName = 'drill'),
	(SELECT PBActivityCategoryId FROM PBActivityCategory where LookupName = 'situation' and sportsId = (select SportsId from sportsType where DefSportsId = 'soccer')),
	GETUTCDATE()),
((SELECT PBTemplateCategoryId FROM PBTemplateCategory where LookupName = 'sports'),(select SportsId from sportsType where DefSportsId = 'soccer'),
	(SELECT PbActivityTypeId FROM PBActivityType WHERE LookupName = 'drill'),
	(SELECT PBActivityCategoryId FROM PBActivityCategory where LookupName = 'indoor' and sportsId = (select SportsId from sportsType where DefSportsId = 'soccer')),
	GETUTCDATE())
	
--============ 17-Mar-2016 ==============
ALTER TABLE AgeGroup ADD DefaultShortName VARCHAR(10);

UPDATE AgeGroup 
	SET DefaultShortName = 'U'+ substring(shortName,1,2)
WHERE
	GroupId < 13
	
--=== Player latest evaluation organizationwise


CREATE VIEW VWLatestEval  AS
WITH Eval AS
(SELECT ROW_NUMBER() OVER (PARTITION BY T.UserId, EM.OwnerOrganizationId ORDER BY EM.StartDate DESC) AS RowNumber
,T.TryoutId, T.EventMetaId, T.UserId, EM.OwnerOrganizationId AS OrganizationId, T.TryoutNumber
,T.TotalScore, T.AverageScore, T.CreateDate, T.CreatedBy, T.HasAttended 
	FROM 
		[dbo].[Tryouts] T WITH (NOLOCK)
	INNER JOIN
		[dbo].[EventMeta] EM WITH (NOLOCK)
		ON T.EventMetaId = EM.EventMetaId
	where ISNULL(T.AverageScore,0) > 0
	AND ISNULL(EM.OwnerOrganizationId,0) <> 0 
	AND EM.deletedDate IS NULL
	AND T.DeletedDate IS NULL
)
SELECT RowNumber
,  TryoutId, EventMetaId,UserId, OrganizationId
,TryoutNumber, TotalScore, AverageScore, HasAttended
,CreatedBy, CreateDate
FROM Eval
WHERE RowNumber = 1



--========== 18-Mar-2016 ============

INSERT INTO	ActivitySubType
(ActivitySubTypeName, DisplayOrder, CreatedDate, SportsId, PBActivityTypeId)
VALUES
('Off Field', 1, GETUTCDATE(), (Select SportsId FROM SportsType WHERE DefSportsId = 'soccer'),
	(SELECT PbActivityTypeId FROM PBActivityType WHERE LookupName = 'drill')),
('Full Field', 1, GETUTCDATE(), (Select SportsId FROM SportsType WHERE DefSportsId = 'soccer'),
	(SELECT PbActivityTypeId FROM PBActivityType WHERE LookupName = 'drill')),
('Half Field', 1, GETUTCDATE(), (Select SportsId FROM SportsType WHERE DefSportsId = 'soccer'),
	(SELECT PbActivityTypeId FROM PBActivityType WHERE LookupName = 'drill')),
('Third Field', 1, GETUTCDATE(), (Select SportsId FROM SportsType WHERE DefSportsId = 'soccer'),
	(SELECT PbActivityTypeId FROM PBActivityType WHERE LookupName = 'drill')),
('Quarter Field', 1, GETUTCDATE(), (Select SportsId FROM SportsType WHERE DefSportsId = 'soccer'),
	(SELECT PbActivityTypeId FROM PBActivityType WHERE LookupName = 'drill')),
('Cross Field', 1, GETUTCDATE(), (Select SportsId FROM SportsType WHERE DefSportsId = 'soccer'),
	(SELECT PbActivityTypeId FROM PBActivityType WHERE LookupName = 'drill')),
('Small Area', 1, GETUTCDATE(), (Select SportsId FROM SportsType WHERE DefSportsId = 'soccer'),
	(SELECT PbActivityTypeId FROM PBActivityType WHERE LookupName = 'drill'));



INSERT ActivityGroup
(SportsId, ProgramTypeCode, ActivityGroupName, CreatedDate)
values
((SELECT SportsId FROM SportsType where DefSportsId = 'soccer'),'TRYOUT', 'Dribbling', GETUTCDATE()),
((SELECT SportsId FROM SportsType where DefSportsId = 'soccer'),'TRYOUT', 'Passing', GETUTCDATE()),
((SELECT SportsId FROM SportsType where DefSportsId = 'soccer'),'TRYOUT', 'Receiving', GETUTCDATE()),
((SELECT SportsId FROM SportsType where DefSportsId = 'soccer'),'TRYOUT', 'Heading', GETUTCDATE()),
((SELECT SportsId FROM SportsType where DefSportsId = 'soccer'),'TRYOUT', 'Crossing', GETUTCDATE()),
((SELECT SportsId FROM SportsType where DefSportsId = 'soccer'),'TRYOUT', 'Possession', GETUTCDATE()),
((SELECT SportsId FROM SportsType where DefSportsId = 'soccer'),'TRYOUT', 'Defending', GETUTCDATE()),
((SELECT SportsId FROM SportsType where DefSportsId = 'soccer'),'TRYOUT', 'Attacking', GETUTCDATE()),
((SELECT SportsId FROM SportsType where DefSportsId = 'soccer'),'TRYOUT', 'Shooting', GETUTCDATE()),
((SELECT SportsId FROM SportsType where DefSportsId = 'soccer'),'TRYOUT', 'Goal Keeping', GETUTCDATE()),
((SELECT SportsId FROM SportsType where DefSportsId = 'soccer'),'TRYOUT', 'Warm-up', GETUTCDATE()),
((SELECT SportsId FROM SportsType where DefSportsId = 'soccer'),'TRYOUT', 'Fun', GETUTCDATE()),
((SELECT SportsId FROM SportsType where DefSportsId = 'soccer'),'TRYOUT', 'Indoor', GETUTCDATE()),
((SELECT SportsId FROM SportsType where DefSportsId = 'soccer'),'TRYOUT', 'Offense', GETUTCDATE()),
((SELECT SportsId FROM SportsType where DefSportsId = 'soccer'),'TRYOUT', 'Stretching', GETUTCDATE()),
((SELECT SportsId FROM SportsType where DefSportsId = 'soccer'),'TRYOUT', 'Situations', GETUTCDATE()),
((SELECT SportsId FROM SportsType where DefSportsId = 'soccer'),'TRYOUT', 'Intangible', GETUTCDATE());

--============== FOR HOCKEY =========== update on local and demo
INSERT INTO PBActivityCategory
(PBActivityTypeId, LookupName, ActivityCategoryName, DisplayOrder, IsActive, CreatedDate, SportsId)
Values
((SELECT PBActivityTYpeId FROM PBActivityType WHERE	LookupName = 'Drill'),'stretching','Stretching',1,1, GETUTCDATE()
	, (SELECT SportsId FROM SportsType where DefSportsId = 'hockey')),
((SELECT PBActivityTYpeId FROM PBActivityType WHERE	LookupName = 'Drill'),'backchecking','Backchecking',1,1, GETUTCDATE()
	, (SELECT SportsId FROM SportsType where DefSportsId = 'hockey')),
((SELECT PBActivityTYpeId FROM PBActivityType WHERE	LookupName = 'Drill'),'competitive','Competitive',1,1, GETUTCDATE()
	, (SELECT SportsId FROM SportsType where DefSportsId = 'hockey')),
((SELECT PBActivityTYpeId FROM PBActivityType WHERE	LookupName = 'Drill'),'goalie','Goalie',1,1, GETUTCDATE()
	, (SELECT SportsId FROM SportsType where DefSportsId = 'hockey')),
((SELECT PBActivityTYpeId FROM PBActivityType WHERE	LookupName = 'Drill'),'passing','Passing',1,1, GETUTCDATE()
	, (SELECT SportsId FROM SportsType where DefSportsId = 'hockey')),
((SELECT PBActivityTYpeId FROM PBActivityType WHERE	LookupName = 'Drill'),'puckcontrol','Puck Control',1,1, GETUTCDATE()
	, (SELECT SportsId FROM SportsType where DefSportsId = 'hockey')),
((SELECT PBActivityTYpeId FROM PBActivityType WHERE	LookupName = 'Drill'),'shooting','Shooting',1,1, GETUTCDATE()
	, (SELECT SportsId FROM SportsType where DefSportsId = 'hockey')),
((SELECT PBActivityTYpeId FROM PBActivityType WHERE	LookupName = 'Drill'),'skating','Skating',1,1, GETUTCDATE()
	, (SELECT SportsId FROM SportsType where DefSportsId = 'hockey')),
((SELECT PBActivityTYpeId FROM PBActivityType WHERE	LookupName = 'Drill'),'smallareagame','Small Area Game',1,1, GETUTCDATE()
	, (SELECT SportsId FROM SportsType where DefSportsId = 'hockey')),
((SELECT PBActivityTYpeId FROM PBActivityType WHERE	LookupName = 'Drill'),'speed&quickness','Speed & Quickness',1,1, GETUTCDATE()
	, (SELECT SportsId FROM SportsType where DefSportsId = 'hockey')),
((SELECT PBActivityTYpeId FROM PBActivityType WHERE	LookupName = 'Drill'),'stations','Stations',1,1, GETUTCDATE()
	, (SELECT SportsId FROM SportsType where DefSportsId = 'hockey')),
((SELECT PBActivityTYpeId FROM PBActivityType WHERE	LookupName = 'Drill'),'stickhandling','Stickhandling',1,1, GETUTCDATE()
	, (SELECT SportsId FROM SportsType where DefSportsId = 'hockey')),
((SELECT PBActivityTYpeId FROM PBActivityType WHERE	LookupName = 'Drill'),'systems','Systems',1,1, GETUTCDATE()
	, (SELECT SportsId FROM SportsType where DefSportsId = 'hockey'));

--== category type map for hockey

INSERT INTO PBActivityTypeCategory
(PBTemplateCategoryId, SportsId, PBActivityTypeId,PBActivityCategoryId, CreatedDate)
VALUES
((SELECT PBTemplateCategoryId FROM PBTemplateCategory where LookupName = 'sports'),(select SportsId from sportsType where DefSportsId = 'hockey'),
	(SELECT PbActivityTypeId FROM PBActivityType WHERE LookupName = 'drill'),
	(SELECT PBActivityCategoryId FROM PBActivityCategory where LookupName = 'stretching' and sportsId = (select SportsId from sportsType where DefSportsId = 'hockey')),
	GETUTCDATE()),
((SELECT PBTemplateCategoryId FROM PBTemplateCategory where LookupName = 'sports'),(select SportsId from sportsType where DefSportsId = 'hockey'),
	(SELECT PbActivityTypeId FROM PBActivityType WHERE LookupName = 'drill'),
	(SELECT PBActivityCategoryId FROM PBActivityCategory where LookupName = 'backchecking' and sportsId = (select SportsId from sportsType where DefSportsId = 'hockey')),
	GETUTCDATE()),
((SELECT PBTemplateCategoryId FROM PBTemplateCategory where LookupName = 'sports'),(select SportsId from sportsType where DefSportsId = 'hockey'),
	(SELECT PbActivityTypeId FROM PBActivityType WHERE LookupName = 'drill'),
	(SELECT PBActivityCategoryId FROM PBActivityCategory where LookupName = 'competitive' and sportsId = (select SportsId from sportsType where DefSportsId = 'hockey')),
	GETUTCDATE()),
((SELECT PBTemplateCategoryId FROM PBTemplateCategory where LookupName = 'sports'),(select SportsId from sportsType where DefSportsId = 'hockey'),
	(SELECT PbActivityTypeId FROM PBActivityType WHERE LookupName = 'drill'),
	(SELECT PBActivityCategoryId FROM PBActivityCategory where LookupName = 'goalie' and sportsId = (select SportsId from sportsType where DefSportsId = 'hockey')),
	GETUTCDATE()),
((SELECT PBTemplateCategoryId FROM PBTemplateCategory where LookupName = 'sports'),(select SportsId from sportsType where DefSportsId = 'hockey'),
	(SELECT PbActivityTypeId FROM PBActivityType WHERE LookupName = 'drill'),
	(SELECT PBActivityCategoryId FROM PBActivityCategory where LookupName = 'passing' and sportsId = (select SportsId from sportsType where DefSportsId = 'hockey')),
	GETUTCDATE()),
((SELECT PBTemplateCategoryId FROM PBTemplateCategory where LookupName = 'sports'),(select SportsId from sportsType where DefSportsId = 'hockey'),
	(SELECT PbActivityTypeId FROM PBActivityType WHERE LookupName = 'drill'),
	(SELECT PBActivityCategoryId FROM PBActivityCategory where LookupName = 'puckcontrol' and sportsId = (select SportsId from sportsType where DefSportsId = 'hockey')),
	GETUTCDATE()),
((SELECT PBTemplateCategoryId FROM PBTemplateCategory where LookupName = 'sports'),(select SportsId from sportsType where DefSportsId = 'hockey'),
	(SELECT PbActivityTypeId FROM PBActivityType WHERE LookupName = 'drill'),
	(SELECT PBActivityCategoryId FROM PBActivityCategory where LookupName = 'shooting' and sportsId = (select SportsId from sportsType where DefSportsId = 'hockey')),
	GETUTCDATE()),
((SELECT PBTemplateCategoryId FROM PBTemplateCategory where LookupName = 'sports'),(select SportsId from sportsType where DefSportsId = 'hockey'),
	(SELECT PbActivityTypeId FROM PBActivityType WHERE LookupName = 'drill'),
	(SELECT PBActivityCategoryId FROM PBActivityCategory where LookupName = 'skating' and sportsId = (select SportsId from sportsType where DefSportsId = 'hockey')),
	GETUTCDATE()),
((SELECT PBTemplateCategoryId FROM PBTemplateCategory where LookupName = 'sports'),(select SportsId from sportsType where DefSportsId = 'hockey'),
	(SELECT PbActivityTypeId FROM PBActivityType WHERE LookupName = 'drill'),
	(SELECT PBActivityCategoryId FROM PBActivityCategory where LookupName = 'smallareagame' and sportsId = (select SportsId from sportsType where DefSportsId = 'hockey')),
	GETUTCDATE()),
((SELECT PBTemplateCategoryId FROM PBTemplateCategory where LookupName = 'sports'),(select SportsId from sportsType where DefSportsId = 'hockey'),
	(SELECT PbActivityTypeId FROM PBActivityType WHERE LookupName = 'drill'),
	(SELECT PBActivityCategoryId FROM PBActivityCategory where LookupName = 'speed&quickness' and sportsId = (select SportsId from sportsType where DefSportsId = 'hockey')),
	GETUTCDATE()),
((SELECT PBTemplateCategoryId FROM PBTemplateCategory where LookupName = 'sports'),(select SportsId from sportsType where DefSportsId = 'hockey'),
	(SELECT PbActivityTypeId FROM PBActivityType WHERE LookupName = 'drill'),
	(SELECT PBActivityCategoryId FROM PBActivityCategory where LookupName = 'stations' and sportsId = (select SportsId from sportsType where DefSportsId = 'hockey')),
	GETUTCDATE()),
((SELECT PBTemplateCategoryId FROM PBTemplateCategory where LookupName = 'sports'),(select SportsId from sportsType where DefSportsId = 'hockey'),
	(SELECT PbActivityTypeId FROM PBActivityType WHERE LookupName = 'drill'),
	(SELECT PBActivityCategoryId FROM PBActivityCategory where LookupName = 'stickhandling' and sportsId = (select SportsId from sportsType where DefSportsId = 'hockey')),
	GETUTCDATE()),
((SELECT PBTemplateCategoryId FROM PBTemplateCategory where LookupName = 'sports'),(select SportsId from sportsType where DefSportsId = 'hockey'),
	(SELECT PbActivityTypeId FROM PBActivityType WHERE LookupName = 'drill'),
	(SELECT PBActivityCategoryId FROM PBActivityCategory where LookupName = 'systems' and sportsId = (select SportsId from sportsType where DefSportsId = 'hockey')),
	GETUTCDATE());
	
--======

INSERT INTO	ActivitySubType
(ActivitySubTypeName, DisplayOrder, CreatedDate, SportsId, PBActivityTypeId)
VALUES
('Off Ice', 1, GETUTCDATE(), (Select SportsId FROM SportsType WHERE DefSportsId = 'hockey'),
	(SELECT PbActivityTypeId FROM PBActivityType WHERE LookupName = 'drill')),
('Full Ice', 1, GETUTCDATE(), (Select SportsId FROM SportsType WHERE DefSportsId = 'hockey'),
	(SELECT PbActivityTypeId FROM PBActivityType WHERE LookupName = 'drill')),
('Half Ice', 1, GETUTCDATE(), (Select SportsId FROM SportsType WHERE DefSportsId = 'hockey'),
	(SELECT PbActivityTypeId FROM PBActivityType WHERE LookupName = 'drill')),
('Third Ice', 1, GETUTCDATE(), (Select SportsId FROM SportsType WHERE DefSportsId = 'hockey'),
	(SELECT PbActivityTypeId FROM PBActivityType WHERE LookupName = 'drill')),
('Quarter Ice', 1, GETUTCDATE(), (Select SportsId FROM SportsType WHERE DefSportsId = 'hockey'),
	(SELECT PbActivityTypeId FROM PBActivityType WHERE LookupName = 'drill')),
('Cross Ice', 1, GETUTCDATE(), (Select SportsId FROM SportsType WHERE DefSportsId = 'hockey'),
	(SELECT PbActivityTypeId FROM PBActivityType WHERE LookupName = 'drill')),
('Small Area', 1, GETUTCDATE(), (Select SportsId FROM SportsType WHERE DefSportsId = 'hockey'),
	(SELECT PbActivityTypeId FROM PBActivityType WHERE LookupName = 'drill')),
('Stations', 1, GETUTCDATE(), (Select SportsId FROM SportsType WHERE DefSportsId = 'hockey'),
	(SELECT PbActivityTypeId FROM PBActivityType WHERE LookupName = 'drill'));
	
	
	
