/* This procedure is used to get bill total with transaction fee, creditcard fee
Created by:      Manoj Kumar Shrestha
Created Date:   13-Jun-2017
Desc:            get Data from [dbo].[OrgLicenseBill] 
Test: 
DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)
EXEC [dbo].[Lc.OrgLicenseBillTotal.Get]
	@OrgLicenseBillIds = '106'
	,@PaymentMethodSystemName = 'creditcard'
	,@RequestingUserId = 2
	,@MsgType =	@MsgType OUTPUT
	,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[Lc.OrgLicenseBillTotal.Get]
(
	@OrgLicenseBillIds	VARCHAR(MAX) = ''
	,@PaymentMethodSystemName VARCHAR(100) = ''
	,@RequestingUserId	INT = 0
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurDateTime DATETIME = GETUTCDATE();
	DECLARE @BillTotal NUMERIC(12,2) = 0,@OrgLicensePaymentId INT,@BillingAddressId INT, @OrganizationId INT ;
	
	SET @MsgType = 'ERROR'
	SET @MsgText = 'ERROR'
	
	-- Eventsids store in tabular form
	SELECT 
		items AS OrgLicenseBillId
	INTO #Tmp_OrgLicenseBill
	FROM [dbo].[SplitBy](@OrgLicenseBillIds,',');
	
	-- CHECK ALL BILLS ARE OF SAME ORGANIZATION
	IF (SELECT COUNT(DISTINCT OL.OrganizationId) FROM OrgLicenseBill OLB WITH (NOLOCK)
		INNER JOIN
			#Tmp_OrgLicenseBill T
			ON T.OrgLicenseBillId = OLB.OrgLicenseBillId
		INNER JOIN OrgLicense OL WITH (NOLOCK)
		ON OL.OrgLicenseId = OLB.OrgLicenseId) > 1
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'All bills are not of same organization'
		RETURN;
	END;
	
	IF EXISTS (SELECT 1 FROM #Tmp_OrgLicenseBill T
				LEFT JOIN
					OrgLicenseBill OLB WITH (NOLOCK)
				ON T.OrgLicenseBillId = OLB.OrgLicenseBillId
				WHERE 
					OLB.OrgLicenseBillId IS NULL)
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Some bills are not exists in license bill'
		RETURN;
	END;
	
	SET @OrganizationId = (SELECT DISTINCT OL.OrganizationId FROM OrgLicenseBill OLB WITH (NOLOCK)
							INNER JOIN
								#Tmp_OrgLicenseBill T
								ON T.OrgLicenseBillId = OLB.OrgLicenseBillId
							INNER JOIN OrgLicense OL WITH (NOLOCK)
							ON OL.OrgLicenseId = OLB.OrgLicenseId)
							
	;WITH TBL AS
	(SELECT  ROW_NUMBER() OVER(ORDER BY CreatedDate DESC) AS RowNumber
		,AddressId
	FROM
		[dbo].[Address] WITH (NOLOCK)
	WHERE
		OrganizationId = @OrganizationId
		AND AddressType = 2 -- 2:Billing
	)
	SELECT  @BillingAddressId = AddressId
	FROM TBL
	WHERE
		RowNumber = 1

	
	SELECT @OrgLicensePaymentId = OLP.OrgLicensePaymentId --, @BillingAddressId = OLP.BillingAddressId
	FROM 
		#Tmp_OrgLicenseBill T
	INNER JOIN
		OrgLicensePaymentDtl OLPD
		ON OLPD.OrgLicenseBillId = T.OrgLicenseBillId
	INNER JOIN
		OrgLicensePayment OLP
		ON OLP.OrgLicensePaymentId = OLPD.OrgLicensePaymentId
	GROUP BY OLP.OrgLicensePaymentId, OLP.BillingAddressId
	
	-- get the total bill amount
	SELECT @BillTotal = SUM(OLB.TotalAmount) FROM OrgLicenseBill OLB WITH (NOLOCK)
	INNER JOIN
		#Tmp_OrgLicenseBill T
		ON T.OrgLicenseBillId = OLB.OrgLicenseBillId;
	PRINT '4'
	
	
	
	
	SELECT @BillTotal As CheckoutPrice,  @BillTotal AS BillTotal
		,@OrgLicensePaymentId AS OrgLicensePaymentId,@BillingAddressId AS BillingAddressId;

	SET @MsgType = 'OK'
	SET @MsgText = 'OK'
	
END;
