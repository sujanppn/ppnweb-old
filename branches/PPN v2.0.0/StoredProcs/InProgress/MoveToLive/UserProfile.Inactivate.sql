/* This procedure is used to Inactivate the UserProfile
Created by:      Manoj Kumar Shrestha
Created Date:    01-Oct-2018
Desc:           
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)
EXEC [dbo].[UserProfile.Inactivate] 
@UserId = ''
,@RequestingUserId = 0
,@MsgType =	@MsgType OUTPUT
,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText, @ReturnPrimaryID 

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/
CREATE PROCEDURE [dbo].[UserProfile.Inactivate] 
(
	@UserId		INT,
	@RequestingUserId INT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
)
AS
BEGIN

	SET NOCOUNT ON;
	DECLARE @CurDate DATETIME = GETUTCDATE()
	
	IF @UserId <> @RequestingUserId
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'You do not have permission';
		RETURN;
	END;
	
	
	--==========
	UPDATE
		UserInfo
	SET
		DeletedDate = @CurDate
	WHERE
		UserId = @UserId
		AND DeletedDate IS NULL;
		
	--===========	
	UPDATE
		UserProfile
	SET
		DeletedDate = @CurDate
	WHERE
		UserId = @UserId
		AND DeletedDate IS NULL;
	
	--=============	
	UPDATE
		OrgPlayer
	SET
		DeletedDate = @CurDate
		,DeletedBy = @RequestingUserId
	WHERE
		UserId = @UserId
		AND DeletedDate IS NULL;
	
	--=============	
	UPDATE
		OTR
	SET
		OTR.DeletedDate = @CurDate
		,OTR.DeletedBy = @RequestingUserId
	FROM
		OrgSeasonTeamRoster OTR
	INNER JOIN
		OrgPlayer OP
		ON OP.PlayerId = OTR.PlayerId
	WHERE
		OP.UserId = @UserId
		AND OTR.DeletedDate IS NULL;
	
	--=============	

	SET @MsgType = 'OK'
	SET @MsgText = 'OK'
		
END;