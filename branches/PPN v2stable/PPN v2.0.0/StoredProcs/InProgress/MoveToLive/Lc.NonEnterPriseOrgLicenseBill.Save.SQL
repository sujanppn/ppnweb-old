
/*THIS PROCEDURE IS USED TO SAVE THE Organization License RENEW BILL 
@Created By: Manoj Kumar Shrestha
Created Date: 12-Jul-2016
Test: 
DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)
EXEC  [dbo].[Lc.NonEnterPriseOrgLicenseBill.Save] 
	@OrgLicenseId	= 1
	,@RequestingUserId	= 3
	,@MsgType =	@MsgType OUTPUT
	,@MsgText =	@MsgText OUTPUT	

SELECT @MsgType, @MsgText
*/

/*
Updated By: Manoj Kumar Shrestha
Change Log Date: 07-Jun-2017 	
Desc: License module structure changed

Updated By: Manoj Kumar Shrestha
Change Log Date: 29-Jan-2018
Desc: For Introductory License, Introductory price should be of the time of License purchased date (ie New introductory price should not apply for that license)

VWOrgUserlatestStatus : latest user status selected
*/

ALTER PROCEDURE [dbo].[Lc.NonEnterPriseOrgLicenseBill.Save]
(
	@OrgLicenseId	INT
	,@RequestingUserId	INT = NULL
	,@ReturnPrimaryId varchar(25) = '' output
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT	
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	
	DECLARE @BillFromDate DATE, @BillToDate DATE, @OrganizationId INT, @LicenseTypeId INT, @OrgLicenseBillId INT
	DECLARE @TotalLicensePrice NUMERIC(12,2), @PaymentFrequency VARCHAR(60),@MonthlyFeePerPlayer NUMERIC(12,2)
	DECLARE @VAT NUMERIC(5,2), @Cnt INT = 0,@YearlyFeePerPlayer NUMERIC(12,2),@PlayerAmount NUMERIC(12,2);
	DECLARE @NumberOfPlayers INT,@NewOrgLicenseBillId INT,@IsIntroductory BIT, @IntroductoryYearlyFee NUMERIC(12,2)
	,@IntroductoryMonthlyFee NUMERIC(12,2),@HasIntroductoryPlan BIT, @IntroductoryPlanCancelDate DATETIME,@LicenseCreatedDate DATETIME ;
	DECLARE @NewBillFromDate DATE,@NewBillToDate DATE, @ActivePlayerCnt INT,@PPNBillId INT, @IntroductoryPrice NUMERIC(12,2);
	DECLARE @MonthDiff INT, @CurDate DATE = CAST(GETUTCDATE() AS DATE), @CurDateTime DATETIME = GETUTCDATE(),@LicenseRefNo INT;
	DECLARE @OrgLicenseBillOUTPUT TABLE (Id INT);
	
	
	IF @RequestingUserId = 0
		SET @RequestingUserId = NULL;
		
	SELECT 
		@LicenseRefNo = LicenseRefNo
	FROM
		OrgLicense 
	WHERE
		OrgLicenseId = @OrgLicenseId;
		
	/*-- SELECTING VAT/TAX PERCENT
	SELECT @VAT = SettingValue FROM [dbo].[PPNSettings] WITH (NOLOCK)
	WHERE SettingName = 'VAT';*/
	
	--====== get effective date for billing, LicenseType
	SELECT @BillFromDate =BillFromDate, @BillToDate =  CAST(BillToDate AS DATE) 
		, @OrganizationId = OrganizationId, @LicenseTypeId = LicenseTypeId
		,@OrgLicenseBillId = OrgLicenseBillId,@PaymentFrequency = PaymentFrequency
		,@NumberOfPlayers = NumberOfPlayers, @LicenseCreatedDate = LicenseCreatedDate
	FROM 
		VWOrgLicenseWithLastBill
	WHERE
		OrgLicenseId = @OrgLicenseId
		AND LicenseRefNo = @LicenseRefNo ;
		
	IF @BillToDate > DATEADD(DD,7,@CurDate)
	BEGIN
	SET @ReturnPrimaryId = ''
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Bill for the next period is already generated.'
		RETURN;
	END;
	
				
	IF @PaymentFrequency = 'Monthly'
	BEGIN
		IF @BillFromDate IS NULL
		BEGIN
			SET @NewBillFromDate = @LicenseCreatedDate;
			SET @NewBillToDate = DATEADD(DD,-1,DATEADD(MM,1,@LicenseCreatedDate));
		END;
		ELSE
		BEGIN
			SET @NewBillFromDate = DATEADD(DD,1, @BillToDate);
			SET @NewBillToDate = DATEADD(DD,-1,DATEADD(MM,1,@NewBillFromDate));
		END;
		
	END;
	ELSE
	BEGIN
		IF @BillFromDate IS NULL
		BEGIN
			SET @NewBillFromDate = @LicenseCreatedDate;
			SET @NewBillToDate = DATEADD(DD,-1,DATEADD(YY,1,@LicenseCreatedDate));
		END;
		ELSE
		BEGIN
			SET @NewBillFromDate = DATEADD(DD,1, @BillToDate);
			SET @NewBillToDate = DATEADD(DD,-1,DATEADD(YY,1,@NewBillFromDate));
		END;
	END;
	
	/*SELECT @MonthlyFeePerPlayer = MonthlyFeePerPlayer, @YearlyFeePerPlayer = YearlyFeePerPlayer
		,@IntroductoryMonthlyFee = IntroductoryMonthlyFee , @IntroductoryYearlyFee = IntroductoryYearlyFee
		, @IsIntroductory = IsIntroductory
	FROM
		VWLicenseType 
	WHERE
		LicenseTypeId = @LicenseTypeId;*/
		
	SELECT @HasIntroductoryPlan = HasIntroductoryPlan, @IntroductoryPlanCancelDate = IntroductoryPlanCancelDate
	FROM
		OrgLicense WITH (NOLOCK)
	WHERE
		OrgLicenseId = @OrgLicenseId
	
	-- For Introductory License (license price is fixed)
	IF @HasIntroductoryPlan = 1 AND @CurDate <=  CAST(ISNULL(@IntroductoryPlanCancelDate,@Curdate) AS DATE)
	BEGIN
		print 'has introductory'
		SELECT @IntroductoryMonthlyFee = IntroductoryMonthlyFee , @IntroductoryYearlyFee = IntroductoryYearlyFee
		FROM
			VWIntroductoryLicenseFee 
		WHERE
			OrgLicenseId = @OrgLicenseId;
		
		
		IF @PaymentFrequency = 'Monthly'
		BEGIN
			SET @IntroductoryPrice = @IntroductoryMonthlyFee
			SET @TotalLicensePrice = @IntroductoryPrice + 
						ISNULL((SELECT SUM(MonthlyFee)
						FROM
							OrgLicensePackage OLP WITH (NOLOCK)
						INNER JOIN
							PPNPackage PP WITH (NOLOCK)
							ON PP.PPNPackageId = OLP.PPNPackageId		
						WHERE
							OLP.OrgLicenseId = @OrgLicenseId
							AND PP.IsActive = 1
							AND OLP.IsActive = 1),0);
		END;
		ELSE
		BEGIN
			SET @IntroductoryPrice = @IntroductoryYearlyFee;
			SET @TotalLicensePrice = @IntroductoryPrice + 
						ISNULL((SELECT SUM(YearlyFee)
						FROM
							OrgLicensePackage OLP WITH (NOLOCK)
						INNER JOIN
							PPNPackage PP WITH (NOLOCK)
							ON PP.PPNPackageId = OLP.PPNPackageId		
						WHERE
							OLP.OrgLicenseId = @OrgLicenseId
							AND PP.IsActive = 1
							AND OLP.IsActive = 1),0);
		END;
	END;
	ELSE
	BEGIN
		SELECT @MonthlyFeePerPlayer = MonthlyFeePerPlayer, @YearlyFeePerPlayer = YearlyFeePerPlayer
			, @IsIntroductory = IsIntroductory
		FROM
			VWLicenseType 
		WHERE
			LicenseTypeId = @LicenseTypeId;
			
		-- Active Player Count at the starting
		SELECT @ActivePlayerCnt = COUNT(*)
		FROM
			[dbo].[VWOrgUserlatestStatus] OUS WITH (NOLOCK)
		INNER JOIN
			[dbo].[ContractStatus] CS WITH (NOLOCK)
			ON OUS.UserStatusId = CS.StatusId
		INNER JOIN
			UserInfo UI
			ON UI.UserId = OUS.UserId
		INNER JOIN
			dbo.EditionCategory EC
			ON UI.EditionCategoryId = EC.EditionCategoryId
		WHERE
			OUS.OrganizationId = @OrganizationId
			AND EC.ShortName ='PL'
			AND @CurDate BETWEEN OUS.EffectiveDate AND ISNULL(OUS.EffectiveToDate,@CurDateTime)
			AND CS.LookupName = 'activeuserstatus'
					
		IF ISNULL(@NumberOfPlayers,0) > @ActivePlayerCnt
			SET @ActivePlayerCnt = @NumberOfPlayers;
		
		
		IF @PaymentFrequency = 'Monthly'
		BEGIN
			SET @PlayerAmount = @ActivePlayerCnt * @MonthlyFeePerPlayer;	
			SET @TotalLicensePrice = @PlayerAmount + 
						ISNULL((SELECT SUM(MonthlyFee)
						FROM
							OrgLicensePackage OLP WITH (NOLOCK)
						INNER JOIN
							PPNPackage PP WITH (NOLOCK)
							ON PP.PPNPackageId = OLP.PPNPackageId		
						WHERE
							OLP.OrgLicenseId = @OrgLicenseId
							AND PP.IsActive = 1
							AND OLP.IsActive = 1),0);
		END;
		ELSE
		BEGIN
			SET @PlayerAmount = @ActivePlayerCnt * @YearlyFeePerPlayer;
			SET @TotalLicensePrice = @PlayerAmount + 
						ISNULL((SELECT SUM(YearlyFee)
						FROM
							OrgLicensePackage OLP WITH (NOLOCK)
						INNER JOIN
							PPNPackage PP WITH (NOLOCK)
							ON PP.PPNPackageId = OLP.PPNPackageId		
						WHERE
							OLP.OrgLicenseId = @OrgLicenseId
							AND PP.IsActive = 1
							AND OLP.IsActive = 1),0);
		END;
	END;
	
	print  @TotalLicensePrice
	BEGIN TRANSACTION DataSave
	BEGIN TRY
		INSERT INTO [dbo].[OrgLicenseBill]
		(OrgLicenseId, BillFromDate, BillToDate, TotalAmount, CreatedDate, Istrial, IsNextBillgenerated, LicenseRefNo, IsRegularBill)
		OUTPUT inserted.OrgLicenseBillId INTO @OrgLicenseBillOUTPUT
		VALUES
		(@OrgLicenseId, @NewBillFromDate, @NewBillToDate, @TotalLicensePrice, @CurDateTime, 0, 0,@LicenseRefNo, 1);
		
		UPDATE [dbo].[OrgLicenseBill]
		SET
			IsNextBillgenerated = 1
		WHERE
			OrgLicenseBillId = @OrgLicenseBillId;
			
		-- get new LicenseBillId
		SELECT @NewOrgLicenseBillId = Id FROM @OrgLicenseBillOUTPUT;
		
		IF @HasIntroductoryPlan = 1 AND @CurDate <=  CAST(ISNULL(@IntroductoryPlanCancelDate,@Curdate) AS DATE)
		BEGIN
			INSERT INTO [dbo].[OrgLicenseBillDtl]
			(OrgLicenseBillId, BillFor, Quantity, TotalAmount)
			VALUES
			(@NewOrgLicenseBillId, 'Introductory Price', NULL, @IntroductoryPrice);
		END;
		ELSE
		BEGIN		
			INSERT INTO [dbo].[OrgLicenseBillDtl]
			(OrgLicenseBillId, BillFor, Quantity, TotalAmount)
			VALUES
			(@NewOrgLicenseBillId, 'NumberOfPlayers', @ActivePlayerCnt, @PlayerAmount);
		END;
		
		INSERT INTO [dbo].[OrgLicenseBillDtl]
		(OrgLicenseBillId, BillFor, Quantity, TotalAmount)
		SELECT @NewOrgLicenseBillId, PP.LookupName, NULL, (CASE WHEN @PaymentFrequency = 'Monthly' THEN MonthlyFee ELSE YearlyFee END)
		FROM
			OrgLicensePackage OLP WITH (NOLOCK)
		INNER JOIN
			PPNPackage PP WITH (NOLOCK)
			ON PP.PPNPackageId = OLP.PPNPackageId		
		WHERE
			OLP.OrgLicenseId = @OrgLicenseId
			AND PP.IsActive = 1
			AND OLP.IsActive = 1;
	
	
	END TRY
	BEGIN CATCH
		ROLLBACK TRANSACTION DataSave;
		SET @ReturnPrimaryId = ''
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Issue in generating licese bill'
		INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
		Values(Error_number(),Error_Message(),'Lc.OrgLicenseRenewBill.Save',
		'Data Insert error in OrgLicenseBill', Error_Line(), GetUtcDate(),@RequestingUserId);
		
		RETURN;
	END CATCH
	
	
	COMMIT TRANSACTION DataSave;
	
	SET @ReturnPrimaryId = @NewOrgLicenseBillId;	
	SET @MsgTypE = 'OK'
	SET @MsgText = 'Transaction successful'
	
	SELECT @NewOrgLicenseBillId As InvoiceId, EmailAddress AS OrganizationEmail ,OrganizationName, 'OrgLicenseRenew' AS BillPurpose
	, @TotalLicensePrice AS TotalAmount, @OrganizationId AS OrganizationId
	,	@NewBillFromDate AS BillFrom, @NewBillToDate AS BillTo
	FROM
		[dbo].[OrganizationInfo] WITH (NOLOCK)
	WHERE 
		OrganizationId = @OrganizationId
	
END;
	
	