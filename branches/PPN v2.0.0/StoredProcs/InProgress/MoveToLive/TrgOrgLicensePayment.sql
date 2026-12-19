
ALTER TRIGGER [dbo].[TrgOrgLicensePayment]
ON [dbo].[OrgLicensePayment]
AFTER INSERT, UPDATE, DELETE
AS 
BEGIN
	DECLARE @CurDate DATETIME = GETUTCDATE();
	
	IF EXISTS (SELECT 1 FROM inserted)
	BEGIN
		-- CASE OF UPDATE
		IF EXISTS(SELECT 1 FROM deleted)
		BEGIN			
			INSERT INTO OrgLicensePaymentAudit
				(ActionType,OrgLicensepaymentId, OrganizationId, BillTotal, PaymentStatusId,PaymentMethodSystemName,BillingAddressId,
				VatNumber,VatBillNumber,TaxAmount,DiscountAmt,CardType,CardName,CardNumber,MaskedCreditCardNumber,CardCvv2,CardExpirationMonth
				,CardExpirationYear,AuthorizationTransactionId,AuthorizationTransactionCode,AuthorizationTransactionResult,CaptureTransactionId,
				CaptureTransactionResult,PaymentGUID,TransactionFee,CreditCardFee,CheckOutPrice,PaidBy,PaidDate,Remarks,ReverseId,IsReversed
				,ReverseRemarks,ChangedBy,ChangedDate)
				SELECT 'UPDATE',OrgLicensepaymentId, OrganizationId, BillTotal, PaymentStatusId,PaymentMethodSystemName,BillingAddressId,
				VatNumber,VatBillNumber,TaxAmount,DiscountAmt,CardType,CardName,CardNumber,MaskedCreditCardNumber,CardCvv2,CardExpirationMonth
				,CardExpirationYear,AuthorizationTransactionId,AuthorizationTransactionCode,AuthorizationTransactionResult,CaptureTransactionId,
				CaptureTransactionResult,PaymentGUID,TransactionFee,CreditCardFee,CheckOutPrice,PaidBy,PaidDate,Remarks,ReverseId,IsReversed
				,ReverseRemarks,NULL,@CurDate
			FROM
				deleted;		
		END;
		
	END;
	ELSE -- CASE OF DELETE
	BEGIN
		INSERT INTO OrgLicensePaymentAudit
			(ActionType,OrgLicensepaymentId, OrganizationId, BillTotal, PaymentStatusId,PaymentMethodSystemName,BillingAddressId,
				VatNumber,VatBillNumber,TaxAmount,DiscountAmt,CardType,CardName,CardNumber,MaskedCreditCardNumber,CardCvv2,CardExpirationMonth
				,CardExpirationYear,AuthorizationTransactionId,AuthorizationTransactionCode,AuthorizationTransactionResult,CaptureTransactionId,
				CaptureTransactionResult,PaymentGUID,TransactionFee,CreditCardFee,CheckOutPrice,PaidBy,PaidDate,Remarks,ReverseId,IsReversed
				,ReverseRemarks,ChangedBy,ChangedDate)
			SELECT 'DELETE',OrgLicensepaymentId, OrganizationId, BillTotal, PaymentStatusId,PaymentMethodSystemName,BillingAddressId,
				VatNumber,VatBillNumber,TaxAmount,DiscountAmt,CardType,CardName,CardNumber,MaskedCreditCardNumber,CardCvv2,CardExpirationMonth
				,CardExpirationYear,AuthorizationTransactionId,AuthorizationTransactionCode,AuthorizationTransactionResult,CaptureTransactionId,
				CaptureTransactionResult,PaymentGUID,TransactionFee,CreditCardFee,CheckOutPrice,PaidBy,PaidDate,Remarks,ReverseId,IsReversed
				,ReverseRemarks,NULL,@CurDate
		FROM deleted;
	END;

END;