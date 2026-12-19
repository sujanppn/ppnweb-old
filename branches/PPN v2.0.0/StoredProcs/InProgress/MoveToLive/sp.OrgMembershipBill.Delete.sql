
/*THIS PROCEDURE IS USED TO delete pending Org membership bill
@Created By: Manoj Kumar Shrestha
Created Date: 17-Mar-2017
Test: 
DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)  
EXEC  [dbo].[sp.OrgMembershipBill.Delete] 
	@OrgMembershipBillId	= 1
	,@RequestingUserId	= 3
	,@MsgType =	@MsgType OUTPUT
	,@MsgText =	@MsgText OUTPUT	

SELECT @MsgType, @MsgText
*/

/*
Updated By: Manoj Kumar Shrestha
Change Log Date: 25-Feb-2019
Desc: allow delete the bill with is peding in payment or cancelled payment
*/

ALTER PROCEDURE [dbo].[sp.OrgMembershipBill.Delete]
(
	@OrgMembershipBillId	INT
	,@RequestingUserId	INT = NULL
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT	
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @OrgMembershipRegistrationId INT, @CurDate DATE = GETUTCDATE();
	
	SELECT @OrgMembershipRegistrationId = OrgMembershipRegistrationId
	FROM
		OrgMembershipBill
	WHERE	
		OrgMembershipBillId = @OrgMembershipBillId;
		
	
	-- IF BILL NOT EXISTS 
	IF NOT EXISTS (SELECT 1 FROM [dbo].[OrgMembershipBill]
					WHERE OrgMembershipBillId = @OrgMembershipBillId)
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = ' OrgMembership bill not found';
		RETURN;
	END;
	
	--=== IF BILL IS PAID NOT ALLOWED TO DELETE
	IF  EXISTS (SELECT 1 FROM [dbo].[OrgMembershipBill] OMB
					INNER JOIN [dbo].[OrgMembershipPayment] OMP
						ON OMP.OrgMembershipBillId = OMB.OrgMembershipBillId
					INNER JOIN
						PaymentStatus PS
						ON PS.PaymentStatusId = OMP.PaymentStatusId
					WHERE 
						omb.OrgMembershipBillId = @OrgMembershipBillId
						--AND OMP.PaymentMethodSystemName = 'CreditCard'
						AND PS.LookupName IN ('Pending','Cancel')
					)
	BEGIN
		-- delete pending  payments
		DELETE OMP FROM OrgMembershipPayment OMP
		INNER JOIN
			PaymentStatus PS
			ON PS.PaymentStatusId = OMP.PaymentStatusId
		WHERE OMP.OrgMembershipBillId = @OrgMembershipBillId
		--AND OMP.PaymentMethodSystemName = 'CreditCard'
		AND PS.LookupName IN ('Pending','Cancel');
		
		
			
		-- delete bills
		DELETE FROM [dbo].[OrgMembershipBill]
		WHERE
			OrgMembershipBillId = @OrgMembershipBillId;		
	END;
	
	--=== cash payment case
	/*ELSE IF  EXISTS (SELECT 1 FROM [dbo].[OrgMembershipBill] OMB
					INNER JOIN [dbo].[OrgMembershipPayment] OMP
						ON OMP.OrgMembershipBillId = OMB.OrgMembershipBillId
					INNER JOIN
						PaymentStatus PS
						ON PS.PaymentStatusId = OMP.PaymentStatusId
					WHERE 
						omb.OrgMembershipBillId = @OrgMembershipBillId
						AND OMP.PaymentMethodSystemName = 'cashcheck'
						AND PS.LookupName = 'Cancel'
					)
	BEGIN
		-- delete pending  payments
		DELETE OMP FROM OrgMembershipPayment OMP
		INNER JOIN
			PaymentStatus PS
			ON PS.PaymentStatusId = OMP.PaymentStatusId
		WHERE OMP.OrgMembershipBillId = @OrgMembershipBillId
		AND OMP.PaymentMethodSystemName = 'cashcheck'
		AND PS.LookupName = 'Cancel'
			
		-- delete bills
		DELETE FROM [dbo].[OrgMembershipBill]
		WHERE
			OrgMembershipBillId = @OrgMembershipBillId;		
	END;*/
	ELSE IF EXISTS (SELECT 1 FROM [dbo].[OrgMembershipBill] OMB
					LEFT JOIN [dbo].[OrgMembershipPayment] OMP
						ON OMP.OrgMembershipBillId = OMB.OrgMembershipBillId
					WHERE 
						OMP.OrgMembershipPaymentId IS NULL)
	BEGIN
		-- only pending bills are allowed to delete
		DELETE FROM [dbo].[OrgMembershipBill]
		WHERE
			OrgMembershipBillId = @OrgMembershipBillId;
	END;
	ELSE
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = ' OrgMembership bill record is in payment table. Please check it first';
		RETURN;
	END;
				
	SET @MsgType = 'OK'
	SET @MsgText = 'OK'
	
END;