
/* THIS PROCEDURE IS USED TO UPDATE JERSEY NUMBER IN SEASON TEAM
Created By: Abin Karmacharya
Created Date: 19-MAR-2015 

Test: 

EXEC [dbo].[sp.SeasonTeamJersey.Update]
	@PlayerId = 18,	
	@SeasonTeamId  = 1059,
	@OrganizationId  = 0,
	@RequestingUserId  = 0,
	@JerseyNumber = 25
*/
ALTER PROCEDURE [dbo].[sp.SeasonTeamJersey.Update]
(
	@PlayerId			INT = 0,
	@SeasonTeamId	INT = 0,
	@OrganizationId INT = 0,
	@RequestingUserId INT = 0,
	@JerseyNumber	INT = NULL,
	@MsgType	VARCHAR(10) =	NULL OUTPUT,
	@MsgText	VARCHAR(100) =	NULL OUTPUT
)
AS 

BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @RequestedId INT = 0
-- to do role check
	/*SELECT @RequestedId = PlayerId FROM OrgPlayer OP WHERE UserId = @UserId AND DeletedDate IS NULL
		AND ISNULL(OP.ContractStatusId,0) NOT In (Select StatusId from
			ContractStatus where UseFor ='Contract' AND StatusName in('Expired','Rejected','Released'))
		print @RequestedId*/
		
		UPDATE OrgSeasonTeamRoster
		SET
			JerseyNumber = @JerseyNumber,
			UpdatedDate = GETUTCDATE()
		WHERE 
			SeasonTeamId = @SeasonTeamId AND
			PlayerId = @PlayerId AND
			DeletedDate IS NULL

		SET @MsgType='OK'
		SET @MsgText='Data updated successfully.'
	

END;


