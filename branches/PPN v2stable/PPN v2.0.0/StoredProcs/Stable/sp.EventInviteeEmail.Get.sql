
/*THIS PROCEDURE IS USED TO GET SEASON TEAM AND PLAYER IN ONE LIST
@Created By: Manoj Kumar Shrestha
Created Date: 03-Mar-20015
Test: 
EXEC [dbo].[sp.EventInviteeEmail.Get]
	@EventMetaId  = 2150
	,@RequestingUserId  = NULL
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.EventInviteeEmail.Get]
(
	@EventMetaId		INT = NULL
	,@RequestingUserId	INT  = NULL
)
AS
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @List VARCHAR(7000);
			
	CREATE TABLE  #Tmp_UserEmail (UserId INT, UserEmail VARCHAR(100));
		
	INSERT INTO #Tmp_UserEmail (UserId, UserEmail)
	(
	SELECT UI.UserId AS UserId, UI.UserEmail AS UserEmail	
	FROM 
		[dbo].[EventInvitees] EI WITH (NOLOCK)
	INNER JOIN 
		[dbo].[OrgPlayer] OP WITH (NOLOCK)
		ON EI.InviteeCode = OP.PlayerId
	INNER JOIN
		VWOrgUserLatestStatus VUL
		ON OP.OrganizationId = VUL.OrganizationId
		AND OP.UserId = VUL.UserId
	INNER JOIN 
		[dbo].[UserInfo] UI WITH (NOLOCK)
		ON OP.UserId = UI.UserId
	WHERE EI.EventMetaId = @EventMetaId
	AND EI.InviteeType = 'P'			-- SELECTING ONLY PLAYER
	AND VUL.UserStatusId NOT IN (Select StatusId FROM
			ContractStatus WHERE UseFor ='userstatus' AND LookupName IN('inactiveUserstatus','releasedUserstatus'))
	UNION
	SELECT UI.UserId AS UserId, UI.UserEmail AS UserEmail	
	FROM 
		[dbo].[EventInvitees] EI WITH (NOLOCK)
	INNER JOIN 
		[dbo].[OrganizationCoach] OC WITH (NOLOCK)
		ON EI.InviteeCode = OC.CoachId
	INNER JOIN 
		[dbo].[UserInfo] UI WITH (NOLOCK)
		ON OC.UserId = UI.UserId
	WHERE EI.EventMetaId = @EventMetaId
	AND EI.InviteeType = 'C'			-- SELECTING ONLY COACH
	
	UNION
	SELECT UI.UserId AS UserId, UI.UserEmail AS UserEmail	
	FROM [dbo].[EventInvitees] EI WITH (NOLOCK)
		INNER JOIN [dbo].[OrgSeasonTeam] ST WITH (NOLOCK)
			ON EI.InviteeCode = ST.SeasonTeamId
		INNER JOIN [dbo].[OrgSeasonTeamRoster] TR WITH (NOLOCK)
			ON ST.SeasonTeamId = TR.SeasonTeamId
		INNER JOIN [dbo].[OrgPlayer] OP WITH (NOLOCK)
			ON TR.PlayerId = OP.PlayerId
		INNER JOIN
			VWOrgUserLatestStatus VUL
			ON OP.OrganizationId = VUL.OrganizationId
			AND OP.UserId = VUL.UserId
		INNER JOIN [dbo].[UserInfo] UI WITH (NOLOCK)
			ON OP.UserId = UI.UserId
		WHERE EI.EventMetaId = @EventMetaId
		AND EI.InviteeType = 'T'
		AND TR.DeletedDate = NULL
		AND VUL.UserStatusId NOT IN (Select StatusId FROM
			ContractStatus WHERE UseFor ='userstatus' AND LookupName IN('inactiveUserstatus','releasedUserstatus'))
	)
	
	SELECT @List = COALESCE (@List + ',','')+ UserEmail
	FROM
		#Tmp_UserEmail ;
	
	
	SELECT @List EmailList;
	
	DROP TABLE #Tmp_UserEmail;

END;  --- End of Procedure



