ALTER VIEW [dbo].[VWUserActiveOrg]
AS
SELECT OP.OrganizationId, OP.UserId, OP.PlayerId
FROM 
	[dbo].[OrgPlayer] OP WITH (NOLOCK)
INNER JOIN
	VWOrgUserLatestStatus VUL
	ON OP.OrganizationId = VUL.OrganizationId
	AND OP.UserId = VUL.UserId
WHERE VUL.UserStatusId NOT IN (Select StatusId FROM
ContractStatus WHERE UseFor ='userstatus' AND LookupName = 'releasedUserstatus')
AND OP.DeletedDate IS NULL
GO

