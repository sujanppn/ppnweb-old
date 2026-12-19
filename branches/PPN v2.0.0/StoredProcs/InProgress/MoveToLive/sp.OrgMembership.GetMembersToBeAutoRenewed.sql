
-- =============================================
-- Author:		Amrit Nepal
-- Create date: 2019-08-06
-- Description:	To get Membership Registration Details of players whose Membership is going to end within next 5 days and needs to be auto renewed
-- =============================================
ALTER PROCEDURE [dbo].[sp.OrgMembership.GetMembersToBeAutoRenewed]
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;

    SELECT OMR.OrgMembershipRegistrationId, OMR.OrgMembershipFeeCategoryId, OMR.EffectiveToDate, OMR.AutoCancelMembership, LOWER(MT.MembershipTypeName) AS MembershipTypeName, OMR.CancelFrom 
	FROM OrgMembershipRegistration OMR
		INNER JOIN MembershipType MT 
			ON MT.MembershipTypeId= OMR.MembershipTypeId
		INNER JOIN OrgMembershipFeeCategory OMF
			ON OMF.OrgMembershipFeeCategoryId = OMR.OrgMembershipFeeCategoryId
		WHERE EffectiveToDate BETWEEN GETUTCDATE() and  DATEADD(day,5,GETDATE()) And AutoCancelMembership <>1
			AND (CancelFrom IS NULL OR ((CancelFrom NOT BETWEEN GETUTCDATE() and  EffectiveToDate) AND CancelFrom > GETUTCDATE()))
			AND OMF.IsActive =1
	
END
