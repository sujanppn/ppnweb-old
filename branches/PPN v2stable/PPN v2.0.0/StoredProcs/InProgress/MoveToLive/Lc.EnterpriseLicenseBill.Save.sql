
/*THIS PROCEDURE IS USED TO SAVE THE Organization License RENEW BILL (Enterprise only)
@Created By: Manoj Kumar Shrestha
Created Date: 23-Jul-2017
Test: 
DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)
EXEC  [dbo].[Lc.EnterpriseLicenseBill.Save] 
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
*/

ALTER PROCEDURE [dbo].[Lc.EnterpriseLicenseBill.Save]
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
	,@IntroductoryMonthlyFee NUMERIC(12,2),@HasIntroductoryPlan BIT, @IntroductoryPlanCancelDate DATETIME ;
	DECLARE @NewBillFromDate DATE, @NewBillToDate DATE, @ActivePlayerCnt INT,@PPNBillId INT, @IntroductoryPrice NUMERIC(12,2), @LicenseCreatedDate DATETIME;
	DECLARE @MonthDiff INT, @CurDate DATE = CAST(GETUTCDATE() AS DATE), @CurDateTime DATETIME = GETUTCDATE(),@NumberOfPlayerLicense INT
		,@EnterpriseLicensePrice NUMERIC(12,2),@LicenseRefNo INT;
	DECLARE @OrgLicenseBillOUTPUT TABLE (Id INT);
	DECLARE @ChargePerPlayer NUMERIC(12,2)
	
	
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
	SELECT @BillFromDate = BillFromDate, @BillToDate =  CAST(BillToDate AS DATE) 
		,@LicenseCreatedDate = LicenseCreatedDate
		, @OrganizationId = OrganizationId, @LicenseTypeId = LicenseTypeId
		,@OrgLicenseBillId = OrgLicenseBillId,@PaymentFrequency = PaymentFrequency
		,@NumberOfPlayers = NumberOfPlayers ,@NumberOfPlayerLicense = NumberOfPlayerLicense
		,@EnterpriseLicensePrice = EnterpriseLicensePrice
	FROM 
		VWOrgLicenseWithLastBill
	WHERE
		OrgLicenseId = @OrgLicenseId
		AND LicenseRefNo = @LicenseRefNo;
		
	IF @BillToDate > DATEADD(DD,7,@CurDate)
	BEGIN
	SET @ReturnPrimaryId = ''
		SET @MsgTypE = 'ERROR'
		SET @MsgText = 'Bill for the next period is already generated.'
		RETURN;
	END;
	--========= ADDED ON 27-Jul-2018 =========== START =====
	SELECT @ChargePerPlayer =  ChargePerPlayer
	FROM
		OrgLicense OL
	WHERE
		OrgLicenseId = @OrgLicenseId;
		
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
	INNER JOIN
		dbo.OrgPlayer OP
		ON OP.OrganizationId = OUS.OrganizationId
		AND OP.UserId = OUS.UserId
	WHERE
		OUS.OrganizationId = @OrganizationId
		AND EC.ShortName ='PL'
		AND @CurDateTime BETWEEN OUS.EffectiveDate AND ISNULL(OUS.EffectiveToDate,@CurDateTime)
		AND CS.LookupName = 'activeuserstatus'
		AND OP.DeletedDate IS NULL;
		
	IF @ChargePerPlayer = 1 
	BEGIN
		SET @TotalLicensePrice  = @EnterpriseLicensePrice * @ActivePlayerCnt;
	END;
	ELSE
	BEGIN
		SET @TotalLicensePrice  = @EnterpriseLicensePrice;
	END;
		
	
	
	--========= ADDED ON 27-Jul-2018 =========== END =====
				
	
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
	
	
	IF ISNULL(@NumberOfPlayers,0) > @ActivePlayerCnt
		SET @ActivePlayerCnt = @NumberOfPlayers;
	
	
	
	BEGIN TRANSACTION DataSave
	BEGIN TRY
		INSERT INTO [dbo].[OrgLicenseBill]
		(OrgLicenseId, BillFromDate, BillToDate, TotalAmount, CreatedDate, Istrial, IsNextBillgenerated, LicenseRefNo, IsRegularBill)
		OUTPUT inserted.OrgLicenseBillId INTO @OrgLicenseBillOUTPUT
		VALUES
		(@OrgLicenseId, @NewBillFromDate, @NewBillToDate, @TotalLicensePrice, @CurDateTime, 0, 0, @LicenseRefNo, 1);
		
		UPDATE [dbo].[OrgLicenseBill]
		SET
			IsNextBillgenerated = 1
		WHERE
			OrgLicenseBillId = @OrgLicenseBillId;
			
		-- get new LicenseBillId
		SELECT @NewOrgLicenseBillId = Id FROM @OrgLicenseBillOUTPUT;
		
		BEGIN		
			INSERT INTO [dbo].[OrgLicenseBillDtl]
			(OrgLicenseBillId, BillFor, Quantity)
			VALUES
			(@NewOrgLicenseBillId, 'Number Of Players', @ActivePlayerCnt)
			,(@NewOrgLicenseBillId, 'Number Of Player License', @NumberOfPlayerLicense);
			
		END;
		
		INSERT INTO [dbo].[OrgLicenseBillDtl]
		(OrgLicenseBillId, BillFor, Quantity)
		SELECT @NewOrgLicenseBillId, PP.LookupName, NULL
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
		SET @MsgTypE = 'ERROR'
		SET @MsgText = 'Issue in generating licese bill'
		INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
		Values(Error_number(),Error_Message(),'Lc.OrgLicenseRenewBill.Save',
		'Data Insert error in OrgLicenseBill', Error_Line(), GetUtcDate(),@RequestingUserId);
		
		RETURN;
	END CATCH
	
	
	COMMIT TRANSACTION DataSave;
	
	SET @ReturnPrimaryId = 	@NewOrgLicenseBillId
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
	
	