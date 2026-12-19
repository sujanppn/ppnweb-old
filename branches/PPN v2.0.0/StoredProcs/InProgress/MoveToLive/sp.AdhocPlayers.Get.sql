/*
	Exec [dbo].[sp.AdhocPlayers.Get]
	@ContractStatusId = 14
	,@OrganizationId = 2
	,@RequestingUserId = 3
	,@PageSize = 30
	,@PageNumber = 1
	,@ShowAll = 0
*/
--Select * from TryoutContract where ContractStatusId= 14

/*
@Created By:Anjana Tripathee
Created Date:8/21/2015
*/
 
ALTER procedure [dbo].[sp.AdhocPlayers.Get]
(
	@ContractStatusId INT
	,@OrganizationId INT
	,@SearchText VARCHAR(100) = ''
	,@RequestingUserId INT = NULL
	,@PageNumber INT = 1
	,@ShowDeleted SMALLINT = 0
	,@PageSize INT = 20
	,@ShowAll INT = 0
)
AS
BEGIN
	DECLARE @TotalRecords INT = 0;
	SELECT DISTINCT
		CAST(UI.UserId AS  VARCHAR) + ':I' AS ID,
		ISNULL(UI.FirstName,'') + ' ' + ISNULL(UI.LastName,'') AS FullName,
		UP.Gender AS Gender,
		ISNULL(CONVERT(VARCHAR(12), UP.BirthDate,101),'') AS BirthDate,
		UP.HighSchoolGraduation AS GraduationYear,
		ISNULL(CS.StatusName,'') AS StatusName
	INTO 
		#Tmp_ContractStatus
	FROM
		[dbo].[UserInfo] UI WITH (NOLOCK)
		INNER JOIN
			[dbo].[UserProfile] UP WITH (NOLOCK)
		   ON UI.UserId = UP.UserId
		 JOIN
		   [dbo].[Tryouts] T WITH (NOLOCK)
		   ON UI.UserId = T.UserId
		 JOIN
		   [dbo].[TryoutContract] TC WITH (NOLOCK)
		   ON T.TryoutId = TC.TryoutId
		 JOIN
		   [dbo].[ContractStatus] CS WITH (NOLOCK)
		   ON TC.ContractStatusId = CS.StatusId
		JOIN
			[dbo].[OrgPlayer] OP WITH (NOLOCK)
			ON OP.UserId = UI.UserId
	WHERE
		TC.ContractStatusId = @ContractStatusId 
		AND OP.OrganizationId = @OrganizationId 
		AND CS.DeletedDate IS NULL 
		AND T.DeletedDate IS NULL
		AND (UI.FirstName LIKE (CASE WHEN ISNULL(@SearchText,'') = '' THEN '%%' ELSE '%'+ @SearchText +'%' END)
							OR UI.LastName LIKE '%'+ @SearchText +'%' )

	;WITH SortedTable AS
	(
		SELECT
			ID,
			FullName,
			Gender,
			BirthDate,
			GraduationYear,
			StatusName,
			ROW_NUMBER() OVER (ORDER BY FullName) AS SNo
		FROM
			#Tmp_ContractStatus
	)
	SELECT
		ID,
		FullName,
		Gender,
		BirthDate,
		GraduationYear,
		StatusName
	FROM
		SortedTable
	WHERE 
		(@ShowAll =1 OR (SNo > ((@PageNumber-1) * @PageSize)))
		AND  ((@ShowAll = 1 OR SNo <=((@PageNumber-1) * @PageSize) +@PageSize))
	
	IF @ShowAll = 0
	BEGIN
		-- Finally Bind Pagination Info
		SELECT @TotalRecords = COUNT(1) FROM #Tmp_ContractStatus

		SELECT
		@PageNumber AS PageNumber
		,@PageSize AS PageSize
		,@TotalRecords AS TotalRecords
		,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END
	DROP TABLE #Tmp_ContractStatus;
END