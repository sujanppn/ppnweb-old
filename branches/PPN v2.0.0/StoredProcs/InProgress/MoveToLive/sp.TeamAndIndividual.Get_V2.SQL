
/*THIS PROCEDURE IS USED TO GET SEASON TEAM AND Individual IN ONE LIST
-- UserId for player and coach and SeasonTeamId for Season Team
@Created By: Abin karmacharya
Created Date: 01-June-2015
Test: 
EXEC [dbo].[sp.TeamAndIndividual.Get_v2]
	@OrganizationId  = 0
	,@PageNumber  = 1
	,@UserId = 402
	,@ShowDeleted  = null
	,@PageSize  = 10
	,@ShowAll = 1
	,@SearchText = 'su'
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.TeamAndIndividual.Get_V2]
(
	@OrganizationId INT = 0
	,@UserId INT = 0
	,@SearchText VARCHAR(100) = ''
	,@PageNumber INT = 1
	,@ShowDeleted SMALLINT = 0
	,@PageSize INT = 1
	,@ShowAll INT = 1
) 
AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @TotalRecords INT = 0;
	
	--========= ADDED BY MANOJ ========== 03-JUN-2015 =========== START ======
	IF ISNULL(@UserId, 0) = 0
		BEGIN
			RETURN;
		END;
		
	
	
	IF ISNULL(@OrganizationId,0) = 0		----============ PLAYER 
		BEGIN
			
			SELECT PlayerId
			INTO #TMP_Player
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
				AND CS.LookupName = 'activeUserstatus'
				--AND @CurDate BETWEEN VLS.EffectiveDate AND EffectiveToDate
				AND OP.DeletedDate IS NULL;
			
			SELECT OP.OrganizationId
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
				AND CS.LookupName = 'activeUserstatus'
				--AND @CurDate BETWEEN VLS.EffectiveDate AND EffectiveToDate
				AND OP.DeletedDate IS NULL;

			--SELECT SeasonTeamId
			--INTO #TMP_SeasonTeam
			--FROM
			--	[dbo].[OrgSeasonTeamRoster] OSTR WITH (NOLOCK)
			--WHERE 
			--	PlayerId IN (SELECT PlayerId FROM #TMP_Player)
			--	AND DeletedDate IS NULL;
				
			
			SELECT (ROW_NUMBER() OVER (ORDER BY P.ID)) AS ROWNUMBER, P.Id, P.Value
			INTO #TBL_TeamAndIndividual	
			FROM
			(
				SELECT CAST(UI.UserId AS  VARCHAR) + ':I' Id , UI.LastName + ', ' + UI.FirstName Value 
				FROM
					#TMP_UserOrganization TUO
				INNER JOIN
					[dbo].[OrgPlayer] OP WITH (NOLOCK)
					ON TUO.OrganizationId = OP.OrganizationId
				INNER JOIN
					[dbo].[UserInfo] UI WITH (NOLOCK)
					ON OP.UserId = UI.UserId
				INNER  JOIN
					VWOrgUserLatestStatus VUL
					ON OP.OrganizationId = VUL.OrganizationId
					AND OP.UserId = VUL.UserId
				INNER JOIN 
					ContractStatus CS WITH (NOLOCK) 
					ON VUL.UserStatusId = CS.StatusId 
					AND CS.DeletedDate IS NULL
				WHERE 
					OP.DeletedDate IS NULL
					AND OP.PlayerId NOT IN (Select PlayerId from #TMP_Player)
					AND UI.DeletedDate IS NULL
					AND CS.LookupName = 'activeUserstatus'
					--AND @CurDate BETWEEN VLS.EffectiveDate AND EffectiveToDate
					AND (UI.FirstName LIKE (CASE WHEN ISNULL(@SearchText,'') = '' THEN '%%' ELSE '%'+ @SearchText +'%' END)
							OR UI.LastName LIKE '%'+ @SearchText +'%' )
				GROUP BY UI.UserId, UI.LastName, UI.FirstName
				
				UNION ALL
				
				SELECT CAST(UI.UserId AS  VARCHAR) + ':I' Id , UI.LastName + ', ' + UI.FirstName Value 
				FROM
					#TMP_UserOrganization TUO
				INNER JOIN
					[dbo].[OrganizationCoach] OC WITH (NOLOCK)
					ON TUO.OrganizationId  = OC.OrganizationId
				INNER JOIN
					[dbo].[UserInfo] UI WITH (NOLOCK)
					ON OC.UserId = UI.UserId
				WHERE 
					OC.DeletedDate IS NULL
					AND UI.DeletedDate IS NULL
					AND (UI.FirstName LIKE (CASE WHEN ISNULL(@SearchText,'') = '' THEN '%%' ELSE '%'+ @SearchText +'%' END)
							OR UI.LastName LIKE '%'+ @SearchText +'%' )
				GROUP BY UI.UserId, UI.LastName, UI.FirstName) P
				
			
			 SELECT * FROM #TBL_TeamAndIndividual
			 WHERE 
			 (@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
			 AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
			 -- Finally Bind Pagination Info
			 SELECT @TotalRecords = COUNT(1) FROM #TBL_TeamAndIndividual

			 SELECT
			 @PageNumber AS PageNumber
			 ,@PageSize AS PageSize
			 ,@TotalRecords AS TotalRecords
			 ,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
			 
			 DROP TABLE #TBL_TeamAndIndividual;
		END;
	ELSE  --- FOR COACH 
		BEGIN
			SELECT (ROW_NUMBER() OVER (ORDER BY P.ID)) AS ROWNUMBER, P.Id, P.Value
			INTO #TBL_TeamAndIndividual1
			FROM 
			(	
				SELECT 
					CAST(OST.SeasonTeamId AS VARCHAR) + ':T' Id, ISNULL(OST.SeasonTeamName,OST.SeasonTeamName) Value 
				FROM 
					[dbo].OrgSeasonTeam OST WITH(NOLOCK)
				INNER JOIN 
					[dbo].[OrgSeason] OS WITH(NOLOCK) ON OS.SeasonId = OST.SeasonId
				INNER JOIN 
					[dbo].[OrganizationInfo] O WITH(NOLOCK) ON O.OrganizationId = OS.OrganizationId
				WHERE 
					(ISNULL(@OrganizationId,0) = 0 OR O.OrganizationId= @OrganizationId)
					AND OST.DeletedDate IS NULL
					AND OS.DeletedDate IS NULL
					AND O.DeletedDate IS NULL
					AND OST.SeasonTeamName LIKE (CASE WHEN ISNULL(@SearchText,'') = '' THEN '%%' ELSE '%'+ @SearchText +'%' END)
				
				UNION ALL	
				
				SELECT 
					CAST(UI.UserId AS  VARCHAR) + ':I' Id , UI.LastName + ', ' + UI.FirstName Value 
				FROM
					[dbo].OrganizationCoach OC WITH(NOLOCK)
				INNER JOIN 
					[dbo].UserInfo UI WITH(NOLOCK) ON OC.UserId = UI.UserId
				WHERE 
					(ISNULL(@OrganizationId,0) = 0 OR OC.OrganizationId= @OrganizationId)
					--AND (ISNULL(OC.ReleaseDate,CONVERT(date, getdate())) >= CONVERT(date, getdate()) )
					AND OC.DeletedDate IS NULL
					AND UI.DeletedDate IS NULL
					AND (UI.FirstName LIKE (CASE WHEN ISNULL(@SearchText,'') = '' THEN '%%' ELSE '%'+ @SearchText +'%' END)
							OR UI.LastName LIKE '%'+ @SearchText +'%' )
				GROUP BY UI.UserId, UI.LastName, UI.FirstName

				UNION ALL
					
				SELECT 
					CAST(UI.UserId AS  VARCHAR) + ':I' Id , UI.LastName + ', ' + UI.FirstName Value 
				FROM
					[dbo].OrgPlayer OP WITH(NOLOCK)
				INNER JOIN 
					[dbo].UserInfo UI WITH(NOLOCK) ON OP.UserId = UI.UserId	
				INNER  JOIN
					VWOrgUserLatestStatus VUL
					ON OP.OrganizationId = VUL.OrganizationId
					AND OP.UserId = VUL.UserId
				INNER JOIN 
					ContractStatus CS WITH (NOLOCK) 
					ON VUL.UserStatusId = CS.StatusId 
					AND CS.DeletedDate IS NULL
				WHERE 
					(ISNULL(@OrganizationId,0) = 0 OR OP.OrganizationId= @OrganizationId)
					--AND (ISNULL(OP.ReleaseDate,CONVERT(date, getdate())) >= CONVERT(date, getdate()) )
					AND OP.DeletedDate IS NULL
					AND UI.DeletedDate IS NULL
					AND CS.LookupName = 'activeUserstatus'
					--AND @CurDate BETWEEN VLS.EffectiveDate AND EffectiveToDate
					AND (UI.FirstName LIKE (CASE WHEN ISNULL(@SearchText,'') = '' THEN '%%' ELSE '%'+ @SearchText +'%' END)
							OR UI.LastName LIKE '%'+ @SearchText +'%' )
				GROUP BY UI.UserId, UI.LastName, UI.FirstName
			) P
			
			SELECT * FROM #TBL_TeamAndIndividual1
			WHERE 
			(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
			AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
			-- Finally Bind Pagination Info
			SELECT @TotalRecords = COUNT(1) FROM #TBL_TeamAndIndividual1

			SELECT
			@PageNumber AS PageNumber
			,@PageSize AS PageSize
			,@TotalRecords AS TotalRecords
			,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
			 
			 DROP TABLE #TBL_TeamAndIndividual1;
		END;
		
	--========= ADDED BY MANOJ ========== 03-JUN-2015 =========== END ======

	/*SELECT (ROW_NUMBER() OVER (ORDER BY P.ID)) AS ROWNUMBER, P.Id, P.Value
	INTO #TBL_TeamAndIndividual
	FROM 
	(	
		SELECT 
			CAST(OST.SeasonTeamId AS VARCHAR) + ':T' Id, ISNULL(OST.SeasonTeamName,OST.SeasonTeamName) Value 
		FROM 
			[dbo].OrgSeasonTeam OST WITH(NOLOCK)
		INNER JOIN 
			[dbo].[OrgSeason] OS WITH(NOLOCK) ON OS.SeasonId = OST.SeasonId
		INNER JOIN 
			[dbo].[OrganizationInfo] O WITH(NOLOCK) ON O.OrganizationId = OS.OrganizationId
		WHERE 
			(ISNULL(@OrganizationId,0) = 0 OR O.OrganizationId= @OrganizationId)
			AND OST.DeletedDate IS NULL
			AND OS.DeletedDate IS NULL
			AND O.DeletedDate IS NULL
			AND OST.SeasonTeamName LIKE (CASE WHEN ISNULL(@SearchText,'') = '' THEN '%%' ELSE '%'+ @SearchText +'%' END)
		
		UNION ALL	
		
		SELECT 
			CAST(UI.UserId AS  VARCHAR) + ':I' Id , UI.LastName + ', ' + UI.FirstName Value 
		FROM
			[dbo].OrganizationCoach OC WITH(NOLOCK)
		INNER JOIN 
			[dbo].UserInfo UI WITH(NOLOCK) ON OC.UserId = UI.UserId
		WHERE 
			(ISNULL(@OrganizationId,0) = 0 OR OC.OrganizationId= @OrganizationId)
			AND (ISNULL(OC.ReleaseDate,CONVERT(date, getdate())) >= CONVERT(date, getdate()) )
			AND OC.DeletedDate IS NULL
			AND UI.DeletedDate IS NULL
		GROUP BY UI.UserId, UI.LastName, UI.FirstName

		UNION ALL
			
		SELECT 
			CAST(UI.UserId AS  VARCHAR) + ':I' Id , UI.LastName + ', ' + UI.FirstName Value 
		FROM
			[dbo].OrgPlayer OP WITH(NOLOCK)
		INNER JOIN 
			[dbo].UserInfo UI WITH(NOLOCK) ON OP.UserId = UI.UserId	
		WHERE 
			(ISNULL(@OrganizationId,0) = 0 OR OP.OrganizationId= @OrganizationId)
			AND (ISNULL(OP.ReleaseDate,CONVERT(date, getdate())) >= CONVERT(date, getdate()) )
			AND OP.DeletedDate IS NULL
			AND UI.DeletedDate IS NULL
		GROUP BY UI.UserId, UI.LastName, UI.FirstName
	) P

	
	 SELECT * FROM #TBL_TeamAndIndividual
	 WHERE 
	 (@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
	 AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	 -- Finally Bind Pagination Info
	 SELECT @TotalRecords = COUNT(1) FROM #TBL_TeamAndIndividual

	 SELECT
	 @PageNumber AS PageNumber
	 ,@PageSize AS PageSize
	 ,@TotalRecords AS TotalRecords
	 ,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	 
	 DROP TABLE #TBL_TeamAndIndividual;
	*/
	
END;




