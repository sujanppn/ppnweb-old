
/* 
Created by:      Amrit Nepal
Created Date:    September 16, 2020
Desc:            To update status that push notification was sent
Test: 

EXEC [dbo].[sp.InsertUserDetailsForPushNotification]
	@Title = 'PPN Sports',
	@TextMobile = 'New Android App available in Play Store',
	@Code = 'ANDROID1',					-- it can be anything for example NEWAPP, FIXES-DONE, or anything but never used code
	@SmartphonePlatform = 'android'			-- this should be either ios, android or both
	

SELECT TOP 50 * FROM SendSystemPushNotification ORDER BY 1 DESC

*/


ALTER PROCEDURE [dbo].[sp.InsertUserDetailsForPushNotification]
(	
	@Title VARCHAR(200),
	@TextMobile VARCHAR(1000),
	@Code VARCHAR(30),
	@SmartphonePlatform VARCHAR(20)
) AS 

BEGIN
	
	IF ISNULL(@SmartphonePlatform,'') <>'' AND ISNULL(@Code,'')<>'' AND ISNULL(@Title,'')<>'' AND ISNULL(@TextMobile,'')<>''
	BEGIN

		-- code that is used should be unique
		IF NOT EXISTS (SELECT 1 FROM SendSystemPushNotification WHERE Code = @Code)
		BEGIN
				CREATE TABLE #Tmp_Users (Id INT PRIMARY KEY IDENTITY(1,1), UserId INT)
				DECLARE @numrows INT, @i INT;
				DECLARE @UserId INT;
		
				IF @SmartphonePlatform = 'ios'
				BEGIN
					INSERT INTO #Tmp_Users
					SELECT DISTINCT UserId 
					FROM MobileDevice MD
					WHERE SmartphonePlatform = 'ios'
					AND Active = 1
			
					SET @i = 1
					SET @numrows = (SELECT COUNT(*) FROM #Tmp_Users)
					IF @numrows > 0
						WHILE (@i <= (SELECT MAX(Id) FROM #Tmp_Users))
						BEGIN
							SET @UserId = (SELECT UserId FROM #Tmp_Users WHERE Id = @i)

							IF @UserId > 0
							BEGIN
								INSERT INTO SendSystemPushNotification (UserId, Title, TextMobile, Code, IsSent, SmartphonePlatform) VALUES
								(@UserId, @Title, @TextMobile, @Code, 0, @SmartphonePlatform)
							END
					
							SET @i = @i + 1
						END
				END

				ELSE IF @SmartphonePlatform = 'android'
				BEGIN
					INSERT INTO #Tmp_Users
					SELECT DISTINCT UserId
					FROM MobileDevice MD
					WHERE SmartphonePlatform = 'android'
					AND Active = 1

					SET @i = 1
					SET @numrows = (SELECT COUNT(*) FROM #Tmp_Users)
					IF @numrows > 0
						WHILE (@i <= (SELECT MAX(Id) FROM #Tmp_Users))
						BEGIN
					
							SET @UserId = (SELECT UserId FROM #Tmp_Users WHERE Id = @i)

							IF @UserId > 0
							BEGIN
								INSERT INTO SendSystemPushNotification (UserId, Title, TextMobile, Code, IsSent, SmartphonePlatform) VALUES
								(@UserId, @Title, @TextMobile, @Code, 0, @SmartphonePlatform)
							END
					
							SET @i = @i + 1
						END
				END

				ELSE IF @SmartphonePlatform = 'both'
				BEGIN
					INSERT INTO #Tmp_Users
					SELECT DISTINCT UserId 
					FROM MobileDevice MD
					WHERE 
						 Active = 1

					SET @i = 1
					SET @numrows = (SELECT COUNT(*) FROM #Tmp_Users)
					IF @numrows > 0
						WHILE (@i <= (SELECT MAX(Id) FROM #Tmp_Users))
						BEGIN
					
							SET @UserId = (SELECT UserId FROM #Tmp_Users WHERE Id = @i)

							IF @UserId > 0
							BEGIN
								INSERT INTO SendSystemPushNotification (UserId, Title, TextMobile, Code, IsSent, SmartphonePlatform) VALUES
								(@UserId, @Title, @TextMobile, @Code, 0, @SmartphonePlatform)
							END
					
							SET @i = @i + 1
						END
				END

				DROP TABLE #Tmp_Users
		END
		ELSE
		BEGIN
			SELECT 'Code already exists. Please use new code' AS ERROR
		END
		
	END
	ELSE
	BEGIN
		SELECT 'One or more parameters are empty. Please check!' AS ERROR
	END

END;
