/*
Created by:      Vivek Shrestha
Created Date:    3/28/2016
Desc:            To Get Data From [dbo].[OrgContractType] For Player
Test: 
EXEC [dbo].[sp.OrgContractType.GetForPlayer]
@ContractTypeId = 0
,@OrgId = 3
,@ContractName = ''
,@Cost = 0.0
,@IsActive = 1
,@PageNumber = 1
,@PageSize = 2
,@ShowDeleted = 0
,@ShowAll = 1
,@RequestingUserId=3
,@UserId=4
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.OrgContractType.GetForPlayer]
(
	@UserId INT 
	,@ContractTypeId INT = 0
	,@OrgId INT = 0
	,@ContractName VARCHAR(512) = ''
	,@Cost MONEY = 0.0
	,@IsActive BIT = 1
	,@PageNumber INT = 1
	,@ShowDeleted SMALLINT = 0
	,@PageSize INT = 20
	,@ShowAll INT = 1
	,@RequestingUserId INT
) AS 
BEGIN
	DECLARE @currentDate DATETIME = GETUTCDATE()
	DECLARE @TotalRecords INT = 0;
	WITH TMP_TBL AS
	(
	SELECT
	(ROW_NUMBER() OVER(ORDER BY O.[ContractTypeId]))  AS RowNumber
	,O.ContractTypeId
	FROM
	[dbo].[OrgContractType] O WITH(NOLOCK)
	WHERE 
		(ISNULL(@ContractTypeId,0) = 0 OR O.ContractTypeId = @ContractTypeId)
		AND (ISNULL(@OrgId,0) = 0 OR O.OrgId = @OrgId)
		AND (ISNULL(@ContractName,'') = '' OR O.ContractName = @ContractName)
		AND (ISNULL(@Cost,0.0) = 0.0 OR O.Cost = @Cost)

		AND (O.IsActive =1 OR O.IsActive= @IsActive)

	--	AND O.IsActive = @IsActive
		AND (O.DeletedOnUtc IS NULL OR (@ShowDeleted = 1))
	)
	
	

	SELECT
		RowNumber
		,ISNULL(O.[ContractTypeId],0) AS ContractTypeId
		,ISNULL(O.[OrgId],0) AS OrgId
		,ISNULL(O.[ContractName],'') AS ContractName
		,ISNULL(O.[Cost],0.0) AS Cost
		,ISNULL(O.[IsActive],1) AS IsActive
		--,ISNULL(O.[ContractFile],'') AS ContractFile
		, (CASE WHEN O.[ContractFile] IS NOT NULL AND O.[ContractFile] <> '' THEN cast(1 as bit)
 ELSE cast(0 as bit)
 END)  AS HasContractFile
	
	INTO #TBL_OrgContractType
	FROM 
	TMP_TBL T

	 INNER JOIN 

	[dbo].[OrgContractType] O  WITH(NOLOCK) ON O.ContractTypeId = T.ContractTypeId
	
	SELECT DISTINCT OrgContractTypeId INTO #Tmp_UsedContractTypes FROM
	#TBL_OrgContractType T WITH(NOLOCK)
	INNER JOIN
	[dbo].[OrgPlayerContractStatus] OPCS ON T.ContractTypeId = OPCS.OrgContractTypeId AND OPCS.DeletedDate IS NULL AND @currentDate < OPCS.EffectiveToDate
	--INNER JOIN
	--[dbo].[OrgPlayerContractDoc] OPCD ON OPCS.OrgPlayerContractStatusId = OPCD.OrgPlayerContractStatusId AND OPCD.DeletedOnUtc IS NULL
	WHERE OPCS.UserId = @UserId
	AND ISNULL(OPCS.IsHistory,0) <> 1


	 SELECT T.*, CASE WHEN TU.OrgContractTypeId IS NULL THEN CAST(0 AS BIT) ELSE CAST(1 AS BIT) END AS AlreadyUsed
	 FROM #TBL_OrgContractType T
	 LEFT JOIN #Tmp_UsedContractTypes TU ON T.ContractTypeId = TU.OrgContractTypeId
	 WHERE
	 (@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
	 AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	 -- Finally Bind Pagination Info
	 SELECT @TotalRecords = COUNT(1) FROM #TBL_OrgContractType
	 
	 if(@ShowAll<>1)
	 BEGIN

	 SELECT
	 @PageNumber AS PageNumber
	 ,@PageSize AS PageSize
	 ,@TotalRecords AS TotalRecords
	 ,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	 END
END

