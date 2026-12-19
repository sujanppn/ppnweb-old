/*
Created by:      Manoj Kumar Shrestha
Created Date:    16-Jun-2017
Desc:            To Get Data From [dbo].[AuthRefreshToken]
Test: 
EXEC [dbo].[sp.AuthRefreshToken.SetExpire]
	@UserId	 = 3
	,@UserName  = ''
	,@TokenGuid  = ''
	,@DeviceId = ''
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.AuthRefreshToken.SetExpire]
(
	@UserId	INT = 0
	,@UserName VARCHAR(100) = ''
	,@TokenGuid VARCHAR(80) = ''
	,@DeviceId VARCHAR(300) = ''
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurDate DATE = GETUTCDATE();
	
	IF ISNULL(@UserId,0) = 0 AND ISNULL(@UserName,'') =  '' AND  ISNULL(@TokenGuid,'') =  '' AND  ISNULL(@DeviceId,'') =  ''
	BEGIN
		RETURN;
	END;
	
	-- select UserId from given username
	IF ISNULL(@UserId,0) = 0 AND ISNULL(@UserName,'') <> '' 
	BEGIN
		SELECT @UserId = UserId
		FROM
			UserInfo 
		WHERE
			UserName = @UserName;
	END
	
	UPDATE
		[dbo].[AuthRefreshToken] 
	SET 
		ExpiredDate = @CurDate
	WHERE
		UserId = (CASE WHEN ISNULL(@UserId,0) = 0 THEN UserId ELSE @UserId END)
		AND TokenGuid = (CASE WHEN ISNULL(@TokenGuid,'') = '' THEN TokenGuid ELSE @TokenGuid END)
		AND ISNULL(DeviceId,'') = (CASE WHEN ISNULL(@DeviceId,'') = '' THEN ISNULL(DeviceId,'') ELSE @DeviceId END)
	
END;

