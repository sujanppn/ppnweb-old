
/*THIS PROCEDURE IS USED TO GET SEASON TEAM AND Individual IN ONE LIST
-- UserId for player and coach and SeasonTeamId for Season Team
@Created By: Abin karmacharya
Created Date: 01-June-2015
Test: 
EXEC [dbo].[sp.TeamAndIndividualWithFilter.Get]
	@OrganizationId  = 29
	,@PageNumber  = 1
	,@UserId = 944
	,@SeasonId = 1648
	,@ShowDeleted  = null
	,@PageSize  = 10
	,@ShowAll = 1
	,@SearchText = ''
	,@Type = 'T'
	,@IncludeAllOrgPlayers = 0
	,@AgeGroupIdArray = ''
	--,@BirthDateFrom = '09/29/1998'
	--,@BirthDateTo = '12/29/1998'
	--,@GraduationYearArray = '2014,2015'
*/

/*
Updated By: Manoj Kumar Shrestha
Change Log Date: 11-Aug-2017 
Desc: Coach is not filtered by he SeasonId

Change Log Date: 16-Nov-2017 
Desc: In Player case, associated active season team player and organization coaches are selected

Updated By: Amrit Nepal
Change Log Date: February 7, 2020
Desc: In case of players, get Administrator and Executive coaches also (this was done for Message module so players could contact admin & executive coaches - Previously,
only those players & coaches were fetched in which player is a team member

*/

