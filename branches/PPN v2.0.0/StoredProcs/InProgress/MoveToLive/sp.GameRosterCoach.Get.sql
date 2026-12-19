
/* Game Roster Coach List
@Created By: Manoj Kumar Shrestha
Created Date: 02-Jan-20108

Test: 
EXEC [dbo].[sp.GameRosterCoach.Get]
	@GameRosterId = 1956
	,@RootURL = 'http://localhost'
	,@RequestingUserId = 0
	
@Updated By :
Updated Date :
Changed Remarks :
*/
ALTER PROCEDURE [dbo].[sp.GameRosterCoach.Get]
(
	@GameRosterId		BIGINT 
	,@RequestingUserId 	INT = NULL
	,@RootURL			VARCHAR(200) = ''
)
AS 

BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	SELECT 
		(ROW_NUMBER() OVER (ORDER BY UI.FullName)) AS RowNumber
		,GRC.[GameRosterCoachId]
		,GR.SeasonTeamId
		,OC.CoachId AS CoachId
		,OC.UserId aS UserId
		,(UI.FullName) AS FullName
		,GRC.[CoachTitle] AS CoachTitle
		, UR.DisplayName AS CoachTitleFull
		, UR.DisplayOrder AS DisplayOrder
		,ISNULL(UI.PhoneNumber,'') AS PhoneNumber
		,MT.[ShortName] AS CoachType
		,UI.[UserEmail] AS UserEmail
		,ISNULL(OC.ReportTo,0) AS ReportTo
		,(UI_R.FullName) AS ReportTo_FullName
		, (CASE WHEN UI.[UserProfileImage] IS NOT NULL THEN @RootURL+UI.[UserProfileImage] ELSE '' END) AS UserProfileImage
	FROM 
		[dbo].[GameRosterCoach] GRC WITH(NOLOCK)
	INNER JOIN
		[dbo].[GameRoster] GR WITH (NOLOCK)
		ON GRC.GameRosterId = GR.GameRosterId
	INNER JOIN 
		[dbo].[OrganizationCoach] OC WITH(NOLOCK) ON GRC.CoachId = OC.CoachId
	INNER JOIN 
		[dbo].[VW_UserProfile] UI WITH(NOLOCK) ON UI.UserId = OC.UserId
	INNER  JOIN
		VWOrgUserLatestStatus VUL
		ON OC.OrganizationId = VUL.OrganizationId
		AND OC.UserId = VUL.UserId
	INNER JOIN 
		ContractStatus CS 
		ON VUL.UserStatusId = CS.StatusId 
		AND CS.DeletedDate IS NULL
	LEFT JOIN 	
		[dbo].[VW_UserProfile] UI_R WITH(NOLOCK) 
		ON UI_R.UserId = OC.ReportTo
	LEFT JOIN 
		[dbo].[MemberType] MT WITH(NOLOCK) 
		ON MT.MemberTypeId = OC.MemberTypeId
	LEFT JOIN
		[dbo].[UserRole] UR WITH (NOLOCK)
		ON GRC.CoachTitle = UR.ShortName	
		AND UR.CategoryType = 'SEASON'
	WHERE 
		GRC.GameRosterId =  @GameRosterId
		AND CS.LookupName = 'activeUserstatus'
		AND GRC.DeletedDate IS NULL
		AND OC.DeletedDate IS NULL
		AND UR.DeletedDate IS NULL;
		
		
END;





