
 
/* This procedure is used to tie First Time license for organization AND RENEW
Created by:      Manoj Kumar Shrestha
Created Date:    07-Jul-2016
Desc:            get data from [dbo].[OrgLicense] , OrgLicenseDtl
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100), @ReturnPrimaryId INT,@ReturnBillingAddressId int
EXEC [dbo].[sp.OrganizationSetup.wizard]
	@OrganizationName 		 = 'Sunil Wizard 1'
	,@OrgEmailAddress		 = ''
	,@OrganizationTypeId	 = 1
	,@OrgSportsId				 = 1
	,@OrgCity				 = 'Kathmandu'
	,@OrgStateId			  = 1
	,@OrgCountryId			 = 1
	,@OrgZipCode			 = '54545'
	,@GoverningOrganization	= 'Sunil1'
	,@League		 = 'Sunil League'
	,@ParentId			 = NULL
	,@OrgAddress1			 = NULL
	,@OrgAddress2			 = NULL
	,@Website		 = 'https://ppnsports.com'
	,@TimeZone  = 'Central Standard Time'
	,@PPNDomain	 = ''
	
	-- Parameter for Bank
	,@AccountName  = 'Sunil Paudel'
	,@AccountNumber  = '98989898989898'
	,@RoutingNumber  = '98989898989'
	,@BankName = 'Nabil Bank'
	,@BankAddress  = 'Kathmandu'
	
	-- billing address for payment
	,@BillingCountryId  = 1
	,@BillingStateId  = 1
	,@BillingCity  = 'CITY'
	,@BillingZipCode  = '4555'
	,@BillingAddressType 	 = NULL
	,@BillingApartmentSuite	 = NULL
	,@BillingFirstName	 = ''
	,@BillingLastName	 = ''	
	
	-- parameter for Mailing address
	,@MailingAddressType		 = NULL
	,@MailingAddress1		 = 'Kathmandu'
	,@MailingAddress2		 = NULL
	,@MailingCity			= 'Kathmandu'
	,@MailingStateId			  = 1
	,@MailingCountryId			 = 38
	,@MailingZipCode		= '45455'
	,@MailingApartmentSuite = '45455454'
	
	--Parameter for License	
	,@LicenseTypeId			 = 7
	,@NumberOfPlayers		 = 20
	,@IsPaymentusingPPN		 = 1
	,@IsDirectDeposit		 = 1
	,@PaymentFrequency		 = 'monthly'
	,@PPNPackageIds			 = '4,1,3'
	,@IsTrial				 = 0 
	,@LicenseAmount			= 0
	
	,@RequestingUserId		 = 976
	,@ReturnPrimaryId		 = @ReturnPrimaryId OUTPUT
	,@ReturnBillingAddressId	 = @ReturnBillingAddressId  OUTPUT
	,@MsgType	=	@MsgType OUTPUT
	,@MsgText	=	@MsgText OUTPUT	

SELECT @MsgType, @MsgText

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.OrganizationSetup.wizard]
(
	--parameter for organizationInfo
	@OrganizationName 		VARCHAR(300) = ''
	,@OrgEmailAddress		VARCHAR(300) = ''
	,@OrganizationTypeId	INT = 0
	,@OrgSportsId				INT = 0
	,@OrgCity				VARCHAR(100) = NULL
	,@OrgStateId			INT  = 0
	,@OrgCountryId			INT = 0
	,@OrgZipCode			VARCHAR(10) = NULL
	,@GoverningOrganization		VARCHAR(100) = NULL
	,@League		VARCHAR(100) = NULL
	,@ParentId			INT = NULL
	,@OrgAddress1			VARCHAR(300) = NULL
	,@OrgAddress2			VARCHAR(300) = NULL
	,@Website		VARCHAR(250) = NULL
	,@TimeZone VARCHAR(100) = 'Central Standard Time'
	,@PPNDomain			VARCHAR(200) = NULL
	
	-- Parameter for Bank
	,@AccountName VARCHAR(200) = ''
	,@AccountNumber VARCHAR(20) = ''
	,@RoutingNumber VARCHAR(10) = ''
	,@BankName VARCHAR(200) = ''
	,@BankAddress VARCHAR(200) = ''
	
	-- BILLING ADDRESS FOR PAYMENT
	,@BillingAddressType 	INT = NULL
	,@BillingApartmentSuite	VARCHAR(60) = NULL
	,@BillingFirstName	VARCHAR(100) = ''
	,@BillingLastName	VARCHAR(100) = ''	
	,@BillingCountryId INT = 0
	,@BillingStateId INT = 0
	,@BillingCity VARCHAR(200) = ''
	,@BillingZipCode VARCHAR(10) = ''
	
	
	-- parameter for Mailing address
	,@MailingAddressType		INT = NULL
	,@MailingAddress1			VARCHAR(300) = NULL
	,@MailingAddress2			VARCHAR(300) = NULL
	,@MailingCity				VARCHAR(100) = NULL
	,@MailingStateId			INT  = 0
	,@MailingCountryId			INT = 0
	,@MailingZipCode			VARCHAR(10) = NULL
	,@MailingApartmentSuite	VARCHAR(60) = NULL
	
	--Parameter for License	
	
	,@LicenseTypeId			INT = 0
	,@NumberOfPlayers		INT = 1
	,@NumberOfTeamLicense	INT = 1
	,@IsTeamLicense			BIT = 0
	,@IsPaymentusingPPN		BIT = 1
	,@IsDirectDeposit		BIT = 1
	,@PaymentFrequency		VARCHAR(20) = 'monthly'
	,@PPNPackageIds			VARCHAR(200) = ''
	,@IsTrial				BIT = 1 
	,@LicenseAmount			NUMERIC(12,2)
	
	,@RequestingUserId		INT = 0
	,@ReturnPrimaryId		INT = 0 OUTPUT
	,@ReturnBillingAddressId	INT = 0 OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT	
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @OrganizationId INT, @BankAccountId INT,@MailingAddressId  INT, @OrgLicenseId INT
	DECLARE @CurDate DATETIME = GETUTCDATE();
	
	SET @ReturnPrimaryId = 0;
	SET @ReturnBillingAddressId = 0;
	
	BEGIN TRANSACTION SaveWizard
	
	BEGIN TRY
	--==== OrganizationInfo update
	EXEC [dbo].[sp.OrganizationInfo.Update]
	@ActionType			= 'ADD'
	,@OrganizationName	= @OrganizationName
	,@EmailAddress		= @OrgEmailAddress
	,@DefaultSportsId	= @OrgSportsId
	,@IsActive			= true
	,@RequestingUserId	= @RequestingUserId
	,@UserId			= @RequestingUserId
	,@Address1			= @OrgAddress1
	,@Address2			= @OrgAddress2
	,@City				= @OrgCity
	,@StateId			= @OrgStateId
	,@CountryId			= @OrgCountryId	
	,@ZipCode			= @OrgZipCode
	,@GoverningOrganization = @GoverningOrganization
	,@League			= @League
	,@ParentId = @ParentId
	,@Website		= @Website
	,@TimeZone = @TimeZone
	,@PPNDomain = @PPNDomain
	,@ReturnPrimaryId	=	@OrganizationId OUTPUT
	,@MsgType			=	@MsgType OUTPUT
	,@MsgText			=	@MsgText OUTPUT
	,@OrganizationTypeId = @OrganizationTypeId
	
	
	SET @ReturnPrimaryId = @OrganizationId
	IF @MsgType = 'ERROR'
	BEGIN
		ROLLBACK TRANSACTION SaveWizard;
		RETURN;
	END;
	
	IF @AccountName IS NOT NULL AND @AccountNumber IS NOT NULL
	BEGIN
		--===== Bank Account update
		EXEC [dbo].[sp.BankAccount.Update]
		@ActionType  = 'ADD'
		,@AccountName = @AccountName
		,@AccountNumber = @AccountNumber
		,@RoutingNumber = @RoutingNumber
		,@BankName = @BankName
		,@Address = @BankAddress
		,@OrganizationId = @OrganizationId
		,@RequestingUserId = @RequestingUserId
		,@ReturnPrimaryID = @BankAccountId OUTPUT
		,@MsgType =	@MsgType OUTPUT
		,@MsgText =	@MsgText OUTPUT
		
		IF @MsgType = 'ERROR'
		BEGIN
			ROLLBACK TRANSACTION SaveWizard;
			RETURN;
		END;
	END;
	
	--========= Billing Address for payment =========
	EXEC [dbo].[sp.Address.Update]
	@ActionType	  = 'ADD'
	,@OrganizationId = @OrganizationId 
	,@UserId = @RequestingUserId
	,@AddressType = @BillingAddressType
	--,@Address1		= @MailingAddress1
	--,@Address2	= @MailingAddress2
	,@City		= @BillingCity
	,@StateId	= @BillingStateId
	,@CountryId	= @BillingCountryId
	,@ZipCode	= @BillingZipCode
	,@IsActive	 = 1
	,@CreatedDate	= @CurDate
	,@ApartmentSuite = @BillingApartmentSuite
	,@FirstName = @BillingFirstName
	,@LastName = @BillingLastName
	,@CreatedBy	= @RequestingUserId
	,@ReturnPrimaryID	 =	@ReturnBillingAddressId OUTPUT
	,@MsgType  =	@MsgType OUTPUT
	,@MsgText =	@MsgText OUTPUT
	IF @MsgType = 'ERROR'
	BEGIN
		ROLLBACK TRANSACTION SaveWizard;
		RETURN;
	END;
		
	IF @IsDirectDeposit <> 1 
	BEGIN
		--========= Mailing Address =========
		EXEC [dbo].[sp.Address.Update]
		@ActionType	  = 'ADD'
		,@OrganizationId = @OrganizationId 
		,@UserId = @RequestingUserId
		,@AddressType = @MailingAddressType
		,@Address1		= @MailingAddress1
		,@Address2	= @MailingAddress2
		,@City		= @MailingCity
		,@StateId	= @MailingStateId
		,@CountryId	= @MailingCountryId
		,@ZipCode	= @MailingZipCode
		,@IsActive	 = 1
		,@CreatedDate	= @CurDate
		,@ApartmentSuite = NULL
		,@CreatedBy	= @RequestingUserId
		,@ReturnPrimaryID	 =	@MailingAddressId OUTPUT
		,@MsgType  =	@MsgType OUTPUT
		,@MsgText =	@MsgText OUTPUT
		IF @MsgType = 'ERROR'
		BEGIN
			ROLLBACK TRANSACTION SaveWizard;
			RETURN;
		END;
	END;
	
	
	--====== OrgLicense update ==========
	EXEC [dbo].[sp.OrgLicense.Update]
	@ActionType 		= 'ADD'
	,@LicenseTypeId		= @LicenseTypeId
	,@OrganizationId	= @OrganizationId
	,@NumberOfPlayers 		= @NumberOfPlayers
	,@NumberOfTeamLicense	= @NumberOfTeamLicense
	,@IsTeamLicense			= @IsTeamLicense
	,@IsPaymentusingPPN		 = @IsPaymentusingPPN
	,@IsDirectDeposit		 = @IsDirectDeposit
	,@PaymentFrequency		 = @PaymentFrequency
	,@PPNPackageIds			 = @PPNPackageIds	
	,@IsTrial				 = @IsTrial
	,@LicenseAmount		= @LicenseAmount	
	,@RequestingUserId		 = @RequestingUserId
	,@ReturnPrimaryID	 = @OrgLicenseId OUTPUT
	,@MsgType	=	@MsgType OUTPUT
	,@MsgText	=	@MsgText OUTPUT	
	IF @MsgType = 'ERROR'
	BEGIN
		ROLLBACK TRANSACTION SaveWizard;
		RETURN;
	END;
	
	END TRY
	BEGIN CATCH
		ROLLBACK TRANSACTION SaveWizard;
		RETURN;
	END CATCH
	COMMIT TRANSACTION SaveWizard;
	SET @MsgType = 'OK'
	SET @MsgText = 'Congratulation, your organization setuped successfully.'
	
END;