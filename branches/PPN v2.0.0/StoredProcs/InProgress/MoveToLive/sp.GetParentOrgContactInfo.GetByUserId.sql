
/* 

@Created By: Amrit Nepal
Created Date: 10-Dec-2019
Remarks: It gets Parent Org Information of any selected org. This was done to display Contact Info of parent org in Mobile app for both coach and player.
In case of coach, orgid should be passed and it will get that particular org ParentOrg info.
In case of player, userid is passed and it will get info of all org in which that player exists with those org Parent Info.

Test: 
EXEC [dbo].[sp.GetParentOrgContactInfo.GetByUserId]
	@UserId  = 1517
	, @OrgId = 20579
*/

ALTER PROCEDURE [dbo].[sp.GetParentOrgContactInfo.GetByUserId]
(
	@UserId INT, @OrgId INT
)
AS 

BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	(
	SELECT DISTINCT 
		-- This section is for player only. Coach section is below
--		O.OrganizationId  AS OrgId
--		,O.OrganizationName AS CurrentOrgName
		(CASE WHEN O.ParentId IS NULL THEN EmailAddress
		WHEN O.ParentId > 0 THEN (SELECT EmailAddress FROM OrganizationInfo WHERE OrganizationId=O.ParentId) ELSE 'NONE' END) AS ParentOrgEmail,
		(CASE WHEN O.ParentId IS NULL THEN PhoneNumber
		WHEN O.ParentId > 0 THEN (SELECT PhoneNumber FROM OrganizationInfo WHERE OrganizationId=O.ParentId) ELSE 'NONE' END) AS ParentOrgPhoneNumber,
		(CASE WHEN O.ParentId IS NULL THEN OrganizationName
		WHEN O.ParentId > 0 THEN (SELECT OrganizationName FROM OrganizationInfo WHERE OrganizationId=O.ParentId) ELSE 'NONE' END) AS ParentOrganizationName
	FROM 
		[dbo].[OrganizationInfo] O WITH(NOLOCK)
	INNER JOIN 
		[dbo].[OrgPlayer] OP WITH(NOLOCK) 
		ON OP.OrganizationId = O.OrganizationId
	INNER  JOIN
		VWOrgUserLatestStatus VUL
		ON OP.OrganizationId = VUL.OrganizationId
		AND OP.UserId = VUL.UserId
	INNER JOIN 
		ContractStatus CS 
		ON VUL.UserStatusId = CS.StatusId 
		AND CS.DeletedDate IS NULL
	WHERE 
		O.DeletedDate IS NULL
		AND OP.DeletedDate IS NULL
		AND OP.UserId = @UserId
		AND CS.LookupName = 'activeUserstatus'
				
	)
	UNION 
	(
	SELECT 
		-- This section is for coach : OrgId also needed for coach case
	--	O.OrganizationId  AS OrgId
	--	,O.OrganizationName AS CurrentOrgName,
		(CASE WHEN O.ParentId IS NULL THEN EmailAddress
		WHEN O.ParentId > 0 THEN (SELECT EmailAddress FROM OrganizationInfo WHERE OrganizationId=O.ParentId) ELSE 'NONE' END) AS ParentOrgEmail,
		(CASE WHEN O.ParentId IS NULL THEN PhoneNumber
		WHEN O.ParentId > 0 THEN (SELECT PhoneNumber FROM OrganizationInfo WHERE OrganizationId=O.ParentId) ELSE 'NONE' END) AS ParentOrgPhoneNumber,
		(CASE WHEN O.ParentId IS NULL THEN OrganizationName
		WHEN O.ParentId > 0 THEN (SELECT OrganizationName FROM OrganizationInfo WHERE OrganizationId=O.ParentId) ELSE 'NONE' END) AS ParentOrganizationName
	FROM 
		[dbo].[OrganizationInfo] O WITH(NOLOCK)
	INNER JOIN 
		[dbo].[OrganizationCoach] OC WITH(NOLOCK) ON OC.OrganizationId = O.OrganizationId
	WHERE 
		O.DeletedDate IS NULL
		AND OC.DeletedDate IS NULL
		AND OC.UserId = @UserId
		AND ISNULL(O.OrganizationId,0) = (CASE WHEN ISNULL(@OrgId,0) = 0 THEN ISNULL(O.OrganizationId,0) ELSE @OrgId END)
	)
	ORDER BY ParentOrganizationName
END
