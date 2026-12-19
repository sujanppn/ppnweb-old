
ALTER TRIGGER [dbo].[TrgOrgMembershipPaymentDtl]
ON [dbo].[OrgMembershipPaymentDtl]
AFTER UPDATE, DELETE
AS 
BEGIN
	DECLARE @CurDate DATETIME = GETUTCDATE();
	
	IF EXISTS (SELECT 1 FROM inserted)
	BEGIN
		-- CASE OF UPDATE
		IF EXISTS(SELECT 1 FROM deleted)
		BEGIN			
			INSERT INTO OrgMembershipPaymentDtlAudit
				(ActionType,OrgMembershipPaymentDtlId,OrgMembershipPaymentId,OrgMembershipBillId  ,ChangedBy,ChangedDate)
				SELECT 'UPDATE',OrgMembershipPaymentDtlId,OrgMembershipPaymentId,OrgMembershipBillId,NULL,@CurDate
			FROM
				deleted;		
		END;
		
	END;
	ELSE -- CASE OF DELETE
	BEGIN
		INSERT INTO OrgMembershipPaymentDtlAudit
			(ActionType,OrgMembershipPaymentDtlId,OrgMembershipPaymentId,OrgMembershipBillId,ChangedBy,ChangedDate)
			SELECT 'DELETE',OrgMembershipPaymentDtlId,OrgMembershipPaymentId,OrgMembershipBillId,NULL,@CurDate
		FROM deleted;
	END;

END;