/* THIS PROCEDURE IS USED TO UPDATE DEFAULT SETTING OF USER
Created by:      Manoj Kumar Shrestha
Created Date:    14-May-2018
Desc:            update [dbo].[UserProfile] 
Test:

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)
EXEC [dbo].[sp.User.DefaultSetting.Update]
	@UserId		 = 3
	,@ActionFor = 'C'
	,@DefaultSportsId	= null
	,@DefaultOrganizationId	= 2
	,@DefaultCalendarView	= 'Week'
	,@MsgType =	@MsgType OUTPUT
	,@MsgText =	@MsgText OUTPUT
	
SELECT @MsgType, @MsgText
*/

/*
Updated By:
Change Log Date: 
Desc: 

*/


alter PROCEDURE [dbo].[sp.User.DefaultSetting.Update]
(
	@UserId		INT
	,@ActionFor VARCHAR(3) = 'O'  -- 'O' for Organization, 'S' for Sports, 'C' for Calendar view
	,@DefaultSportsId	INT = NULL
	,@DefaultOrganizationId	INT = NULL
	,@DefaultCalendarView	VARCHAR(40) = NULL
	,@RequestingUserId	INT = NULL
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	IF @DefaultSportsId = 0
		SET @DefaultSportsId = NULL;
		
	IF @DefaultOrganizationId = 0
		SET @DefaultOrganizationId = NULL;
	
	-- IF USER EXISTS
	IF EXISTS (SELECT 1 FROM [dbo].[UserProfile] WHERE UserId = @UserId)
		AND @UserId = @RequestingUserId
	BEGIN
		IF @ActionFor = 'S'
		BEGIN
			UPDATE 
				[dbo].[UserProfile]
			SET
				DefaultSportsId = @DefaultSportsId
			WHERE
				UserId = @UserId;
		END;
		ELSE IF @ActionFor = 'o'
		BEGIN
			UPDATE 
				[dbo].[UserProfile]
			SET
				DefaultOrganizationId = @DefaultOrganizationId
			WHERE
				UserId = @UserId;
		END;
		IF @ActionFor = 'C'
		BEGIN
			UPDATE 
				[dbo].[UserProfile]
			SET
				DefaultCalendarView = @DefaultCalendarView
			WHERE
				UserId = @UserId;
		END;
			
		SET @MsgType = 'OK'
		SET @MsgText = 'User default settings updated successfully'
	END;
	ELSE
	BEGIN
		SET @MsgType = 'ERROR';
		SET @MsgText = 'User not found or not a valid request'
	END;

END;