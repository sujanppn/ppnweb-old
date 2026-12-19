
/* Request to accept as parent/player map
1.If Parent request to Player : 
	a) Player not exists case : create Player Profile : then Direct join as into ParentPlayerMap table
	b) Player already exists case: request to Player, Player get notification/mail then after player accept the request and join to the ParentPlayer table
2. If Player Request to Parent : Mail is sent with Guid, Parent click on link and create his/her profile then accept the request and at last join to parentPlayerMap table.

Created by:      Manoj Kumar Shrestha
Created Date:    26-Oct-2017
Desc:            

Test:
DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100), @RequestGUID VARCHAR(80), @RequestStatus VARCHAR(20) 
EXEC [dbo].[sp.ParentPlayerMap.Request]
    @RequestFrom = 'parent'
	,@UserEmail	    = ''
	,@FirstName	    = ''
	,@LastName	    = ''
	,@DateOfBirth 	= 	NULL
	,@SportsId		= NULL
	,@Gender	= 'M'
	,@RequestingUserId	= 3
	,@RequestStatus = @RequestStatus OUTPUT
	,@RequestGUID = @RequestGUID OUTPUT
	,@MsgType	 =	@MsgType OUTPUT
	,@MsgText	 =	@MsgText OUTPUT
	
	
SELECT @MsgType MsgType, @MsgText MsgText, @RequestGUID AS RequestGUID, @RequestStatus as RequestStatus
*/

