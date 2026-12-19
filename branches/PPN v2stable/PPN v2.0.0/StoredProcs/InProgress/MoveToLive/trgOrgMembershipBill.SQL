--SELECT BillNumber,OrgMembershipRegistrationId,FromDate,ToDate,MembershipFee,DiscountAmt,TaxAmt,TotalAmt,
	--			PaymentStatusId,Remarks,CreatedDate,IsNotified,AutoPaymentTries,PaymentTriesOn,BillDueDate,InstallmentNo,TransactionFee,CreditCardFee 
	--			INTO OrgMembershipBillAudit FROM OrgMembershipBill WHERE 1 = 0

--ALTER TABLE OrgMembershipBillAudit ADD  OrgMembershipBillId INT,ActionType VARCHAR(20), ChangedBy INT, ChangedDate DATETIME;
--ALTER TABLE OrgMembershipBillAudit ADD Session_Host_Name VARCHAR(500), Session_Program_Name VARCHAR(500), Client_net_address varchar(60)

-- PaymentTriesOn Field extra on LIVE DB

CREATE TRIGGER [dbo].[trgOrgMembershipBill]
ON [dbo].OrgMembershipBill
AFTER INSERT, UPDATE, DELETE
AS 
BEGIN
	DECLARE @CurDate DATETIME = GETUTCDATE();
	IF EXISTS (SELECT 1 FROM inserted)
	BEGIN
		-- CASE OF UPDATE
		IF EXISTS(SELECT 1 FROM deleted)
		BEGIN			
			INSERT INTO OrgMembershipBillAudit
				(ActionType,OrgMembershipBillId,BillNumber,OrgMembershipRegistrationId,FromDate,ToDate,MembershipFee,DiscountAmt,TaxAmt,TotalAmt,
				PaymentStatusId,Remarks,CreatedDate,IsNotified,AutoPaymentTries,PaymentTriesOn,BillDueDate,InstallmentNo,TransactionFee,CreditCardFee,
				ChangedBy,ChangedDate)
				SELECT 'UPDATE',OrgMembershipBillId,BillNumber,OrgMembershipRegistrationId,FromDate,ToDate,MembershipFee,DiscountAmt,TaxAmt,TotalAmt,
				PaymentStatusId,Remarks,CreatedDate,IsNotified,AutoPaymentTries,PaymentTriesOn,BillDueDate,InstallmentNo,TransactionFee,CreditCardFee,
				NULL,@CurDate
			FROM
				deleted;		
		END;
		
	END;
	ELSE -- CASE OF DELETE
	BEGIN
		INSERT INTO OrgMembershipBillAudit
			(ActionType,OrgMembershipBillId,BillNumber,OrgMembershipRegistrationId,FromDate,ToDate,MembershipFee,DiscountAmt,TaxAmt,TotalAmt,
				PaymentStatusId,Remarks,CreatedDate,IsNotified,AutoPaymentTries,PaymentTriesOn,BillDueDate,InstallmentNo,TransactionFee,CreditCardFee,
				ChangedBy,ChangedDate)
				SELECT 'DELETE',OrgMembershipBillId,BillNumber,OrgMembershipRegistrationId,FromDate,ToDate,MembershipFee,DiscountAmt,TaxAmt,TotalAmt,
				PaymentStatusId,Remarks,CreatedDate,IsNotified,AutoPaymentTries,PaymentTriesOn,BillDueDate,InstallmentNo,TransactionFee,CreditCardFee,
				NULL,@CurDate
		FROM deleted;
	END;

END;
