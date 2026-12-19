
/* This procedure is used to get Current bill of player license with prev balance summary
Created by:      Manoj Kumar Shrestha
Created Date:    26-Aug-2016
Desc:            get data from [dbo].[PPNBill] , PPNBillDtl
Test: 

EXEC [dbo].[Lc.PlayerCurrentBill.Get]
	@UserId = 335
	,@RequestingUserId = NULL


*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[Lc.PlayerCurrentBill.Get]
(
	@UserId	INT
	,@RequestingUserId	INT = NULL
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurDateTime DATETIME  = GETUTCDATE();
	DECLARE @PrevBalance MONEY = 0, @AdvanceAmt MONEY  = 0, @PrevVat MONEY = 0, @TotPrevBalance MONEY = 0;
	DECLARE @PPNBillId INT, @EffectiveFromDate DATETIME, @EffectiveToDate DATETIME
		,@LicenseAmt MONEY = 0, @Vat MONEY = 0, @BillDate DATETIME 
		
	DECLARE @UserFullName VARCHAR(100), @LicenseTypeId INT, @LicenseSubTypeId INT, @DueDate DATETIME, @PlayerLicenseDtlId INT;
		
	
	--=========== GET THE USER FULL NAME
	SELECT @UserFullName  = (UI.FirstName + ' ' + UI.LastName)
	FROM 
		[dbo].[UserInfo] UI WITH (NOLOCK)
	WHERE 
		UI.UserId = @UserId;
	
	-- Calculating total pending amount
	SELECT @PrevBalance = SUM(ISNULL(RemainingAmount,(TotalAmount+VatAmount))), @PrevVat = SUM(VatAmount)
	FROM 
		[dbo].[PPNBill] WITH (NOLOCK) 
	WHERE
		UserId = @UserId
		AND BillFor = 'PLAYER'
		AND ISNULL(BillState,'NEW') <> 'PAID';
		
	--== GET THE ADVANCE AMOUNT
	SELECT @AdvanceAmt = SUM(ISNULL(AdvanceRemainingAmt, AdvanceAmount))
	FROM
		[dbo].[AdvancePayment] AP WITH (NOLOCK)
	INNER JOIN
		[dbo].[BillPayment] BP WITH (NOLOCK)
		ON AP.BillPaymentId = BP.BillPaymentId
	WHERE
		BP.UserId = @UserId
		AND BP.PaidFor = 'PLAYER';
		
	--========= GET THE CURRENT PLAYER LICENSE BILL
	WITH CurBill
	AS
	(SELECT ROW_NUMBER() OVER (ORDER  BY BillDate DESC) RowNumber
		, PPNBillId, BillNumber, EffectiveFromDate, EffectiveToDate, TotalMonth, TotalAmount, VatAmount, BillDate, LicenseDtlId
	FROM
		[dbo].[PPNBill] WITH (NOLOCK)
	WHERE
		UserId = @UserId
		AND BillFor = 'PLAYER'
		AND BillType = 'PLAYERLICENSE'
		AND ISNULL(BillState,'NEW') <> 'PAID'
		AND BillDate > DateAdd(MM,-1, DATEADD(DD,-7,@CurDateTime)))
	SELECT 
		@PPNBillId = C.PPNBillId
		,@EffectiveFromDate= C.EffectiveFromDate
		,@EffectiveToDate = C.EffectiveToDate
		,@LicenseAmt = C.TotalAmount
		,@Vat = C.VatAmount
		,@BillDate = C.BillDate
		,@PlayerLicenseDtlId = C.LicenseDtlId
	FROM
		CurBill C
	INNER JOIN
		[dbo].[PPNBillDtl] PBD WITH (NOLOCK)
		ON C.PPNBillId = PBD.PPNBillId
	WHERE RowNumber = 1
		AND PBD.ItemName = 'PlayerLicense';
	
	
		
		
	--====== GET THE BILL DUE DATE
	IF @PPNBillId IS NOT NULL
	BEGIN
		SELECT @DueDate = DATEADD(DD,CutOffDays, EffectiveFromDate)
		FROM 
			[dbo].[PlayerLicenseDtl] WITH (NOLOCK)
		WHERE 
			PlayerLicenseDtlId = @PlayerLicenseDtlId;	
		
		SET @PrevBalance = @PrevBalance - @LicenseAmt - @Vat;
		SET @PrevVat = @PrevVat - @Vat ;
		
		SET @TotPrevBalance = @PrevBalance ;
		IF SIGN(@TotPrevBalance) <> 1
			SET @TotPrevBalance = 0;
		
		SELECT @UserFullName AS UserFullName, @BillDate AS InvoiceDate, CAST(@PPNBillId AS VARCHAR(10)) AS InvoiceNumber
		,@TotPrevBalance AS PreviousBalance, @LicenseAmt AS LicenseCharge
		,@EffectiveFromDate AS BillFromDate, @EffectiveToDate AS BillToDate
		, @Vat AS TotalVat, @AdvanceAmt AS AdvanceAmount
		, (ISNULL(@LicenseAmt,0) + ISNULL(@Vat,0)) AS CurrentBalance
		, (ISNULL(@LicenseAmt,0) + ISNULL(@Vat,0) - ISNULL(@AdvanceAmt,0)+ @PrevBalance) AS TotalDueBalance
		, @DueDate AS DueDate
	END;			
	--====== DON'T HAVE CURRENT BILL ==========
	ELSE
	BEGIN
		SELECT @UserFullName AS UserFullName, NULL AS InvoiceDate, NULL AS InvoiceNumber
		,CAST(@PrevBalance AS MONEY) AS PreviousBalance, 0.00 AS LicenseCharge
		,NULL AS BillFromDate, NULL AS BillToDate
		, 0.00 AS TotalVat, CAST(@AdvanceAmt AS MONEY) AS AdvanceAmount
		, 0.00 AS CurrentBalance
		, CAST((0 - ISNULL(@AdvanceAmt,0)) AS MONEY) AS TotalDueBalance
		, NULL AS DueDate
	END;
	
END;