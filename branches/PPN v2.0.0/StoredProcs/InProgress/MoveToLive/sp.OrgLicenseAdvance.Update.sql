
/* This procedure is used to add advance License
Created by:      Manoj Kumar Shrestha
Created Date:    27-May-20198
Desc:            get data from [dbo].[OrgLicenseAdvance] , OrgLicense
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25), @BillId VARCHAR(25)
EXEC [dbo].[sp.OrgLicenseAdvance.Update]
	@ActionType 		= 'ADD'
	,@OrgLicenseAdvanceId		= 0
	,@LicenseTypeId			 = 6
	,@OrganizationId		 = 2
	,@NumberOfPlayers 		= 100
	,@IsPaymentusingPPN		 = 1
	,@IsDirectDeposit		 = 1
	,@PaymentFrequency		= 'monthly'
	,@PPNPackageIds			= '1,2,3'
	,@LicenseAmount		= 0
	,@EffectiveDate = ''
	,@RequestingUserId		 = 0
	,@ReturnPrimaryID	 = @ReturnPrimaryID OUTPUT
	,@BillId = @BillId OUTPUT,
	,@MsgType	=	@MsgType OUTPUT
	,@MsgText	=	@MsgText OUTPUT	

SELECT @MsgType, @MsgText, @ReturnPrimaryID, @BillId AS BillId

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.OrgLicenseAdvance.Update]
(
	@ActionType            VARCHAR(10) ,  --- ADD, UPDATE 
	@OrgLicenseAdvanceId   INT            = 0,
	@OrgLicenseId          INT            = 0,
	@LicenseTypeId         INT            = 0,
	@NumberOfPlayers       INT            = 1,
	@NumberOfPlayerLicense INT            = 0,
	@IsPaymentusingPPN     BIT            = 1,
	@IsDirectDeposit       BIT            = 1,
	@PaymentFrequency      VARCHAR(20)    = 'monthly',
	@PPNPackageIds         VARCHAR(200)   = '',
	@LicenseAmount         NUMERIC(12, 2)  = 0,
	@EffectiveDate			DATE ,
	@ChargePerPlayer				BIT = 0,
	@WithUnlimitedStorage			BIT = 0,
	@RequestingUserId      INT            = 0,
	@IsSystemUser          BIT            = 0,
	@ReturnPrimaryID       VARCHAR(25)    = NULL OUTPUT,
	@BillId			VARCHAR(25) = NULL OUTPUT,
	@MsgType               VARCHAR(10)    = NULL OUTPUT,
	@MsgText               VARCHAR(100)   = NULL OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
    SET NOCOUNT ON;
             
	DECLARE @IsEnterprise BIT, @CurDate DATE = GETUTCDATE(),@LicenseRefNo INT,@LastBillToDate DATE
		,@LastBillFromDate DATE;
		
   /* IF ISNULL(@LicenseTypeId, 0) = 0
        AND ISNULL(@OrgLicenseId, 0) <> 0
	BEGIN
		SELECT @LicenseTypeId = LicenseTypeId
		FROM OrgLicense
		WHERE OrgLicenseId = @OrgLicenseId;
	END;*/
	
	-- 
	IF @OrgLicenseId  IS NULL
	BEGIN
		SET @MsgType='ERROR'
		SET @MsgText='OrgLicenseId should not be null.'
		RETURN;
	END;
	
	IF @EffectiveDate IS NULL
	BEGIN
		SET @MsgType='ERROR'
		SET @MsgText='EffectiveDate should not be null.'
		RETURN;
	END;
	
	IF @EffectiveDate < @CurDate
	BEGIN
		SET @MsgType='ERROR'
		SET @MsgText='EffectiveDate should not be earlier than current date.'
		RETURN;
	END;
	
	-- License Ref No to know the latest License bill
	SELECT @LicenseRefNo  = LicenseRefNo
	FROM
		OrgLicense 
	WHERE
		OrgLicenseId = @OrgLicenseId;
		
	-- GET the last bill's BillFromdate and BillTodate
	SELECT @LastBillToDate = MAX(BillToDate), @LastBillFromDate = MAX(BillFromDate)
	FROM
		OrgLicenseBill
	WHERE	
		OrgLicenseId = @OrgLicenseId
		AND LicenseRefNo = @LicenseRefNo
		AND ISNULL(IsAdvanceBill,0) = 0;
	
	IF @EffectiveDate <= @LastBillFromDate
	BEGIN
		SET @MsgType='ERROR'
		SET @MsgText='EffectiveDate should not be earlier than last bill from date (' + CAST(CAST(@LastBillFromDate AS DATE) AS VARCHAR(30)) + ')'
		RETURN;
	END;
	
	IF @EffectiveDate > DATEADD(DAY,20,@LastBillToDate)
	BEGIN
		SET @MsgType='ERROR'
		SET @MsgText='EffectiveDate should not be greater than last bill to date + 20 days (' + CAST(CAST(DATEADD(DAY,20,@LastBillToDate) AS DATE) AS VARCHAR(30)) + ')'
		RETURN;
	END;
	
	IF EXISTS (SELECT 1 FROM OrgLicenseAdvance
				WHERE OrgLicenseId = @OrgLicenseId 
				AND EffectiveDate > @CurDate)
	AND @ActionType = 'ADD'
	BEGIN
		SET @MsgType='ERROR'
		SET @MsgText='Advance license already exists.'
		RETURN;
	END;
	
	
	IF EXISTS
	(
		SELECT 1
		FROM [dbo].[LicenseType] WITH (NOLOCK)
		WHERE LicenseTypeId = @LicenseTypeId
			  AND LookUpName = 'enterprise'
	)
		BEGIN
			SET @IsEnterprise = 1;
		END;
	ELSE
		SET @IsEnterprise = 0;
		
	--=========	
	IF @IsEnterprise = 1
		BEGIN
			EXEC [dbo].[sp.EnterPriseLicenseAdvance.Update]
				@ActionType = @ActionType,
				@OrgLicenseAdvanceId = @OrgLicenseAdvanceId,
				@OrgLicenseId = @OrgLicenseId,
				@LicenseTypeId = @LicenseTypeId,
				@NumberOfPlayers = @NumberOfPlayers,
				@NumberOfPlayerLicense = @NumberOfPlayerLicense,
				@IsPaymentusingPPN = @IsPaymentusingPPN,
				@IsDirectDeposit = @IsDirectDeposit,
				@PaymentFrequency = @PaymentFrequency,
				@PPNPackageIds = @PPNPackageIds,
				@LicenseAmount = @LicenseAmount,
				@EffectiveDate = @EffectiveDate,
				@ChargePerPlayer = @ChargePerPlayer ,
				@WithUnlimitedStorage = @WithUnlimitedStorage,
				@RequestingUserId = @RequestingUserId,
				@IsSystemUser = @IsSystemUser,
				@ReturnPrimaryID = @ReturnPrimaryID OUTPUT,
				@BillId = @BillId OUTPUT,
				@MsgType = @MsgType OUTPUT,
				@MsgText = @MsgText OUTPUT;
		END;
		ELSE
		BEGIN
			EXEC [dbo].[sp.NonEnterpriseOrgLicenseAdvance.Update]
				@ActionType = @ActionType,
				@OrgLicenseAdvanceId = @OrgLicenseAdvanceId,
				@OrgLicenseId = @OrgLicenseId,
				@LicenseTypeId = @LicenseTypeId,
				@NumberOfPlayers = @NumberOfPlayers,
				@IsPaymentusingPPN = @IsPaymentusingPPN,
				@IsDirectDeposit = @IsDirectDeposit,
				@PaymentFrequency = @PaymentFrequency,
				@PPNPackageIds = @PPNPackageIds,
				@LicenseAmount = @LicenseAmount,
				@EffectiveDate = @EffectiveDate,
				@ChargePerPlayer = @ChargePerPlayer ,
				@WithUnlimitedStorage = @WithUnlimitedStorage,
				@RequestingUserId = @RequestingUserId,
				@IsSystemUser = @IsSystemUser,
				@ReturnPrimaryID = @ReturnPrimaryID OUTPUT,
				@BillId = @BillId OUTPUT,
				@MsgType = @MsgType OUTPUT,
				@MsgText = @MsgText OUTPUT
		END;
END;