ALTER PROCEDURE [dbo].[sp.TeamAndIndividualWithFilter.Get]
(
	@OrganizationId INT = 0
	,@UserId INT = 0
	,@SearchText VARCHAR(100) = ''
	,@SeasonId	INT = 0
	,@AgeGroupIdArray VARCHAR(512) = ''
	,@GraduationYearArray VARCHAR(512) = ''
	,@PositionArray VARCHAR(512) = ''
	,@BirthDateFrom DATETIME = NULL
	,@BirthDateTo DATETIME = NULL
	,@Type VARCHAR(20) = ''
	,@IncludeAllOrgPlayers BIT = 0
	,@PageNumber INT = 1
	,@ShowDeleted SMALLINT = 0
	,@PageSize INT = 1
	,@ShowAll INT = 1
	,@RootUrl VARCHAR(50) = ''
) 
AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @TotalRecords INT = 0;
	
	SELECT CAST(ISNULL(items,0) AS INT) AS Id INTO #Tmp_AgeGroups FROM [dbo].[SplitBy] (@AgeGroupIdArray,',');
	SELECT CAST(ISNULL(items,0) AS INT) AS Id INTO #Tmp_GradYears FROM [dbo].[SplitBy] (@GraduationYearArray,',');
	SELECT CAST(ISNULL(items,0) AS INT) AS Id INTO #Tmp_Positions FROM [dbo].[SplitBy] (@PositionArray,',');
	
	/*IF ISNULL(@Type,'') = ''
		SET @Type = 'T,G,C,P';*/
		
	SELECT items AS UserType INTO #Tmp_UserType FROM [dbo].[SplitBy] (@Type,',');

	--========= ADDED BY MANOJ ========== 03-JUN-2015 =========== START ======
	IF ISNULL(@UserId, 0) = 0
	BEGIN
		RETURN;
	END;
		
	
	
	IF ISNULL(@OrganizationId,0) = 0		----============ PLAYER ( can invite associated organizaton player and coaches)
	BEGIN
		-- SELECT USER'S organization and PlayerId
		SELECT OP.PlayerId AS OwnPlayerId, OP.OrganizationId
		INTO #TMP_UserOrganization
		FROM 
			[dbo].[OrgPlayer] OP WITH (NOLOCK)
		INNER  JOIN
			VWOrgUserLatestStatus VUL
			ON OP.OrganizationId = VUL.OrganizationId
			AND OP.UserId = VUL.UserId
		INNER JOIN 
			ContractStatus CS WITH (NOLOCK) 
			ON VUL.UserStatusId = CS.StatusId 
			AND CS.DeletedDate IS NULL	
		WHERE 
			OP.UserId = @UserId
			AND CS.LookupName IN (N'activeUserstatus',N'3odaystrialUserstatus')
			AND OP.DeletedDate IS NULL;
	
		-- get the SeasonTeam of User
		SELECT OST.SeasonTeamId 
		INTO #Tmp_SeasonTeam
		FROM
			OrgSeasonTeamRoster OSTR
		INNER JOIN
			OrgSeasonTeam OST
			ON OST.SeasonTeamId = OSTR.SeasonTeamId
		INNER JOIN
			#TMP_UserOrganization T
			ON OSTR.PlayerId = T.OwnPlayerId
		WHERE
			OSTR.IsActive = 1
			AND OSTR.DeletedDate IS NULL
			AND OST.DeletedDate IS NULL
	--SELECT 'SeasonTeamId', * from #Tmp_SeasonTeam
		
				
			
		SELECT (ROW_NUMBER() OVER (ORDER BY P.Id)) AS ROWNUMBER, P.Id, P.FullName, P.BirthDate, P.GraduationYear, P.UserType, P.ProfilePhoto
		INTO #TBL_TeamAndIndividual	
		FROM
		(
			SELECT CAST(UI.UserId AS  VARCHAR) + N':I' Id , UI.FullName FullName, CONVERT(VARCHAR(12), UP.BirthDate, 101) BirthDate, UP.HighSchoolGraduation AS GraduationYear, 
			'P' UserType, CASE WHEN ISNULL(UP.UserProfileImage, '') = '' THEN '' ELSE @RootUrl + UP.UserProfileImage END AS ProfilePhoto
			FROM
				#Tmp_SeasonTeam ST
			INNER JOIN
				OrgSeasonTeamRoster OSTR
				ON OSTR.SeasonTeamId = ST.SeasonTeamId
			INNER JOIN
				[dbo].[OrgPlayer] OP WITH (NOLOCK)
				ON OP.PlayerId = OSTR.PlayerId
			INNER JOIN	
				[dbo].[OrganizationInfo] OI WITH (NOLOCK)
				ON OP.OrganizationId = OI.OrganizationId
			INNER JOIN
				[dbo].[VW_UserProfile] UI WITH (NOLOCK)
				ON OP.UserId = UI.UserId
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
			WHERE
				OSTR.IsActive = 1				
				AND CS.LookupName IN (N'activeUserstatus',N'3odaystrialUserstatus')
				AND (UP.HighSchoolGraduation IN (SELECT Id from #Tmp_GradYears)
					OR @GraduationYearArray IS NULL OR @GraduationYearArray = '')				
				AND (ISNULL(@BirthDateFrom, '') = '' OR UP.BirthDate >= @BirthDateFrom OR UP.BirthDate IS NULL)
				AND (ISNULL(@BirthDateTo, '') = '' OR UP.BirthDate <= @BirthDateTo OR UP.BirthDate IS NULL)
				AND (
					ISNULL(@AgeGroupIdArray, '') = '' 
					OR dbo.[Fn.UserAge](UI.UserId,OI.DefaultSportsId) IN (SELECT AG.UptoAge from #Tmp_AgeGroups TAG JOIN AgeGroup AG ON TAG.Id = AG.GroupId AND AG.DeletedDate IS NULL) 
					OR (Select GroupId from AgeGroup Where GroupName = 'All Ages' AND SportsId = OI.DefaultSportsId ) IN (SELECT Id from #Tmp_AgeGroups)
					)
				AND (UI.FullName) LIKE '%'+ (CASE WHEN ISNULL(@SearchText,'') = '' 
						THEN (UI.FullName) ELSE @SearchText END) +'%' 
				AND OSTR.DeletedDate IS NULL
				AND OP.DeletedDate IS NULL
			GROUP BY UI.UserId, UI.FullName, UP.BirthDate, UP.HighSchoolGraduation, UP.UserProfileImage		
			
			UNION ALL
			-- get coach
				SELECT 
					CAST(UI.UserId AS  VARCHAR) + N':I' Id , UI.FullName FullName, CONVERT(VARCHAR(12), UP.BirthDate, 101) BirthDate, NULL AS GraduationYear, 'C' AS UserType,
					 CASE WHEN ISNULL(UP.UserProfileImage, '') = '' THEN '' ELSE @RootUrl + UP.UserProfileImage END AS ProfilePhoto
				FROM
					[dbo].OrganizationCoach OC WITH(NOLOCK)
				INNER JOIN
					[dbo].[OrganizationUserRoles] OUR WITH(NOLOCK) ON OUR.OrganizationId = OC.OrganizationId AND OUR.UserId  = OC.UserId
				INNER JOIN 
					[dbo].[VW_UserProfile] UI WITH(NOLOCK) ON OC.UserId = UI.UserId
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
				WHERE
					OC.OrganizationId IN (SELECT OrganizationId FROM #TMP_UserOrganization)
					AND CS.LookupName IN (N'activeUserstatus',N'3odaystrialUserstatus')
					AND ISNULL(@GraduationYearArray, '') = ''
					AND ISNULL(@AgeGroupIdArray, '') = ''
					AND ISNULL(@BirthDateFrom, '') = ''
					AND ISNULL(@BirthDateTo, '') = ''
					AND ((SELECT COUNT(*) FROM #Tmp_UserType) = 0 OR 'C' IN (SELECT UserType FROM #Tmp_UserType))
					AND (UI.FullName LIKE (CASE WHEN ISNULL(@SearchText,'') = '' THEN '%%' ELSE '%'+ @SearchText +'%' END))
					AND OC.DeletedDate IS NULL
					AND OUR.UserRoleId IN (SELECT UserRoleId FROM [dbo].[UserRole] WITH (NOLOCK)
									WHERE CategoryType = 'ORGANIZATION'
									AND ShortName IN ('OE', 'RC', 'OA')
									AND DeletedDate IS NULL)				
				GROUP BY UI.UserId, UI.FullName, UP.BirthDate, UP.UserProfileImage
				
			UNION ALL
			
			SELECT CAST(UI.UserId AS  VARCHAR) + ':I' Id , UI.FullName FullName, CONVERT(VARCHAR(12), UP.BirthDate, 101) BirthDate, NULL AS GraduationYear,
			 'C' AS UserType, CASE WHEN ISNULL(UP.UserProfileImage, '') = '' THEN '' ELSE @RootUrl + UP.UserProfileImage END AS ProfilePhoto
			FROM
				#Tmp_SeasonTeam ST
			INNER JOIN
				dbo.SeasonTeamCoach STC
				ON ST.SeasonTeamId = STC.SeasonTeamId
			INNER JOIN
				[dbo].[OrganizationCoach] OC WITH (NOLOCK)
				ON OC.CoachId = STC.CoachId
			INNER JOIN
				[dbo].[VW_UserProfile] UI WITH (NOLOCK)
				ON OC.UserId = UI.UserId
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
			WHERE
				CS.LookupName IN (N'activeUserstatus',N'3odaystrialUserstatus')
				AND ISNULL(@AgeGroupIdArray, '') = ''
				AND ISNULL(@BirthDateFrom, '') = ''
				AND ISNULL(@BirthDateTo, '') = ''
				AND ISNULL(@GraduationYearArray, '') = ''
				AND OC.DeletedDate IS NULL
				AND STC.DeletedDate IS NULL
				AND (UI.FullName LIKE (CASE WHEN ISNULL(@SearchText,'') = '' THEN '%%' ELSE '%'+ @SearchText +'%' END) )
			GROUP BY UI.UserId, UI.FullName, UP.BirthDate, UP.UserProfileImage
			) P
		--select * from #TBL_TeamAndIndividual	
		
		SELECT DISTINCT Id, FullName, BirthDate, GraduationYear, UserType, ProfilePhoto INTO #TBL_TeamAndIndividualFinal FROM #TBL_TeamAndIndividual
				
		;WITH SortedTable AS
		(
			SELECT
				Id,
				FullName,
				BirthDate,
				GraduationYear,
				UserType AS UserType,
				ProfilePhoto,
				ROW_NUMBER() OVER (ORDER BY FullName,UserType) AS SNo
			FROM
				#TBL_TeamAndIndividualFinal
		)
		SELECT
			Id,
			FullName,
			BirthDate,
			GraduationYear,
			UserType AS UserType,
			ProfilePhoto
		FROM
			SortedTable
		WHERE 
		 (@ShowAll =1 OR (SNo > ((@PageNumber-1) * @PageSize)))
		 AND  ((@ShowAll = 1 OR SNo <=((@PageNumber-1) * @PageSize) +@PageSize))
		ORDER BY  SNo
		 
		 --SELECT * FROM #TBL_TeamAndIndividual
		 --WHERE 
		 --(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
		 --AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
		 -- Finally Bind Pagination Info
		 SELECT @TotalRecords = COUNT(1) FROM #TBL_TeamAndIndividual

		SELECT
		@PageNumber AS PageNumber
		,@PageSize AS PageSize
		,@TotalRecords AS TotalRecords
		,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
		 
		DROP TABLE #TBL_TeamAndIndividual;
	END;
	ELSE  --- FOR COACH ( can invite oranization team, group,player and coach)
	BEGIN
		-- Checked Organization admin in parent organization also
		IF ([dbo].[Fn.IsOrgExecutive] (@UserId,@OrganizationId)) = 1 OR 
			([dbo].[Fn.AdminUserRole.check] (@UserId,@OrganizationId,'NAME')) = 'Org_Admin'
		BEGIN	
		
			SELECT (ROW_NUMBER() OVER (ORDER BY P.Id)) AS ROWNUMBER, P.Id, P.FullName, P.BirthDate, P.GraduationYear, P.UserType, P.ProfilePhoto
			INTO #TBL_TeamAndIndividual1
			FROM 
			(	 
			-- get teams
				SELECT 
					CAST(OST.SeasonTeamId AS VARCHAR) + ':T' Id, ISNULL(OST.SeasonTeamName,OST.SeasonTeamName) FullName, '' BirthDate, NULL AS GraduationYear, 'T' AS UserType,
					 CASE WHEN ISNULL(OST.RosterPhoto, '') = '' THEN '' ELSE @RootUrl + OST.RosterPhoto END AS ProfilePhoto
				FROM 
					[dbo].OrgSeasonTeam OST WITH(NOLOCK)
				INNER JOIN 
					[dbo].[PlayingCategory] PC WITH (NOLOCK) ON OST.PlayingCategoryId = PC.PlayingCategoryId
				INNER JOIN 
					[dbo].[OrgSeason] OS WITH(NOLOCK) ON OS.SeasonId = OST.SeasonId
				INNER JOIN 
					[dbo].[OrganizationInfo] O WITH(NOLOCK) ON O.OrganizationId = OS.OrganizationId
				WHERE
					O.OrganizationId= @OrganizationId
					AND (OST.Rosterstatus = N'A' OR OST.Rosterstatus = N'S')
					AND (1 = (CASE WHEN @IncludeAllOrgPlayers = 1 THEN 1 ELSE 0 END)
						OR OS.SeasonId = @SeasonId )
					AND ISNULL(@GraduationYearArray, '') = ''
					AND ISNULL(@BirthDateFrom, '') = ''
					AND ISNULL(@BirthDateTo, '') = ''
					AND (ISNULL(@AgeGroupIdArray, '') = '' OR PC.AgeGroupId IN (SELECT Id from #Tmp_AgeGroups UNION (Select GroupId from AgeGroup Where GroupName = 'All Ages' AND SportsId = O.DefaultSportsId)))
					AND ((SELECT COUNT(*) FROM #Tmp_UserType) = 0 OR 'T' IN (SELECT UserType FROM #Tmp_UserType))				
					AND OST.SeasonTeamName LIKE (CASE WHEN ISNULL(@SearchText,'') = '' THEN '%%' ELSE '%'+ @SearchText +'%' END)
					AND OST.DeletedDate IS NULL				
					AND OS.DeletedDate IS NULL
					AND O.DeletedDate IS NULL
					
					--AND 'T' IN ISNULL((SELECT UserType FROM #Tmp_UserType)
				
				UNION ALL	
				-- get coach
				SELECT 
					CAST(UI.UserId AS  VARCHAR) + N':I' Id , UI.FullName FullName, CONVERT(VARCHAR(12), UP.BirthDate, 101) BirthDate, NULL AS GraduationYear, 'C' AS UserType,
					 CASE WHEN ISNULL(UP.UserProfileImage, '') = '' THEN '' ELSE @RootUrl + UP.UserProfileImage END AS ProfilePhoto
				FROM
					[dbo].OrganizationCoach OC WITH(NOLOCK)
				INNER JOIN 
					[dbo].[VW_UserProfile] UI WITH(NOLOCK) ON OC.UserId = UI.UserId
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
				WHERE
					OC.OrganizationId = @OrganizationId
					AND CS.LookupName IN (N'activeUserstatus',N'3odaystrialUserstatus')
					AND ISNULL(@GraduationYearArray, '') = ''
					AND ISNULL(@AgeGroupIdArray, '') = ''
					AND ISNULL(@BirthDateFrom, '') = ''
					AND ISNULL(@BirthDateTo, '') = ''
					AND ((SELECT COUNT(*) FROM #Tmp_UserType) = 0 OR 'C' IN (SELECT UserType FROM #Tmp_UserType))
					AND (UI.FullName LIKE (CASE WHEN ISNULL(@SearchText,'') = '' THEN '%%' ELSE '%'+ @SearchText +'%' END))
					AND OC.DeletedDate IS NULL					
				GROUP BY UI.UserId, UI.FullName, UP.BirthDate, UP.UserProfileImage

				UNION ALL
				-- get player	
				SELECT 
					CAST(UI.UserId AS  VARCHAR) + N':I' Id , UI.FullName FullName, CONVERT(VARCHAR(12), UP.BirthDate, 101) BirthDate, UP.HighSchoolGraduation AS GraduationYear,
					'P' AS UserType, CASE WHEN ISNULL(UP.UserProfileImage, '') = '' THEN '' ELSE @RootUrl + UP.UserProfileImage END AS ProfilePhoto
				FROM
					[dbo].OrgPlayer OP WITH(NOLOCK)
				INNER JOIN	
					[dbo].[OrganizationInfo] OI WITH (NOLOCK)
					ON OP.OrganizationId = OI.OrganizationId
				INNER JOIN 
					[dbo].VW_UserProfile UI WITH(NOLOCK) ON OP.UserId = UI.UserId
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
					AND SP.SeasonId = @SeasonId
					AND SP.DeletedDate IS NULL
					AND SP.IsActive = 1
				WHERE 
					CS.LookupName IN (N'activeUserstatus',N'3odaystrialUserstatus')
					AND ( OP.OrganizationId= @OrganizationId
						OR @OrganizationId = 0 
						OR @OrganizationId IS NULL)
					AND (1 = (CASE WHEN @IncludeAllOrgPlayers = 1 THEN 1 END)
						OR OP.PlayerId = SP.PlayerId)
					AND (ISNULL(@GraduationYearArray, '') = '' OR UP.HighSchoolGraduation IN (SELECT Id from #Tmp_GradYears))
			
					AND (ISNULL(@BirthDateFrom, '') = '' OR UP.BirthDate >= @BirthDateFrom OR UP.BirthDate IS NULL)
					AND (ISNULL(@BirthDateTo, '') = '' OR UP.BirthDate <= @BirthDateTo OR UP.BirthDate IS NULL)
					AND ((SELECT COUNT(*) FROM #Tmp_UserType) = 0 OR 'P' IN (SELECT UserType FROM #Tmp_UserType))
					AND (
						ISNULL(@AgeGroupIdArray, '') = '' 
						OR dbo.[Fn.UserAge](UI.UserId,OI.DefaultSportsId) IN (SELECT AG.UptoAge from #Tmp_AgeGroups TAG JOIN AgeGroup AG ON TAG.Id = AG.GroupId AND AG.DeletedDate IS NULL) 
						OR (Select GroupId from AgeGroup Where GroupName = 'All Ages' AND SportsId = OI.DefaultSportsId ) IN (SELECT Id from #Tmp_AgeGroups)
						)
					AND (UI.FullName LIKE (CASE WHEN ISNULL(@SearchText,'') = '' THEN '%%' ELSE '%'+ @SearchText +'%' END))
					AND OP.DeletedDate IS NULL
					
				GROUP BY UI.UserId, UI.FullName, UP.BirthDate, UP.HighSchoolGraduation, UP.UserProfileImage

				UNION ALL
				-- get group
				SELECT 
					CAST(OG.OrgGroupId AS VARCHAR) + N':G' Id, OG.Name as FullName, '' BirthDate, NULL AS GraduationYear,'G' AS UserType, '' AS ProfilePhoto
				FROM 
					[dbo].OrgGroup OG WITH(NOLOCK)
				WHERE
					OG.OrganizationId= @OrganizationId
					AND ISNULL(@GraduationYearArray, '') = ''
					AND ISNULL(@BirthDateFrom, '') = ''
					AND ISNULL(@BirthDateTo, '') = ''
					AND ((SELECT COUNT(*) FROM #Tmp_UserType) = 0 OR 'G' IN (SELECT UserType FROM #Tmp_UserType))
					AND OG.Name LIKE (CASE WHEN ISNULL(@SearchText,'') = '' THEN '%%' ELSE '%'+ @SearchText +'%' END)
			) P
			
			
			
			;WITH SortedTable AS
			(
				SELECT
					Id,
					FullName,
					BirthDate,
					GraduationYear,
					UserType,
					ProfilePhoto,
					ROW_NUMBER() OVER (ORDER BY FullName,UserType) AS SNo
				FROM
					#TBL_TeamAndIndividual1
			)
			SELECT
				Id,
				FullName,
				BirthDate,
				GraduationYear,
				UserType,
				ProfilePhoto
			FROM
				SortedTable
			WHERE 
			 (@ShowAll =1 OR (SNo > ((@PageNumber-1) * @PageSize)))
			 AND  ((@ShowAll = 1 OR SNo <=((@PageNumber-1) * @PageSize) +@PageSize))
			ORDER BY SNo
			
			-- Finally Bind Pagination Info
			SELECT @TotalRecords = COUNT(1) FROM #TBL_TeamAndIndividual1

			SELECT
			@PageNumber AS PageNumber
			,@PageSize AS PageSize
			,@TotalRecords AS TotalRecords
			,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
			 
			 DROP TABLE #TBL_TeamAndIndividual1;
		END;
		ELSE -- NORMAL COACH
		BEGIN			
			SELECT (ROW_NUMBER() OVER (ORDER BY P.Id)) AS ROWNUMBER, P.Id, P.FullName, P.BirthDate, P.GraduationYear, P.UserType, P.ProfilePhoto
			INTO #TBL_TeamAndIndividual2
			FROM 
			(	 
			-- get teams
				SELECT 
					CAST(OST.SeasonTeamId AS VARCHAR) + ':T' Id, ISNULL(OST.SeasonTeamName,OST.SeasonTeamName) FullName, '' BirthDate, NULL AS GraduationYear, 'T' AS UserType,
					 CASE WHEN ISNULL(OST.RosterPhoto, '') = '' THEN '' ELSE @RootUrl + OST.RosterPhoto END AS ProfilePhoto
				FROM 
					[dbo].OrgSeasonTeam OST WITH(NOLOCK)
				INNER JOIN 
					[dbo].[PlayingCategory] PC WITH (NOLOCK) ON OST.PlayingCategoryId = PC.PlayingCategoryId
				INNER JOIN 
					[dbo].[OrgSeason] OS WITH(NOLOCK) ON OS.SeasonId = OST.SeasonId
				INNER JOIN 
					[dbo].[OrganizationInfo] O WITH(NOLOCK) ON O.OrganizationId = OS.OrganizationId
				INNER JOIN
					[dbo].[SeasonTeamCoach] STC
					ON OST.SeasonTeamId = STC.SeasonTeamId 
				INNER JOIN
					[dbo].[OrganizationCoach] OC
					ON OC.CoachId = STC.CoachId
				WHERE
					O.OrganizationId= @OrganizationId
					AND OC.UserId = @UserId
					AND (OST.Rosterstatus = N'A' OR OST.Rosterstatus = N'S')
					AND (1 = (CASE WHEN @IncludeAllOrgPlayers = 1 THEN 1 END)
						OR OS.SeasonId = @SeasonId )
					AND ISNULL(@GraduationYearArray, '') = ''
					AND ISNULL(@BirthDateFrom, '') = ''
					AND ISNULL(@BirthDateTo, '') = ''
					AND (ISNULL(@AgeGroupIdArray, '') = '' OR PC.AgeGroupId IN (SELECT Id from #Tmp_AgeGroups UNION (Select GroupId from AgeGroup Where GroupName = 'All Ages' AND SportsId = O.DefaultSportsId)))
					AND ((SELECT COUNT(*) FROM #Tmp_UserType) = 0 OR 'T' IN (SELECT UserType FROM #Tmp_UserType))				
					AND OST.SeasonTeamName LIKE (CASE WHEN ISNULL(@SearchText,'') = '' THEN '%%' ELSE '%'+ @SearchText +'%' END)
					AND OST.DeletedDate IS NULL				
					AND OS.DeletedDate IS NULL
					AND STC.DeletedDate IS NULL
					AND OC.DeletedDate IS NULL
					AND O.DeletedDate IS NULL
					
				UNION ALL	
				-- get coach
				SELECT 
					CAST(UI.UserId AS  VARCHAR) + N':I' Id , UI.FullName FullName, CONVERT(VARCHAR(12), UP.BirthDate, 101) BirthDate, NULL AS GraduationYear, 'C' AS UserType,
					 CASE WHEN ISNULL(UP.UserProfileImage, '') = '' THEN '' ELSE @RootUrl + UP.UserProfileImage END AS ProfilePhoto
				FROM
					[dbo].OrganizationCoach OC WITH(NOLOCK)
				INNER JOIN 
					[dbo].[VW_UserProfile] UI WITH(NOLOCK) ON OC.UserId = UI.UserId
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
				WHERE
					OC.OrganizationId = @OrganizationId
					AND CS.LookupName IN (N'activeUserstatus',N'3odaystrialUserstatus')
					AND ISNULL(@GraduationYearArray, '') = ''
					AND ISNULL(@AgeGroupIdArray, '') = ''
					AND ISNULL(@BirthDateFrom, '') = ''
					AND ISNULL(@BirthDateTo, '') = ''
					AND ((SELECT COUNT(*) FROM #Tmp_UserType) = 0 OR 'C' IN (SELECT UserType FROM #Tmp_UserType))
					AND (UI.FullName LIKE (CASE WHEN ISNULL(@SearchText,'') = '' THEN '%%' ELSE '%'+ @SearchText +'%' END))
					AND OC.DeletedDate IS NULL
					
				GROUP BY UI.UserId, UI.FullName, UP.BirthDate, UP.UserProfileImage

				UNION ALL
				-- get player	
				SELECT 
					CAST(UI.UserId AS  VARCHAR) + N':I' Id , UI.FullName FullName, CONVERT(VARCHAR(12), UP.BirthDate, 101) BirthDate, UP.HighSchoolGraduation AS GraduationYear,
					'P' AS UserType, CASE WHEN ISNULL(UP.UserProfileImage, '') = '' THEN '' ELSE @RootUrl + UP.UserProfileImage END AS ProfilePhoto
				FROM
					[dbo].OrgPlayer OP WITH(NOLOCK)
				INNER JOIN	
					[dbo].[OrganizationInfo] OI WITH (NOLOCK)
					ON OP.OrganizationId = OI.OrganizationId
				INNER JOIN 
					[dbo].VW_UserProfile UI WITH(NOLOCK) ON OP.UserId = UI.UserId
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
				INNER JOIN
					dbo.OrgSeasonTeamRoster OSTR
					ON OP.PlayerId = OSTR.PlayerId
				INNER JOIN
					dbo.OrgSeasonTeam OST
					ON OST.SeasonTeamId = OSTR.SeasonTeamId
				INNER JOIN
					[dbo].[SeasonTeamCoach] STC
					ON OSTR.SeasonTeamId = STC.SeasonTeamId 
				INNER JOIN
					[dbo].[OrganizationCoach] OC
					ON OC.CoachId = STC.CoachId
				LEFT JOIN
					[dbo].[SeasonPlayer] SP WITH (NOLOCK)
					ON OP.PlayerId = SP.PlayerId
					AND SP.SeasonId = @SeasonId
					AND SP.DeletedDate IS NULL
					AND SP.IsActive = 1
				WHERE 
					CS.LookupName IN (N'activeUserstatus',N'3odaystrialUserstatus')
					AND  OP.OrganizationId= @OrganizationId
					AND OC.UserId = @UserId
					AND (1 = (CASE WHEN @IncludeAllOrgPlayers = 1 THEN 1 END)
						OR OP.PlayerId = SP.PlayerId)
					AND (ISNULL(@GraduationYearArray, '') = '' OR UP.HighSchoolGraduation IN (SELECT Id from #Tmp_GradYears))
			
					AND (ISNULL(@BirthDateFrom, '') = '' OR UP.BirthDate >= @BirthDateFrom OR UP.BirthDate IS NULL)
					AND (ISNULL(@BirthDateTo, '') = '' OR UP.BirthDate <= @BirthDateTo OR UP.BirthDate IS NULL)
					AND ((SELECT COUNT(*) FROM #Tmp_UserType) = 0 OR 'P' IN (SELECT UserType FROM #Tmp_UserType))
					AND (
						ISNULL(@AgeGroupIdArray, '') = '' 
						OR dbo.[Fn.UserAge](UI.UserId,OI.DefaultSportsId) IN (SELECT AG.UptoAge from #Tmp_AgeGroups TAG JOIN AgeGroup AG ON TAG.Id = AG.GroupId AND AG.DeletedDate IS NULL) 
						OR (Select GroupId from AgeGroup Where GroupName = 'All Ages' AND SportsId = OI.DefaultSportsId ) IN (SELECT Id from #Tmp_AgeGroups)
						)
					AND (UI.FullName LIKE (CASE WHEN ISNULL(@SearchText,'') = '' THEN '%%' ELSE '%'+ @SearchText +'%' END))
					AND OP.DeletedDate IS NULL
					AND OC.DeletedDate IS NULL
					AND OSTR.DeletedDate IS NULL
					AND OST.DeletedDate IS NULL
					AND STC.DeletedDate IS NULL
				GROUP BY UI.UserId, UI.FullName, UP.BirthDate, UP.HighSchoolGraduation, UP.UserProfileImage

				UNION ALL
				-- get group
				SELECT 
					CAST(OG.OrgGroupId AS VARCHAR) + N':G' Id, OG.Name as FullName, '' BirthDate, NULL AS GraduationYear,'G' AS UserType, '' AS ProfilePhoto
				FROM 
					[dbo].OrgGroup OG WITH(NOLOCK)
				INNER JOIN
					dbo.OrgGroupMember OGM
					ON OG.OrgGroupId = OGM.OrgGroupId
				WHERE
					OG.OrganizationId= @OrganizationId
					AND OGM.UserId = @UserId
					AND ISNULL(@GraduationYearArray, '') = ''
					AND ISNULL(@BirthDateFrom, '') = ''
					AND ISNULL(@BirthDateTo, '') = ''
					AND ((SELECT COUNT(*) FROM #Tmp_UserType) = 0 OR 'G' IN (SELECT UserType FROM #Tmp_UserType))
					
					AND OG.Name LIKE (CASE WHEN ISNULL(@SearchText,'') = '' THEN '%%' ELSE '%'+ @SearchText +'%' END)
					AND OGM.DeletedDate IS NULL
			) P
			
			;WITH SortedTable AS
			(
				SELECT
					Id,
					FullName,
					BirthDate,
					GraduationYear,
					UserType,
					ProfilePhoto,
					ROW_NUMBER() OVER (ORDER BY FullName,UserType) AS SNo
				FROM
					#TBL_TeamAndIndividual2
			)
			SELECT
				Id,
				FullName,
				BirthDate,
				GraduationYear,
				UserType,
				ProfilePhoto
			FROM
				SortedTable
			WHERE 
			 (@ShowAll =1 OR (SNo > ((@PageNumber-1) * @PageSize)))
			 AND  ((@ShowAll = 1 OR SNo <=((@PageNumber-1) * @PageSize) +@PageSize))
			ORDER BY SNo
			
			-- Finally Bind Pagination Info
			SELECT @TotalRecords = COUNT(1) FROM #TBL_TeamAndIndividual2

			SELECT
			@PageNumber AS PageNumber
			,@PageSize AS PageSize
			,@TotalRecords AS TotalRecords
			,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
			 
			 DROP TABLE #TBL_TeamAndIndividual2;
		END;
	END;
		
	--========= ADDED BY MANOJ ========== 03-JUN-2015 =========== END ======
	
	
END;




