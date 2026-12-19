
/* THIS PROCEDURE IS USED TO FETCH THE PLAYER USERID LIST CURRENTLY TIED UP WITH THE GameRoster
@Created By: Vivek Shrestha
Created Date: 5-Aug-2015

Test: 
EXEC [dbo].[sp.GameRosterPlayer.GetUserId]
	@GameRosterId = 2292
	,@RequestingUserId = 3
	
@Updated By :
Updated Date :
Changed Remarks :
*/
ALTER PROCEDURE [dbo].[sp.GameRosterPlayer.GetUserId]
(
	@GameRosterId		BIGINT = 0
	,@RequestingUserId	INT
)
AS 

BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	SELECT
		GR.GameRosterPlayerId
		,OP.PlayerId
		,OP.UserId
		,UI.UserEmail as Email
		,ISNULL((UI.FirstName +' '+ UI.LastName), UI.FirstName) AS FullName
		--,([dbo].[fn_UserDisplayName] (UI.UserId)) AS DisplayName
			
	FROM 
		[dbo].[GameRosterPlayer] GR WITH(NOLOCK)
	INNER JOIN 
		[dbo].[OrgPlayer] OP WITH(NOLOCK) ON GR.PlayerId = OP.PlayerId
	INNER JOIN
		[dbo].[UserInfo] UI WITH(NOLOCK) ON UI.UserId = OP.UserId
	INNER  JOIN
		VWOrgUserLatestStatus VUL
		ON OP.OrganizationId = VUL.OrganizationId
		AND OP.UserId = VUL.UserId
	INNER JOIN 
		ContractStatus CS 
		ON VUL.UserStatusId = CS.StatusId 
		AND CS.DeletedDate IS NULL
	WHERE
		GR.GameRosterId = @GameRosterId
		AND OP.DeletedDate IS NULL
		AND UI.DeletedDate IS NULL
		aND GR.DeletedDate Is NULL
		AND CS.LookupName = 'activeUserstatus'
		--AND @CurDate BETWEEN VLS.EffectiveDate AND EffectiveToDate
	
		
END;



