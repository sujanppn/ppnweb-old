/* This procedure is used to get list of Tryout Event Players
Created by:      Manoj Kumar Shrestha
Created Date:    30-Dec-2015
Desc:            To Get Data From [dbo].[EventMeta], [dbo].[Tryouts]
Test: 

	EXEC [dbo].[Rep.Tryout.PlayerList]
	@EventMetaId = 2133
	,@RequestingUserId	= 335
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


ALTER PROCEDURE [dbo].[Rep.Tryout.PlayerList]
(
	@EventMetaId BIGINT
	,@RequestingUserId INT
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
	CREATE TABLE #Tmp_TryoutPlayers2
	(
		RowNumber1 INT
		,TryoutId INT
		,AverageScore NUMERIC(9,4)
		,UserId INT
		,PlayerName VARCHAR(200)
		,Attendance VARCHAR(10)
		,StatusName VARCHAR(20)
	);
	
	--CHECK EVENT IS TRYOUT EVENT OR NOT
	IF EXISTS (SELECT 1 FROM [dbo].[EventMeta] WITH (NOLOCK) 
					WHERE EventMetaId = @EventMetaId
					AND ProgramTypeCode = 'TRYOUT'
					AND DeletedDate IS Null)
	BEGIN
	
		SELECT
			UI.UserId AS UserId
			,T.TryOutID AS TryOutId
			, T.AverageScore AS AverageScore
			,(UI.FirstName + ' ' + UI.LastName) AS PlayerName
			,(CASE WHEN T.InviteStatus = 'J' THEN 'Yes' ELSE 'No' END) AS Attendance
			,C.StatusName AS StatusName		
		INTO #Tmp_TryoutPlayers
		FROM 
			[dbo].[EventMeta] EM WITH (NOLOCK)
		INNER JOIN
			[dbo].[Tryouts] T WITH (NOLOCK)
			ON EM.EventMetaId = T.EventMetaId
		INNER JOIN
			[dbo].[UserInfo] UI WITH (NOLOCK)
			ON T.UserId = UI.UserId
		LEFT JOIN
			[dbo].[TryoutContract] TC WITH (NOLOCK)
			ON T.TryoutId = TC.TryoutId
			AND TC.DeletedDate IS NULL
		LEFT JOIN
			[dbo].[ContractStatus] C WITH (NOLOCK)
			ON TC.ContractStatusId = C.StatusId
			AND C.DeletedDate IS NULL
		WHERE
			EM.EventMetaId = @EventMetaId
			AND EM.ProgramTypeCode = 'TRYOUT'
			AND EM.DeletedDate IS NULL
			AND T.DeletedDate IS NULL
			AND UI.DeletedDate IS NULL
			
		-- ADDED FOR SORTING PURPOSE ONLY ======	
	
		DECLARE @SQL NVARCHAR(MAX) = N'INSERT INTO #Tmp_TryoutPlayers2 
										(RowNumber1, UserId, TryoutId,AverageScore, PlayerName,Attendance, StatusName)
										SELECT 
										(ROW_NUMBER() OVER( ORDER BY '
										+ (CASE WHEN ISNULL(@Field,'') = '' THEN 'TryoutId' ELSE @Field END) + ' '+
										(CASE WHEN ISNULL(@Dir,'') = '' THEN 'ASC' ELSE @Dir END) +
										')) AS RowNumber1, *
										FROM #Tmp_TryoutPlayers '
										 

		--print @sql
										
		EXECUTE sp_executeSQL      -- Dynamic T-SQL
				@SQL
		
		DROP TABLE #Tmp_TryoutPlayers;
		
	END;
	
	SELECT * FROM #Tmp_TryoutPlayers2
	WHERE 
	(@ShowAll =1 OR (RowNumber1 > ((@PageNumber-1) * @PageSize)))
	AND  ((@ShowAll = 1 OR RowNumber1 <=((@PageNumber-1) * @PageSize) +@PageSize))
	order by RowNumber1
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #Tmp_TryoutPlayers2

	-- ONLY WHEN SHOW ALL IS 0
	IF @ShowAll <> 1 
	BEGIN
		SELECT
		@PageNumber AS PageNumber
		,@PageSize AS PageSize
		,@TotalRecords AS TotalRecords
		,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END;
	
	DROP TABLE #Tmp_TryoutPlayers2;

END;