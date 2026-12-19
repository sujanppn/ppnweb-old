--select * from UserInfo where UserId=1106

/* @Updated By : Sunil
Updated Date : 15-MAY-2017
Changed Remarks : Permission to edit Player Profile will control by Player themselves. So, selecting 'AllowEditPlayerProfile' 

Test: 
EXEC [dbo].[sp.PlayerOrganizations.Get]
	@UserId  = 335
	,@RequestingUserId=335
	,@RootURL = 'https://api.ppnsports.com'

*/


ALTER PROCEDURE [dbo].[sp.PlayerOrganizations.Get]
(
	@UserId INT,
	@RequestingUserId INT,
	@RootURL VARCHAR(100) = 'https://api.ppnsports.com'
)
AS 

BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	(
	SELECT 
		--OP.PlayerId AS RootId
		O.OrganizationId  AS OrganizationId
		,O.OrganizationName AS OrganizationName
		,CAST(ISNULL(OP.AllowEditPlayerProfile,0) AS  BIT) AS AllowEditPlayerProfile
		,O.DefaultSportsId SportsId
		,(CASE WHEN ISNULL(O.[ProfilePhoto],'') <> '' THEN @RootURL + O.[ProfilePhoto] ELSE '' END) AS ProfilePhoto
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
		AND CS.LookupName  in ('activeUserstatus','inactiveUserstatus')

		--AND @CurDate BETWEEN VLS.EffectiveDate AND EffectiveToDate
	)
	UNION 
	(
	SELECT 
		--OC.CoachId AS RootId
		O.OrganizationId  AS OrganizationId
		,O.OrganizationName AS OrganizationName
		, CAST(0 AS BIT) AS AllowEditPlayerProfile
		,O.DefaultSportsId SportsId
		,(CASE WHEN ISNULL(O.[ProfilePhoto],'') <> '' THEN @RootURL + O.[ProfilePhoto] ELSE '' END) AS ProfilePhoto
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






