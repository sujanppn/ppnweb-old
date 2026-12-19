/* This PROCEDURE IS USE TO LIST COACH AND PLAYER OF THE GIVEN TEAM
Created by: Manoj Kumar Shrestha
Created Date: 28-May-2015

Test: 
EXEC [dbo].[sp.TeamMember.Get]
	@SeasonTeamId = 107
	,@RequestingUserId = NULL
	

*/


/*
Updated By: 	
Change Log Date: 
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.TeamMember.Get]
(
	@SeasonTeamId		INT
	,@RequestingUserId	INT = NULL
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	--INSERTING PALYER FIRST
	SELECT OP.PlayerId AS CoachPlayerId, UI.UserId AS UserId, UI.FirstName As FirstName, UI.LastName AS LastName
	,UI.FullName , UI.UserEmail AS UserEmail
	, 'P' AS UserType, CAST(Null AS VARCHAR(100)) AS CoachRole
	INTO #Tmp_TeamMember
	FROM
		[dbo].[OrgSeasonTeamRoster] OSTR WITH (NOLOCK)
	INNER JOIN 
		[dbo].[OrgPlayer] OP WITH (NOLOCK)
		ON OSTR.PlayerId = OP.PlayerId
	INNER JOIN 
		[dbo].[VW_UserProfile] UI WITH (NOLOCK)
		ON OP.UserId = UI.UserId
	INNER  JOIN
		VWOrgUserLatestStatus VUL
		ON OP.OrganizationId = VUL.OrganizationId
		AND OP.UserId = VUL.UserId
	INNER JOIN 
		ContractStatus CS WITH (NOLOCK) 
		ON VUL.UserStatusId = CS.StatusId 
		AND CS.DeletedDate IS NULL
	WHERE 
		OSTR.SeasonTeamId = @SeasonTeamId
		AND CS.LookupName = 'activeUserstatus'
		--AND @CurDate BETWEEN VLS.EffectiveDate AND EffectiveToDate
		AND OSTR.DeletedDate IS NULL;
		
	-- INSERTING COACH FROM TEAM
	INSERT INTO #Tmp_TeamMember
	SELECT OC.CoachId AS CoachPlayerId,  UI.UserId AS UserId, UI.FirstName As FirstName, UI.LastName AS LastName
	,UI.FullName , UI.UserEmail AS UserEmail
	, 'C' AS UserType, UR.RoleName AS CoachRole
	FROM
		[dbo].[SeasonTeamCoach] STC WITH (NOLOCK)
	INNER JOIN
		[dbo].[OrganizationCoach] OC WITH (NOLOCK)
		ON STC.CoachId = OC.CoachId
	INNER JOIN
		[dbo].[VW_UserProfile] UI WITH (NOLOCK)
		ON OC.UserId = UI.UserId
	LEFT JOIN
		[dbo].[SeasonTeamUserRoles] STUR WITH (NOLOCK)
		ON STC.SeasonTeamId = STUR.SeasonTeamId
		AND OC.UserId = STUR.UserId
		AND STUR.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[UserRole] UR WITH (NOLOCK)
		ON STUR.UserRoleId = UR.UserRoleId
	WHERE
		STC.SeasonTeamId = @SeasonTeamId
		AND STC.Deleteddate IS NULL
		AND OC.DeletedDate IS NULL

	SELECT * FROM #Tmp_TeamMember;
	
	DROP TABLE #Tmp_TeamMember;
END;