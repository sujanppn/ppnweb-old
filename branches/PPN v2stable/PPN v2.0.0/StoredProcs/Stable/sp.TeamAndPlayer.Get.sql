
/*THIS PROCEDURE IS USED TO GET SEASON TEAM AND PLAYER IN ONE LIST
-- PlayerId for player, CoachId for coach and SeasonTeamId for Season Team
@Created By: Manoj Kumar Shrestha
Created Date: 03-Mar-20015
Test: 
EXEC [dbo].[sp.TeamAndPlayer.Get]
	@OrganizationId  = 8
	,@PageNumber  = 1
	,@UserId = 373
	,@SearchText = NULL
	,@ShowDeleted  = null
	,@PageSize  = 1
	,@ShowAll = 1
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.TeamAndPlayer.Get]
(
	@OrganizationId INT = 0
	,@SeasonId	INT = 0
	,@SearchText VARCHAR(100) = ''
	,@UserId INT = 0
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
	
	
	/*IF (ISNULL(@OrganizationId,0) = 0)
	BEGIN
		SELECT
		@OrganizationId = O.OrganizationId
		FROM 
			[dbo].[OrganizationInfo] O WITH(NOLOCK)
		WHERE 
			(O.UserId = @UserId)
	END*/

		print 'a'
	SELECT (ROW_NUMBER() OVER (ORDER BY P.ID)) AS ROWNUMBER, P.ID, P.Name
	INTO #TBL_TeamAndPlayer
	FROM 
	(	
		SELECT 
			CAST(OST.SeasonTeamId AS VARCHAR) + ':Team' ID, ISNULL(OST.SeasonTeamName,OST.SeasonTeamName) Name 
		FROM 
			[dbo].OrgSeasonTeam OST WITH(NOLOCK)
		INNER JOIN 
			[dbo].[OrgSeason] OS WITH(NOLOCK) ON OS.SeasonId = OST.SeasonId
		INNER JOIN 
			[dbo].[OrganizationInfo] O WITH(NOLOCK) ON O.OrganizationId = OS.OrganizationId
		WHERE 
			O.OrganizationId= @OrganizationId
			AND OS.SeasonId = @SeasonId
			AND OST.DeletedDate IS NULL
			AND OST.Rosterstatus ='A'
			AND OS.DeletedDate IS NULL
			AND O.DeletedDate IS NULL
			AND OST.SeasonTeamName LIKE (CASE WHEN ISNULL(@SearchText,'') = '' THEN '%%' ELSE '%'+ @SearchText +'%' END)
		
		UNION ALL	
		
		SELECT 
			CAST(OC.CoachId AS  VARCHAR) + ':Coach' ID , UI.LastName + ', ' + UI.FirstName + ' ('+OS.SeasonTeamName + ')' Name 
		FROM 
			[dbo].OrgSeasonTeam OS WITH(NOLOCK)
		INNER JOIN 
			[dbo].SeasonTeamCoach ST WITH(NOLOCK) ON ST.SeasonTeamId = OS.SeasonTeamId
		INNER JOIN 
			[dbo].OrganizationCoach OC WITH(NOLOCK) ON OC.CoachId = ST.CoachId
		INNER JOIN 
			[dbo].UserInfo UI WITH(NOLOCK) ON OC.UserId = UI.UserId
		WHERE 
			OC.OrganizationId= @OrganizationId
			AND OS.SeasonId = @SeasonId
			AND (ISNULL(OC.ReleaseDate,CONVERT(date, getdate())) >= CONVERT(date, getdate()) )
			AND  ISNULL(OC.ContractStatusId,0) NOT IN (SELECT StatusId FROM [dbo].[ContractStatus] WITH (NOLOCK) 
											WHERE UseFor = 'contract' AND StatusName in ('Released','Rejected','Expired'))
			AND OS.DeletedDate Is NULL
			AND OS.RosterStatus ='A'
			AND ST.DeletedDate IS NULL
			AND OC.DeletedDate IS NULL
			AND UI.DeletedDate IS NULL
			AND (UI.FirstName LIKE (CASE WHEN ISNULL(@SearchText,'') = '' THEN '%%' ELSE '%'+ @SearchText +'%' END)
			OR UI.LastName LIKE '%'+ @SearchText +'%' )
		UNION ALL
		SELECT 
			CAST(OP.PlayerId AS  VARCHAR) + ':Player' ID , UI.LastName + ', ' + UI.FirstName 
			+ ISNULL((' ('+(Select SeasonTeamName FROM [dbo].[OrgSeasonTeam] WITH (NOLOCK) WHERE SeasonTeamId 
						= ([dbo].[Fn.PlayerLatestTeam.Organizationwise] (OP.UserId, OP.OrganizationId))) + ')'),'') Name 
		FROM 
			[dbo].OrgPlayer OP WITH(NOLOCK) 
		INNER JOIN 
			[dbo].UserInfo UI WITH(NOLOCK) 
			ON OP.UserId = UI.UserId
		INNER JOIN
			[dbo].[SeasonPlayer] SP WITH (NOLOCK)
			ON OP.PlayerId = SP.PlayerId
		/*LEFT JOIN
			[dbo].OrgSeasonTeamRoster ST WITH(NOLOCK) 
			ON OP.PlayerId = ST.PlayerId
			AND ST.DeletedDate IS NULL
		LEFT JOIN 
			[dbo].OrgSeasonTeam OS WITH(NOLOCK)
			ON ST.SeasonTeamId = OS.SeasonTeamId
			AND OS.DeletedDate IS NULL*/
		WHERE 
			OP.OrganizationId= @OrganizationId
			AND SP.SeasonId = @SeasonId
			AND (ISNULL(OP.ReleaseDate,CONVERT(date, getdate())) >= CONVERT(date, getdate()) )	
			AND OP.DeletedDate IS NULL
			AND UI.DeletedDate IS NULL
			AND SP.DeletedDate IS NULL
			AND ISNULL(OP.ContractStatusId,0) NOT In (Select StatusId from
				ContractStatus where UseFor ='Contract' AND StatusName in('Expired','Rejected','Released'))
			AND (UI.FirstName LIKE (CASE WHEN ISNULL(@SearchText,'') = '' THEN '%%' ELSE '%'+ @SearchText +'%' END)
				OR UI.LastName LIKE '%'+ @SearchText +'%' 
				OR UI.UserEmail LIKE '%'+ @SearchText +'%')
		
		
			
		/*SELECT 
			CAST(OP.PlayerId AS  VARCHAR) + ':Player' ID , UI.LastName + ', ' + UI.FirstName + ' ('+OS.SeasonTeamName + ')' Name 
		FROM 
			[dbo].OrgSeasonTeam OS WITH(NOLOCK)
		INNER JOIN 
			[dbo].OrgSeasonTeamRoster ST WITH(NOLOCK) ON ST.SeasonTeamId = OS.SeasonTeamId
		INNER JOIN  
			[dbo].OrgPlayer OP WITH(NOLOCK) ON OP.PlayerId = ST.PlayerId
		INNER JOIN 
			[dbo].UserInfo UI WITH(NOLOCK) ON OP.UserId = UI.UserId	
		WHERE 
			(ISNULL(@OrganizationId,0) = 0 OR OP.OrganizationId= @OrganizationId)
			AND (ISNULL(OP.ReleaseDate,CONVERT(date, getdate())) >= CONVERT(date, getdate()) )	
			AND OS.DeletedDate IS NULL
			AND ST.DeletedDate Is NULL
			AND OP.DeletedDate IS NULL
			AND UI.DeletedDate IS NULL
			AND (UI.FirstName LIKE (CASE WHEN ISNULL(@SearchText,'') = '' THEN '%%' ELSE '%'+ @SearchText +'%' END)
			OR UI.LastName LIKE '%'+ @SearchText +'%' )*/
	) P

	print 'b'
	
	 SELECT * FROM #TBL_TeamAndPlayer
	 WHERE 
	 (@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
	 AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	 -- Finally Bind Pagination Info
	 SELECT @TotalRecords = COUNT(1) FROM #TBL_TeamAndPlayer

	 SELECT
	 @PageNumber AS PageNumber
	 ,@PageSize AS PageSize
	 ,@TotalRecords AS TotalRecords
	 ,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	 
	 DROP TABLE #TBL_TeamAndPlayer;

	
END;




