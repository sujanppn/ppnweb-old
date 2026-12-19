
/*THIS PROCEDURE IS USED TO get Pending Bills to be paid
@Created By: Manoj Kumar Shrestha
Created Date: 27-Jun-2017
Test: 

EXEC [dbo].[Lc.OrgLicensePendingBill.get]
	@OrganizationId		 = 3565
	, @RequestingUserId  = 335
	, @PageNumber = 1
	,@Pagesize = 2
	,@ShowAll =	0

SELECT @MsgType, @MsgText

*/

/*
Updated By: 	
Change Log Date:
Desc: 

*/

ALTER PROCEDURE [dbo].[Lc.OrgLicensePendingBill.get]
(
	@OrganizationId			INT = 0
	,@RequestingUserId		INT = null
	,@PageNumber INT = 1
	,@PageSize INT = 1
	,@ShowAll INT = 1
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @TotalRecords INT;
	
	--==========
	SELECT ROW_NUMBER() OVER( ORDER BY OI.OrganizationName, OLB.BillFromDate DESC) AS RowNumber
		,OI.OrganizationId, OI.OrganizationName
		,LT.LicenseTypeId, LT.LicenseTypeName
		, OLB.BillFromDate, OLB.BillToDate
		, OLB.OrgLicenseBillId
		,TotalAmount AS BillAmount
	INTO #Tmp_PendingBill
	FROM
		[dbo].[OrgLicense] OL WITH (NOLOCK)
	INNER JOIN
		[dbo].[LicenseType] LT WITH (NOLOCK)
		ON LT.LicenseTypeId = OL.LicenseTypeId
	INNER JOIN
		[dbo].[OrganizationInfo] OI WITH (NOLOCK)
		ON OI.OrganizationId = OL.OrganizationId
	INNER JOIN
		[dbo].[OrgLicenseBill] OLB WITH (NOLOCK)
		ON OLB.OrgLicenseId = OL.OrgLicenseId
	LEFT JOIN
		[dbo].[OrgLicensePaymentDtl] OLPD WITH (NOLOCK)
		ON OLPD.OrgLicenseBillId = OLB.OrgLicenseBillId
	LEFT JOIN
		[dbo].[OrgLicensePayment] OLP WITH (NOLOCK)
		ON OLP.OrgLicensePaymentId = OLPD.OrgLicensePaymentId
	LEFT JOIN
		[dbo].[PaymentStatus] PS WITH (NOLOCK)
		ON PS.PaymentStatusId = OLP.PaymentStatusId
	WHERE
		OLB.TotalAmount <> 0 
		AND OI.OrganizationId = CASE WHEN ISNULL(@OrganizationId,0) = 0 THEN OI.OrganizationId ELSE @OrganizationId END
		AND (OLPD.OrgLicensePaymentDtlId IS NULL OR PS.LookupName IN ('cancel'))
	
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #Tmp_PendingBill;
	
	
	--PAGINATION AS PER GIVEN PARAMETER
	SELECT * FROM #Tmp_PendingBill
	WHERE (@ShowAll= 1 OR (RowNumber > ((@PageNumber - 1) * @PageSize))) 
		AND (@ShowAll = 1 OR ( RowNumber <= (@PageNumber * @PageSize)));

	IF (ISNULL(@ShowAll,0) <> 1)
	BEGIN
		SELECT
			@PageNumber AS PageNumber
			,@PageSize AS PageSize
			,@TotalRecords AS TotalRecords
			,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END

	DROP TABLE #Tmp_PendingBill;
END;
	