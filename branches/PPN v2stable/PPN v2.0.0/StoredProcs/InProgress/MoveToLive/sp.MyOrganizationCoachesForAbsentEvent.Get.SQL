
/*
Created by:      Vivek Shrestha
Created Date:    4/21/2015
Desc:            To Get All Coaches of Organization in which the player is linked and player is absent in any event for which he is invited.
Test:

EXEC [dbo].[sp.MyOrganizationCoachesForAbsentEvent.Get]
@UserId = 31
,@UnAvailableFrom ='5/29/2015 00:00'
,@UnAvailableTo = '5/30/2015 23:00'

EXEC [dbo].[sp.MyOrganizationCoaches.Get]
@UserId = 31
,@UnAvailableFrom ='02-19-2015'
,@UnAvailableTo = '02-22-2015'

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER Proc [dbo].[sp.MyOrganizationCoachesForAbsentEvent.Get]
	(
		@UserId INT
		,@UnAvailableFrom DateTime
		,@UnAvailableTo DateTime
	)
AS
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	
	---- Select organizations that user is linked to.
	Select OP.OrganizationId, OP.PlayerId into #TmpPlayerOganizations from OrgPlayer OP 
	INNER  JOIN
		VWOrgUserLatestStatus VUL
		ON OP.OrganizationId = VUL.OrganizationId
		AND OP.UserId = VUL.UserId
	INNER JOIN 
		ContractStatus CS 
		ON VUL.UserStatusId = CS.StatusId 
		AND CS.DeletedDate IS NULL
	Where OP.UserId = @UserId AND OP.DeletedDate IS NULL
	AND CS.LookupName = 'activeUserstatus'
	--AND @CurDate BETWEEN VLS.EffectiveDate AND EffectiveToDate

	---- Select all the coaches of the organizations from #TmpPlayerOganizations that has events that coincides with player unavailable dates
	---- To do: Condition if 
	Select OC.UserId , EM.EventMetaId, EM.EventTitle, EM.OwnerOrganizationId 
		from OrganizationCoach OC 
			JOIN 
		EventMeta EM ON OC.OrganizationId = EM.OwnerOrganizationId 
			JOIN 
		#TmpPlayerOganizations T on EM.OwnerOrganizationId = T.OrganizationId
			JOIN
		EventInvitees EIP ON EIP.EventMetaId = EM.EventMetaId
		where 
		((EM.StartDate <= @UnAvailableFrom and EM.EndDate >= @UnAvailableFrom) OR (EM.StartDate <= @UnAvailableTo and EM.EndDate >= @UnAvailableTo)
		OR (@UnAvailableFrom <= EM.StartDate AND @UnAvailableTo >= EM.StartDate) OR (@UnAvailableFrom <= EM.EndDate AND @UnAvailableTo >= EM.EndDate))
		AND EM.DeletedDate IS NULL
		AND OC.DeletedDate IS NULL
		AND EIP.InviteeType ='P'
		AND EIP.InviteeCode = T.PlayerId
		AND EIP.DeletedDate IS NULL

	Union

	Select OC.UserId , EM.EventMetaId, EM.EventTitle, EM.OwnerOrganizationId 
		from OrganizationCoach OC 
			JOIN 
		EventMeta EM ON OC.OrganizationId = EM.OwnerOrganizationId 
			JOIN 
		#TmpPlayerOganizations T on EM.OwnerOrganizationId = T.OrganizationId
			JOIN
		EventInvitees EIT ON EIT.EventMetaId = EM.EventMetaId
			LEFT JOIN
		OrgSeason OS ON OS.OrganizationId = T.OrganizationId
			LEFT JOIN
		OrgSeasonTeam OST ON OST.SeasonId = OS.SeasonId AND OST.SeasonTeamId = EIT.InviteeCode
		where 
		((EM.StartDate <= @UnAvailableFrom and EM.EndDate >= @UnAvailableFrom) OR (EM.StartDate <= @UnAvailableTo and EM.EndDate >= @UnAvailableTo))
		AND EM.DeletedDate IS NULL
		AND OC.DeletedDate IS NULL
		AND EIT.InviteeType = 'T'
		AND EIT.DeletedDate IS NULL
END



