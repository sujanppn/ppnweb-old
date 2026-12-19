--DROP TABLE OrgMembershipRegistrationAudit

--SELECT OrganizationId,UserId,OrgMembershipFeeCategoryId,MembershipTypeId,EffectiveDate,EffectiveToDate,MembershipFee,
--	DiscountAmt,TaxAmt,TotalAmt,CreatedBy,CreatedDate,SubscriptionTransactionId,EnableRecurring,AutoCancelMembership,CancelBy,CancelledDate,CancelFrom,
--	NumberOfInstallment,TransactionFee,CreditCardFee,TCandCCPaidByPlayer INTO OrgMembershipRegistrationAudit FROM OrgMembershipRegistration  WHERE 1 = 0

--ALTER TABLE OrgMembershipRegistrationAudit ADD OrgMembershipRegistrationId INT, ActionType VARCHAR(20), ChangedBy INT, ChangedDate DATETIME;

CREATE TRIGGER [dbo].[trgOrgMembershipRegistration]
ON [dbo].[OrgMembershipRegistration]
AFTER INSERT, UPDATE, DELETE
AS 
BEGIN
	DECLARE @CurDate DATETIME = GETUTCDATE();
	IF EXISTS (SELECT 1 FROM inserted)
	BEGIN
		-- CASE OF UPDATE
		IF EXISTS(SELECT 1 FROM deleted)
		BEGIN			
			INSERT INTO OrgMembershipRegistrationAudit
				(ActionType,OrgMembershipRegistrationId,OrganizationId,UserId,OrgMembershipFeeCategoryId,MembershipTypeId,EffectiveDate,EffectiveToDate,MembershipFee,
				DiscountAmt,TaxAmt,TotalAmt,CreatedBy,CreatedDate,SubscriptionTransactionId,EnableRecurring,AutoCancelMembership,CancelBy,CancelledDate,CancelFrom,
				NumberOfInstallment,TransactionFee,CreditCardFee,TCandCCPaidByPlayer,ChangedBy,ChangedDate)
				SELECT 'UPDATE',OrgMembershipRegistrationId,OrganizationId,UserId,OrgMembershipFeeCategoryId,MembershipTypeId,EffectiveDate,EffectiveToDate,MembershipFee,
				DiscountAmt,TaxAmt,TotalAmt,CreatedBy,CreatedDate,SubscriptionTransactionId,EnableRecurring,AutoCancelMembership,CancelBy,CancelledDate,CancelFrom,
				NumberOfInstallment,TransactionFee,CreditCardFee,TCandCCPaidByPlayer,NULL,@CurDate
			FROM
				deleted;		
		END;
		
	END;
	ELSE -- CASE OF DELETE
	BEGIN
		INSERT INTO OrgMembershipRegistrationAudit
			(ActionType,OrgMembershipRegistrationId,OrganizationId,UserId,OrgMembershipFeeCategoryId,MembershipTypeId,EffectiveDate,EffectiveToDate,MembershipFee,
				DiscountAmt,TaxAmt,TotalAmt,CreatedBy,CreatedDate,SubscriptionTransactionId,EnableRecurring,AutoCancelMembership,CancelBy,CancelledDate,CancelFrom,
				NumberOfInstallment,TransactionFee,CreditCardFee,TCandCCPaidByPlayer,ChangedBy,ChangedDate)
		SELECT 'DELETE',OrgMembershipRegistrationId,OrganizationId,UserId,OrgMembershipFeeCategoryId,MembershipTypeId,EffectiveDate,EffectiveToDate,MembershipFee,
				DiscountAmt,TaxAmt,TotalAmt,CreatedBy,CreatedDate,SubscriptionTransactionId,EnableRecurring,AutoCancelMembership,CancelBy,CancelledDate,CancelFrom,
				NumberOfInstallment,TransactionFee,CreditCardFee,TCandCCPaidByPlayer,NULL,@CurDate
		FROM deleted;
	END;

END;
