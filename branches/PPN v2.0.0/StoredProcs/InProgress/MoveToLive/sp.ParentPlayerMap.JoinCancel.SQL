/* parent/player map CANCEL


Created by:      Manoj Kumar Shrestha
Created Date:    02-Nov-2017
Desc:            

Test:
DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)
EXEC [dbo].[sp.ParentPlayerMap.JoinCancel]
    @MapId		= 5
	,@Remarks		 = ''
	,@RequestingUserId	= 3
	,@MsgType	 =	@MsgType OUTPUT
	,@MsgText	 =	@MsgText OUTPUT	
	
SELECT @MsgType MsgType, @MsgText MsgText
*/

ALTER PROCEDURE [dbo].[sp.ParentPlayerMap.JoinCancel]
(
	@MapId			INT
	,@Remarks		VARCHAR(500) = ''
	,@RequestingUserId	INT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT	
)
AS 
BEGIN
	SET NOCOUNT ON;
	
	DECLARE @CurDate DATETIME = GETUTCDATE();
	
	--================ UserInfo =====
	IF EXISTS (SELECT 1 FROM ParentPlayerMap
				WHERE 
					MapId = @MapId
					AND CancelledDate IS NULL
					AND (ParentuserId = @RequestingUserId
						OR PlayerUserId = @RequestingUserId))
	BEGIN
		UPDATE 
			ParentPlayerMap
		SET
			CancelledBy = @RequestingUserId
			,CancelledDate = @CurDate 
			,Remarks = @Remarks
		WHERE
			MapId = @MapId;
			
		SET @MsgType = 'OK'
		SET @MsgText = 'Parent player relation cancelled successfully';
	END;
	ELSE
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Unauthorized Action';
		RETURN;
	END;
	

END;

select * from ParentPlayerMap