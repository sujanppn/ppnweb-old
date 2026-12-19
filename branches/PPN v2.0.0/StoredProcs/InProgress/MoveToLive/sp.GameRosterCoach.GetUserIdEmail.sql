
/* THIS PROCEDURE IS USED TO FETCH THE COACH USERID AND EMAIL LIST CURRENTLY TIED UP WITH THE GameRoster
@Created By: Vivek Shrestha
Created Date: 5-Aug-2015

Test: 
EXEC [dbo].[sp.GameRosterCoach.GetUserIdEmail]
	@GameRosterId = 2914
	,@RequestingUserId = 3
	
@Updated By :
Updated Date :
Changed Remarks :
*/
ALTER PROCEDURE [dbo].[sp.GameRosterCoach.GetUserIdEmail]
(
	@GameRosterId		BIGINT = 0
	,@RequestingUserId	INT
)
AS 

BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	SELECT
		GRC.GameRosterCoachId
		,OC.CoachId
		,OC.UserId
		,UI.UserEmail as Email
		,ISNULL((UI.FirstName +' '+ UI.LastName), UI.FirstName) AS FullName
		--,([dbo].[fn_UserDisplayName] (UI.UserId)) AS DisplayName
			
	FROM 
		[dbo].[GameRosterCoach] GRC WITH(NOLOCK)
	INNER JOIN 
		[dbo].[OrganizationCoach] OC WITH(NOLOCK) ON GRC.CoachId = OC.CoachId
	INNER JOIN
		[dbo].[UserInfo] UI WITH(NOLOCK) ON UI.UserId = OC.UserId
	INNER  JOIN
		VWOrgUserLatestStatus VUL
		ON OC.OrganizationId = VUL.OrganizationId
		AND OC.UserId = VUL.UserId
	INNER JOIN 
		ContractStatus CS 
		ON VUL.UserStatusId = CS.StatusId 
		AND CS.DeletedDate IS NULL
	WHERE
		GRC.GameRosterId = @GameRosterId
		AND OC.DeletedDate IS NULL
		AND UI.DeletedDate IS NULL
		AND GRC.DeletedDate Is NULL
		AND CS.LookupName = 'activeUserstatus'
		--AND @CurDate BETWEEN VLS.EffectiveDate AND EffectiveToDate
	
		
END;



