

/* This Procedure is used to Skip/Unskip Activity by Player
Created by:      Manoj Kumar Shrestha
Created Date:    17-Mar-2017
Desc:            Update Data to ActivityAssign, 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)

EXEC [dbo].[sp.ActivityAssign.Skip]
	@ActionType  = 'UPDATE'
	,@UserId = 3970
	,@ActivityAssignId = 948
	,@RequestingUserId = 0
	,@MsgType =	@MsgType OUTPUT
	,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText

*/

/*
Updated By: 
Change Log Date: 
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.ActivityAssign.Skip]
(
	@ActionType VARCHAR(10)
	,@UserId INT = 0
	,@ActivityAssignId INT = 0
	,@RequestingUserId INT = 0
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @CurDate DATETIME = GETUTCDATE();
	
	IF ([dbo].[fn.IsActivityAssigned] ( @ActivityAssignId, @UserId)) = 0
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Activity is not assigned to user';
		RETURN;
	END;
	
	
	IF (@ActionType IN ('ADD','UPDATE'))
	BEGIN
			
	
		--
		IF  EXISTS (SELECT 1 FROM ActivityAssignSkip WITH (NOLOCK)
						WHERE UserId = @UserId
						AND ActivityAssignId = @ActivityAssignId)
		BEGIN
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Activity is already skipped';
			RETURN;
		END;
		
		INSERT INTO ActivityAssignSkip
		(UserId, ActivityAssignId, CreatedBy, CreatedDate)
		VALUES
		(@UserId, @ActivityAssignId,@RequestingUserId, @CurDate);
		
		SET @MsgType='OK'
		SET @MsgText='Activity is skipped.'	
	END
		
	ELSE IF (@ActionType = 'DELETE')
	BEGIN
		DELETE FROM ActivityAssignSkip
		WHERE UserId = @UserId
		AND ActivityAssignId = @ActivityAssignId;		
		
		SET @MsgType='OK'
		SET @MsgText='Activity skip undo.'
	END
END
