--============= 18-May-2017 =============
ALTER TABLE PBTemplateActivity DROP CONSTRAINT FK_PBTemplateActivity_PBTemplateActivityGroup;
ALTER TABLE PBTemplateActivity DROP  column PBTemplateActivityGroupId;

ALTER TABLE PlayerActivityMeasurement DROP CONSTRAINT FK_PlayerActivityMeasurement_ProgramTemplateActivity;
ALTER TABLE PlayerActivityMeasurement DROP  column ProgramTemplateActivityId;

ALTER TABLE PlayerActivityAccuracy DROP CONSTRAINT FK_PlayerActivityAccuracy_ProgramTemplateActivity;
ALTER TABLE PlayerActivityAccuracy DROP  column ProgramTemplateActivityId;

--===== 19-May-2017 =========
ALTER TABLE Position ADD IsUsedInDepthChart BIT;

alter table SportsType ADD DepthChartPlayerNo INT;

update sportsType
set
	DepthChartPlayerNo = 4
WHERE
	DefSportsId = 'baseball'

update sportsType
set
	DepthChartPlayerNo = 9
WHERE
	DefSportsId = 'soccer'

update sportsType
set
	DepthChartPlayerNo = 4
WHERE
	DefSportsId = 'hockey'

update sportsType
set
	DepthChartPlayerNo = 4
WHERE
	DefSportsId = 'softball'
	
--============= 22-May-2017 =======
ALTER TABLE PlayerActivityGroupNote DROP CONSTRAINT FK_PlayerActivityGroupNote_ProgramTemplate;
 DROP index Index_PlayerActivityGroupNote_ProgramTemplateId ON PlayerActivityGroupNote
ALTER TABLE PlayerActivityGroupNote DROP  column ProgramTemplateId;


ALTER VIEW VWPlayerNotes AS
SELECT Id, NoteType, PlayerId, Note, CreatedBy, CreatedByName, CreatedDate
FROM 
(
SELECT
		O.OrgPlayerNoteId AS Id
		,'' AS NoteType
		,ISNULL(O.[PlayerId],0) AS PlayerId
		,ISNULL(O.[Note],'') AS Note
		,ISNULL(O.[CreatedBy],0) AS CreatedBy
		,(UI.FirstName + ' ' + UI.LastName) AS CreatedByName
		,O.[CreatedDate] AS CreatedDate	
	FROM 
		[dbo].[OrgPlayerNote] O  WITH(NOLOCK) 
	INNER JOIN
		[dbo].[UserInfo] UI WITH (NOLOCK)
		ON UI.UserId = O.CreatedBy

UNION ALL

SELECT 
	UN.UserUnavailableId AS Id
	,'Unavailable' AS NoteType
	,ISNULL(OP.[PlayerId],0) AS PlayerId
	,ISNULL(UN.Remarks,'') AS Note
	,ISNULL(UN.[CreatedBy],0) AS CreatedBy
	,(UI.FirstName + ' ' + UI.LastName) AS CreatedByName
	,UN.[CreatedDate] AS CreatedDate	
FROM	
	[dbo].[UserUnavailableNote]  UN WITH (NOLOCK)
INNER JOIN
	[dbo].[OrgPlayer] OP WITH (NOLOCK)
	ON OP.OrganizationId = UN.OrganizationId
	AND OP.UserId = UN.UserId
INNER JOIN
	[dbo].[UserInfo] UI WITH (NOLOCK)
	ON UI.UserId = UN.CreatedBy
WHERE
	ISNULL(UN.Remarks,'') <> ''

UNION ALL

SELECT 
	PAG.PlayerActivityGroupNoteId AS Id
	,'Activity' AS NoteType
	,ISNULL(OP.[PlayerId],0) AS PlayerId
	,ISNULL(PAG.Note,'') AS Note
	,ISNULL(PAG.[CreatedBy],0) AS CreatedBy
	,(UI.FirstName + ' ' + UI.LastName) AS CreatedByName
	,PAG.[CreatedDate] AS CreatedDate	
FROM	
	[dbo].[PlayerActivityGroupNote]  PAG WITH (NOLOCK)
INNER JOIN
	[dbo].[TryOuts] T
	ON T.TryoutId = PAG.TryoutId
INNER JOIN
	[dbo].[EventMeta] E WITH (NOLOCK)
	ON E.EventMetaId = T.EventMetaId
INNER JOIN
	[dbo].[OrgPlayer] op
	ON OP.OrganizationId = E.OwnerOrganizationId
	AND OP.UserId =  T.UserId
INNER JOIN
	[dbo].[UserInfo] UI WITH (NOLOCK)
	ON UI.UserId = ISNULL(PAG.UpdatedBy,PAG.CreatedBy)
INNER JOIN
	[dbo].[EditionCategory] EC WITH (NOLOCK)
	ON EC.EditionCategoryId = UI.EditionCategoryId
WHERE
	EC.ShortName = 'CO'
	AND ISNULL(PAG.Note,'') <> ''
) A

