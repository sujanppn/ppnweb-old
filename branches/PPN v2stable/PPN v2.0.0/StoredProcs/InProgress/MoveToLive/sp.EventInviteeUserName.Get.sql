



/*THIS PROCEDURE IS USED TO GET SEASON TEAM AND PLAYER IN ONE LIST
@Created By: Manoj Kumar Shrestha
Created Date: 13-APR-2015
Test: 
EXEC [dbo].[sp.EventInviteeUserName.Get]
	@EventMetaId  = 374
	,@RequestingUserId  = NULL
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.EventInviteeUserName.Get]
(
	@EventMetaId		INT = NULL
	,@RequestingUserId	INT  = NULL
)
AS
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @List VARCHAR(7000);
			
	CREATE TABLE  #Tmp_UserName (UserId INT, UserName VARCHAR(100));
		
	INSERT INTO #Tmp_UserName (UserId, UserName)
	(
	SELECT UI.UserId AS UserId, UI.UserName AS UserName
	FROM 
		[dbo].[EventInvitees] EI WITH (NOLOCK)
	INNER JOIN 
		[dbo].[OrgPlayer] OP WITH (NOLOCK)
		ON EI.InviteeCode = OP.PlayerId
	INNER JOIN 
		[dbo].[UserInfo] UI WITH (NOLOCK)
		ON OP.UserId = UI.UserId
	LEFT JOIN 
		VWTerminatedUser VTU
		ON OP.OrganizationId = VTU.OrganizationId
		AND OP.UserId = VTU.UserId
	WHERE EI.EventMetaId = @EventMetaId
	AND EI.InviteeType = 'P'			-- SELECTING ONLY PLAYER
	AND VTU.OrgUserStatusId IS NULL
	UNION
	SELECT UI.UserId AS UserId, UI.UserName AS UserName
	FROM 
		[dbo].[EventInvitees] EI WITH (NOLOCK)
	INNER JOIN 
		[dbo].[OrganizationCoach] OC WITH (NOLOCK)
		ON EI.InviteeCode = OC.CoachId
	INNER JOIN 
		[dbo].[UserInfo] UI WITH (NOLOCK)
		ON OC.UserId = UI.UserId
	LEFT JOIN
		VWTerminatedUser VTU
		ON OC.OrganizationId = VTU.OrganizationId
		AND OC.UserId = VTU.UserId
	WHERE EI.EventMetaId = @EventMetaId
	AND VTU.OrgUserStatusId IS NULL
	AND EI.InviteeType = 'C'			-- SELECTING ONLY COACH
	UNION
	SELECT UI.UserId AS UserId, UI.UserName AS UserName	
	FROM [dbo].[EventInvitees] EI WITH (NOLOCK)
		INNER JOIN [dbo].[OrgSeasonTeam] ST WITH (NOLOCK)
			ON EI.InviteeCode = ST.SeasonTeamId
		INNER JOIN [dbo].[OrgSeasonTeamRoster] TR WITH (NOLOCK)
			ON ST.SeasonTeamId = TR.SeasonTeamId
		INNER JOIN [dbo].[OrgPlayer] OP WITH (NOLOCK)
			ON TR.PlayerId = OP.PlayerId
		INNER JOIN [dbo].[UserInfo] UI WITH (NOLOCK)
			ON OP.UserId = UI.UserId
		LEFT JOIN
			VWTerminatedUser VTU
			ON OP.OrganizationId = VTU.OrganizationId
			AND OP.UserId = VTU.UserId
		WHERE EI.EventMetaId = @EventMetaId
		AND EI.InviteeType = 'T'
		AND ST.RosterStatus ='A'
		AND VTU.OrgUserStatusId IS NULL
		AND TR.DeletedDate = NULL
	)

	SELECT * FROM #Tmp_UserName;
	
	SELECT @List = COALESCE (@List + ',','')+ CAST(UserId AS VARCHAR(10))
	FROM
		#Tmp_UserName ;
	
	
	SELECT @List EmailName;
	
	DROP TABLE #Tmp_UserName;

END;  --- End of Procedure



