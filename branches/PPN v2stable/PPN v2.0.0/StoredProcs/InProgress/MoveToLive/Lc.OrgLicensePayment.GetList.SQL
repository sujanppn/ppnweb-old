/* THIS PROCEDURE IS USED TO get all the bill Payment list of organization
Created by:      Manoj Kumar Shrestha
Created Date:    22-Jul
Desc:            get data from [dbo].[OrgLicensePayment] , OrgLicenseBill, OrgLicensePaymentDtl
Test: 
EXEC [dbo].[Lc.OrgLicensePayment.GetList]
	@OrganizationId = 0
	,@OrgLicensePaymentId	 = 133
	,@RequestingUserId	 = 0
	,@PageNumber  = 1
	,@PageSize  = 20
	,@ShowAll  = 0


*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[Lc.OrgLicensePayment.GetList]
(
	@OrganizationId	INT = 0
	,@OrgLicensePaymentId	INT = 0
	,@IncludePendingPayment BIT = 0
	,@FromDate  DATETIME = NULL
	,@ToDate DATETIME = NULL
	,@LicenseAmount NUMERIC(12,2) = NULL
	,@RequestingUserId	INT = 0
	,@PageNumber INT = 1
	,@PageSize INT = 20
	,@ShowAll INT = 0
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @TotalRecords INT = 0, @CurDate DATETIME = GETUTCDATE();
	
	--========================
	SELECT ROW_NUMBER() OVER (ORDER BY OLP.PaidDate DESC) AS RowNumber
			,OLP.OrgLicensePaymentId AS OrgLicensePaymentId 
			,OLP.PaymentMethodSystemName
			,OLP.MaskedCreditCardNumber
			,OLP.PaidDate
			,OLP.PaidBy
			,(UI.FullName) AS PaidByName
			,OLP.PaymentStatusId
			,PS.PaymentstatusName
			,OLP.BillTotal AS PaidAmount
			,'[' +ISNULL((SELECT STUFF((SELECT ', ' 
							+ '{"PaymentDtlId":'+ CAST(OLPD.OrgLicensePaymentDtlId AS VARCHAR(10)) + ','
							+ '"LicenseBillId":' + CAST(OLPD.OrgLicenseBillId AS VARCHAR(10)) + ','
							+ '"BillFromDate":"' + CAST(OLB.BillFromDate AS VARCHAR(25)) + '",'
							+ '"BillToDate":"' + CAST(OLB.BillToDate AS VARCHAR(25)) + '",'
							+ '"BillAmount":' + CAST(OLPD.BillAmount AS VARCHAR(20)) + ','	
							+ '"RefundedAmount":' + ISNULL(CAST(OLPD.RefundedAmount AS VARCHAR(20)),0) + ','	
							+ '"RefundedDate":"' + ISNULL(CAST(OLPD.RefundedDate AS VARCHAR(20)),'') + '",'	
							+ '"RefundedBy":' + ISNULL(CAST(OLPD.RefundedBy AS VARCHAR(20)),0) + ','	
							+ '"RefundRemarks":"' + ISNULL(OLPD.RefundRemarks,'') + '"}'	
				FROM 
					OrgLicensePaymentDtl OLPD
				INNER JOIN
					OrgLicenseBill  OLB
					ON OLB.OrgLicenseBillId = OLPD.OrgLicenseBillId
				WHERE
					OLPD.OrgLicensePaymentId = OLP.OrgLicensePaymentId
				FOR XML PATH ('') , root('MyString'), type 
						 ).value('/MyString[1]','varchar(max)'),1,2,'')),'')
				+ ']' AS BillDetail
			,OI.OrganizationId
			,OI.OrganizationName	
		INTO #Tmp_LicenseBill
		FROM
			[dbo].[OrgLicensePayment] OLP WITH (NOLOCK)
		INNER JOIN
			[dbo].[OrganizationInfo] OI WITH (NOLOCK)
			ON OI.OrganizationId = OLP.OrganizationId
		INNER JOIN
			PaymentStatus PS WITH (NOLOCK)
			ON PS.PaymentStatusId = OLP.PaymentStatusId
			--AND PS.LookUpName NOT IN ('pending','cancel')
		LEFT JOIN 
			VW_UserProfile UI
			ON UI.UserId = OLP.PaidBy				
		WHERE 
			OLP.OrganizationId = CASE WHEN ISNULL(@OrganizationId,0) = 0 THEN OLP.OrganizationId ELSE @OrganizationId END
			AND OLP.OrgLicensePaymentId = CASE WHEN ISNULL(@OrgLicensePaymentId,0) = 0 THEN OLP.OrgLicensePaymentId ELSE @OrgLicensePaymentId END
			AND OLP.PaidDate BETWEEN (CASE WHEN @FromDate IS NULL THEN OLP.PaidDate ELSE @FromDate END)
								AND (CASE WHEN @ToDate IS NULL THEN OLP.PaidDate ELSE @ToDate END)
			AND OLP.BillTotal = CASE WHEN ISNULL(@LicenseAmount,0) = 0 THEN OLP.BillTotal  ELSE @LicenseAmount END
			AND OLP.BillTotal > 0
			AND OLP.PaymentStatusId = (CASE WHEN @IncludePendingPayment = 1 THEN OLP.PaymentStatusId ELSE 
				(SELECT PaymentStatusId FROM PaymentStatus WHERE PaymentStatusId = OLP.PaymentStatusId AND PS.LookUpName <> 'pending') END);
	
	
	
	
	
	-- Paging
	SELECT * FROM #Tmp_LicenseBill
	WHERE 
		(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
		AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	ORDER BY RowNumber
	
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #Tmp_LicenseBill

	IF (ISNULL(@ShowAll,0) <> 1)
	BEGIN
		 SELECT
			 @PageNumber AS PageNumber
			 ,@PageSize AS PageSize
			 ,@TotalRecords AS TotalRecords
			 ,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END
	
	DROP TABLE #Tmp_LicenseBill;
	
END;
	
	