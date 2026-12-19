
/*
-- Author:		Amrit Nepal
-- Create date: January 1, 2020
-- Description:	Get the basic details of user using UserId or UserEmail

Note:
	 Parameter UserId is used for getting player details in case of player contacted Partner
	 Parameter OrganizationId and UserEmail is used to get DontSendEmail flag details before sending emails

Test:
		EXEC [dbo].[sp.GetUserBasicInfo]
	--	@UserEmail = 'kellyahrens@starsandstripessports.com',
		@UserId = 944,
		@OrganizationId = 29

*/

ALTER PROCEDURE [dbo].[sp.GetUserBasicInfo]
(
	@UserId INT = 0
	,@UserEmail VARCHAR(100) = NULL
	,@OrganizationId INT = 0

)	
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	SET NOCOUNT ON;

	CREATE TABLE #Tmp_User (Id INT IDENTITY(1,1), FullName VARCHAR(200), UserEmail VARCHAR(200), UserPhone VARCHAR(20), UserType VARCHAR(20), DontSendEmail BIT)

	IF(@UserId>0)
	BEGIN
		INSERT INTO #Tmp_User (FullName, UserEmail, UserPhone, UserType, DontSendEmail)
		SELECT CONCAT(UI.FirstName, ' ', UI.LastName) AS FullName, UI.UserEmail AS UserEmail, UP.PhoneNumber AS UserPhone, EC.EditionCategoryName AS UserType,
		ISNULL(UI.DontSendEmail,0) AS DontSendEmail
		FROM UserInfo UI
		INNER JOIN UserProfile UP
		ON UI.UserId = UP.UserId
		INNER JOIN EditionCategory EC
		ON EC.EditionCategoryId = UI.EditionCategoryId
		WHERE UP.UserId = @UserId
		AND UI.DeletedDate IS NULL
		AND UP.DeletedDate IS NULL

		SELECT FullName, UserEmail, UserPhone, UserType, DontSendEmail FROM #Tmp_User
	END
	ELSE IF (@UserEmail <> '')
	BEGIN
		INSERT INTO #Tmp_User (FullName, UserEmail, UserPhone, UserType, DontSendEmail)
		SELECT CONCAT(UI.FirstName, ' ', UI.LastName) AS FullName, UI.UserEmail AS UserEmail, UP.PhoneNumber AS UserPhone, EC.EditionCategoryName AS UserType,
		ISNULL(UI.DontSendEmail,0) AS DontSendEmail
		FROM UserInfo UI
		LEFT JOIN UserProfile UP
		ON UI.UserId = UP.UserId
		INNER JOIN EditionCategory EC
		ON EC.EditionCategoryId = UI.EditionCategoryId
		WHERE UI.UserEmail = @UserEmail
		AND UI.DeletedDate IS NULL
		AND UP.DeletedDate IS NULL

		-- If any user's DontSendEmail flag is FALSE, but is terminated for particular organization then make it TRUE so they don't get any emails
		IF EXISTS (SELECT 1 FROM #Tmp_User WHERE DontSendEmail = 0)
		BEGIN
			IF ISNULL(@OrganizationId,0) <> 0
			BEGIN

				IF EXISTS(
					SELECT 1 FROM VWOrgUserLatestStatus VW
					INNER JOIN ContractStatus CS
					ON VW.UserStatusId = CS.StatusId
					WHERE VW.OrganizationId = @OrganizationId
					AND VW.UserId = (SELECT UserId FROM UserInfo WHERE UserEmail = @UserEmail AND DeletedDate IS NULL)
					AND CS.StatusName = 'Terminated')
						BEGIN
							UPDATE #Tmp_User SET DontSendEmail = 1 WHERE Id = 1
						END

				-- If any user's DontSendEmail flag is FALSE, but user has Unsubscribed from that organization then make it TRUE so they don't get any emails
				SELECT @UserId = UserId FROM UserInfo WHERE UserEmail = @UserEmail
				IF EXISTS (SELECT 1 FROM [dbo].[EmailUnsubscribed] WHERE UserId = @UserId AND OrganizationId = @OrganizationId AND DeletedDate IS NULL)
				BEGIN
					UPDATE #Tmp_User SET DontSendEmail = 1 WHERE Id = 1
				END
			END
		END

		SELECT FullName, UserEmail, UserPhone, UserType, DontSendEmail FROM #Tmp_User
	END

	DROP TABLE #Tmp_User;
END

