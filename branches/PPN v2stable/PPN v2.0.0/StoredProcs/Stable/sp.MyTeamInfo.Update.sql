
/* THIS PROCEDURE IS USED TO UPDATE JERSEY NUMBER IN SEASON TEAM
Created By: Abin Karmacharya
Created Date: 19-MAR-2015 

Test: 
EXEC [dbo].[sp.MyTeamInfo.Update]
	@UserId = 18,	
	@SeasonTeamId  = 1059,
	@MemberType = 'player',
	@JerseyNumber = 25
*/
/*
UpdatedBy : Manoj Kumar Shrestha
UpdatedDate : 07-Jan-2015
Description : Organization ID is not checked to get playerId and coachId
*/
ALTER PROCEDURE [dbo].[sp.MyTeamInfo.Update]
(
	@UserId			INT = 0,
	@SeasonTeamId	INT = 0,
	@MemberType		VARCHAR(20),
	@JerseyNumber	INT = NULL,
	@MsgType	VARCHAR(10) =	NULL OUTPUT,
	@MsgText	VARCHAR(100) =	NULL OUTPUT
)
AS 

BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @RequestedId INT = 0, @OrganizationId INT
	
	SELECT @OrganizationId = OrganizationId 
	FROM 
		[dbo].[OrgSeasonTeam] WITH (NOLOCK)
	WHERE 
		SeasonTeamId = @SeasonTeamId
		AND DeletedDate IS NULL;

	IF (@MemberType = 'coach')
	BEGIN
		SELECT @RequestedId = CoachId FROM OrganizationCoach 
		WHERE 
			UserId = @UserId
			AND OrganizationId = @OrganizationId
			AND DeletedDate IS NULL
		
		UPDATE SeasonTeamCoach
		SET
			JerseyNumber = @JerseyNumber,
			UpdatedDate = GETDATE()
		WHERE 
			SeasonTeamId = @SeasonTeamId AND
			CoachId = @RequestedId AND
			DeletedDate IS NULL

		SET @MsgType='OK'
		SET @MsgText='Data updated successfully.'
	END

	ELSE IF (@MemberType = 'player')
	BEGIN
		SELECT @RequestedId = PlayerId FROM OrgPlayer OP 
		WHERE 
			UserId = @UserId
			AND OrganizationId = @OrganizationId
			AND DeletedDate IS NULL			
			AND ISNULL(OP.ContractStatusId,0) NOT In (Select StatusId from
				ContractStatus where UseFor ='Contract' AND StatusName in('Expired','Rejected','Released'))
				
		print @RequestedId
		
		UPDATE OrgSeasonTeamRoster
		SET
			JerseyNumber = @JerseyNumber,
			UpdatedDate = GETDATE()
		WHERE 
			SeasonTeamId = @SeasonTeamId AND
			PlayerId = @RequestedId AND
			DeletedDate IS NULL

		SET @MsgType='OK'
		SET @MsgText='Data updated successfully.'
	END

END;


