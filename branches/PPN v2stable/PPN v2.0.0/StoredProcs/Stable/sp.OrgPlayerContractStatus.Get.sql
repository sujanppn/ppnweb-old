
/*
Created by:      Vivek Shrestha
Created Date:    2/5/2016
Desc:            To Get Data From [dbo].[OrgPlayerContractStatus] 
Test: 
EXEC [dbo].[sp.OrgPlayerContractStatus.Get]
@OrgPlayerContractStatusId = 0
,@OrganizationId =2
,@UserId = 0
,@ContractStatusId = 0
,@RequestingUserId = 0
,@PageNumber = 1
,@ShowDeleted = 0
,@PageSize = 20
,@ShowAll = 1
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.OrgPlayerContractStatus.Get]
(
	@OrgPlayerContractStatusId INT = 0
	,@OrganizationId INT 
	,@UserId INT = 0
	,@ContractStatusId INT = 0
	,@RequestingUserId INT = 0
	,@PageNumber INT = 1
	,@ShowDeleted SMALLINT = 0
	,@PageSize INT = 20
	,@ShowAll INT = 1
) AS 
BEGIN

	DECLARE @TotalRecords INT = 0;
	WITH TMP_TBL AS
	(
	SELECT
	(ROW_NUMBER() OVER(ORDER BY O.[OrgPlayerContractStatusId]))  AS RowNumber
	,O.OrgPlayerContractStatusId
	FROM
	[dbo].[OrgPlayerContractStatus] O WITH(NOLOCK)
	WHERE 
		(ISNULL(@OrgPlayerContractStatusId,0) = 0 OR O.OrgPlayerContractStatusId = @OrgPlayerContractStatusId)
		AND (ISNULL(@OrganizationId,0) = 0 OR O.OrganizationId = @OrganizationId)
		AND (ISNULL(@UserId,0) = 0 OR O.UserId = @UserId)
		AND (ISNULL(@ContractStatusId,0) = 0 OR O.ContractStatusId = @ContractStatusId)
		AND (O.DeletedDate IS NULL OR (@ShowDeleted = 1))
	)

	SELECT
		RowNumber
		,ISNULL(O.[OrgPlayerContractStatusId],0) AS OrgPlayerContractStatusId
		,ISNULL(O.[OrganizationId],0) AS OrganizationId
		,ISNULL(O.[UserId],0) AS UserId
		,ISNULL(O.[ContractStatusId],0) AS ContractStatusId
		,ISNULL(CS.StatusName,'') AS ContractStatusName
		,O.[EffectiveDate] AS EffectiveDate
		,O.[EffectiveToDate] AS EffectiveToDate
		,O.[RenewalDate] AS RenewalDate
		,O.[ContractSignedDate] as ContractSignedDate
		,O.[Note] AS Note
		,O.[ContractPrice] AS ContractPrice
		,O.[PaidAmount] AS PaidAmount
		,O.[OrgContractTypeId] AS OrgContractTypeId
		,O.[IsMonthlyPayment] AS IsMonthlyPayment
		,ISNULL(OCT.ContractName,'') AS OrgContractTypeName

	INTO #TBL_OrgPlayerContractStatus
	FROM 
	TMP_TBL T
	INNER JOIN 
	[dbo].[OrgPlayerContractStatus] O  WITH(NOLOCK) ON O.OrgPlayerContractStatusId = T.OrgPlayerContractStatusId
	LEFT JOIN
	[dbo].[ContractStatus] CS ON CS.StatusId = O.ContractStatusId	
	LEFT JOIN
	[dbo].[OrgContractType] OCT ON OCT.ContractTypeId = O.OrgContractTypeId 
	AND OCT.DeletedOnUtc IS NULL
	
	 SELECT * FROM #TBL_OrgPlayerContractStatus
	 WHERE 
	 (@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
	 AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	 -- Finally Bind Pagination Info
	 SELECT @TotalRecords = COUNT(1) FROM #TBL_OrgPlayerContractStatus

	 SELECT
	 @PageNumber AS PageNumber
	 ,@PageSize AS PageSize
	 ,@TotalRecords AS TotalRecords
	 ,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
END


