/* THIS PROCEDURE IS USED TO GET PLAYER CONTRACT HISTORY WITH THE DOCUMENT HISTORY
Created by:      Manoj Kumar Shrestha
Created Date:    18-Feb-2016
Desc:            To Get Data From [dbo].[OrgPlayerContractStatus], [dbo].[OrgPlayerContractDoc]
Test: 
EXEC [dbo].[sp.PlayerContractDoc.Get]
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

ALTER PROCEDURE [dbo].[sp.PlayerContractDoc.Get]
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
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @TotalRecords INT = 0, @EditionCategory VARCHAR(10);
	
	-- find out requesting user is player or coach
	SELECT @EditionCategory = EC.ShortName
	FROM 
		UserInfo UI WITH (NOLOCK)
	INNER JOIN
		EditionCategory EC WITH (NOLOCK)
		ON UI.EditionCategoryId = EC.EditionCategoryId
	WHERE
		UI.UserId = @RequestingUserId
		AND EC.DeletedDate IS NULL;
	
	WITH TMP_TBL AS
	(
	SELECT
	(ROW_NUMBER() OVER(ORDER BY O.[EffectiveDate] DESC))  AS RowNumber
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
		T.RowNumber
		,ISNULL(O.[OrgPlayerContractStatusId],0) AS OrgPlayerContractStatusId
		,ISNULL(O.[OrganizationId],0) AS OrganizationId
		, OI.OrganizationName AS OrganizationName
		,ISNULL(O.[UserId],0) AS UserId
		, (UI.FirstName + ' '+ UI.LastName) AS PlayerName 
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
		, CAST((CASE WHEN EC.ShortName = 'CO' AND @EditionCategory = 'PL' AND @RequestingUserId = O.UserId THEN 1 ELSE 0 END) AS BIT) 
			AS PlayerCanUpload

	INTO #TBL_OrgPlayerContractStatus
	FROM 
	TMP_TBL T
	INNER JOIN 
	[dbo].[OrgPlayerContractStatus] O  WITH(NOLOCK) ON O.OrgPlayerContractStatusId = T.OrgPlayerContractStatusId
	INNER JOIN
		[dbo].[OrgPlayer] OP WITH (NOLOCK)
		ON O.organizationId = OP.OrganizationId
		AND O.UserId = OP.userId	
	INNER JOIN
		[dbo].[OrganizationInfo] OI WITH (NOLOCK)
		ON O.OrganizationId = OI.OrganizationId
	INNER JOIN
		[dbo].[UserInfo] UI WITH (NOLOCK)
		ON O.UserId = UI.UserId
	LEFT JOIN
	[dbo].[ContractStatus] CS ON CS.StatusId = O.ContractStatusId	
	LEFT JOIN
	[dbo].[OrgContractType] OCT ON OCT.ContractTypeId = O.OrgContractTypeId 
	AND OCT.DeletedOnUtc IS NULL
	LEFT JOIN
		VWPlayerLatestContractDoc VPLCD
		ON O.OrgPlayerContractStatusId = VPLCD.OrgPlayerContractStatusId
	LEFT JOIN
		[dbo].[UserInfo] UI_A WITH (NOLOCK)
		ON VPLCD.CreatedBy = UI_A.UserId
		AND UI_A.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[EditionCategory] EC WITH (NOLOCK)
		ON UI_A.EditioncategoryId = EC.EditionCategoryId
		AND EC.DeletedBy IS NULL
	WHERE
		OP.DeletedDate IS NULL
		AND OI.DeletedDate IS NULL
		AND UI.DeletedDate IS NULL
		
	
		
	
	ALTER TABLE #TBL_OrgPlayerContractStatus ADD ContractDoc VARCHAR(MAX);
	
	-- updating multiple contract doc in json format
	UPDATE T
		SET T.ContractDoc = (CASE WHEN TMP.ContractDoc IS NOT NULL THEN '['+ TMP.ContractDoc + ']' ELSE NULL END)		
	FROM 
		#TBL_OrgPlayerContractStatus T
	LEFT JOIN
		( SELECT 
			TPCS_A.OrgPlayerContractStatusId
			,ContractDoc = 
				STUFF(( SELECT ', ' + '{"OrgPlayerContractDocId":' + CAST(OrgPlayerContractDocId AS VARCHAR(6)) + ','
								+'"ContractDocCode":"'+ ContractDocCode + '",'
								+'"Note":"' + Note + '",'
								+ '"CreatedBy":' + CreatedBy + ','
								+ '"CreatedOnUtc":"' + CreatedOnUTC + '"}'
								
				FROM
					#TBL_OrgPlayerContractStatus TPCS
				INNER JOIN
					[dbo].[OrgPlayerContractDoc] PCD
					ON TPCS.OrgPlayerContractStatusId = PCD.OrgPlayerContractStatusId
					AND PCD.DeletedOnUtc IS NULL
				WHERE
				TPCS.OrgPlayerContractStatusId = TPCS_A.OrgPlayerContractStatusId
				FOR XML PATH ('')),1,2,'')
		FROM
			#TBL_OrgPlayerContractStatus TPCS_A
		) TMP
		ON T.OrgPlayerContractStatusId = TMP.OrgPlayerContractStatusId
					
		
	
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

