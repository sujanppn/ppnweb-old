/*
Created by:      Manoj Kumar Shrestha
Created Date:    29-Nov-2017
Desc:            To Get Data From [dbo].[OrgSalesAgent] 
Test: 
EXEC [dbo].[sp.OrgSalesAgent.GetDetail]
	@OrgSalesAgentId = 0
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.OrgSalesAgent.GetDetail]
(
	@OrgSalesAgentId INT 
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurDate DATETIME = GETUTCDATE();
	
	-- organization sales agent Name, OrganizationName
	SELECT
		S.SalesAgentId
		,S.OrgSalesAgentId AS OrgSalesAgentId
		,UI.FullName AS UserFullName
		,S.[OrganizationId] AS OrganizationId
		,OI.OrganizationName AS OrganizationName
		,S.[EffectiveDate] AS EffectiveDate
		,S.[EffectiveToDate] AS EffectiveToDate		
	FROM
		[dbo].[OrgSalesAgent] S  WITH(NOLOCK) 
	INNER JOIN
		dbo.SalesAgent SA
		ON SA.SalesAgentId = S.SalesAgentId
	INNER JOIN
		VW_UserProfile UI WITH (NOLOCK)
		ON UI.UserId = SA.UserId
	INNER JOIN
		OrganizationInfo  OI WITH (NOLOCK)
		ON OI.OrganizationId = S.OrganizationId
	WHERE
		S.OrgSalesAgentId = @OrgSalesAgentId;
		
	-- commission detail of organization sales agent	
	SELECT CT.Id AS CommissionTypeId
		,CT.Value AS CommissionType
		,CT.LookupName AS CommissionTypeLookupName
		,SAD.CommissionPercent AS CommissionPercent		
	FROM
		CommissionType CT
	INNER JOIN
		OrgSalesAgentDtl SAD
		ON CT.Id = SAD.CommissionTypeId
	WHERE 
		SAD.OrgSalesAgentId = @OrgSalesAgentId
	
	
END