ALTER PROCEDURE [dbo].[sp.ParentPlayerMap.Request]
(
	@RequestFrom		VARCHAR(10) = 'parent' -- parent, player
	,@RequestingUserId		INT
	,@UserEmail	    VARCHAR(200) = ''
	,@FirstName	    VARCHAR(100) = ''
	,@LastName	    VARCHAR(100) = ''
	,@DateOfBirth 	DATE = 	NULL
	,@SportsId		INT = NULL
	,@Gender		CHAR(1) = 'M'
	,@RequestStatus	VARCHAR(20) = NULL OUTPUT
	,@RequestGUID	VARCHAR(80) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT	
	,@OutUserId INT = NULL OUTPUT
)
AS 
BEGIN
	SET NOCOUNT ON;
	DECLARE @RequestedTo INT, @CurDate DATETIME = GETUTCDATE(), @UserId INT;
	DECLARE @RequestOUTPUT TABLE (RequestGUID VARCHAR(80))
	DECLARE @UserIdOUTPUT TABLE (Id INT);
	SET @RequestGUID = ''
	SET @OutUserId=0
	
	IF ISNULL(@UserEmail,'') = ''
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'UserEmail is required'
		RETURN;
	END;
	
	IF EXISTS (SELECT 1 FROM ParentToPlayerRequest
				WHERE UserEmail = @UserEmail
				AND RequestedBy = @RequestingUserId
				AND ISNULL(RequestStatus,'') <> 'cancelled')
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'You have already requested'
		RETURN;
	END;
	
	
	-- IF PARENT
	IF @RequestFrom = 'parent'
	BEGIN
		IF EXISTS (SELECT 1 FROM UserInfo UI
					WHERE UI.UserEmail = @UserEmail)
		BEGIN
			IF EXISTS (SELECT 1 FROM UserInfo UI
					INNER JOIN
						EditionCategory EC
						ON UI.EditionCategoryId = EC.EditionCategoryId
					WHERE UI.UserEmail = @UserEmail
					AND EC.ShortName = 'PL')
			BEGIN
				SELECT @RequestedTo = UserId
				FROM
					UserInfo 
				WHERE
					UserEmail = @UserEmail;
			END;
			ELSE
			BEGIN
				SET @MsgType = 'ERROR'
				SET @MsgText = 'User is not a player.'
				RETURN;
			END;
			
			INSERT INTO ParentToPlayerRequest
			(RequestedTo, FirstName, LastName, UserEmail,IsRequestedByParent, RequestedBy, RequestedDate)
			OUTPUT inserted.RequestGUID INTO @RequestOUTPUT
			VALUES
			(@RequestedTo,@FirstName, @LastName, @UserEmail, 1, @RequestingUserId, @CurDate);
			
			SELECT @RequestGUID = RequestGUID FROM @RequestOUTPUT
			SET @RequestStatus = 'REQUESTED'
			SET @MsgType = 'OK'
			SET @MsgText = 'OK'
		END;
		ELSE
		BEGIN
			--================ UserInfo =====
			INSERT INTO UserInfo
			([UserName] ,[FirstName]  ,[LastName] ,[UserEmail] ,[UserPassword]   
			,[EditionCategoryId], EmailVerified, ReceiveInfo
				,[ReferenceFrom] ,[RegisterDate]  ,[PreventLogin]
				,[InitialPasswordChange]  ,[PreventLoginNote] ,[LastLogin]  ,[CreatedDate])
			OUTPUT inserted.UserId INTO @UserIdOUTPUT
			VALUES
			(@UserEmail, @FirstName, @LastName, @UserEmail,'COd9PeCwQpu6jge8zvTbfw=='  
			,(SELECT EditionCategoryId FROM EditionCategory WHERE ShortName = 'PL') 
			,0 , 0
			, 'Internet', @CurDate, 0
			, 0, NULL, NULL, @CurDate );
			
			SELECT @UserId = Id FROM @UserIdOUTPUT;
			
			--======= UserProfile =============
			INSERT INTO [dbo].[UserProfile]
			(UserId, BirthDate, Gender, SportsId, CreatedDate)
			VALUES
			(@UserId, @DateOfBirth, @Gender, @SportsId, @CurDate);
			
			INSERT INTO [dbo].[PlayerDraft]
			(UserId, SportsId, IsActive, CreatedBy, CreatedDate)
			VALUES
			(@UserId, @SportsId, 1, NULL,  @CurDate)
			
			--======= ParentPlayerMap =============
			INSERT INTO ParentPlayerMap
				(ParentUserId, PlayerUserId, CreatedDate)
				VALUES
				(@RequestingUserId, @UserId,  @CurDate);
				
			SET @RequestGUID = ''
			SET @RequestStatus = 'JOINED'
			SET @OutUserId=@UserId
			SET @MsgType = 'OK'
			SET @MsgText = 'OK'
		END;
		
		
	END;
	ELSE IF @RequestFrom = 'player'
	BEGIN
		IF EXISTS (SELECT 1 FROM UserInfo UI
					WHERE UI.UserEmail = @UserEmail)
		BEGIN
			IF EXISTS (SELECT 1 FROM UserInfo UI
					INNER JOIN
						EditionCategory EC
						ON UI.EditionCategoryId = EC.EditionCategoryId
					WHERE UI.UserEmail = @UserEmail
					AND EC.ShortName = 'PR')
			BEGIN
				SELECT @RequestedTo = UserId
				FROM
					UserInfo 
				WHERE
					UserEmail = @UserEmail;
			END;
			ELSE
			BEGIN
				SET @MsgType = 'ERROR'
				SET @MsgText = 'User is not a parent.'
				RETURN;
			END;
		END;
		
		INSERT INTO ParentToPlayerRequest
		(RequestedTo, FirstName, LastName, UserEmail,IsRequestedByParent, RequestedBy, RequestedDate)
		OUTPUT inserted.RequestGUID INTO @RequestOUTPUT
		VALUES
		(@RequestedTo,@FirstName, @LastName, @UserEmail,0, @RequestingUserId, @CurDate);
		
		SELECT @RequestGUID = RequestGUID FROM @RequestOUTPUT
		SET @RequestStatus = 'REQUESTED'
		SET @MsgType = 'OK'
		SET @MsgText = 'OK'
	END;

END;