--=========== 23-MAY-2017 =========
-- Have to confirm first
ALTER TABLE ContractType ADD LookupName VARCHAR(60);


INSERT INTO	ContractType 
(ContractName, IsActive, CreatedDate, LookupName)
Values
('Monthly membership', 1 , GETUTCDATE(), 'monthlymembership'),
('Annual membership', 1 , GETUTCDATE(), 'annualmembership'),
('National Team', 1 , GETUTCDATE(), 'nationalteam'),
('Developmental', 1 , GETUTCDATE(), 'developmental'),
('Performance Training', 1 , GETUTCDATE(), 'performancetraining');

---=====
CREATE VIEW VWSeasonTeamInfo AS
(
SELECT 
	OST.SeasonTeamId , ISNULL(OST.SeasonTeamName,'') SeasonTeamName, OST.Rosterstatus
	, PC.AgeGroupId,O.DefaultSportsId,O.OrganizationId,OS.SeasonId
FROM 
	[dbo].OrgSeasonTeam OST WITH(NOLOCK)
INNER JOIN 
	[dbo].[PlayingCategory] PC WITH (NOLOCK) ON OST.PlayingCategoryId = PC.PlayingCategoryId
INNER JOIN 
	[dbo].[OrgSeason] OS WITH(NOLOCK) ON OS.SeasonId = OST.SeasonId
INNER JOIN 
	[dbo].[OrganizationInfo] O WITH(NOLOCK) ON O.OrganizationId = OS.OrganizationId
WHERE OST.DeletedDate IS NULL
	AND OS.DeletedDate IS NULL
	AND O.DeletedDate IS NULL)
	
--=== coach
CREATE VIEW VWCoachInfo AS
(SELECT 
	UI.UserId, OC.CoachId , (UI.FirstName + ' ' +  UI.LastName) FullName, UP.BirthDate,OC.OrganizationId ,OS.SeasonId, ST.SeasonTeamId
FROM
	[dbo].OrganizationCoach OC WITH(NOLOCK)
INNER JOIN 
	[dbo].UserInfo UI WITH(NOLOCK) ON OC.UserId = UI.UserId
INNER JOIN
	[dbo].UserProfile UP WITH(NOLOCK) ON UP.UserId = UI.UserId
INNER  JOIN
	VWOrgUserLatestStatus VUL
	ON OC.OrganizationId = VUL.OrganizationId
	AND OC.UserId = VUL.UserId
INNER JOIN 
	ContractStatus CS WITH (NOLOCK) 
	ON VUL.UserStatusId = CS.StatusId 
	AND CS.DeletedDate IS NULL
LEFT JOIN 
	[dbo].SeasonTeamCoach ST WITH(NOLOCK) 
	ON ST.CoachId = OC.CoachId 
	AND ST.DeletedDate IS NULL
LEFT JOIN
	[dbo].OrgSeasonTeam OS WITH(NOLOCK) 
	ON ST.SeasonTeamId = OS.SeasonTeamId 
	AND OS.DeletedDate Is NULL 
	AND OS.RosterStatus ='A'
WHERE
	CS.LookupName = 'activeUserstatus'
	--AND @CurDate BETWEEN VLS.EffectiveDate AND EffectiveToDate
	AND OC.DeletedDate IS NULL
	AND UI.DeletedDate IS NULL
GROUP BY UI.UserId,OC.CoachId, UI.LastName, UI.FirstName, UP.BirthDate,OC.OrganizationId ,OS.SeasonId, ST.SeasonTeamId
)

--====== PLAYER
CREATE VIEW VWPlayerInfo AS
(SELECT 
	UI.UserId , (UI.FirstName + ' ' +  UI.LastName) FullName,  UP.BirthDate
	, UP.HighSchoolGraduation AS GraduationYear, OI.OrganizationId, SP.SeasonId
	,OI.DefaultSportsId,OP.PlayerId
FROM
	[dbo].OrgPlayer OP WITH(NOLOCK)
INNER JOIN	
	[dbo].[OrganizationInfo] OI WITH (NOLOCK)
	ON OP.OrganizationId = OI.OrganizationId
INNER JOIN 
	[dbo].UserInfo UI WITH(NOLOCK) ON OP.UserId = UI.UserId
INNER JOIN 
	[dbo].UserProfile UP WITH (NOLOCK)
	ON UI.UserId = UP.UserId
INNER  JOIN
	VWOrgUserLatestStatus VUL
	ON OP.OrganizationId = VUL.OrganizationId
	AND OP.UserId = VUL.UserId
INNER JOIN 
	ContractStatus CS WITH (NOLOCK) 
	ON VUL.UserStatusId = CS.StatusId 
	AND CS.DeletedDate IS NULL
LEFT JOIN
	[dbo].[SeasonPlayer] SP WITH (NOLOCK)
	ON OP.PlayerId = SP.PlayerId
	AND SP.DeletedDate IS NULL
	AND SP.IsActive = 1
WHERE 
	 OP.DeletedDate IS NULL
	AND UI.DeletedDate IS NULL
	AND CS.LookupName = 'activeUserstatus'
	GROUP BY UI.UserId, UI.LastName, UI.FirstName, UP.BirthDate, UP.HighSchoolGraduation, OI.OrganizationId
, SP.SeasonId,OI.DefaultSportsId, OP.PlayerId
)


