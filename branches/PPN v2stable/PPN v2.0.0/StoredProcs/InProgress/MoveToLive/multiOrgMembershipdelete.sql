SELECT MR.OrganizationId, MR.UserId, Count(*) as cnt FROM [dbo].[OrgMembershipRegistration]  MR WITH (NOLOCK)
WHERE GETUTCDATE() BETWEEN MR.EffectiveDate AND 
    (CASE WHEN MR.CancelFrom IS NOT NULL THEN MR.CancelFrom
	   WHEN MR.AutoCancelMembership = 1 THEN MR.EffectiveToDate ELSE GETUTCDATE() END)
GROUP BY MR.OrganizationId, MR.UserId
having count(*) > 1


SELECT * FROM [OrgMembershipRegistration] MR WHERE OrganizationId = 87 and UserId = 1379
    AND GETUTCDATE() BETWEEN MR.EffectiveDate AND 
    (CASE WHEN MR.CancelFrom IS NOT NULL THEN MR.CancelFrom
	   WHEN MR.AutoCancelMembership = 1 THEN MR.EffectiveToDate ELSE GETUTCDATE() END)

SELECT * FROM OrgMembershipPaymentDtl

--DELETE  FROM OrgMembershipPayment where OrgMembershipBillId IN(SELECT OrgMembershipBillId FROM OrgMembershipBill WHERE OrgMembershipRegistrationId IN (225,285,287,301))
--DELETE FROM OrgMembershipBill WHERE OrgMembershipRegistrationId IN (225,285,287,301)
--DELETE FROM [OrgMembershipRegistration] WHERE OrgMembershipRegistrationId IN (225,285,287,301)