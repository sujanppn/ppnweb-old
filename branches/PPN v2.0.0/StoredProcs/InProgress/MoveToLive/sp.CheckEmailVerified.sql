
/*
	 Author:		Amrit Nepal
	 Create date:	September 23, 2020
	 Description:	Check if email is verified or not by UserId


Test:
		DECLARE @IsEmailVerified BIT = 0;
		EXEC [dbo].[sp.CheckEmailVerified]
		@UserId = 1336,
		@IsEmailVerified = ''

*/

ALTER PROCEDURE [dbo].[sp.CheckEmailVerified]
(
	@UserId INT,
	@IsEmailVerified BIT OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	SET NOCOUNT ON;
	
	DECLARE @UserEmail VARCHAR(200), @EmailVerified BIT = 0

	IF ISNULL(@Userid,0) = 0
	BEGIN
		SET @IsEmailVerified = 0
		SELECT @IsEmailVerified AS IsEmailVerified
		RETURN;
	END


	IF EXISTS (SELECT 1 FROM UserInfo WHERE UserId = @UserId AND DeletedDate IS NULL)
	BEGIN
		SELECT @UserEmail = UserEmail, @EmailVerified = @EmailVerified FROM UserInfo WHERE UserId = @UserId

		IF ISNULL(@EmailVerified,0) = 0 AND @UserEmail LIKE '%@starsandstripessports.com%'
		BEGIN
			UPDATE UserInfo SET EmailVerified=1 WHERE UserId = @UserId
			SET @IsEmailVerified = 1
			SELECT @IsEmailVerified AS IsEmailVerified
			RETURN;
		END

		IF ISNULL(@EmailVerified,0) = 0
			SET @IsEmailVerified = 0
		ELSE IF @EmailVerified = 1
			SET @IsEmailVerified = 1

		SELECT @IsEmailVerified AS IsEmailVerified
	END
	ELSE
	BEGIN
		SET @IsEmailVerified = 0
		SELECT @IsEmailVerified AS IsEmailVerified
		RETURN;
	END

END

