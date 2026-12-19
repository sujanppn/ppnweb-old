
/*
Created by:      Manoj Kumar Shrestha
Created Date:    08-Mar-2017
Desc:            Update Data to [dbo].[OrgPlayer] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[sp.OrgPlayerRank.Update]
@OrganizationId = 0
,@UserId = 0
,@PlayerId = 0
,@PlayerRank = null
,@RequestingUserId = 0
,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
,@MsgType =	@MsgType OUTPUT
,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText, @ReturnPrimaryID 

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.OrgPlayerRank.Update]
(
	@OrganizationId INT = 0
	,@UserId INT = 0
	,@PlayerId INT = 0
	,@PlayerRank INT = 0
	,@RequestingUserId INT = 0
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	-- case when player id is not given there should be organizationId AND UserId
	IF ISNULL(@PlayerId,0) = 0
	BEGIN
		-- Invalid Player case
		IF ISNULL(@OrganizationId,0) = 0 OR ISNULL(@UserId,0) = 0
		BEGIN
			SET @ReturnPrimaryID = ''
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Invalid Player'
			RETURN;
		END;
		ELSE
		BEGIN
			SELECT @PlayerId = PlayerId FROM [dbo].[OrgPlayer] WITH (NOLOCK)
			WHERE OrganizationId = @OrganizationId
			AND UserId = @UserId
			AND DeletedDate IS NULL;
			
			-- invalid player case
			IF ISNULL(@PlayerId,0) = 0
			BEGIN
				SET @ReturnPrimaryID = ''
				SET @MsgType = 'ERROR'
				SET @MsgText = 'Invalid Player'
				RETURN;
			END;
		END;
	END;
	
	-- if player is deleted
	IF EXISTS (SELECT 1 FROM [dbo].[OrgPlayer]
				WHERE PlayerId = @PlayerId
				AND DeletedDate IS NOT NULL)
	BEGIN
		SET @ReturnPrimaryID = ''
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Player is already deleted'
		RETURN;
	END;
	
	
	IF @PlayerRank = 0
		SET @PlayerRank = NULL; 
	
	
	UPDATE 
		[dbo].[OrgPlayer]
	SET
		PlayerRank = @PlayerRank
	WHERE
		PlayerId = @PlayerId;
		
	SET @ReturnPrimaryID = @PlayerId
	SET @MsgType = 'OK'
	SET @MsgText = 'PlayerRank updated'
		
	

END;