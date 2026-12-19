
--select * from UserInfo where UserId=1106

/* THIS PROCEDURE IS USED TO FETCH ORGANIZATION SEASON TEAM SELECT MODEL
@Created By: Sunil
Created Date: 03-March-20015 

Test: 
EXEC [dbo].[sp.Organization.GetByUserIdAddressList]

	@UserId  = 1106
	
@Updated By :
Updated Date :
Changed Remarks :
*/

ALTER PROCEDURE [dbo].[sp.Organization.GetByUserIdAddressList]
(
	@UserId INT
)
AS 

BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	(
	SELECT 
		--OP.PlayerId AS RootId
		O.OrganizationId  AS Id
		,O.OrganizationName AS Value
		,A.City AS City
		,A.Address1 AS Street
		--,'Player' AS OtherType
	FROM 
		[dbo].[OrganizationInfo] O WITH(NOLOCK)
	INNER JOIN 
		[dbo].[OrgPlayer] OP WITH(NOLOCK) ON OP.OrganizationId = O.OrganizationId
	INNER JOIN
		VWOrgUserLatestStatus VUL
		ON OP.OrganizationId = VUL.OrganizationId
		AND OP.UserId = VUL.UserId
	INNER JOIN 
		ContractStatus CS 
		ON VUL.UserStatusId = CS.StatusId 
		AND CS.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[Address] A 
		ON A.OrganizationId = O.OrganizationId 
		AND AddressType IS NULL 
		AND A.DeletedDate IS NULL	
	WHERE 
		O.DeletedDate IS NULL
		AND OP.DeletedDate IS NULL
		AND OP.UserId = @UserId
		AND CS.LookupName = 'activeUserstatus'
		--AND @CurDate BETWEEN VLS.EffectiveDate AND EffectiveToDate
				
			
	)
	UNION 
	(
	SELECT 
		--OC.CoachId AS RootId
		O.OrganizationId  AS Id
		,O.OrganizationName AS Value
		,A.City AS City
		,A.Address1 AS Street
		
		--,'Coach' AS OtherType
	FROM 
		[dbo].[OrganizationInfo] O WITH(NOLOCK)
	INNER JOIN 
		[dbo].[OrganizationCoach] OC WITH(NOLOCK) ON OC.OrganizationId = O.OrganizationId
			LEFT JOIN
		[dbo].[Address] A 
		ON A.OrganizationId = O.OrganizationId 
		AND AddressType IS NULL 
		AND A.DeletedDate IS NULL
	INNER JOIN
		VWOrgUserLatestStatus VUL
		ON OC.OrganizationId = VUL.OrganizationId
		AND OC.UserId = VUL.UserId
	INNER JOIN 
		ContractStatus CS 
		ON VUL.UserStatusId = CS.StatusId 
		AND CS.DeletedDate IS NULL
	WHERE 
		O.DeletedDate IS NULL
		AND OC.DeletedDate IS NULL
		AND OC.UserId = @UserId
		AND CS.LookupName = 'activeUserstatus'
		--AND @CurDate BETWEEN VLS.EffectiveDate AND EffectiveToDate
				
	)
	

	
END





