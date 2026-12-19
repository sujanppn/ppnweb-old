
/*
Created by:      Manoj Kumar Shrestha
Created Date:    18-Apr-2017
Desc:            Update Data to [dbo].[InviteesAttendance] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)
EXEC [dbo].[sp.SkipSurvey.Update]
	@EventMetaId	= 12313 
	,@SkipFlag 	= 1
	,@RequestingUserId  = 3	
	,@MsgType =	@MsgType OUTPUT
	,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.SkipSurvey.Update]
(
	@EventMetaId	BIGINT 
	,@SkipFlag 			BIT
	,@UserId			INT
	,@RequestingUserId INT = 0	
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @IsParent BIT = 0
	
	-- check requesting User is parent of given user or not
	EXEC [dbo].[sp.IsParent.check]
	 @UserId  = @UserId
	,@RequestingUserId = @RequestingUserId
	,@IsParent = @IsParent OUTPUT
	
	IF @UserId <> @RequestingUserId AND @IsParent <> 1 
	BEGIN
		SET @MsgType='ERROR'
		SET @MsgText='You don''t have permission to skip and undo skip the survey'	
		RETURN;
	END;
	
	IF EXISTS (SELECT 1 FROM [dbo].[EventMeta] WITH (NOLOCK)
				WHERE 
					EventMetaId = @EventMetaId
					AND ISNULL(SurveyId,0) <> 0)
	BEGIN
		IF NOT EXISTS (SELECT 1 FROM [dbo].[InviteesAttendance] WITH (NOLOCK)
						WHERE
							EventMetaId = @EventMetaId
							AND UserId = @UserId
							AND DeletedDate IS NULL)
		BEGIN
			INSERT INTO [dbo].[InviteesAttendance]
			(UserId, IsSignUped, AcceptEvent, AttendanceFlag, EventMetaId, IsSurveySkipped, SignUpBy)
			VALUES
			(@UserId, 0,0,0,@EventMetaId, @SkipFlag, @RequestingUserId);
		END;
		ELSE
		BEGIN
			UPDATE
				[dbo].[InviteesAttendance]
			SET
				IsSurveySkipped = @SkipFlag
			WHERE
				EventMetaId = @EventMetaId
				AND UserId = @UserId
				AND DeletedDate IS NULL
		END;
		SET @MsgType='OK'
		SET @MsgText='Survey for Event is skipped.'
	END;
	ELSE
	BEGIN
		SET @MsgType='ERROR'
		SET @MsgText='Event has no survey.'
	END;
END;
	
