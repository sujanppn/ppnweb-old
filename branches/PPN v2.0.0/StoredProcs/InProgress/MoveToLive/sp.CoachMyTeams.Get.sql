
/*
Created by: Manoj Kumar Shrestha
Created Date:	27-Apr-2017
Desc: Get My Teams 
Test: 
EXEC [dbo].[sp.CoachMyTeams.Get]
	@OrganizationID = 2
	,@UserId  = 3
	,@AssignedTeamOnly = 0
	,@RootUrl = 'http://localhost'
	
*/


/*
Updated By: 	
Change Log Date: 
Desc: 

*/


ALTER PROCEDURE [dbo].[sp.CoachMyTeams.Get]
(
	 @UserId				INT
	,@OrganizationId	INT = 0
	,@AssignedTeamOnly BIT = 0
	--,@SeasonId		INT = 0
	,@RootURL			VARCHAR(200) = ''
)AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	
	
	CREATE TABLE #TMP_SeasonTeamList( SeasonId INT ,SeasonName VARCHAR(300), SeasonTeamId INT
				,SeasonTeamName VARCHAR(300), RosterPhoto VARCHAR(3000), RoleName VARCHAR(40));
	
	--======  FOR Organization Admin and Regional Coach ========
	-- Checked Organization admin in parent organization also
	IF (([dbo].[Fn.IsOrgExecutive] (@UserId,@OrganizationId)) = 1 OR 
		([dbo].[Fn.AdminUserRole.check] (@UserId,@OrganizationId,'NAME')) = 'Org_Admin')
		AND @AssignedTeamOnly = 0
	BEGIN
		INSERT INTO #TMP_SeasonTeamList(SeasonId, SeasonName, SeasonTeamId,SeasonTeamName,RosterPhoto, RoleName)
		SELECT 
			OS.SeasonId
			,OS.SeasonName		
			,OST.[SeasonTeamId]
			,OST.SeasonTeamName
			,(CASE WHEN ISNULL(OST.RosterPhoto,'') <> '' THEN @RootURL+ OST.RosterPhoto ELSE 
				(CASE WHEN ISNULL(OI.ProfilePhoto,'') <> '' THEN @RootURL + OI.ProfilePhoto ELSE '' END) END) AS RosterPhoto					
			,ISNULL(UR1.DisplayName,UR.DisplayName) AS RoleName			
		FROM 
			[dbo].[OrgSeasonTeam] OST WITH(NOLOCK)
		INNER JOIN
			[dbo].[OrgSeason] OS WITH (NOLOCK)
			ON OST.SeasonId = OS.SeasonId
		INNER JOIN
			[dbo].[OrganizationInfo] OI WITH (NOLOCK)
			ON OST.OrganizationId = OI.OrganizationId
		INNER JOIN
			[dbo].[OrganizationCoach] OC WITH (NOLOCK)
			ON OST.OrganizationId = OC.OrganizationId
		INNER  JOIN
			VWOrgUserLatestStatus VUL
			ON OC.OrganizationId = VUL.OrganizationId
			AND OC.UserId = VUL.UserId
		INNER JOIN 
			ContractStatus CS 
			ON VUL.UserStatusId = CS.StatusId 
			AND CS.DeletedDate IS NULL
		INNER JOIN
			OrganizationUserRoles OUR
			ON OUR.OrganizationId = OC.OrganizationId
			AND OUR.UserId = OC.UserId
		INNER JOIN
			UserRole UR
			ON UR.UserRoleId = OUR.UserRoleId
		LEFT JOIN
			[dbo].[SeasonTeamCoach] STC WITH (NOLOCK)
			ON OST.SeasonTeamId = STC.SeasonTeamId
			AND OST.DeletedDate IS NULL
		LEFT JOIN
			SeasonTeamUserRoles STUR
			ON STUR.SeasonTeamId=OST.SeasonTeamId 
			AND STUR.UserId = OC.UserId
			AND STUR.DeletedDate IS NULL
		LEFT JOIN
			UserRole UR1
			ON UR1.UserRoleId = STUR.UserRoleId
		WHERE 
			(OST.OrganizationId = @OrganizationId)
			AND OS.IsActive = 1
			AND OC.UserId = @UserId
			AND OST.RosterStatus = 'A'
			AND CS.LookupName = 'activeUserstatus'
			AND OS.DeletedDate IS NULL
			AND OI.DeletedDate IS NULL
			AND OST.DeletedDate IS NULL
			AND OC.DeletedDate IS NULL
			AND OUR.DeletedDate IS NULL
		GROUP BY OS.SeasonId,OS.SeasonName,OST.[SeasonTeamId],OST.SeasonTeamName,OST.RosterPhoto
		,OI.ProfilePhoto,UR1.DisplayName,UR.DisplayName ;			
		--SELECT * FROM #TMP_SeasonTeamList;			
	END;
	--======== FOR COACH HAVING ROLE OTHER THAN Organization Admin and Regional Coach =======
	ELSE 
	BEGIN
		print 'normal coach'
		INSERT INTO #TMP_SeasonTeamList(SeasonId, SeasonName, SeasonTeamId,SeasonTeamName,RosterPhoto, RoleName)
		SELECT 
			OS.SeasonId
			,OS.SeasonName		
			,OST.[SeasonTeamId]
			,OST.SeasonTeamName
			,(CASE WHEN ISNULL(OST.RosterPhoto,'') <> '' THEN @RootURL+ OST.RosterPhoto ELSE 
				(CASE WHEN ISNULL(OI.ProfilePhoto,'') <> '' THEN @RootURL + OI.ProfilePhoto ELSE '' END) END) AS RosterPhoto					
			,UR.DisplayName AS RoleName	
		FROM 
			[dbo].[OrgSeasonTeam] OST WITH(NOLOCK)
		INNER JOIN
			[dbo].[OrgSeason] OS WITH (NOLOCK)
			ON OST.SeasonId = OS.SeasonId
		INNER JOIN
			[dbo].[OrganizationInfo] OI WITH (NOLOCK)
			ON OST.OrganizationId = OI.OrganizationId
		INNER JOIN
			[dbo].[SeasonTeamCoach] STC WITH (NOLOCK)
			ON OST.SeasonTeamId = STC.SeasonTeamId					
		INNER JOIN
			[dbo].[OrganizationCoach] OC WITH (NOLOCK)
			ON STC.CoachId = OC.CoachId	
		INNER  JOIN
			VWOrgUserLatestStatus VUL
			ON OC.OrganizationId = VUL.OrganizationId
			AND OC.UserId = VUL.UserId
		INNER JOIN 
			ContractStatus CS 
			ON VUL.UserStatusId = CS.StatusId 
			AND CS.DeletedDate IS NULL
		INNER JOIN
			SeasonTeamUserRoles STUR
			ON STUR.SeasonTeamId=OST.SeasonTeamId 
			AND STUR.UserId = OC.UserId
		INNER JOIN
			UserRole UR
			ON UR.UserRoleId = STUR.UserRoleId
		WHERE 
			(OST.OrganizationId = @OrganizationId)
			--AND OS.SeasonId = @SeasonId
			AND OST.RosterStatus = 'A'
			AND OS.IsActive = 1
			AND OI.DeletedDate IS NULL
			AND OC.UserId = @UserId
			AND CS.LookupName = 'activeUserstatus'
			AND OS.DeletedDate IS NULL
			AND OST.DeletedDate IS NULL
			AND OC.DeletedDate IS NULL
			AND STC.DeletedDate IS NULL
			AND STUR.DeletedDate IS NULL;			
	END;
	
	
	SELECT T.SeasonId, T.SeasonName
		, '['+  STUFF((SELECT ' ,'
						+ '{"SeasonTeamId":"' + CAST(T1.SeasonTeamId AS VARCHAR(15)) + '",' 
						+ '"SeasonTeamName":"' +  T1.SeasonTeamName + '",' 
						+ '"RosterPhoto":"' +  T1.RosterPhoto + '",' 
						+ '"RoleName":"' +  T1.RoleName + '"}' 
					FROM 
						#TMP_SeasonTeamList T1
					WHERE 
						T1.SeasonId = T.SeasonId
					ORDER BY T1.SeasonTeamName
					FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),1,2,'') + ']' AS Teams
	FROM
		#TMP_SeasonTeamList T
	GROUP BY 
		T.SeasonId, T.SeasonName
	ORDER BY T.SeasonName
	
		
	--DROP TABLE #Tmp_Season;
	DROP TABLE #TMP_SeasonTeamList;
END;

