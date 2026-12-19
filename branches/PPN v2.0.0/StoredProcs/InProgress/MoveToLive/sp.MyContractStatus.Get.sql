
/*
Created by:      Vivek Shrestha
Created Date:    2/5/2016
Desc:            To Get Data From [dbo].[OrgPlayerContractStatus] 
Test:
SELECT * FROM CONTRACTSTATUS
Select * from OrgPlayerContractStatus

EXEC [dbo].[sp.MyContractStatus.Get]
@OrgPlayerContractStatusId = 0
,@OrganizationId =0
,@ActiveOnly = 0
,@ContractStatusId = 0
,@RequestingUserId = 335
,@PageNumber = 1
,@ShowDeleted = 0
,@PageSize = 20
,@ShowAll = 1



EXEC [dbo].[sp.MyContractStatus.Get]
 @OrganizationId =2
,@ActiveOnly = 1
,@RequestingUserId = 1517

EXEC [dbo].[sp.MyContractStatus.Get]
@OrganizationId = 0, @OrgPlayerContractStatusId = 0, @ContractStatusId = 0,@ShowDeleted = 0, @UserId =1185 , @ActiveOnly= 1, @RequestingUserId = 1185


EXEC [dbo].[sp.MyContractStatus.Get]
@OrganizationId = 0,  @ActiveOnly= 1, @RequestingUserId = 1185

Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.MyContractStatus.Get]
(
	@OrgPlayerContractStatusId INT = 0
	,@OrganizationId INT = 0
	,@ContractStatusId INT = 0
	,@UserId		INT = 0
	,@RequestingUserId INT
	,@PageNumber INT = 1
	,@ShowDeleted SMALLINT = 0
	,@ActiveOnly INT=0
	,@PageSize INT = 20
	,@ShowAll INT = 1
) AS 
BEGIN

	DECLARE @TotalRecords INT = 0;
	DECLARE @IsParent BIT = 0
	
	IF (@OrganizationId = 0 OR @UserId = 0)
	BEGIN
		SET @UserId = @RequestingUserId
	END
	
	-- check requesting User is parent of given user or not
	EXEC [dbo].[sp.IsParent.check]
	 @UserId  = @UserId
	,@RequestingUserId = @RequestingUserId
	,@IsParent = @IsParent OUTPUT
	
	-- PARENT AND PLAYER CAN ACCESS
--	IF @RequestingUserId = @UserId AND @IsParent = 1
	BEGIN

		SELECT ROW_NUMBER() OVER(ORDER BY AB.RequestedOn DESC) AS RowNumber, AB.* INTO #TBL_OrgPlayerContractStatus from (
			SELECT
				(ROW_NUMBER() OVER(partition by OD.OrgPlayerContractStatusId order by OD.CreatedOnUtc Desc))  AS DocRowNumber
				,ISNULL(O.[OrgPlayerContractStatusId],0) AS OrgPlayerContractStatusId
				,ISNULL(O.[OrganizationId],0) AS OrganizationId
				,ISNULL(OI.[OrganizationName],'') AS OrganizationName
				,ISNULL(O.[ContractStatusId],0) AS ContractStatusId
				,ISNULL(CS.StatusName,'') AS ContractStatusName
				,O.[EffectiveDate] AS EffectiveDate
				,O.[EffectiveToDate] AS EffectiveToDate
				,O.[RenewalDate] AS RenewalDate
				,O.[ContractSignedDate] as ContractSignedDate
				,OD.[Notes] AS Note
				,O.[ContractPrice] AS ContractPrice
				,O.[PaidAmount] AS PaidAmount
				,O.[OrgContractTypeId] AS OrgContractTypeId
				,ISNULL(OCT.ContractName,'') AS OrgContractTypeName
				,OD.[SignedNotes] AS SignedNotes
				,OD.ContractDocCode
				,OD.SignedContractDocCode
				,OD.SignedOn AS RespondedOn
				,ISNULL(O.UpdatedDate, O.CreatedDate) AS RequestedOn
				,CASE WHEN ContractDocCode IS NOT NULL AND SignedContractDocCode IS NULL AND CS.LookupName IN ('offeredContract','verbalcommitContract') AND CS.UseFor = 'contract' THEN CAST(1 AS BIT) ELSE CAST(0 AS BIT) END AS CanUpload
			FROM
			[dbo].[OrgPlayerContractStatus] O WITH(NOLOCK)
			INNER JOIN
			[dbo].[OrganizationInfo] OI  WITH(NOLOCK) ON O.OrganizationId = OI.OrganizationId
			LEFT JOIN
			[dbo].[ContractStatus] CS WITH(NOLOCK) ON CS.StatusId = O.ContractStatusId	
			LEFT JOIN
			[dbo].[OrgContractType] OCT WITH(NOLOCK) ON OCT.ContractTypeId = O.OrgContractTypeId 
			AND OCT.DeletedOnUtc IS NULL
			LEFT JOIN
			[dbo].[OrgPlayerContractDoc] OD  WITH(NOLOCK) ON O.OrgPlayerContractStatusId = OD.OrgPlayerContractStatusId
			WHERE 
				(ISNULL(@OrgPlayerContractStatusId,0) = 0 OR O.OrgPlayerContractStatusId = @OrgPlayerContractStatusId)
				AND (ISNULL(@OrganizationId,0) = 0 OR O.OrganizationId = @OrganizationId)
				AND  O.UserId = @UserId
				AND (OD.ContractDocCode IS NOT NULL)
				AND (ISNULL(@ContractStatusId,0) = 0 OR O.ContractStatusId = @ContractStatusId)
				AND ((@ActiveOnly = 1 AND O.EffectiveToDate > = GETUTCDATE() AND ISNULL(O.IsHistory,0) <> 1) OR (@ActiveOnly = 0 AND ISNULL(O.IsHistory,0) = 1))
				AND (O.DeletedDate IS NULL OR (@ShowDeleted = 1))
		) AB Where AB.DocRowNumber = 1
		Order By RequestedOn DESC
		
		--GROUP BY
		--	T.RowNumber, O.[OrgPlayerContractStatusId], O.[OrganizationId], O.[UserId], O.[ContractStatusId], CS.StatusName, O.[EffectiveDate], O.[EffectiveToDate] 
		--	, O.[RenewalDate], O.[ContractSignedDate], O.[Note], O.[ContractPrice], O.[PaidAmount], O.[OrgContractTypeId], O.[IsMonthlyPayment]
		--	, OCT.ContractName

		 SELECT * FROM #TBL_OrgPlayerContractStatus
		 WHERE 
		 (@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
		 AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
		 Order By RequestedOn DESC
		 -- Finally Bind Pagination Info
		 SELECT @TotalRecords = COUNT(1) FROM #TBL_OrgPlayerContractStatus

		 --Select * from OrgPlayerContractStatus
		 SELECT
		 @PageNumber AS PageNumber
		 ,@PageSize AS PageSize
		 ,@TotalRecords AS TotalRecords
		 ,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	
	END;
END


