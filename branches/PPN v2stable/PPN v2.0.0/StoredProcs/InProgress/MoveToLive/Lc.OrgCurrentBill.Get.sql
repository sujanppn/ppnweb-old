
/* This procedure is used to get Current bill with prev balance summary
Created by:      Manoj Kumar Shrestha
Created Date:    22-Aug-2016
Desc:            get data from [dbo].[PPNBill] , PPNBillDtl
Test: 

EXEC [dbo].[Lc.OrgCurrentBill.Get]
	@OrganizationId = 2
	,@RequestingUserId = NULL


*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[Lc.OrgCurrentBill.Get]
(
	@OrganizationId	INT
	,@RequestingUserId	INT = NULL
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @CurDateTime DATETIME  = GETUTCDATE();
	DECLARE @PrevBalance MONEY = 0, @AdvanceAmt MONEY  = 0, @PrevVat MONEY = 0, @TotPrevBalance MONEY = 0;
	DECLARE @OrgLicenseMonthlyperiodId INT, @PPNBillId1 INT ,@PPNBillId2 INT
		,@EffectiveFromDate1 DATETIME ,@EffectiveFromDate2 DATETIME, @EffectiveToDate1 DATETIME, @EffectiveToDate2 DATETIME
		,@LicenseAmt MONEY = 0, @ActivationAmt MONEY = 0, @Vat1 MONEY = 0, @Vat2 MONEY = 0, @BillDate1 DATETIME , @BillDate2 DATETIME
		,@NumberOfPlayers INT, @ActivePlayers INT, @OrgActivePlayer INT = 0
	DECLARE @OrganizationName VARCHAR(100), @LicenseTypeId INT, @LicenseSubTypeId INT, @DueDate DATETIME, @OrgLicenseDtlId INT;
	DECLARE @PlayersAllowed INT, @PricePerAdditionPlayer MONEY,@NewActivePlayerDue MONEY, @NewActivePlayer INT
		,@NewActivePlayerTax MONEY, @VAT MONEY;
		
	--====== Organiztion Active player count in current time =
	SET @OrgActivePlayer = [dbo].[Fn.LcOrgActivePlayer.count] (@OrganizationId, @CurDateTime,0) ;
	
	-- SELECTING VAT/TAX PERCENT
	SELECT @VAT = SettingValue FROM [dbo].[PPNSettings] WITH (NOLOCK)
	WHERE SettingName = 'VAT';
	
	--====== checking number of players in License =======
	SELECT  @PlayersAllowed = NumberOfPlayers, @LicenseTypeId = LicenseTypeId, @LicenseSubTypeId = LicenseSubTypeId
	FROM
		[dbo].[VWOrgLicense] VOL 
	WHERE
		VOL.OrganizationId = @OrganizationId
		AND @CurDateTime BETWEEN VOL.EffectiveFromDate AND VOL.EffectiveToDate;	
		
	-- SELECTING License Type for default
	IF @LicenseTypeId IS NULL
		SELECT  @LicenseTypeId = LicenseTypeId
		FROM 
			[dbo].[LicenseType] WITH (NOLOCK)
		WHERE
			LookupName = 'premium';
	
	IF @LicenseSubTypeId IS NULL
		SELECT  @LicenseSubTypeId = LicenseSubTypeId
		FROM 
			[dbo].[LicenseSubType] WITH (NOLOCK)
		WHERE
			LookupName = 'ppnbundlewithadmin';
	
	--======== checking Addional players Rate ==========
	SELECT @PricePerAdditionPlayer = PricePerAdditionPlayer
	FROM
		[dbo].[VWLicense] VL
	WHERE
		VL.LicenseTypeId = @LicenseTypeId
		AND VL.LicenseSubTypeId = @LicenseSubTypeId
		AND @CurDateTime > VL.EffectiveDate ;
	
	-- calculation newActivePlayer Due
	IF @OrgActivePlayer > ISNULL(@PlayersAllowed,0)
	BEGIN
		SET @NewActivePlayerDue = (@OrgActivePlayer - ISNULL(@PlayersAllowed,0)) * @PricePerAdditionPlayer;
		SET @NewActivePlayer = @OrgActivePlayer - ISNULL(@PlayersAllowed,0);
		SET @NewActivePlayerTax = @NewActivePlayerDue * @VAT/100;
	END;
	ELSE
	BEGIN
		SET @NewActivePlayerDue = 0;
		SET @NewActivePlayer = 0;
		SET @NewActivePlayerTax = 0;
	END;
	
	--===========
	SELECT @OrganizationName = OI.OrganizationName
	FROM 
		[dbo].[OrganizationInfo] OI WITH (NOLOCK)
	WHERE 
		OI.OrganizationId = @OrganizationId
	
	-- Calculating total pending amount
	SELECT @PrevBalance = SUM(ISNULL(RemainingAmount,(TotalAmount+VatAmount))), @PrevVat = SUM(VatAmount)
	FROM 
		[dbo].[PPNBill] WITH (NOLOCK) 
	WHERE
		OrganizationId = @OrganizationId
		AND BillFor = 'ORGANIZATION'
		AND ISNULL(BillState,'NEW') NOT IN ('PAID','CANCELLED');
		
	--==
	SELECT @AdvanceAmt = SUM(ISNULL(AdvanceRemainingAmt, AdvanceAmount))
	FROM
		[dbo].[AdvancePayment] AP WITH (NOLOCK)
	INNER JOIN
		[dbo].[BillPayment] BP WITH (NOLOCK)
		ON AP.BillPaymentId = BP.BillPaymentId
	WHERE
		BP.OrganizationId = @OrganizationId
		AND BP.PaidFor = 'ORGANIZATION';
		
	--=========
	WITH CurBill
	AS
	(SELECT ROW_NUMBER() OVER (ORDER  BY BillDate DESC) RowNumber
		, PPNBillId, BillNumber, EffectiveFromDate, EffectiveToDate, TotalMonth, TotalAmount, VatAmount, BillDate, LicenseDtlId
	FROM
		[dbo].[PPNBill] WITH (NOLOCK)
	WHERE
		OrganizationId = @OrganizationId
		AND BillFor = 'ORGANIZATION'
		AND BillType = 'PPNLICENSE'
		AND ISNULL(BillState,'NEW') NOT IN ('PAID','CANCELLED')
		AND BillDate > DateAdd(MM,-1, DATEADD(DD,-7,@CurDateTime)))
	SELECT 
		@PPNBillId1 = C.PPNBillId
		,@EffectiveFromDate1= C.EffectiveFromDate
		,@EffectiveToDate1 = C.EffectiveToDate
		,@LicenseAmt = C.TotalAmount
		,@Vat1 = C.VatAmount
		,@BillDate1 = C.BillDate
		,@NumberOfPlayers = PBD.Quantity  
		,@OrgLicenseDtlId = C.LicenseDtlId
	FROM
		CurBill C
	LEFT JOIN
		[dbo].[PPNBillDtl] PBD WITH (NOLOCK)
		ON C.PPNBillId = PBD.PPNBillId
		AND PBD.ItemName = 'Number Of Players'
	WHERE RowNumber = 1;
		
	/*SELECT PPNBillId, BillNumber, EffectiveFromDate, EffectiveToDate, TotalMonth, TotalAmount, VatAmount, BillDate, LicenseDtlId
	FROM
		[dbo].[PPNBill] WITH (NOLOCK)
	WHERE
		OrganizationId = @OrganizationId
		AND BillFor = 'ORGANIZATION'
		AND BillType = 'PPNLICENSE'
		AND ISNULL(BillState,'NEW') NOT IN ('PAID','CANCELLED')
		AND @CurDateTime BETWEEN EffectiveFromDate AND EffectiveToDate
		AND BillDate > DateAdd(MM,-1, DATEADD(DD,-7,@CurDateTime)))*/
	
	--==	
	WITH ActiveBill
	AS
	(SELECT ROW_NUMBER() OVER (ORDER  BY BillDate DESC) RowNumber
		, PPNBillId, BillNumber, EffectiveFromDate, EffectiveToDate, TotalMonth, TotalAmount, VatAmount, BillDate, LicenseDtlId
	FROM
		[dbo].[PPNBill] WITH (NOLOCK)
	WHERE
		OrganizationId = @OrganizationId
		AND BillFor = 'ORGANIZATION'
		AND BillType = 'ACTIVEPLAYER'
		AND ISNULL(BillState,'NEW') NOT IN ('PAID','CANCELLED')
		AND BillDate > DateAdd(MM,-1, DATEADD(DD,-7,@CurDateTime)))
	SELECT 
		@PPNBillId2 = A.PPNBillId
		,@EffectiveFromDate2= A.EffectiveFromDate
		,@EffectiveToDate2 = A.EffectiveToDate
		,@ActivationAmt = A.TotalAmount
		,@Vat2 = A.VatAmount
		,@BillDate2 = A.BillDate
		,@ActivePlayers =PBD.Quantity 
		,@OrgLicenseMonthlyperiodId = A.LicenseDtlId
	FROM
		ActiveBill A
	LEFT JOIN
		[dbo].[PPNBillDtl] PBD WITH (NOLOCK)
		ON A.PPNBillId = PBD.PPNBillId
		AND PBD.ItemName = 'Active Players'
	WHERE RowNumber = 1;
		
		
	--======
	IF @PPNBillId1 IS NOT NULL
	BEGIN
		SELECT @DueDate = DATEADD(DD,CutOffDays, EffectiveFromDate)
		FROM 
			[dbo].[OrgLicenseDtl] WITH (NOLOCK)
		WHERE 
			OrgLicenseDtlId = @OrgLicenseDtlId
			
		
	END;
	ELSE IF  @PPNBillId2 IS NOT NULL
	BEGIN
		SELECT @DueDate = DATEADD(DD,OL.CutOffDays, OLM.EffectiveToDate)
		FROM 
			[dbo].[OrgLicenseDtl] OL WITH (NOLOCK)
		INNER JOIN
			[dbo].[OrgLicenseMonthlyperiod] OLM WITH (NOLOCK)
			ON OL.OrgLicenseDtlId = OLM.OrgLicenseDtlId
		WHERE 
			OLM.OrgLicenseMonthlyperiodId  = @OrgLicenseMonthlyperiodId
	END;
		
	--======
	IF @PPNBillId1 IS NOT NULL AND @PPNBillId2 IS NOT NULL
	BEGIN
		SET @PrevBalance = @PrevBalance - @LicenseAmt - @ActivationAmt - @Vat1 - @Vat2;
		SET @PrevVat = @PrevVat - @Vat1 - @Vat2 ;
		
		SET @TotPrevBalance = @PrevBalance ;
		IF SIGN(@TotPrevBalance) <> 1
			SET @TotPrevBalance = 0;
		
		SELECT @OrganizationName AS OrganizationName, @BillDate1 AS InvoiceDate, CAST(@PPNBillId1 AS VARCHAR(10)) AS InvoiceNumber
		,@TotPrevBalance AS PreviousBalance, @LicenseAmt AS LicenseCharge, @NumberOfPlayers AS NumberOfPlayers
		,@EffectiveFromDate1 AS BillFromDate, @EffectiveToDate1 AS BillToDate
		,@ActivationAmt AS ActivationCharge, @ActivePlayers AS ActivatedPlayers, @EffectiveFromDate2 AS ActivatedFrom
		,@EffectiveToDate2 AS ActivatedTo, (@Vat1 + @Vat2) AS TotalVat, @AdvanceAmt AS AdvanceAmount
		, (ISNULL(@LicenseAmt,0) + ISNULL(@ActivationAmt,0) + ISNULL(@Vat1,0) + ISNULL(@Vat2,0)) AS CurrentBalance
		, (ISNULL(@LicenseAmt,0) + ISNULL(@ActivationAmt,0) + ISNULL(@Vat1,0) + ISNULL(@Vat2,0) - ISNULL(@AdvanceAmt,0)+ @PrevBalance
			+ @NewActivePlayerDue + @NewActivePlayerTax) AS TotalDueBalance
		, @DueDate AS DueDate
		, @OrgActivePlayer AS OrgActivePlayer
		, @NewActivePlayer AS NewActivePlayer
		,@NewActivePlayerDue AS NewActivePlayerDue
		, @NewActivePlayerTax AS NewActivePlayerTax
		, (ISNULL(@LicenseAmt,0) + ISNULL(@ActivationAmt,0) + ISNULL(@Vat1,0) + ISNULL(@Vat2,0) + @NewActivePlayerDue + @NewActivePlayerTax) AS TotalCurrentDue
		
	
	END;
	
	
	--======
	IF @PPNBillId1 IS NOT NULL AND @PPNBillId2 IS NULL
	BEGIN
		SET @PrevBalance = ISNULL(@PrevBalance,0) - ISNULL(@LicenseAmt,0) - @Vat1  ;
		SET @PrevVat = @PrevVat - @Vat1  ;
		
		SET @TotPrevBalance = @PrevBalance ;
		IF SIGN(@TotPrevBalance) <> 1
			SET @TotPrevBalance = 0;
		
		
		SELECT @OrganizationName AS OrganizationName, @BillDate1 AS InvoiceDate, CAST(@PPNBillId1 AS VARCHAR(10)) AS InvoiceNumber
		,@TotPrevBalance AS PreviousBalance, @LicenseAmt AS LicenseCharge, @NumberOfPlayers AS NumberOfPlayers
		,@EffectiveFromDate1 AS BillFromDate, @EffectiveToDate1 AS BillToDate
		,0.00 AS ActivationCharge, 0 AS ActivatedPlayers, NULL AS ActivatedFrom
		,NULL AS ActivatedTo, @Vat1  AS TotalVat, @AdvanceAmt AS AdvanceAmount
		, (ISNULL(@LicenseAmt,0) + ISNULL(@Vat1,0) ) AS CurrentBalance
		, (ISNULL(@LicenseAmt,0) + ISNULL(@Vat1 ,0) - ISNULL(@AdvanceAmt,0)+ @PrevBalance 
			+ @NewActivePlayerDue + @NewActivePlayerTax) AS TotalDueBalance
		, @DueDate AS DueDate
		, @OrgActivePlayer AS OrgActivePlayer
		, @NewActivePlayer AS NewActivePlayer
		,@NewActivePlayerDue AS NewActivePlayerDue
		, @NewActivePlayerTax AS NewActivePlayerTax
		, (ISNULL(@LicenseAmt,0) + ISNULL(@Vat1,0) + @NewActivePlayerDue + @NewActivePlayerTax) AS TotalCurrentDue
	END;
		
		
	--======
	IF @PPNBillId1 IS  NULL AND @PPNBillId2 IS NOT NULL
	BEGIN
		SET @PrevBalance = @PrevBalance  - @ActivationAmt -  @Vat2;
		SET @PrevVat = @PrevVat -  @Vat2 ;
		
		SET @TotPrevBalance = @PrevBalance ;
		IF SIGN(@TotPrevBalance) <> 1
			SET @TotPrevBalance = 0;
		
		SELECT @OrganizationName AS OrganizationName, @BillDate2 AS InvoiceDate, CAST(@PPNBillId2 AS VARCHAR(10)) AS InvoiceNumber
		,@TotPrevBalance AS PreviousBalance, 0.00 AS LicenseCharge, 0 AS NumberOfPlayers
		,NULL AS BillFromDate, NULL AS BillToDate
		,@ActivationAmt AS ActivationCharge, @ActivePlayers AS ActivatedPlayers, @EffectiveFromDate2 AS ActivatedFrom
		,@EffectiveToDate2 AS ActivatedTo, @Vat2  AS TotalVat, @AdvanceAmt AS AdvanceAmount
		, (ISNULL(@ActivationAmt,0) + ISNULL(@Vat2,0) ) AS CurrentBalance
		, CAST((ISNULL(@ActivationAmt,0) + ISNULL(@Vat2,0)  - ISNULL(@AdvanceAmt,0) + @PrevBalance
			+ @NewActivePlayerDue + @NewActivePlayerTax) AS MONEY) AS TotalDueBalance
		, @DueDate AS DueDate
		, @OrgActivePlayer AS OrgActivePlayer
		, @NewActivePlayer AS NewActivePlayer
		,@NewActivePlayerDue AS NewActivePlayerDue
		, @NewActivePlayerTax AS NewActivePlayerTax
		, (ISNULL(@ActivationAmt,0) + ISNULL(@Vat2,0) + @NewActivePlayerDue + @NewActivePlayerTax) AS TotalCurrentDue
	END;
		
	--====== DON'T HAVE CURRENT BILL ==========
	IF @PPNBillId1 IS  NULL AND @PPNBillId2 IS NULL
	BEGIN
		SELECT @OrganizationName AS OrganizationName, null AS InvoiceDate, null  AS InvoiceNumber
		,CAST(@PrevBalance AS MONEY) AS PreviousBalance, 0.00 AS LicenseCharge, 0 AS NumberOfPlayers
		,NULL AS BillFromDate, NULL AS BillToDate
		,0.00 AS ActivationCharge,0 AS ActivatedPlayers, NULL AS ActivatedFrom
		,NULL AS ActivatedTo, 0.00 AS TotalVat, CAST(@AdvanceAmt AS MONEY) AS AdvanceAmount
		, 0.00 AS CurrentBalance
		,CAST((0 - ISNULL(@AdvanceAmt,0) + @NewActivePlayerDue + @NewActivePlayerTax) AS MONEY) AS TotalDueBalance
		, NULL AS DueDate
		, @OrgActivePlayer AS OrgActivePlayer
		, @NewActivePlayer AS NewActivePlayer
		,@NewActivePlayerDue AS NewActivePlayerDue
		, @NewActivePlayerTax AS NewActivePlayerTax
		, ( @NewActivePlayerDue + @NewActivePlayerTax) AS TotalCurrentDue
	END;
		
	
		
	
	
	
END;