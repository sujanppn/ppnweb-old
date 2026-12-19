/* This procedure is used to get list of Tryout Events
Created by:      Manoj Kumar Shrestha
Created Date:    30-Dec-2015
Desc:            To Get Data From [dbo].[EventMeta] 
Test: 

	EXEC [dbo].[Rep.Tryout.Getlist]
	@StartDate ='8/2/2016 12:00:00 AM '
	,@EndDate = '8/3/2016 11:59:00 PM'
	,@SearchText = ''
	,@OrganizationId = 2
	,@RequestingUserId	= 3
	,@Field 	= ''
	,@Dir	= ''
	,@PageNumber  = 1
	,@ShowDeleted  = 0
	,@PageSize  = 20
	,@ShowAll  = 1
	,@TimeZoneIdentifier= "-300"
	
	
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
	,@TimeZoneIdentifier NVARCHAR(100) = 'Central Standard Time'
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

	IF @ShowAll IS NULL
		SET @ShowAll  = 0
	--==time zone checking
	SET @TimeZoneIdentifier = [TSqlToolbox].[DateTimeUtil].[Fn.CheckTimeZone](@TimeZoneIdentifier);
	-- for Sorting purpose only
	-- creating Temp table for sorting
	CREATE TABLE #Tmp_Tryout2
	(
		RowNumber1 INT
		,EventMetaId BIGINT
		,StartDate DATETIME
		,EndDate DATETIME
		,EventTitle VARCHAR(100)
		,ProgramTemplateId INT
		,Location VARCHAR(1000)
		,SeasonName VARCHAR(500)
		, TryoutJoinedCnt INT
		,TryoutCompletedCnt INT
	);
	
	--== CHECKING FOR ORGANIZATION ADMIN
	-- Checked Organization admin in parent organization also
	IF ([dbo].[Fn.IsOrgExecutive] (@RequestingUserId,@OrganizationId)) = 1 OR 
		([dbo].[Fn.AdminUserRole.check] (@RequestingUserId,@OrganizationId,'NAME')) = 'Org_Admin'
	BEGIN
	
		-- SELECTING TryOutEvent
		SELECT 
			--(ROW_NUMBER() OVER(ORDER BY EventMetaId)) AS RowNumber
			E.EventMetaId AS EventMetaId
			,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,CAST(E.StartDate AS DATETIME) ) AS StartDate
			,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,CAST(E.EndDate AS DATETIME) ) AS EndDate
			,E.EventTitle AS EventTitle
			,E.ProgramTemplateId AS ProgramTemplateId
			,([dbo].[Fn.EventLocation.Get](E.EventMetaId)) AS Location
			,ISNULL(OS.SeasonName,'') AS SeasonName
			,(SELECT COUNT(*) FROM dbo.Tryouts T WHERE T.EventMetaId = E.EventMetaId AND T.InviteStatus = 'J' AND T.DeletedDate IS NULL) AS TryoutJoinedCnt
			,(SELECT COUNT(*) FROM dbo.Tryouts T WHERE T.EventMetaId = E.EventMetaId AND T.IsComplete = 1 AND T.DeletedDate IS NULL) AS TryoutCompletedCnt
		INTO #Tmp_Tryout
		FROM 
			[dbo].[EventMeta] E WITH (NOLOCK)
		INNER JOIN
			[dbo].[ProgramType] PT WITH (NOLOCK)
			ON E.ProgramTypeCode = PT.ProgramTypeCode
		LEFT JOIN
			[dbo].[OrgSeason] OS WITH (NOLOCK)
			ON OS.SeasonId = E.SeasonId
		WHERE
			E.OwnerOrganizationId = @OrganizationId
			AND PT.IsEvaluationRequired = 1
			--AND ProgramTypeCode IN ('TRYOUT','EVALUATION')
			AND [TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,CAST(E.StartDate AS DATETIME) )  BETWEEN @StartDate AND @EndDate
			AND (E.EventTitle LIKE '%'+@SearchText+'%')
			AND E.DeletedDate IS NULL
			
		-- ADDED FOR SORTING PURPOSE ONLY ======	
	
		DECLARE @SQL NVARCHAR(MAX) = N'INSERT INTO #Tmp_Tryout2 (RowNumber1, EventMetaId, StartDate,EndDate,Location, EventTitle,ProgramTemplateId
											,SeasonName,TryoutJoinedCnt, TryoutCompletedCnt)
										SELECT 
										(ROW_NUMBER() OVER( ORDER BY '
										+ (CASE WHEN ISNULL(@Field,'') = '' THEN 'EventMetaId' ELSE @Field END) + ' '+
										(CASE WHEN ISNULL(@Dir,'') = '' THEN 'ASC' ELSE @Dir END) +
										')) AS RowNumber1, EventMetaId, StartDate,EndDate,Location, EventTitle,ProgramTemplateId,SeasonName
										,TryoutJoinedCnt, TryoutCompletedCnt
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