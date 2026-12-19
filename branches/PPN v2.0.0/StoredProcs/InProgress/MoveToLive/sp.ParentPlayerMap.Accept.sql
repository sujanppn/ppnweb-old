

/* Request to accept as parent/player map

Created by:      Manoj Kumar Shrestha
Created Date:    26-Oct-2017
Desc:            

Test:
DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@RequestStatus VARCHAR(20)
EXEC [dbo].[sp.ParentPlayerMap.Accept]
	@RequestId = 0
    ,@RequestGUID = ''
	,@RequestStatus = @RequestStatus OUTPUT
	,@MsgType	 =	@MsgType OUTPUT
	,@MsgText	 =	@MsgText OUTPUT	
	
SELECT @MsgType MsgType, @MsgText MsgText, @RequestStatus AS RequestStatus
*/

ALTER PROCEDURE [dbo].[sp.ParentPlayerMap.Accept]
(
	@RequestId			INT = 0
	,@RequestGUID  VARCHAR(60) = ''
	,@RequestingUserId INT = NULL
	,@RequestStatus VARCHAR(20) = '' OUTPUT
	,@MsgType           VARCHAR(10)='' OUTPUT
	,@MsgText          VARCHAR(200)='' OUTPUT
)
AS 
BEGIN
	SET NOCOUNT ON;
	
	DECLARE @CurDateTime DATETIME = GETUTCDATE(), @RequestedTo INT, @IsRequestedByParent BIT, @RequestedBy INT;
	
	SET @RequestStatus = ''
	IF ISNULL(@RequestGUID,'') <> ''
	BEGIN
		SELECT @RequestId = RequestId
		FROM
			ParentToPlayerRequest
		WHERE
			RequestGUID = @RequestGUID ;
	END;
	
	SELECT @RequestedTo = RequestedTo, @IsRequestedByParent = IsRequestedByParent, @RequestedBy = RequestedBy
	FROM
		ParentToPlayerRequest
	WHERE
		RequestId = @RequestId;
		
	IF @RequestingUserId <> @RequestedTo
	BEGIN
		SET @MsgType = 'ERROR';
		SET @MsgText = 'Parent/child request not for you.';
		RETURN;
	END;
	
	-- check user already responded to the request or not
	IF EXISTS (SELECT 1 FROM ParentToPlayerRequest
				WHERE
					RequestId = @RequestId
					AND RequestStatus IS NOT NULL)
	BEGIN
		SET @RequestStatus=(SELECT  RequestStatus FROM ParentToPlayerRequest
				WHERE
					RequestId = @RequestId);
		SET @MsgType = 'ERROR';
		SET @MsgText = 'You already have responded to this request';
		SET @RequestStatus=(SELECT RequestStatus FROM ParentToPlayerRequest
				WHERE RequestId = @RequestId)
		RETURN;
	END;
	
	
		
	--======= Requested user null means user is not registered to PPN now  -- redirect user to the registration page
	IF @RequestedTo IS NULL
	BEGIN
		UPDATE 
			ParentToPlayerRequest
		SET 
			RequestStatus = 'accepted'
			,StatusChangedDate = @CurDateTime
		WHERE
			RequestId = @RequestId ;
			
		SET @RequestStatus = 'accepted'
	END;
	ELSE
	BEGIN
		UPDATE 
			ParentToPlayerRequest
		SET 
			RequestStatus = 'joined'
			,StatusChangedDate = @CurDateTime
		WHERE
			RequestId = @RequestId ;
			
		-- if parent is requesting player to join	
		IF 	@IsRequestedByParent = 1
		BEGIN
			INSERT INTO ParentPlayerMap
			(ParentUserId, PlayerUserId, CreatedDate)
			VALUES
			(@RequestedBy, @RequestedTo,  @CurDateTime);
		END;
		ELSE
		BEGIN
			INSERT INTO ParentPlayerMap
			(ParentUserId, PlayerUserId, CreatedDate)
			VALUES
			(@RequestedTo, @RequestedBy,  @CurDateTime);
		END;
		
		SET @RequestStatus = 'joined'
	END;
	SET @MsgType = 'OK'
	SET @MsgText = 'OK'
	
	--=============
	
END;

