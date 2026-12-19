
/* THIS PROCEDURE IS USED TO KNOW THE LICENSE OF ALL ORGANIZATION
Created by:      Manoj Kumar Shrestha
Created Date:    07-Aug-2017
Desc:            get data from OrgLicense, OrgLicenseDtl
Test: 
DECLARE @MsgType VARCHAR(40), @MsgText VARCHAR(100)
EXEC [dbo].[Lc.OrgLicense.Cancel]
	@OrgLicenseId   = 0
	,@RequestingUserId = 0
	,@MsgType = @MsgType OUTPUT
	,@MsgText = @MsgText OUTPUT
SELECT @MsgType, @MsgText


*/

/*
Updated By: 
Change Log Date:
Desc: 
*/
ALTER PROCEDURE [dbo].[Lc.OrgLicense.Cancel]
(
	@OrgLicenseId           INT
	,@RequestingUserId      INT
	,@IsSystemRequest		BIT = 0
	,@MsgType           	VARCHAR(10)='' OUTPUT
	,@MsgText          		VARCHAR(200)='' OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	IF (@IsSystemRequest <> 1)
	BEGIN
		-- allow only premium license to be cancelled by org admin
		DECLARE @CoachRole VARCHAR(30), @OrgId INT, @LicenseType VARCHAR(30);
		
		SELECT @OrgId = OL.OrganizationId, @LicenseType = LT.LookupName
		FROM OrgLicense OL
		INNER JOIN LicenseType LT ON LT.LicenseTypeId = OL.LicenseTypeId
		WHERE OL.OrgLicenseId = @OrgLicenseId
		
		SELECT @CoachRole = [dbo].[Fn.AdminUserRole.check](@RequestingUserId, @OrgId, 'Name');
		
		IF(@CoachRole <> 'Org_Admin' OR @LicenseType <> 'premium')
		BEGIN
			SET @MsgType = 'ERROR';
			SET @MsgText = 'Authorization has been denied.';
			RETURN;
		END;
	END;

	DECLARE @OrgLicenseBillId INT, @LicenseRefNo INT,@BillFromDate DATETIME, @NewLicenseRefNo INT, @CurDate DATE = GETUTCDATE();
	
	SET @MsgType ='OK' 
	SET @MsgText = ''
	
	SELECT @OrgLicenseBillId = OrgLicenseBillId, @LicenseRefNo = LicenseRefNo, @BillFromDate = BillFromDate
	FROM
		VWOrgLicenseWithLastBill 
	WHERE
		OrgLicenseId = @OrgLicenseId;
		
	SET @NewLicenseRefNo=ISNULL(
		(
		   SELECT MAX([LicenseRefNo]) + 1
		   FROM [OrgLicense]
		   WHERE [OrgLicenseId] = @OrgLicenseId
		), 1);
	
	
	-- if last bill is paid and User cancelled the License, License cancelled date will be last bill last date
	IF EXISTS (SELECT 1 FROM VWOrgLicenseWithLastBill LB
					INNER JOIN
						OrgLicensePaymentDtl OLPD WITH (NOLOCK)
						ON LB.OrgLicenseBillId = OLPD.OrgLicenseBillId
					INNER JOIN
						OrgLicensePayment OLP WITH (NOLOCK)
						ON OLP.OrgLicensePaymentId = OLPD.OrgLicensePaymentId
					INNER JOIN
						PaymentStatus PS WITH (NOLOCK)
						ON PS.PaymentStatusId = OLP.PaymentStatusId
					WHERE
						LB.OrgLicenseId = @OrgLicenseId
						AND PS.LookupName = 'paid')
	BEGIN
	
		BEGIN TRY
			UPDATE OL
				SET 
				IsActive = 0
				, InActivatedDate = OLB.BillToDate
				, CancelledDate = GETUTCDATE()
				, CancelledBy = @RequestingUserId
			FROM
				OrgLicense OL
			INNER JOIN
				VWOrgLicenseWithLastBill OLB
				ON OL.OrgLicenseId = OLB.OrgLicenseId
			WHERE
				OL.OrgLicenseId = @OrgLicenseId;
				
			SET @MsgType = 'OK'
			SET @MsgText = 'Subscription cancelled successfully.'
		END TRY
		BEGIN CATCH
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Unable to cancel subscription.'
		END CATCH
	END;
	ELSE  -- LAST BILL IS NOT PAID
	BEGIN
		
		BEGIN TRANSACTION
		
		BEGIN TRY
			-- delete From License Payment Detail
			DELETE OLPD 
			FROM
				OrgLicensePaymentDtl OLPD
			INNER JOIN
				VWOrgLicenseWithLastBill LB
				ON LB.OrgLicenseBillId = OLPD.OrgLicenseBillId
			WHERE
				LB.OrgLicenseId = @OrgLicenseId
				
			-- delete From License Payment 
			DELETE OLP 
			FROM
				OrgLicensePayment OLP
			INNER JOIN
				OrgLicensePaymentDtl OLPD
				ON OLP.OrgLicensePaymentId = OLPD.OrgLicensePaymentId
			INNER JOIN
				VWOrgLicenseWithLastBill LB
				ON LB.OrgLicenseBillId = OLPD.OrgLicenseBillId
			WHERE
				LB.OrgLicenseId = @OrgLicenseId
				
			-- delete From License bill detail 
			DELETE OLBD 
			FROM
				OrgLicenseBillDtl OLBD
			INNER JOIN
				VWOrgLicenseWithLastBill LB
				ON LB.OrgLicenseBillId = OLBD.OrgLicenseBillId
			WHERE
				LB.OrgLicenseId = @OrgLicenseId
				
			--========== DELETE FROM OrgLicense Package
			DELETE 
			FROM
				OrgLicensePackage 
			WHERE
				OrgLicenseId = @OrgLicenseId
		
		
			--======
			IF EXISTS (SELECT 1 FROM 
							OrgLicenseBill OLB
						WHERE
							OLB.OrgLicenseId = @OrgLicenseId
							AND OLB.LicenseRefNo = @LicenseRefNo
							AND OLB.OrgLicenseBillId <> @OrgLicenseBillId
							)  -- any prev. bill exists
				AND EXISTS (SELECT 1 FROM VWOrgLicenseWithLastBill LB
							WHERE
								LB.OrgLicenseId = @OrgLicenseId
								AND LB.BillFromDate > @CurDate) -- last bill is cancelled before last bill period start
			BEGIN
			
				-- delete From License Bill 
				DELETE OLB 
				FROM
					OrgLicenseBill OLB
				INNER JOIN
					VWOrgLicenseWithLastBill LB
					ON LB.OrgLicenseBillId = OLB.OrgLicenseBillId
				WHERE
					LB.OrgLicenseId = @OrgLicenseId;
					
				-- UPDATE THE LICENSE FROM INFORMATION PROVIDED
				UPDATE [OrgLicense]
				SET
					[UpdatedDate]=@CurDate,
					[IsActive]= 0,
					[InactivatedDate]= DATEADD(DD,-1,@BillFromDate),
					[CancelledDate]= @CurDate
					,UpdatedBy = @RequestingUserId
					,CancelledBy = @RequestingUserId
				WHERE [OrgLicenseId] = @OrgLicenseId;
			
			END;
			ELSE
			BEGIN					
				-- throw the License in Log
				INSERT INTO [dbo].[OrgLicenseLog]
					([OrgLicenseId],
					[OrganizationId],
					[LicenseTypeId],
					[CreatedDate],
					[UpdatedDate],
					[NumberOfPlayers],
					--[IsPaymentUsingPPN],
					[IsDirectDeposit],
					[PaymentFrequency],
					[IsActive],
					[InactivatedDate],
					[HasIntroductoryPlan],
					[HasLifeTimeIntroductoryPlan],
					[IsTrialUsed],
					[NumberOfPlayerLicense],
					[IsEnterprise],
					[EnterpriseLicensePrice],
					[LicenseRefNo],
					[cancelledDate]
					,CreatedBy
					,UpdatedBy
					,CancelledBy)
				SELECT [OrgLicenseId],
					[OrganizationId],
					[LicenseTypeId],
					[CreatedDate],
					[UpdatedDate],
					[NumberOfPlayers],
					--[IsPaymentUsingPPN],
					[IsDirectDeposit],
					[PaymentFrequency],
					[IsActive],
					@CurDate,
					[HasIntroductoryPlan],
					[HasLifeTimeIntroductoryPlan],
					[IsTrialUsed],
					[NumberOfPlayerLicense],
					[IsEnterprise],
					[EnterpriseLicensePrice],
					[LicenseRefNo],
					@CurDate
					,CreatedBy
					,UpdatedBy
					,CancelledBy
				FROM [dbo].[OrgLicense] AS [O]
				WHERE [O].[OrgLicenseId] = @OrgLicenseId
				
				-- delete From License Bill 
				DELETE OLB 
				FROM
					OrgLicenseBill OLB
				INNER JOIN
					VWOrgLicenseWithLastBill LB
					ON LB.OrgLicenseBillId = OLB.OrgLicenseBillId
				WHERE
					LB.OrgLicenseId = @OrgLicenseId

				-- UPDATE THE LICENSE FROM INFORMATION PROVIDED
				UPDATE [OrgLicense]
				SET
					LicenseTypeId = (SELECT LicenseTypeId FROM LicenseType WHERE LookUpName = 'coachbasic')						
					,NumberOfPlayerLicense = null
					,IsPaymentUsingPPN = NULL
					,IsDirectDeposit = NULL
					,PaymentFrequency = NULL
					,IsTrialUsed = 0
					,HasIntroductoryPlan = 0
					,EnterpriseLicensePrice = NULL
					,[UpdatedDate]=@CurDate,
					[LicenseRefNo]=@NewLicenseRefNo,
					[IsActive]=1,
					[InactivatedDate]=NULL,
					[CancelledDate]=NULL
					,UpdatedBy = @RequestingUserId
					,CancelledBy = NULL
				WHERE [OrgLicenseId] = @OrgLicenseId;

			END;
			
			
			
				
			SET @MsgType ='OK' 
			SET @MsgText = 'Subscription cancelled successfully.'
			COMMIT TRANSACTION;
		END TRY
		BEGIN CATCH
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Unable to cancel subscription.'
			ROLLBACK TRANSACTION;
		END CATCH
		
	END;
	
END;