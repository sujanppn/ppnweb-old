

/*
Created by:      Manoj Kumar Shrestha
Created Date:    3-May-2017
Desc:            Update Data to [dbo].[OrgMemberShipRegistration] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)

EXEC [dbo].[sp.OrgMemberShipRegistration.Cancel]
@OrgMembershipRegistrationId = 282
,@DiscontinueFrom = '05/04/2017'
,@IsDelete = 0
,@RequestingUserId = 3
,@MsgType =	@MsgType OUTPUT
,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.OrgMemberShipRegistration.Cancel]
(
	@OrgMembershipRegistrationId INT = 0
	,@DiscontinueFrom DATETIME = ''
	,@IsDelete BIT = 0
	,@RequestingUserId INT = 0
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN

	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @CurDate DATE = GETUTCDATE(),@BillFromDate DATE , @BillToDate DATE,  @EffectiveDate DATE,  @EffectiveToDate DATE
		,@CurDateTime DATETIME = GETUTCDATE();
	SET @MsgType= 'OK'
	SET @MsgText = 'OK'
	
	-- USER WANTS TO DELETE THE Membership Registration
	IF @IsDelete = 1
	BEGIN
		IF EXISTS (SELECT 1 FROM 
						OrgMembershipBill OMB WITH (NOLOCK)
					INNER JOIN
						OrgMembershipPayment OMP WITH (NOLOCK)
						ON OMP.OrgMembershipBillId = OMB.OrgMembershipBillId
					INNER JOIN
						PaymentStatus PS WITH (NOLOCK)
						ON PS.PaymentStatusId = OMP.PaymentStatusId						
					WHERE OMB.OrgMembershipRegistrationId = @OrgMembershipRegistrationId
						AND PS.LookUpName <> 'Cancel'
							)
		BEGIN
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Not allowed to delete. Bill is paid for membership registration'
			RETURN;	
		END;
		ELSE
		BEGIN
			-- DELETE CANCELLED PAYMENT IF ANY FOR THE REGISTRATION
			DELETE  OMP FROM OrgMembershipPayment OMP
				INNER JOIN 
					OrgMembershipBill OMB
					ON OMP.OrgMembershipBillId = OMB.OrgMembershipBillId
				INNER JOIN
						PaymentStatus PS WITH (NOLOCK)
						ON PS.PaymentStatusId = OMP.PaymentStatusId						
				WHERE OMB.OrgMembershipRegistrationId = @OrgMembershipRegistrationId
				AND PS.LookUpName = 'cancel';
			
			-- DELETE BILL OF Membership Registration
			DELETE FROM OrgMembershipBill WHERE OrgMembershipRegistrationId = @OrgMembershipRegistrationId;
			
			--Delete Membership Registration 
			DELETE FROM OrgMembershipRegistration WHERE OrgMembershipRegistrationId = @OrgMembershipRegistrationId;
		END;
		
		SET @MsgType= 'OK'
		SET @MsgText = 'Successfully deleted.'
		
	
	END;
	ELSE -- WANT TO TERMINATE Membership Registration on middle of its period
	BEGIN
		IF ISNULL(@DiscontinueFrom,'') = ''
				SET @DiscontinueFrom = @CurDate
			
		SELECT @EffectiveDate = EffectiveDate, @EffectiveToDate = EffectiveToDate
		FROM
			OrgMemberShipRegistration
		WHERE
			OrgMembershipRegistrationId = @OrgMembershipRegistrationId;
						
		
		IF @DiscontinueFrom < @EffectiveDate
		BEGIN
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Discontinuity must be after member registration'
			RETURN;
		END;
			
		-- BILL IS PAID FOR MEMBERSHIP REGISTRATION 
		IF EXISTS (SELECT 1 FROM VWLatestOrgMembershipPaidBill WHERE OrgMembershipRegistrationId = @OrgMembershipRegistrationId)
		BEGIN
			/*-- last paid bill
			SELECT @BillFromDate = FromDate, @BillToDate = ToDate
			FROM 
				VWLatestOrgMembershipPaidBill 
			WHERE 
				OrgMembershipRegistrationId = OrgMembershipRegistrationId;
				
			IF @DiscontinueFrom < @BillToDate
			BEGIN
				SET @MsgType = 'ERROR'
				SET @MsgText = 'Bill is paid upto ' + CAST(@BillToDate AS VARCHAR(20))
				RETURN;
			END;*/
				
			DELETE OMB
			FROM
				OrgMembershipBill OMB
			LEFT JOIN
				OrgMembershipPayment OMP
				ON OMP.OrgMembershipBillId = OMB.OrgMembershipBillId
			WHERE
				OrgMembershipRegistrationId = @OrgMembershipRegistrationId
				AND OMB.ToDate > @DiscontinueFrom
				AND OMP.OrgMembershipPaymentId IS NULL;
			
			
			UPDATE
				[dbo].[OrgMembershipRegistration]
			SET
				CancelFrom = @DiscontinueFrom
				,CancelBy = @RequestingUserId
				,CancelledDate = @CurDateTime
			WHERE
				OrgMembershipRegistrationId = @OrgMembershipRegistrationId;
				
			SET @MsgType = 'OK'
			SET @MsgText = 'Choosen Membership registration will discontinued from '+ CONVERT(VARCHAR(20),@DiscontinueFrom,101) +' date.'
			RETURN;
		END;
			
			
			
		/*IF @DiscontinueFrom < DATEADD(Month,1,@EffectiveDate)
		BEGIN
			SET @MsgType = 'ERROR'
			SET @MsgText = 'At least one month gap expected to discontinue Registration'
			RETURN;
		END;		
		
		
		UPDATE
			[dbo].[OrgMembershipRegistration]
		SET
			EffectiveToDate = @DiscontinueFrom
		WHERE
			OrgMembershipRegistrationId = @OrgMembershipRegistrationId;
			
		SET @MsgType = 'OK'
		SET @MsgText = 'Choosen Membership registration will discontinued from '+ CONVERT(VARCHAR(20),@DiscontinueFrom,101)+' date.'*/
		
		-- DELETE CANCELLED PAYMENT IF ANY FOR THE REGISTRATION
		DELETE  OMP FROM OrgMembershipPayment OMP
			INNER JOIN 
				OrgMembershipBill OMB
				ON OMP.OrgMembershipBillId = OMB.OrgMembershipBillId
			INNER JOIN
					PaymentStatus PS WITH (NOLOCK)
					ON PS.PaymentStatusId = OMP.PaymentStatusId						
			WHERE OMB.OrgMembershipRegistrationId = @OrgMembershipRegistrationId
			AND PS.LookUpName = 'cancel';
		
		-- DELETE BILL OF Membership Registration
		DELETE FROM OrgMembershipBill WHERE OrgMembershipRegistrationId = @OrgMembershipRegistrationId;
		
		--Delete Membership Registration 
		DELETE FROM OrgMembershipRegistration WHERE OrgMembershipRegistrationId = @OrgMembershipRegistrationId;
		
			
		SET @MsgType = 'OK'
		SET @MsgText = 'Membership registration deleted.'
		RETURN;
		
	END;
	
END;
