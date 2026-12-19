
/* parent/player map
request pending in 'accepted' status to 'joined' status

Created by:      Manoj Kumar Shrestha
Created Date:    27-Oct-2017
Desc:            

Test:
DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)
EXEC [dbo].[sp.ParentPlayerMap.Join]
    @RequestingUserId	= 3
	,@MsgType	 =	@MsgType OUTPUT
	,@MsgText	 =	@MsgText OUTPUT	
	
SELECT @MsgType MsgType, @MsgText MsgText
*/

ALTER PROCEDURE [dbo].[sp.ParentPlayerMap.Join]
(
	@RequestingUserId	INT
	,@MsgType           VARCHAR(10)='' OUTPUT
	,@MsgText          VARCHAR(200)='' OUTPUT
)
AS 
BEGIN
	SET NOCOUNT ON;
	
	--DECLARE @RequestOUTPUT TABLE (RequestId INT, RequestedBy INT, IsRequestedByParent BIT);
	DECLARE @CurDate DATETIME = GETUTCDATE(), @UserEmail VARCHAR(300);
	
	SELECT @UserEmail = UserEmail
	FROM
		UserInfo
	WHERE
		UserId = @RequestingUserId;
	
	
	IF EXISTS (SELECT 1 FROM ParentToPlayerRequest
				WHERE
					UserEmail = @UserEmail
					AND RequestStatus = 'Accepted')
	BEGIN
		-- map parent player whose request is pending in 'accepted' status
		INSERT INTO ParentPlayerMap
		(ParentUserId, PlayerUserId, CreatedDate)
		SELECT (CASE WHEN IsRequestedByParent = 1 THEN RequestedBy ELSE  @RequestingUserId END)
			,(CASE WHEN IsRequestedByParent = 1 THEN @RequestingUserId ELSE  RequestedBy END), @CurDate
		FROM
			ParentToPlayerRequest
		WHERE
			UserEmail = @UserEmail
			AND RequestStatus = 'accepted';
		
		-- update accepted status to joined
		UPDATE
			ParentToPlayerRequest
		SET
			RequestStatus = 'joined'
			,RequestedTo = @RequestingUserId
		WHERE
			UserEmail = @UserEmail
			AND RequestStatus = 'accepted';
		
		SET @MsgType = 'OK';
		SET @MsgText = 'OK';
	
	END;
	ELSE
	BEGIN
		SET @MsgType = 'OK';
		SET @MsgText = 'You do not have pending request';
	END;
	
	
END;