
/* inactivate the current License and create the basic License of Organization
Created by:      Manoj Kumar Shrestha
Created Date:    07-Jul-2016
Desc:            get data from [dbo].[OrgLicense] , OrgLicenseDtl
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)
EXEC [dbo].[Lc.OrgLicense.Downgrade]
	@OrganizationId		 = 446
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

ALTER PROCEDURE [dbo].[Lc.OrgLicense.Downgrade]
(
	@OrganizationId		INT = 0
	,@RequestingUserId		INT = 0
	,@IsSystemUser  BIT = 0
	,@ReturnPrimaryId	VARCHAR(25) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT	
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurDateTime DATETIME = GETUTCDATE(), @CurDate DATE = GETUTCDATE(), @NewLicenseRefNo INT;
	DECLARE @OrgLicenseIdOUTPUT TABLE (Id INT);
	
	
	SET @ReturnPrimaryId = ''
	SET @MsgType = 'OK'
	SET @MsgText = ''
	
	IF @RequestingUserId = 0
		SET @RequestingUserId = NULL;
	
	/*IF NOT EXISTS( SELECT 1 FROM VWOrgLicenseWithLastBill OLB
					WHERE OLB.organizationId = @OrganizationId
					AND OLB.IsRegularBill = 1
					AND @CurDate BETWEEN OLB.BillFromDate AND OLB.BillToDate)
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Organization does not have any active license to downgrade'
		RETURN;
	END;*/
	
	IF NOT EXISTS( SELECT 1 FROM OrgLicense OL
					WHERE OL.organizationId = @OrganizationId)
		OR EXISTS (SELECT 1 FROM OrgLicense OL
					INNER JOIN
						LicenseType LT
						ON LT.LicenseTypeId = OL.LicenseTypeId
					WHERE OL.organizationId = @OrganizationId
					AND LT.LookupName IN ('coachbasic','playerbasic')) 
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Organization does not have any active license to downgrade'
		RETURN;
	END;
	
		
	BEGIN TRANSACTION Downgrade
	
	BEGIN TRY
		-- Inactivate the current OrgLicense
		UPDATE 
			OrgLicense
		SET
			InActivatedDate = @CurDateTime
			, IsActive = 0
		WHERE
			OrganizationId = @OrganizationId
			AND InActivatedDate IS NULL;
	END TRY
	BEGIN CATCH
		SET @ReturnPrimaryId = ''
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Issue in inactivating current License'
		ROLLBACK TRANSACTION Downgrade
		RETURN
	END CATCH
	
	BEGIN TRY
	
		SET @NewLicenseRefNo = ISNULL((SELECT MAX(LicenseRefNo)+ 1 FROM OrgLicense
										WHERE
											OrganizationId = @OrganizationId),1);
											
		INSERT INTO [dbo].[OrgLicenseLog]
		(
			OrgLicenseId
			,OrganizationId
			,LicenseTypeId
			,CreatedDate
			,UpdatedDate
			,NumberOfPlayers
			,IsPaymentUsingPPN
			,IsDirectDeposit
			,PaymentFrequency
			,IsActive
			,InactivatedDate
			,HasIntroductoryPlan
			,HasLifeTimeIntroductoryPlan
			,IsTrialUsed
			,NumberOfPlayerLicense
			,IsEnterprise
			,EnterpriseLicensePrice
			,LicenseRefNo
			,CancelledDate
			,CreatedBy 
			,UpdatedBy
			,CancelledBy
		)
		SELECT OrgLicenseId
			,OrganizationId
			,LicenseTypeId
			,CreatedDate
			,UpdatedDate
			,NumberOfPlayers
			,IsPaymentUsingPPN
			,IsDirectDeposit
			,PaymentFrequency
			,IsActive
			,InactivatedDate
			,HasIntroductoryPlan
			,HasLifeTimeIntroductoryPlan
			,IsTrialUsed
			,NumberOfPlayerLicense
			,IsEnterprise
			,EnterpriseLicensePrice
			,LicenseRefNo
			,CancelledDate
			,CreatedBy 
			,UpdatedBy
			,CancelledBy
		FROM 
			[dbo].[OrgLicense] O 
		WHERE
			O.OrganizationId = @OrganizationId
		
		-- UPDATE THE LICENSE FROM INFORMATION PROVIDED
		UPDATE
			OrgLicense
		SET
			LicenseTypeId = (SELECT LicenseTypeId FROM LicenseType WHERE LookUpName = 'coachbasic')						
			--,NumberOfPlayers = NULL -- SRS: commented cause this affected to show number of players in admin section.
			,NumberOfPlayerLicense = null
			,IsPaymentUsingPPN = NULL
			,IsDirectDeposit = NULL
			,PaymentFrequency = NULL
			,IsTrialUsed = 0
			,UpdatedDate = @CurDateTime
			,IsEnterprise = 0
			,EnterpriseLicensePrice = NULL
			,LicenseRefNo = @NewLicenseRefNo
			,IsActive = 1
			,InactivatedDate = NULL
			,CancelledDate = NULL
			,UpdatedBy = @RequestingUserId
			,CancelledBy = NULL
		WHERE
			OrganizationId = @OrganizationId;
			
		
		-- get the Id of OrgLicense table
		SELECT @ReturnPrimaryId = OrgLicenseId 
		FROM 
			OrgLicense 
		WHERE
			OrganizationId = @OrganizationId; 
	END TRY
	BEGIN CATCH
		SET @ReturnPrimaryId = ''
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Issue in downgrading license'
		ROLLBACK TRANSACTION Downgrade
		RETURN;
	END CATCH
	
	
	COMMIT TRANSACTION Downgrade;
	SET @MsgType = 'OK'
	SET @MsgText = 'License successfully downgraded'
	
END;
	
	
	