
/*THIS PROCEDURE IS USED TO List orgLicenseAdvance which are ready to Implement as current License
@Created By: Manoj Kumar Shrestha
Created Date: 30-May-2019
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC  [dbo].[Lc.OrgLicense.AdvanceToCurrent]
	@OrgLicenseAdvanceId = 9
	,@OrgLicenseId = 12
	,@RequestingUserId = NULL
	,@MsgType	=	@MsgType OUTPUT
	,@MsgText	=	@MsgText OUTPUT	
SELECT @MsgType AS MsgType, @MsgText AS MsgText
*/

/*
Updated By: 
Change Log Date: 
Desc: 
*/


ALTER PROCEDURE [dbo].[Lc.OrgLicense.AdvanceToCurrent]
(
	@OrgLicenseAdvanceId INT
	,@OrgLicenseId INT
	,@RequestingUserId INT = NULL
	,@MsgType           VARCHAR(10)=NULL OUTPUT
	,@MsgText          VARCHAR(100)=NULL OUTPUT

)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @CurDate DATE = GETUTCDATE(),@CurDateTime DATETIME = GETUTCDATE(), @RefNo INT ;
	
	--== CHECK Record is exists according to the parameter given (Advance License Record check)
	IF EXISTS (SELECT 1 FROM 
					OrgLicense OL
				INNER JOIN
					OrgLicenseAdvance OLA
					ON OL.OrgLicenseId = OLA.OrgLicenseId
				WHERE
					OL.OrgLicenseId = @OrgLicenseId
					AND OLA.OrgLicenseAdvanceId = @OrgLicenseAdvanceId
					AND ISNULL(OLA.IsImplemented,0) = 0)
	AND EXISTS (SELECT 1 FROM 
					OrgLicenseAdvance
				WHERE
					OrgLicenseAdvanceId = @OrgLicenseAdvanceId
					AND EffectiveDate <= @CurDate
					AND ISNULL(IsImplemented,0) = 0)
	BEGIN
		SELECT @RefNo = LicenseRefNo
		FROM
			OrgLicense
		WHERE
			OrgLicenseId = @OrgLicenseId;
			
		BEGIN TRANSACTION AdvanceSave
		BEGIN TRY
			-- KEEP THE Log of Previous License
			INSERT INTO [OrgLicenseLog]
				([OrganizationId],
				[LicenseTypeId],
				[IsEnterPrise],
				[CreatedDate],
				[UpdatedDate],
				[NumberOfPlayers],
				[IsPaymentUsingPPN],
				[IsDirectDeposit],
				[PaymentFrequency],
				[IsActive],
				[InactivatedDate],
				[HasIntroductoryPlan],
				[HasLifeTimeIntroductoryPlan],
				[IntroductoryPlanCancelDate],
				[EnterpriseLicensePrice],
				[LicenseRefNo],
				[OrgLicenseId],
				[CancelledDate]
				,CreatedBy
				,UpdatedBy
				,CancelledBy
				,ChargePerPlayer
				,WithUnlimitedStorage)
			SELECT [OrganizationId],
				[LicenseTypeId],
				[IsEnterPrise],
				[CreatedDate],
				[UpdatedDate],
				[NumberOfPlayers],
				[IsPaymentUsingPPN],
				[IsDirectDeposit],
				[PaymentFrequency],
				[IsActive],
				[InactivatedDate],
				[HasIntroductoryPlan],
				[HasLifeTimeIntroductoryPlan],
				[IntroductoryPlanCancelDate],
				[EnterpriseLicensePrice],
				[LicenseRefNo],
				[OrgLicenseId],
				[CancelledDate]
				,CreatedBy
				,UpdatedBy
				,CancelledBy
				,ChargePerPlayer
				,WithUnlimitedStorage
			FROM [OrgLicense]
			WHERE OrgLicenseId = @OrgLicenseId;
			
			-- Change The License according to the Advance License Information
			UPDATE 
				OL
			SET
				OL.LicenseTypeId = OLA.LicenseTypeId
				,OL.IsEnterprise = OLA.IsEnterprise
				,OL.NumberOfPlayers = OLA.NumberOfPlayers
				,OL.IsPaymentUsingPPN = OLA.IsPaymentUsingPPN
				,OL.IsDirectDeposit = OLA.IsDirectDeposit
				,OL.PaymentFrequency = OLA.PaymentFrequency
				,OL.HasIntroductoryPlan = OLA.HasIntroductoryPlan
				,OL.HasLifeTimeIntroductoryPlan = OLA.HasLifeTimeIntroductoryPlan
				,OL.NumberOfPlayerLicense = OLA.NumberOfPlayerLicense
				,OL.EnterpriseLicensePrice = OLA.EnterpriseLicensePrice
				,OL.ChargePerPlayer = OLA.ChargePerPlayer
				,OL.WithUnlimitedStorage = OLA.WithUnlimitedStorage
				,OL.UpdatedBy = OLA.UpdatedBy
				,OL.UpdatedDate = @CurDateTime
				,OL.LicenseRefNo = OL.LicenseRefNo + 1
			FROM
				OrgLicense OL
			INNER JOIN
				OrgLicenseAdvance OLA
				ON OL.OrgLicenseId = OLA.OrgLicenseId
			WHERE
				OL.OrgLicenseId = @OrgLicenseId
				AND OLA.OrgLicenseAdvanceId = @OrgLicenseAdvanceId
				AND ISNULL(OLA.IsImplemented,0) = 0
				
			-- update package of current license according to advance license package	
			DELETE OL
			FROM
				OrgLicensePackage OL
			LEFT JOIN
				OrgLicenseAdvancePackage OLP
				ON OL.PPNPackageId = OLP.PPNPackageId
				AND OLP.OrgLicenseAdvanceId = @OrgLicenseAdvanceId
			WHERE 
				OL.OrgLicenseId = @OrgLicenseId
				AND OLP.OrgLicenseAdvancePackageId IS NULL;
				
			-- insert into OrgLicensePackage
			INSERT INTO OrgLicensePackage
			(OrgLicenseId, PPNPackageId, CreatedDate,IsActive)
			SELECT @OrgLicenseId, OLP.PPNPackageId, @CurDate,1			
			FROM
				OrgLicenseAdvancePackage OLP
			LEFT JOIN
				OrgLicensePackage OL
				ON OLP.PPNPackageId = OL.PPNPackageId
				AND OL.OrgLicenseId = @OrgLicenseId
			WHERE
				OLP.OrgLicenseAdvanceId = @OrgLicenseAdvanceId
				AND OL.OrgLicensePackageId IS NULL;
			
			
		
			-- changeing flag to indicate Advance License is converted to the Current License
			UPDATE
				OrgLicenseAdvance
			SET 
				IsImplemented = 1
				,ImplementDate = @CurDateTime
			WHERE
				OrgLicenseAdvanceId = OrgLicenseAdvanceId;
				
				
			-- update the License ref no of the Advance License Bill
			UPDATE 
				OrgLicenseBill
			SET
				LicenseRefNo = @RefNo+1
				,IsAdvanceBill = 0
				,IsRegularBill = 1
			WHERE
				OrgLicenseId = @OrgLicenseId
				AND LicenseRefNo = @RefNo
				AND IsAdvanceBill = 1
				AND CAST(BillFromDate AS DATE) <= @CurDate;
		END TRY
		BEGIN CATCH
			ROLLBACK TRANSACTION 
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Error in converting advance license into current license'
			RETURN;
		END CATCH
		
		COMMIT TRANSACTION
		SET @MsgType='OK'
		SET @MsgText='OK.'
	END;
	ELSE
	BEGIN
		SET @MsgType='ERROR'
		SET @MsgText='Data not found to convert Advance to current license.'
	END;
	

END;