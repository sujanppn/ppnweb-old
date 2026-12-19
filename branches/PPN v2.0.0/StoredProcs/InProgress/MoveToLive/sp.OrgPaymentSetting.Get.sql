
/*
Created by:      RAJ SILWAL
Created Date:    9/15/2016
Desc:            To Get Data From [dbo].[OrgPaymentSetting] 
Test: 
EXEC [dbo].[sp.OrgPaymentSetting.Get]
@OrgPaymentSettingId = 0
,@OrganizationId = 0
,@CreditCardFeesByInvitee = 1
,@TransactionFeesByInvitee = 1
,@PageNumber = 1
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.OrgPaymentSetting.Get]
(
	@OrgPaymentSettingId INT = NULL
	,@OrganizationId INT = 0
	,@CreditCardFeesByInvitee BIT = NULL
	,@TransactionFeesByInvitee BIT = NULL
	,@PageNumber INT = NULL
	--,@ShowDeleted SMALLINT = 0
	--,@PageSize INT = 20
	--,@ShowAll INT = 0
) AS 
BEGIN

	DECLARE @TotalRecords INT = 0;
	

	SELECT
		ISNULL(O.[OrgPaymentSettingId],0) AS OrgPaymentSettingId
		,ISNULL(OI.[OrganizationId],0) AS OrganizationId
		,ISNULL(O.[CreditCardFeesByInvitee],1) AS CreditCardFeesByInvitee
		,ISNULL(O.[TransactionFeesByInvitee],1) AS TransactionFeesByInvitee
		,ISNULL(OPS.[EnableCashNCheque],0) AS EnableCashNCheque
		,ISNULL(OPS.[EnableEventFee],0) AS EnablePaymentSystem
	INTO #TBL_OrgPaymentSetting
	FROM 
		[dbo].[OrganizationInfo] OI WITH(NOLOCK) 
	LEFT JOIN
		OrgPaymentSettingByPPN OPS
		ON OPS.OrganizationId = OI.OrganizationId
	LEFT JOIN
		[dbo].[OrgPaymentSetting] O  WITH (NOLOCK)
		ON OI.OrganizationId = O.OrganizationId
		AND (ISNULL(@OrgPaymentSettingId,0) = 0 OR O.OrgPaymentSettingId = @OrgPaymentSettingId)
		AND (ISNULL(@CreditCardFeesByInvitee,1) = 1 OR O.CreditCardFeesByInvitee = @CreditCardFeesByInvitee)
		AND (ISNULL(@TransactionFeesByInvitee,1) = 1 OR O.TransactionFeesByInvitee = @TransactionFeesByInvitee)
	WHERE
		(ISNULL(@OrganizationId,0) = 0 OR OI.OrganizationId = @OrganizationId)
		

	 SELECT * FROM #TBL_OrgPaymentSetting
	 --WHERE 
	 --(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
	 --AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	 ---- Finally Bind Pagination Info
	 --SELECT @TotalRecords = COUNT(1) FROM #TBL_OrgPaymentSetting

	 --SELECT
	 --@PageNumber AS PageNumber
	 --,@PageSize AS PageSize
	 --,@TotalRecords AS TotalRecords
	 --,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
END
