--============= 29-Mar-2017 ==============
CREATE TRIGGER trgEventPayment
ON EventPayment
AFTER INSERT, UPDATE, DELETE
AS 
BEGIN
	DECLARE @CurDate DATETIME = GETUTCDATE();
	IF EXISTS (SELECT 1 FROM inserted)
	BEGIN
		-- CASE OF UPDATE
		IF EXISTS(SELECT 1 FROM deleted)
		BEGIN			
			INSERT INTO EventPaymentAudit
				(ActionType,EventPaymentId,EventMetaId,EventFee,PaidDate,PaidBy,Remarks,PaymentStatusId,PaymentMethodSystemName
				,BillingAddressId,VatNumber,VatBillNumber,VatAmount,DiscountAmt,CardType,CardName,CardNumber,MaskedCreditCardNumber
				,CardCvv2,CardExpirationMonth,CardExpirationYear,AuthorizationTransactionId,AuthorizationTransactionCode
				,AuthorizationTransactionResult,CaptureTransactionId,CaptureTransactionResult,PaymentGUID,TransactionFee
				,CreditCardFee,CheckOutPrice,NetPayAmt,OrgCommission,CreditCardFeesByInvitee,TransactionFeesByInvitee,RefundedAmount
				,ChequeNumber,DiscountAmount,IsGroupPayment,IsSettled,ChangedBy,ChangedDate)
				SELECT 'UPDATE',EventPaymentId,EventMetaId,EventFee,PaidDate,PaidBy,Remarks,PaymentStatusId,PaymentMethodSystemName
				,BillingAddressId,VatNumber,VatBillNumber,VatAmount,DiscountAmt,CardType,CardName,CardNumber,MaskedCreditCardNumber
				,CardCvv2,CardExpirationMonth,CardExpirationYear,AuthorizationTransactionId,AuthorizationTransactionCode
				,AuthorizationTransactionResult,CaptureTransactionId,CaptureTransactionResult,PaymentGUID,TransactionFee
				,CreditCardFee,CheckOutPrice,NetPayAmt,OrgCommission,CreditCardFeesByInvitee,TransactionFeesByInvitee,RefundedAmount
				,ChequeNumber,DiscountAmount,IsGroupPayment,IsSettled,NULL,@CurDate
			FROM
				deleted;		
		END;
		/*ELSE -- CASE OF INSERT
		BEGIN 
			INSERT INTO EventPaymentAudit
				(ActionType,EventPaymentId,EventMetaId,EventFee,PaidDate,PaidBy,Remarks,PaymentStatusId,PaymentMethodSystemName
				,BillingAddressId,VatNumber,VatBillNumber,VatAmount,DiscountAmt,CardType,CardName,CardNumber,MaskedCreditCardNumber
				,CardCvv2,CardExpirationMonth,CardExpirationYear,AuthorizationTransactionId,AuthorizationTransactionCode
				,AuthorizationTransactionResult,CaptureTransactionId,CaptureTransactionResult,PaymentGUID,TransactionFee
				,CreditCardFee,CheckOutPrice,NetPayAmt,OrgCommission,CreditCardFeesByInvitee,TransactionFeesByInvitee,RefundedAmount
				,ChequeNumber,DiscountAmount,IsGroupPayment,IsSettled,ChangedBy,ChangedDate)
				SELECT 'INSERT',EventPaymentId,EventMetaId,EventFee,PaidDate,PaidBy,Remarks,PaymentStatusId,PaymentMethodSystemName
				,BillingAddressId,VatNumber,VatBillNumber,VatAmount,DiscountAmt,CardType,CardName,CardNumber,MaskedCreditCardNumber
				,CardCvv2,CardExpirationMonth,CardExpirationYear,AuthorizationTransactionId,AuthorizationTransactionCode
				,AuthorizationTransactionResult,CaptureTransactionId,CaptureTransactionResult,PaymentGUID,TransactionFee
				,CreditCardFee,CheckOutPrice,NetPayAmt,OrgCommission,CreditCardFeesByInvitee,TransactionFeesByInvitee,RefundedAmount
				,ChequeNumber,DiscountAmount,IsGroupPayment,IsSettled,NULL,@CurDate
			FROM inserted;
		END;*/
	END;
	ELSE -- CASE OF DELETE
	BEGIN
		INSERT INTO EventPaymentAudit
			(ActionType,EventPaymentId,EventMetaId,EventFee,PaidDate,PaidBy,Remarks,PaymentStatusId,PaymentMethodSystemName
			,BillingAddressId,VatNumber,VatBillNumber,VatAmount,DiscountAmt,CardType,CardName,CardNumber,MaskedCreditCardNumber
			,CardCvv2,CardExpirationMonth,CardExpirationYear,AuthorizationTransactionId,AuthorizationTransactionCode
			,AuthorizationTransactionResult,CaptureTransactionId,CaptureTransactionResult,PaymentGUID,TransactionFee
			,CreditCardFee,CheckOutPrice,NetPayAmt,OrgCommission,CreditCardFeesByInvitee,TransactionFeesByInvitee,RefundedAmount
			,ChequeNumber,DiscountAmount,IsGroupPayment,IsSettled,ChangedBy,ChangedDate)
			SELECT 'INSERT',EventPaymentId,EventMetaId,EventFee,PaidDate,PaidBy,Remarks,PaymentStatusId,PaymentMethodSystemName
			,BillingAddressId,VatNumber,VatBillNumber,VatAmount,DiscountAmt,CardType,CardName,CardNumber,MaskedCreditCardNumber
			,CardCvv2,CardExpirationMonth,CardExpirationYear,AuthorizationTransactionId,AuthorizationTransactionCode
			,AuthorizationTransactionResult,CaptureTransactionId,CaptureTransactionResult,PaymentGUID,TransactionFee
			,CreditCardFee,CheckOutPrice,NetPayAmt,OrgCommission,CreditCardFeesByInvitee,TransactionFeesByInvitee,RefundedAmount
			,ChequeNumber,DiscountAmount,IsGroupPayment,IsSettled,NULL,@CurDate
		FROM deleted;
	END;

