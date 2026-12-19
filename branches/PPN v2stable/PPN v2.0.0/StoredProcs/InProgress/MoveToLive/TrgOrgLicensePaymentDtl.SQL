
ALTER TRIGGER [dbo].[TrgOrgLicensePaymentDtl]
ON [dbo].[OrgLicensePaymentDtl]
AFTER INSERT, UPDATE, DELETE
AS 
BEGIN
	DECLARE @CurDate DATETIME = GETUTCDATE();
	
	IF EXISTS (SELECT 1 FROM inserted)
	BEGIN
		-- CASE OF UPDATE
		IF EXISTS(SELECT 1 FROM deleted)
		BEGIN			
			INSERT INTO OrgLicensePaymentDtlAudit
				(ActionType,OrgLicensePaymentDtlId, OrgLicensePaymentId, OrgLicenseBillId, BillAmount, RefundedAmount, 
				RefundRemarks,RefundedBy, RefundedDate ,ChangedBy,ChangedDate)
				SELECT 'UPDATE',OrgLicensePaymentDtlId, OrgLicensePaymentId, OrgLicenseBillId, BillAmount, RefundedAmount, 
				RefundRemarks,RefundedBy, RefundedDate,NULL,@CurDate
			FROM
				deleted;		
		END;
		
	END;
	ELSE -- CASE OF DELETE
	BEGIN
		INSERT INTO OrgLicensePaymentDtlAudit
			(ActionType,OrgLicensePaymentDtlId, OrgLicensePaymentId, OrgLicenseBillId, BillAmount, RefundedAmount, 
				RefundRemarks,RefundedBy, RefundedDate,ChangedBy,ChangedDate)
			SELECT 'DELETE',OrgLicensePaymentDtlId, OrgLicensePaymentId, OrgLicenseBillId, BillAmount, RefundedAmount, 
				RefundRemarks,RefundedBy, RefundedDate,NULL,@CurDate
		FROM deleted;
	END;

END;