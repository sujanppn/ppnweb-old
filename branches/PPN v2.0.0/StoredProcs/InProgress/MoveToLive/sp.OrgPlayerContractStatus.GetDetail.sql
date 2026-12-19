/*
Created by:      Vivek Shrestha
Created Date:    2/5/2016
Desc:            To Get Data From [dbo].[OrgPlayerContractStatus] 
Test:
SELECT * FROM CONTRACTSTATUS
EXEC [dbo].[sp.OrgPlayerContractStatus.GetDetail]
@OrgPlayerContractStatusId = 42
,@RequestingUserId = 335
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

CREATE PROCEDURE [dbo].[sp.OrgPlayerContractStatus.GetDetail]
(
	@OrgPlayerContractStatusId INT = 0
	,@RequestingUserId INT = 0
) AS 
BEGIN
	WITH TMP_TBL AS
	(
	SELECT
	(ROW_NUMBER() OVER(partition by O.OrgContractTypeId order by ISNULL(O.UpdatedDate, O.CreatedDate) Desc))  AS RowNumber
	,O.OrgPlayerContractStatusId
	FROM
	[dbo].[OrgPlayerContractStatus] O WITH(NOLOCK)
	WHERE 
		(ISNULL(@OrgPlayerContractStatusId,0) = 0 OR O.OrgPlayerContractStatusId = @OrgPlayerContractStatusId)
	)

	SELECT AB.* INTO #TBL_OrgPlayerContractStatus from (
		SELECT
			RowNumber
			,(ROW_NUMBER() OVER(partition by OD.OrgPlayerContractStatusId order by OD.CreatedOnUtc Desc))  AS DocRowNumber
			,ISNULL(O.[OrgPlayerContractStatusId],0) AS OrgPlayerContractStatusId
			,ISNULL(O.[OrganizationId],0) AS OrganizationId
			,ISNULL(OI.[OrganizationName],'') AS OrganizationName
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
			,ISNULL(O.[IsMembershipContract],0) AS IsMembershipContract
			,ISNULL(OCT.ContractName,'') AS OrgContractTypeName
			,OD.ContractDocCode
			,OD.IsSent
			,O.CreatedDate
			,O.UpdatedDate
			,CASE WHEN O.UserId = @RequestingUserId AND ISNULL(OD.IsSent,0) <> 1 AND CS.LookupName IN ('offeredContract','verbalcommitContract') AND CS.UseFor = 'contract' THEN CAST(1 AS BIT) ELSE CAST(0 AS BIT) END AS CanUpload
		FROM 
		TMP_TBL T
		INNER JOIN 
		[dbo].[OrgPlayerContractStatus] O  WITH(NOLOCK) ON O.OrgPlayerContractStatusId = T.OrgPlayerContractStatusId
		INNER JOIN
		[dbo].[OrganizationInfo] OI  WITH(NOLOCK) ON O.OrganizationId = OI.OrganizationId
		LEFT JOIN
		[dbo].[ContractStatus] CS ON CS.StatusId = O.ContractStatusId	
		LEFT JOIN
		[dbo].[OrgContractType] OCT ON OCT.ContractTypeId = O.OrgContractTypeId 
		AND OCT.DeletedOnUtc IS NULL
		LEFT JOIN
		[dbo].[OrgPlayerContractDoc] OD  WITH(NOLOCK) ON O.OrgPlayerContractStatusId = OD.OrgPlayerContractStatusId
		WHERE
			(T.RowNumber = 1)
	) AB Where AB.DocRowNumber = 1
	Order By
	ISNULL(AB.UpdatedDate, AB.CreatedDate) DESC

	SELECT * FROM #TBL_OrgPlayerContractStatus
END