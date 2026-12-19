/*

Created by:      Abin
Created Date:    8/25/2017
Desc:            To Get Data From [dbo].[OrgSeasonTeam] - get team list by Active Seasons or by SeasonId
Test: 

EXEC [dbo].[sp.OrgActiveSeasons.GetTeams]
@OrganizationId = 2,
@SeasonId = 0,
@ShowDistinct = 1, 
@RequestingUserId = 3
*/

/*
Updated By: 
Change Log Date: 
Desc: 

*/

ALTER PROCEDURE [dbo].[sp.OrgActiveSeasons.GetTeams]
(
	@OrganizationId INT = 0,
	@SeasonId INT = 0,
	@ShowDistinct	BIT = 0,
	@RequestingUserId INT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;	
	
	DECLARE @IsOrgAdmin BIT = 0
	IF ([dbo].[Fn.AdminUserRole.check] (@RequestingUserId, @OrganizationId,'NAME') = 'Org_Admin')
	BEGIN
		 SET @IsOrgAdmin = 1;
	END;

	IF @ShowDistinct = 1 
	BEGIN
	  /* ;WITH CTE AS 
	   (SELECT 
		  ROW_NUMBER() OVER(PARTITION BY SeasonTeamName order by seasonTeamId) AS RowNumber,
		  seasonTeamId, SeasonTeamName FROM OrgSeasonTeam WITH (NOLOCK)
	   WHERE
		  SeasonId IN (CASE WHEN ISNULL(@SeasonId,0) = 0 THEN [dbo].[udf.GetCurrentFutureOrgSeasonTeams] ELSE @SeasonId END)
		  AND DeletedDate IS NULL)
	   SELECT  seasonTeamId, SeasonTeamName
	   FROM CTE
	   WHERE
		  RowNumber = 1;*/

	   DECLARE @sql1 NVARCHAR(MAX) = N' ;WITH CTE AS 
	   (SELECT 
		  ROW_NUMBER() OVER(PARTITION BY ST.SeasonTeamName order by ST.seasonTeamId) AS RowNumber, ST.SeasonTeamId AS Id, ST.SeasonTeamName AS Value FROM [OrgSeasonTeam] ST ';

	    IF(ISNULL(@SeasonId, 0) = 0)
	    BEGIN
		    SET @sql1 += ' INNER JOIN [dbo].[udf.GetCurrentFutureOrgSeasonTeams]('+ CAST(@OrganizationId AS VARCHAR(10)) +') OS ON OS.SeasonId = ST.SeasonId '
	    END;

	    IF(ISNULL(@IsOrgAdmin, 0) = 0)
	    BEGIN
		    SET @sql1 += ' INNER JOIN SeasonTeamUserRoles STUR ON STUR.UserId = ' + CAST(@RequestingUserId AS VARCHAR(10)) + ' AND STUR.SeasonTeamId = ST.SeasonTeamId AND STUR.DeletedDate IS NULL '
	    END;

	    SET @sql1 += ' WHERE ST.DeletedDate IS NULL '

	    IF(@SeasonId > 0)
	    BEGIN
		    SET @sql1 += ' AND ST.SeasonId = ' + CAST(@SeasonId AS VARCHAR(10))
	    END;

	    SET @sql1 += ') SELECT  Id, Value
					   FROM CTE
					   WHERE
						  RowNumber = 1'
	--PRINT @SQL1;
	    EXECUTE sp_executesql @sql1
	END;

	ELSE
	BEGIN

	    DECLARE @sql NVARCHAR(500) = N'SELECT ST.SeasonTeamId AS Id, ST.SeasonTeamName AS Value FROM [OrgSeasonTeam] ST ';

	    IF(ISNULL(@SeasonId, 0) = 0)
	    BEGIN
		    SET @sql += ' INNER JOIN [dbo].[udf.GetCurrentFutureOrgSeasonTeams]('+ CAST(@OrganizationId AS VARCHAR(10)) +') OS ON OS.SeasonId = ST.SeasonId '
	    END;

	    IF(ISNULL(@IsOrgAdmin, 0) = 0)
	    BEGIN
		    SET @sql += ' INNER JOIN SeasonTeamUserRoles STUR ON STUR.UserId = ' + CAST(@RequestingUserId AS VARCHAR(10)) + ' AND STUR.SeasonTeamId = ST.SeasonTeamId AND STUR.DeletedDate IS NULL '
	    END;

	    SET @sql += ' WHERE ST.DeletedDate IS NULL '

	    IF(@SeasonId > 0)
	    BEGIN
		    SET @sql += ' AND ST.SeasonId = ' + CAST(@SeasonId AS VARCHAR(10))
	    END;
	
	    EXECUTE sp_executesql @sql
    END;
END
