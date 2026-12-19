
/* THIS PROCEDURE IS USED TO GET Seasons 
@Created By: Manoj Kumar Shrestha
Created Date: 04-Feb-2016

Test: 


Exec  [dbo].[sp.OrgSeason.Select]
	@OrganizationId = 2
	,@SeasonState = 'CURRENT'
	,@RequestingUserId = 3
	,@PageNumber	 = 1
	,@ShowDeleted = 0
	,@PageSize = 20
	,@ShowAll = 0
	
	


*/
/*	
@Updated By :
Updated Date :
Changed Remarks :
*/

ALTER PROCEDURE [dbo].[sp.OrgSeason.Select]
(
	@OrganizationId	INT = 0
	,@SeasonState VARCHAR(20) = 'CURRENT'  -- CURRENT, FUTURE, PAST, ALL
	,@RequestingUserId	INT = 0
	,@PageNumber		INT = 1
	,@ShowDeleted		SMALLINT = 0
	,@PageSize			INT = 20
	,@ShowAll			INT = 1
)
AS

BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurDate DATE = GETUTCDATE();
	DECLARE @TotalRecords INT = 0;
	
	-- IF ORGANIZATION is not given
	IF ISNULL(@OrganizationId,0) = 0
	BEGIN
		RETURN
	END;
	
	CREATE TABLE #Tmp_Seasons (RowNumber INT IDENTITY,SeasonId INT, SeasonName VARCHAR(60), SeasonStartDate DATE, SeasonEndDate DATE);
	
	-- IF Requesting User is OrganizationCoach
	IF EXISTS (SELECT 1 FROM [dbo].[OrganizationCoach] WITH (NOLOCK)
				WHERE 
					OrganizationId = @OrganizationId
					AND UserId = @RequestingUserId
					AND DeletedDate IS NULL)
	BEGIN
		-- ALL SEASON
		IF @SeasonState = 'ALL'
		BEGIN
			INSERT INTO #Tmp_Seasons
			(SeasonId, SeasonName, SeasonStartDate, SeasonEndDate)
			SELECT SeasonId, SeasonName, SeasonStartDate, SeasonEndDate
			FROM 
				[dbo].[OrgSeason] WITH (NOLOCK)
			WHERE
				OrganizationId = @OrganizationId
				AND IsActive = 1
				AND DeletedDate IS NULL
			ORDER BY SeasonName;
		END;
		-- PAST SEASON ONLY
		ELSE IF @SeasonState = 'PAST'
		BEGIN
			INSERT INTO #Tmp_Seasons
			(SeasonId, SeasonName, SeasonStartDate, SeasonEndDate)
			SELECT SeasonId, SeasonName, SeasonStartDate, SeasonEndDate
			FROM 
				[dbo].[OrgSeason] WITH (NOLOCK)
			WHERE
				OrganizationId = @OrganizationId
				AND IsActive = 1
				AND @CurDate > SeasonEndDate
				AND DeletedDate IS NULL
			ORDER BY SeasonName	;
		END;
		-- FUTURE SEASON ONLY
		ELSE IF @SeasonState = 'FUTURE'
		BEGIN
			INSERT INTO #Tmp_Seasons
			(SeasonId, SeasonName, SeasonStartDate, SeasonEndDate)
			SELECT SeasonId, SeasonName, SeasonStartDate, SeasonEndDate
			FROM 
				[dbo].[OrgSeason] WITH (NOLOCK)
			WHERE
				OrganizationId = @OrganizationId
				AND IsActive = 1
				AND @CurDate < SeasonStartDate
				AND DeletedDate IS NULL
			ORDER BY SeasonName;
		END;
		-- CURRENT SEASON ONLY
		ELSE IF ISNULL(@SeasonState, 'CURRENT') = 'CURRENT'
		BEGIN
			INSERT INTO #Tmp_Seasons
			(SeasonId, SeasonName, SeasonStartDate, SeasonEndDate)
			SELECT SeasonId, SeasonName, SeasonStartDate, SeasonEndDate
			FROM 
				[dbo].[OrgSeason] WITH (NOLOCK)
			WHERE
				OrganizationId = @OrganizationId
				AND IsActive = 1
				AND @CurDate BETWEEN SeasonStartDate AND SeasonEndDate
				AND DeletedDate IS NULL
			ORDER BY SeasonName;
		END;
		-- CURRENT AND FUTURE SEASON
		ELSE IF @SeasonState = 'CURRENT,FUTURE'
		BEGIN
			INSERT INTO #Tmp_Seasons
			(SeasonId, SeasonName, SeasonStartDate, SeasonEndDate)
			SELECT SeasonId, SeasonName, SeasonStartDate, SeasonEndDate
			FROM 
				[dbo].[OrgSeason] WITH (NOLOCK)
			WHERE
				OrganizationId = @OrganizationId
				AND IsActive = 1
				AND @CurDate <= SeasonEndDate
				AND DeletedDate IS NULL
			ORDER BY SeasonName;
		END;
		-- PAST AND CURRENT SEASON
		ELSE IF @SeasonState = 'PAST,CURRENT'
		BEGIN
			INSERT INTO #Tmp_Seasons
			(SeasonId, SeasonName, SeasonStartDate, SeasonEndDate)
			SELECT SeasonId, SeasonName, SeasonStartDate, SeasonEndDate
			FROM 
				[dbo].[OrgSeason] WITH (NOLOCK)
			WHERE
				OrganizationId = @OrganizationId
				AND IsActive = 1
				AND @CurDate >= SeasonStartDate
				AND DeletedDate IS NULL
			ORDER BY SeasonName;
		END;
	
	END;
	
	
	
	SELECT * FROM #Tmp_Seasons
	WHERE 
		(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
		AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize));

	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #Tmp_Seasons

	IF (ISNULL(@ShowAll,0) <> 1)
	BEGIN
		SELECT
			@PageNumber AS PageNumber
			,@PageSize AS PageSize
			,@TotalRecords AS TotalRecords
			,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END
	
	DROP TABLE #Tmp_Seasons;
	
END;



