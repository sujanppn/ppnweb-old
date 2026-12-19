 
/* This procedure is used to tie First Time license for organization AND RENEW
Created by:      Manoj Kumar Shrestha
Created Date:    07-Jul-2016
Desc:            get data from [dbo].[OrgLicense] , OrgLicenseDtl
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)
EXEC [dbo].[sp.OrgLicense.Update]
	@ActionType 		= 'ADD'
	,@OrgLicenseId		= 0
	,@LicenseTypeId			 = 6
	,@OrganizationId		 = 2
	,@NumberOfPlayers 		= 100
	,@IsPaymentusingPPN		 = 1
	,@IsDirectDeposit		 = 1
	,@PaymentFrequency		= 'monthly'
	,@PPNPackageIds			= '1,2,3'
	,@IsTrial				 = 1 
	,@LicenseAmount		= 0
	,@RequestingUserId		 = 0
	,@ReturnPrimaryID	 = @ReturnPrimaryID OUTPUT
	,@MsgType	=	@MsgType OUTPUT
	,@MsgText	=	@MsgText OUTPUT	

SELECT @MsgType, @MsgText, @ReturnPrimaryID

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.OrgLicense.Update]
(@ActionType            VARCHAR(10)
 ,  --- ADD, RENEW 
 @OrgLicenseId          INT            = 0,
 @LicenseTypeId         INT            = 0,
 @OrganizationId        INT            = 0,
 @NumberOfPlayers       INT            = 1,
 @NumberOfPlayerLicense INT            = 0,
 @NumberOfTeamLicense	INT			   = 1,
 @IsTeamLicense			BIT			   = 0,
 @IsPaymentusingPPN     BIT            = 1,
 @IsDirectDeposit       BIT            = 1,
 @PaymentFrequency      VARCHAR(20)    = 'monthly',
 @PPNPackageIds         VARCHAR(200)   = '',
 @IsTrial               BIT            = 1,
 @LicenseAmount         NUMERIC(12, 2)  = 0,
 @RequestingUserId      INT            = 0,
 @IsSystemUser          BIT            = 0,
 @ReturnPrimaryID       VARCHAR(25)    = NULL OUTPUT,
 @MsgType               VARCHAR(10)    = NULL OUTPUT,
 @MsgText               VARCHAR(100)   = NULL OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
    SET NOCOUNT ON;
             
	DECLARE @IsEnterprise BIT;
    IF ISNULL(@LicenseTypeId, 0) = 0
        AND ISNULL(@OrgLicenseId, 0) <> 0
	BEGIN
		SELECT @LicenseTypeId = LicenseTypeId
		FROM OrgLicense
		WHERE OrgLicenseId = @OrgLicenseId;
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
	IF @IsEnterprise = 1
		BEGIN
			EXEC [dbo].[sp.EnterPriseLicense.Update]
				@ActionType = @ActionType,
				@OrgLicenseId = @OrgLicenseId,
				@LicenseTypeId = @LicenseTypeId,
				@OrganizationId = @OrganizationId,
				@NumberOfPlayers = @NumberOfPlayers,
				@NumberOfPlayerLicense = @NumberOfPlayerLicense,
				@IsPaymentusingPPN = @IsPaymentusingPPN,
				@IsDirectDeposit = @IsDirectDeposit,
				@PaymentFrequency = @PaymentFrequency,
				@PPNPackageIds = @PPNPackageIds,
				@IsTrial = @IsTrial,
				@LicenseAmount = @LicenseAmount,
				@RequestingUserId = @RequestingUserId,
				@IsSystemUser = @IsSystemUser,
				@ReturnPrimaryID = @ReturnPrimaryID OUTPUT,
				@MsgType = @MsgType OUTPUT,
				@MsgText = @MsgText OUTPUT;
		END;
		ELSE
		BEGIN
			EXEC [dbo].[sp.NonEnterpriseOrgLicense.Update]
				@ActionType = @ActionType,
				@OrgLicenseId = @OrgLicenseId,
				@LicenseTypeId = @LicenseTypeId,
				@OrganizationId = @OrganizationId,
				@NumberOfPlayers = @NumberOfPlayers,
				@NumberOfTeamLicense = @NumberOfTeamLicense,
				@IsTeamLicense = @IsTeamLicense,
				@IsPaymentusingPPN = @IsPaymentusingPPN,
				@IsDirectDeposit = @IsDirectDeposit,
				@PaymentFrequency = @PaymentFrequency,
				@PPNPackageIds = @PPNPackageIds,
				@IsTrial = @IsTrial,
				@LicenseAmount = @LicenseAmount,
				@RequestingUserId = @RequestingUserId,
				@IsSystemUser = @IsSystemUser,
				@ReturnPrimaryID = @ReturnPrimaryID OUTPUT,
				@MsgType = @MsgType OUTPUT,
				@MsgText = @MsgText OUTPUT
		END;
END;