END;

--============= 30-Mar-2017 ==============
--===== TRIGGER FOR EventPaymentDtl
CREATE TRIGGER trgEventPaymentDtl
ON EventPaymentDtl
AFTER INSERT, UPDATE, DELETE
AS 
BEGIN
	DECLARE @CurDate DATETIME = GETUTCDATE();
	IF EXISTS (SELECT 1 FROM inserted)
	BEGIN
		-- CASE OF UPDATE
		IF EXISTS(SELECT 1 FROM deleted)
		BEGIN			
			INSERT INTO EventPaymentDtlAudit
				(ActionType,EventPaymentDtlId,EventPaymentId,EventMetaId,EventFee,ChangedBy,ChangedDate)
				SELECT 'UPDATE',EventPaymentDtlId,EventPaymentId,EventMetaId,EventFee,NULL,@CurDate
			FROM
				deleted;		
		END;
		/*ELSE -- CASE OF INSERT
		BEGIN 
			INSERT INTO EventPaymentDtlAudit
				(ActionType,EventPaymentDtlId,EventPaymentId,EventMetaId,EventFee,ChangedBy,ChangedDate)
				SELECT 'INSERT',EventPaymentDtlId,EventPaymentId,EventMetaId,EventFee,NULL,@CurDate
			FROM inserted;
		END;*/
	END;
	ELSE -- CASE OF DELETE
	BEGIN
		INSERT INTO EventPaymentDtlAudit
			(ActionType,EventPaymentDtlId,EventPaymentId,EventMetaId,EventFee,ChangedBy,ChangedDate)
			SELECT 'INSERT',EventPaymentDtlId,EventPaymentId,EventMetaId,EventFee,NULL,@CurDate
		FROM deleted;
	END;

END;