--================ 24-May-2017 =============
--lookup table for organization
--License,OrgMemberShip,EventFee,StationReservation,EnableCashNCheque
CREATE TABLE PPNPackage
(
	PPNPackageId	INT IDENTITY
	,PackageName	VARCHAR(300)
	,LookUpName		VARCHAR(300)
	,MonthlyFee		NUMERIC(12,2) 
	,YearlyFee		NUMERIC(12,2)
	,IsActive		BIT
	,CreatedDate	DATETIME
)
ALTER TABLE PPNPackage ADD CONSTRAINT PK_PPNPackage PRIMARY KEY (PPNPackageId);

-- Agent table, who get commission from organization
CREATE TABLE SalesAgent
(
	SalesAgentId	INT IDENTITY
	,UserId			INT
	,OrganizationId	INT	
	,CommissionPercent NUMERIC(5,2)
	,EffectiveDate		DATETIME
	,EffectiveToDate	DATETIME	
	,CreatedDate		DATETIME
	,UpdatedDate		DATETIME
);
ALTER TABLE SalesAgent ADD CONSTRAINT PK_SalesAgent PRIMARY KEY (SalesAgentId);
ALTER TABLE SalesAgent ADD CONSTRAINT FK_SalesAgent_UserInfo FOREIGN KEY (UserId)
	REFERENCES UserInfo (UserId);
ALTER TABLE SalesAgent ADD CONSTRAINT FK_SalesAgent_OrganizationInfo FOREIGN KEY (OrganizationId)
	REFERENCES OrganizationInfo (OrganizationId);
	
CREATE TABLE SalesAgentDtl
(
	SalesAgentDtlId		INT IDENTITY
	,SalesAgentId		INT
	,PPNPackageId		INT
	--,CommissionPercent NUMERIC(5,2)	
	--,EffectiveDate		DATETIME
	--,EffectiveToDate	DATETIME
	,CreatedDate		DATETIME
	,UpdatedDate		DATETIME
);
ALTER TABLE SalesAgentDtl ADD CONSTRAINT PK_SalesAgentDtl PRIMARY KEY (SalesAgentDtlId);
ALTER TABLE SalesAgentDtl ADD CONSTRAINT FK_SalesAgentDtl_SalesAgent FOREIGN KEY (SalesAgentId)
	REFERENCES SalesAgent (SalesAgentId);
ALTER TABLE SalesAgentDtl ADD CONSTRAINT FK_SalesAgentDtl_PPNPackage FOREIGN KEY (PPNPackageId)
	REFERENCES PPNPackage (PPNPackageId);
	
--======== 25-May-2017 ========	
ALTER TABLE OrgGroup ADD GroupGUID UNIQUEIDENTIFIER, URLActiveFrom DATETIME, URLActiveTo DATETIME;
--ALTER TABLE OrgGroup ADD CONSTRAINT DEF_OrgGroup DEFAULT NEWID() FOR GroupGUID;

--====== 26-May-2017 ===============
EXEC sp_rename 'dbo.LicenseSubTypePlayerRangeFee', 'LicenseSubTypePlayerRangeFee_old';  
EXEC sp_rename 'dbo.LicenseSubType', 'LicenseSubType_old';   
EXEC sp_rename 'dbo.LicenseModuleMap', 'LicenseModuleMap_old';  
EXEC sp_rename 'dbo.LicenseModule', 'LicenseModule_old';  
EXEC sp_rename 'dbo.LicenseFeature', 'LicenseFeature_old';  
EXEC sp_rename 'dbo.LicenseDiscountRule', 'LicenseDiscountRule_old';  

insert into NotificationTemplate
(Code,TriggerCondition,Title,[Text],SelfText,SendIN,Sender,ActionRequired,CreatedDate,TextMobile,Module,[Action])
values
('ORGMEM001','Organization Membership Assign','Congratulation! you are assigned to %OrgMemberShipName% Membership','Congratulation! you are assigned to %OrgMemberShipName% Membership, %OrgName%',NULL,'web','Admin Coach',NULL,GETUTCDATE(),'Congratulation! you are assigned to %OrgMemberShipName% Membership, %OrgName%','OrgMembership',NULL)
