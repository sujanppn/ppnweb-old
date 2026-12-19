

/*
Created by:      Vivek Shrestha
Created Date:    4/21/2015
Desc:            To Get All Coaches of Organization in which the player is linked.
Test:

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

ALTER Proc [dbo].[sp.MyOrganizationCoaches.Get]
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
	Select OP.OrganizationId into #TmpPlayerOganizations from OrgPlayer OP 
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
	Select OC.UserId , EM.EventMetaId, EM.EventTitle, EM.OwnerOrganizationId 
		from OrganizationCoach OC 
			JOIN 
		EventMeta EM ON OC.OrganizationId = EM.OwnerOrganizationId 
			JOIN 
		#TmpPlayerOganizations T on EM.OwnerOrganizationId = T.OrganizationId
		where 
		((EM.StartDate <= @UnAvailableFrom and EM.EndDate >= @UnAvailableFrom) OR (EM.StartDate <= @UnAvailableTo and EM.EndDate >= @UnAvailableTo))
		AND EM.DeletedDate IS NULL
		AND OC.DeletedDate IS NULL
END