--===== TRIGGER FOR OrgPayment
CREATE TRIGGER trgOrgPayment
ON OrgPayment
AFTER INSERT, UPDATE, DELETE
AS 
BEGIN
	DECLARE @CurDate DATETIME = GETUTCDATE();
	IF EXISTS (SELECT 1 FROM inserted)
	BEGIN
		-- CASE OF UPDATE
		IF EXISTS(SELECT 1 FROM deleted)
		BEGIN			
			INSERT INTO OrgPaymentAudit
				(ActionType,OrgPaymentId,OrganizationId,Amount,ReferenceFile,ReferenceFileCode,CreatedDate,CreatedBy,
				PaidDate,PaidBy,ApprovedBy,ApprovedDate,PaymentType,TransactionNo,BankName,AccountName,BankBranchAddress
				,AccountNumber,PaymentStatusId,RefundedAmount,ChangedBy,ChangedDate)
				SELECT 'UPDATE',OrgPaymentId,OrganizationId,Amount,ReferenceFile,ReferenceFileCode,CreatedDate,CreatedBy,
				PaidDate,PaidBy,ApprovedBy,ApprovedDate,PaymentType,TransactionNo,BankName,AccountName,BankBranchAddress
				,AccountNumber,PaymentStatusId,RefundedAmount,NULL,@CurDate
			FROM
				deleted;		
		END;
		/*ELSE -- CASE OF INSERT
		BEGIN 
			INSERT INTO OrgPaymentAudit
				(ActionType,OrgPaymentId,OrganizationId,Amount,ReferenceFile,ReferenceFileCode,CreatedDate,CreatedBy,
				PaidDate,PaidBy,ApprovedBy,ApprovedDate,PaymentType,TransactionNo,BankName,AccountName,BankBranchAddress
				,AccountNumber,PaymentStatusId,RefundedAmount,ChangedBy,ChangedDate)
				SELECT 'INSERT',OrgPaymentId,OrganizationId,Amount,ReferenceFile,ReferenceFileCode,CreatedDate,CreatedBy,
				PaidDate,PaidBy,ApprovedBy,ApprovedDate,PaymentType,TransactionNo,BankName,AccountName,BankBranchAddress
				,AccountNumber,PaymentStatusId,RefundedAmount,NULL,@CurDate
			FROM inserted;
		END;*/
	END;
	ELSE -- CASE OF DELETE
	BEGIN
		INSERT INTO OrgPaymentAudit
			(ActionType,OrgPaymentId,OrganizationId,Amount,ReferenceFile,ReferenceFileCode,CreatedDate,CreatedBy,
				PaidDate,PaidBy,ApprovedBy,ApprovedDate,PaymentType,TransactionNo,BankName,AccountName,BankBranchAddress
				,AccountNumber,PaymentStatusId,RefundedAmount,ChangedBy,ChangedDate)
			SELECT 'INSERT',OrgPaymentId,OrganizationId,Amount,ReferenceFile,ReferenceFileCode,CreatedDate,CreatedBy,
				PaidDate,PaidBy,ApprovedBy,ApprovedDate,PaymentType,TransactionNo,BankName,AccountName,BankBranchAddress
				,AccountNumber,PaymentStatusId,RefundedAmount,NULL,@CurDate
		FROM deleted;
	END;

END;

--===== TRIGGER FOR OrgPaymentDtl
CREATE TRIGGER trgOrgPaymentDtl
ON OrgPaymentDtl
AFTER INSERT, UPDATE, DELETE
AS 
BEGIN
	DECLARE @CurDate DATETIME = GETUTCDATE();
	IF EXISTS (SELECT 1 FROM inserted)
	BEGIN
		-- CASE OF UPDATE
		IF EXISTS(SELECT 1 FROM deleted)
		BEGIN			
			INSERT INTO OrgPaymentDtlAudit
				(ActionType,OrgPaymentDtlId,OrgPaymentId,EventPaymentId,PaidAmount,ChangedBy,ChangedDate)
				SELECT 'UPDATE',OrgPaymentDtlId,OrgPaymentId,EventPaymentId,PaidAmount,NULL,@CurDate
			FROM
				deleted;		
		END;
		/*ELSE -- CASE OF INSERT
		BEGIN 
			INSERT INTO OrgPaymentDtlAudit
				(ActionType,OrgPaymentDtlId,OrgPaymentId,EventPaymentId,PaidAmount,ChangedBy,ChangedDate)
				SELECT 'INSERT',OrgPaymentDtlId,OrgPaymentId,EventPaymentId,PaidAmount,NULL,@CurDate
			FROM inserted;
		END;*/
	END;
	ELSE -- CASE OF DELETE
	BEGIN
		INSERT INTO OrgPaymentDtlAudit
			(ActionType,OrgPaymentDtlId,OrgPaymentId,EventPaymentId,PaidAmount,ChangedBy,ChangedDate)
			SELECT 'INSERT',OrgPaymentDtlId,OrgPaymentId,EventPaymentId,PaidAmount,NULL,@CurDate
		FROM deleted;
	END;

END;