


--select * from UserInfo where UserId=1106

/* THIS PROCEDURE IS USED TO FETCH ORGANIZATION SEASON TEAM SELECT MODEL
@Created By: Sunil
Created Date: 03-March-2015 

Test: 
EXEC [dbo].[sp.Organization.GetByUserId]
	@UserId  = 1106
	
@Updated By : Manoj Kumar Shrestha
Updated Date : 21-Nov-2016
Changed Remarks : Permission to edit Player Profile will control by Player themselves. So, selecting 'AllowEditPlayerProfile' 
*/

ALTER PROCEDURE [dbo].[sp.Organization.GetByUserId]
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
		,CAST(ISNULL(OP.AllowEditPlayerProfile,1) AS  BIT) AS IsChecked
		--,'Player' AS OtherType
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
		--AND @CurDate BETWEEN VLS.EffectiveDate AND EffectiveToDate
	)
	UNION 
	(
	SELECT 
		--OC.CoachId AS RootId
		O.OrganizationId  AS Id
		,O.OrganizationName AS Value
		, CAST(0 AS BIT) AS IsChecked
		--,'Coach' AS OtherType
	FROM 
		[dbo].[OrganizationInfo] O WITH(NOLOCK)
	INNER JOIN 
		[dbo].[OrganizationCoach] OC WITH(NOLOCK) ON OC.OrganizationId = O.OrganizationId
	WHERE 
		O.DeletedDate IS NULL
		AND OC.DeletedDate IS NULL
		AND OC.UserId = @UserId
	)
	

	
END






