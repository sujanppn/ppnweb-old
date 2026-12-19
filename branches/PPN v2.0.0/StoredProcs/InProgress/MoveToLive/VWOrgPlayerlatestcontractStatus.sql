ALTER VIEW [dbo].[VWOrgPlayerlatestcontractStatus]
AS
WITH PS AS (
SELECT Row_Number() OVER (partition by OrganizationId, UserId order by ISNULL(UpdatedDate, CreatedDate) Desc) AS RowNumber,
OrgPlayerContractStatusId, OrganizationId, UserId, ContractStatusId, EffectiveDate, EffectiveToDate
,CreatedBy, CreatedDate, UpdatedBy, UpdatedDate, DeletedBy, DeletedDate, Note, ContractPrice,
OrgContractTypeId, RenewalDate, IsMonthlyPayment, PaidAmount, ContractSignedDate
FROM OrgPlayerContractStatus
WHERE 
	IsMembershipContract = 1
	AND DeletedDate IS NULL)
SELECT RowNumber,
OrgPlayerContractStatusId, OrganizationId, UserId, ContractStatusId, EffectiveDate, EffectiveToDate
,CreatedBy, CreatedDate, UpdatedBy, UpdatedDate, DeletedBy, DeletedDate, Note, ContractPrice,
OrgContractTypeId, RenewalDate, IsMonthlyPayment, PaidAmount, ContractSignedDate
FROM PS
WHERE RowNumber = 1;


GO