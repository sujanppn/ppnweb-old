
ALTER TRIGGER [dbo].[TrgOrgMembershipPayment]
ON [dbo].[OrgMembershipPayment]
AFTER  UPDATE, DELETE
AS 
BEGIN
	DECLARE @CurDate DATETIME = GETUTCDATE();
	
	IF EXISTS (SELECT 1 FROM inserted)
	BEGIN
		-- CASE OF UPDATE
		IF EXISTS(SELECT 1 FROM deleted)
		BEGIN			
			INSERT INTO OrgMembershipPaymentAudit
				(ActionType,OrgMembershipBillId,PaidBy,PaidDate,Remarks,PaidAmount, PaymentStatusId,PaymentMethodSystemName,BillingAddressId,
				VatNumber,VatBillNumber,VatAmount,CardType,CardName,CardNumber,MaskedCreditCardNumber,CardCvv2,CardExpirationMonth
				,CardExpirationYear,AuthorizationTransactionId,AuthorizationTransactionCode,AuthorizationTransactionResult,CaptureTransactionId,
				CaptureTransactionResult,PaymentGUID,IsSettled,TransactionFee,CreditCardFee,BillAmount,RefundedAmount,OrgCommission,CheckNumber,ReverseId,IsReversed
				,ReverseRemarks,NetPayAmt,CreditCardFeesByInvitee,TransactionFeesByInvitee,ChangedBy,ChangedDate)
				SELECT 'UPDATE',OrgMembershipBillId,PaidBy,PaidDate,Remarks,PaidAmount, PaymentStatusId,PaymentMethodSystemName,BillingAddressId,
				VatNumber,VatBillNumber,VatAmount,CardType,CardName,CardNumber,MaskedCreditCardNumber,CardCvv2,CardExpirationMonth
				,CardExpirationYear,AuthorizationTransactionId,AuthorizationTransactionCode,AuthorizationTransactionResult,CaptureTransactionId,
				CaptureTransactionResult,PaymentGUID,IsSettled,TransactionFee,CreditCardFee,BillAmount,RefundedAmount,OrgCommission,CheckNumber,ReverseId,IsReversed
				,ReverseRemarks,NetPayAmt,CreditCardFeesByInvitee,TransactionFeesByInvitee,NULL,@CurDate
			FROM
				deleted;		
		END;
		
	END;
	ELSE -- CASE OF DELETE
	BEGIN
		INSERT INTO OrgMembershipPaymentAudit
			(ActionType,OrgMembershipBillId,PaidBy,PaidDate,Remarks,PaidAmount, PaymentStatusId,PaymentMethodSystemName,BillingAddressId,
				VatNumber,VatBillNumber,VatAmount,CardType,CardName,CardNumber,MaskedCreditCardNumber,CardCvv2,CardExpirationMonth
				,CardExpirationYear,AuthorizationTransactionId,AuthorizationTransactionCode,AuthorizationTransactionResult,CaptureTransactionId,
				CaptureTransactionResult,PaymentGUID,IsSettled,TransactionFee,CreditCardFee,BillAmount,RefundedAmount,OrgCommission,CheckNumber,ReverseId,IsReversed
				,ReverseRemarks,NetPayAmt,CreditCardFeesByInvitee,TransactionFeesByInvitee,ChangedBy,ChangedDate)
			SELECT 'DELETE',OrgMembershipBillId,PaidBy,PaidDate,Remarks,PaidAmount, PaymentStatusId,PaymentMethodSystemName,BillingAddressId,
				VatNumber,VatBillNumber,VatAmount,CardType,CardName,CardNumber,MaskedCreditCardNumber,CardCvv2,CardExpirationMonth
				,CardExpirationYear,AuthorizationTransactionId,AuthorizationTransactionCode,AuthorizationTransactionResult,CaptureTransactionId,
				CaptureTransactionResult,PaymentGUID,IsSettled,TransactionFee,CreditCardFee,BillAmount,RefundedAmount,OrgCommission,CheckNumber,ReverseId,IsReversed
				,ReverseRemarks,NetPayAmt,CreditCardFeesByInvitee,TransactionFeesByInvitee,NULL,@CurDate
		FROM deleted;
	END;

END;