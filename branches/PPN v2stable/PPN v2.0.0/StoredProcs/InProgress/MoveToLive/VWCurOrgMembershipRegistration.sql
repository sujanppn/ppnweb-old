
GO

/****** Object:  View [dbo].[VWCurOrgMembershipRegistration]    Script Date: 8/24/2017 5:33:35 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



ALTER VIEW  [dbo].[VWCurOrgMembershipRegistration] AS
WITH Tmp_OMR AS
(SELECT ROW_NUMBER() OVER (PARTITION BY OrganizationId, UserId ORDER BY EffectiveDate) AS RowNumber
	,OrgMembershipRegistrationId, OrganizationId, UserId, OrgMembershipFeeCategoryId, MembershipTypeId
, EffectiveDate, EffectiveToDate, MembershipFee, DiscountAmt,TaxAmt, TotalAmt, CreatedBy, CreatedDate
, SubscriptionTransactionId, EnableRecurring, AutoCancelMembership, CancelBy, CancelledDate, CancelFrom	 
FROM
	OrgMembershipRegistration  WITH (NOLOCK)
WHERE
	CAST(GETUTCDATE() AS DATE) BETWEEN EffectiveDate AND 
				(CASE 
					WHEN CancelFrom IS NOT NULL THEN CancelFrom
					WHEN AutoCancelMembership = 1 THEN EffectiveToDate
					ELSE GETUTCDATE() END)
)
SELECT * FROM Tmp_OMR
WHERE
	RowNumber = 1
GO


