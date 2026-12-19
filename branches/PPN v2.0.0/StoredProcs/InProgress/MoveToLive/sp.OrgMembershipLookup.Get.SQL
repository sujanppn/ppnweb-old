

/*
Created by:      Mahesh Kumar Thakur
Created Date:    4/5/2017
Desc:            To Get Data From [dbo].[OrgMembershipRegistration] 
Test: 
EXEC [dbo].[sp.OrgMembershipLookup.Get]
@UserId = 0

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/



ALTER PROCEDURE [dbo].[sp.OrgMembershipLookup.Get]
(
	@UserId INT = 0

) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	SELECT distinct
		--ISNULL(M.[OrgMembershipRegistrationId],0) AS OrgMembershipRegistrationId
		ISNULL(M.[OrganizationId],0) AS OrganizationId
		,OI.OrganizationName AS OrganizationName 
	FROM 
		[dbo].[OrgMembershipRegistration] M  WITH(NOLOCK) 
	INNER JOIN 
		[dbo].[UserInfo] UI WITH (NOLOCK)
		ON UI.UserId = M.USerId
	INNER JOIN 
		[dbo].[OrganizationInfo] OI WITH (NOLOCK)
		ON OI.OrganizationId = M.OrganizationId
		WHERE
	ISNULL(@UserId,0) = 0 OR M.UserId = @UserId
	
END
