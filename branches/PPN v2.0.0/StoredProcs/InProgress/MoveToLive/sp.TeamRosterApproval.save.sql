
/* THIS PROCEDURE SAVES THE TEAM ROSTER APPROVAL STATE
Created by:      Manoj Kumar Shrestha
Created Date:   19-APR-2015

Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)
EXEC [dbo].[sp.TeamRosterApproval.save]
	@SeasonTeamId	= 1955
	,@RosterStatus	= 'A'
	,@Notes	= 'abc'
	,@RequestingUserId = 3
	,@MsgType =	@MsgType OUTPUT
	,@MsgText =	@MsgText OUTPUT

	SELECT @MsgType as MsgType, @MsgText as MsgText

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.TeamRosterApproval.save]
(
	@SeasonTeamId	INT
	,@RosterStatus	VARCHAR(20)
	,@Notes	VARCHAR(500)
	,@RequestingUserId INT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
)
AS
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @CurrentDate DATETIME = GETUTCDATE();
	DECLARE @OrganizationId INT, @UserRoleId INT;
	
	
	-- selecting organization of the team
	SELECT @OrganizationId = OrganizationId
	FROM 
		[dbo].[OrgSeasonTeam] WITH (NOLOCK)
	WHERE 
		SeasonTeamId = @SeasonTeamId
		AND DeletedDate IS NULL;
		
	--========== SELECTING USER ROLE OF GIVEN USER =======
	SELECT @UserRoleId = UserRoleId 
	FROM [dbo].[OrganizationUserRoles] WITH (NOLOCK)
	WHERE OrganizationId = @OrganizationId
	AND UserId = @RequestingUserId;
	
	--IF Requesting user is admin of organization
	-- Checked Organization admin in parent organization also
	IF ([dbo].[Fn.IsOrgExecutive] (@RequestingUserId,@OrganizationId)) = 1 OR 
		([dbo].[Fn.AdminUserRole.check] (@RequestingUserId,@OrganizationId,'NAME')) = 'Org_Admin'   
	BEGIN
	
		BEGIN TRANSACTION ROSTER
		--======= ROSTER IS CANCEL APPROVE (ie. Save status)
		IF @RosterStatus = 'S'
		BEGIN
			BEGIN TRY
				Select * from OrgSeasonTeam Where SeasonTeamId = 111
				--Select * from TeamRosterApproval WHere SeasonTeamId = 111
				DELETE FROM [dbo].[TeamRosterApproval] 
				WHERE SeasonTeamId = @SeasonTeamId;
				
				UPDATE 
					[dbo].[OrgSeasonTeam]
				SET
					RosterStatus = @RosterStatus
				WHERE 
					SeasonTeamId = @SeasonTeamId;

				UPDATE [dbo].[OrgSeasonTeam] SET RosterStatus = @RosterStatus, 
					UpdatedBy = @RequestingUserId,
					UpdatedDate = GETUTCDATE() 
				WHERE SeasonTeamId = @SeasonTeamId
			END TRY
				
			BEGIN CATCH
				SET @MsgType = 'ERROR'
				SET @MsgText = 'Error in Transaction'
				ROLLBACK TRANSACTION ROSTER;
				INSERT INTO ErrorLog(ErrorNumber,ErrorMessage,ErrorProc,ErrorLine,ErrorManual,Errordate,ErrorWhenUsedBy)
				values(Error_Number(),Error_Message(),'sp.TeamRosterApproval.save',Error_Line(),'Error in Transaction',GetutcDate(),@RequestingUserId)
				RETURN;
			END CATCH
			
		END
			-- roster is rejected or approved
		ELSE IF @RosterStatus IN ('A','R')
		BEGIN
			BEGIN TRY
				INSERT INTO [dbo].[TeamRosterApproval] 
					(SeasonTeamId, RosterStatus,ActionBy, ActionDate, Notes)
				Values
					(@SeasonTeamId, @RosterStatus, @RequestingUserId, @CurrentDate, @Notes); 
					
				UPDATE 
					[dbo].[OrgSeasonTeam]
				SET
					RosterStatus = @RosterStatus
				WHERE 
					SeasonTeamId = @SeasonTeamId;
			END TRY
			
			BEGIN CATCH
				SET @MsgType = 'ERROR'
				SET @MsgText = 'Error in Transaction'				
				ROLLBACK TRANSACTION ROSTER;
				INSERT INTO ErrorLog(ErrorNumber,ErrorMessage,ErrorProc,ErrorLine,ErrorManual,Errordate,ErrorWhenUsedBy)
				values(Error_Number(),Error_Message(),'sp.TeamRosterApproval.save',Error_Line(),'Error in Transaction',GetutcDate(),@RequestingUserId)
				RETURN;
			END CATCH
		END;
		
		
		COMMIT TRANSACTION ROSTER;
	
		SET @MsgType = 'OK'
		SET @MsgText = 'Transaction Successful'	
	END;
	ELSE
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Unauthorized action'	
	END;
	
	
	
END;
-- END OF PROCEDURE



