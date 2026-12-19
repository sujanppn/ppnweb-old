/* This procedure is used to get list of Tryout Events
Created by:      Manoj Kumar Shrestha
Created Date:    30-Dec-2015
Desc:            To Get Data From [dbo].[EventMeta] 
Test: 

	EXEC [dbo].[Rep.Tryout.Getlist]
	@StartDate ='12/15/2015'
	,@EndDate = '12/30/2015'
	,@SearchText = ''
	,@OrganizationId = 2
	,@RequestingUserId	= 3
	,@Field 	= ''
	,@Dir	= ''
	,@PageNumber  = 1
	,@ShowDeleted  = 0
	,@PageSize  = 20
	,@ShowAll  = 1
	
	
*/

/*
Updated By: 
Change Log Date: 
Desc: 
*/

ALTER PROCEDURE [dbo].[Rep.Tryout.Getlist]
(
	
	@StartDate DATETIME
	,@EndDate DATETIME
	,@SearchText	VARCHAR(100) = ''
	,@OrganizationId	INT
	,@RequestingUserId	INT
	,@Field 	VARCHAR(40)
	,@Dir		VARCHAR(5)
	,@PageNumber INT = 1
	,@ShowDeleted SMALLINT = 0
	,@PageSize INT = 20
	,@ShowAll INT = 0
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @TotalRecords INT = 0;
	
	-- for Sorting purpose only
	-- creating Temp table for sorting
	CREATE TABLE #Tmp_Tryout2
	(
		RowNumber1 INT
		,EventMetaId BIGINT
		,StartDate DATETIME
		,EndDate DATETIME
		,EventTitle VARCHAR(100)
		,Location VARCHAR(1000)
	);
	
	-- ONLY ADMIN COACH CAN SEE THE REPORT
	--== CHECKING FOR ORGANIZATION ADMIN
	IF EXISTS (SELECT 1 FROM [dbo].[OrganizationUserRoles] WITH (NOLOCK)
				WHERE OrganizationId = @OrganizationId
				AND UserId = @RequestingUserId
				AND UserRoleId IN (SELECT UserRoleId FROM [dbo].[UserRole] WITH (NOLOCK)
									WHERE CategoryType = 'ORGANIZATION'
									AND ShortName IN ('OA','RC')
									AND DeletedDate IS NULL)
				AND DeletedDate IS NULL)
	BEGIN
	
		-- SELECTING TryOutEvent
		SELECT 
			--(ROW_NUMBER() OVER(ORDER BY EventMetaId)) AS RowNumber
			EventMetaId AS EventMetaId
			,StartDate AS StartDate
			,EndDate AS EndDate
			,EventTitle AS EventTitle
			,Location AS Location
		INTO #Tmp_Tryout
		FROM 
			[dbo].[EventMeta] WITH (NOLOCK)
		WHERE
			OwnerOrganizationId = @OrganizationId
			AND ProgramTypeCode = 'TRYOUT'
			AND CAST(StartDate AS DATE) BETWEEN @StartDate AND @EndDate
			AND (EventTitle LIKE '%'+@SearchText+'%')
			AND DeletedDate IS NULL
			
		-- ADDED FOR SORTING PURPOSE ONLY ======	
	
		DECLARE @SQL NVARCHAR(MAX) = N'INSERT INTO #Tmp_Tryout2 (RowNumber1, EventMetaId, StartDate,EndDate,Location, EventTitle)
										SELECT 
										(ROW_NUMBER() OVER( ORDER BY '
										+ (CASE WHEN ISNULL(@Field,'') = '' THEN 'EventMetaId' ELSE @Field END) + ' '+
										(CASE WHEN ISNULL(@Dir,'') = '' THEN 'ASC' ELSE @Dir END) +
										')) AS RowNumber1, *
										FROM #Tmp_Tryout '
										 

		--print @sql
										
		EXECUTE sp_executeSQL      -- Dynamic T-SQL
				@SQL
		
		DROP TABLE #Tmp_Tryout;
	END;
	
			
	SELECT * FROM #Tmp_Tryout2
	WHERE 
	(@ShowAll =1 OR (RowNumber1 > ((@PageNumber-1) * @PageSize)))
	AND  ((@ShowAll = 1 OR RowNumber1 <=((@PageNumber-1) * @PageSize) +@PageSize))
	order by RowNumber1
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #Tmp_Tryout2

	-- ONLY WHEN SHOW ALL IS 0
	IF @ShowAll <> 1 
	BEGIN
		SELECT
		@PageNumber AS PageNumber
		,@PageSize AS PageSize
		,@TotalRecords AS TotalRecords
		,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END;
	
	DROP TABLE #Tmp_Tryout2;
	
	
END;