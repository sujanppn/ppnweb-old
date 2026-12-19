/*
Created by:      Manoj Kumar Shrestha
Created Date:    11-Oct-2017
Desc:            Update Data to [dbo].[UserNotificationUnsubscribe] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)

EXEC [dbo].[sp.UserNotificationUnsubscribe.Update]
@OrganizationId = 0
,@UserId = 0
,@ApplyToAllOrg = 0
,@ModuleXML = '<ArrayOfModule> 
				<Modules> 
					<ModuleCode></ModuleCode> <BlockPushNotification>1</BlockPushNotification><BlockEmail>0</BlockEmail>
				</Modules>
				</ArrayOfModul>'
,@RequestingUserId = 3
,@MsgType =	@MsgType OUTPUT
,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.UserNotificationUnsubscribe.UpdateBulk]
(
	@OrganizationId INT = 0
	,@UserId INT = 0
	,@ApplyToAllOrg BIT = 0
	,@ModuleXML XML
	,@RequestingUserId INT = 0
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @ShortName VARCHAR(20)
	
	--SELECTING XML value in to table
	SELECT
		@OrganizationId AS OrganizationId
		,@UserId AS UserId
		,doc.col.value('ModuleCode[1]','VARCHAR(50)') AS ModuleCode
		, doc.col.value('BlockPushNotification[1]','BIT') As BlockPushNotification
		, doc.col.value('BlockEmail[1]','BIT') As BlockEmail
	INTO #Tmp_Modules
	FROM @ModuleXML.nodes('/ArrayOfModule/Modules') doc(col);
	
	
	IF ISNULL(@OrganizationId,0) = 0 
	BEGIN
		-- FIND OUT USER IS PLAYER OR COACH
		SELECT @ShortName = ShortName FROM 
			UserInfo UI
		INNER JOIN
			EditionCategory  EC
			ON UI.EditionCategoryId = EC.EditionCategoryId
		WHERE
			UI.UserId = @UserId;
		
		
		CREATE TABLE #Tmp_Organization ( OrganizationId INT);
		--GET THE ASSOCIATE ORGANIZATION OF USER
		
		--=== Player Case ===========
		IF @ShortName = 'PL'
		BEGIN
			INSERT INTO #Tmp_Organization (OrganizationId)
			SELECT OrganizationId
			FROM
				OrgPlayer
			WHERE
				UserId = @UserId;
		END;
	
		--==== Coach Case =========
		IF @ShortName = 'CO'
		BEGIN
			INSERT INTO #Tmp_Organization (OrganizationId)
			SELECT OrganizationId
			FROM
				OrganizationCoach
			WHERE
				UserId = @UserId;
		END;
		
		SELECT O.OrganizationId , T.UserId, T.ModuleCode, T.BlockPushNotification, T.BlockEmail
		INTO #Tmp_AllOrgModules
		FROM
			#Tmp_Modules T
		CROSS JOIN
			#Tmp_Organization O
		
		--======= INSERT ===========
		INSERT INTO UserNotificationUnsubscribe
		(OrganizationId, UserId, ModuleCode, BlockPushNotification, BlockEmail)
		SELECT T.OrganizationId , T.UserId, T.ModuleCode, T.BlockPushNotification, T.BlockEmail
		FROM 
			#Tmp_AllOrgModules T
		LEFT JOIN
			UserNotificationUnsubscribe U
			ON T.OrganizationId = U.OrganizationId
			AND T.UserId = U.UserId
			AND T.ModuleCode = U.ModuleCode
		WHERE
			U.OrganizationId IS NULL;
		
		--======= UPDATE ===========
		UPDATE
			U
		SET
			U.BlockPushNotification = T.BlockPushNotification
			,U.BlockEmail = T.BlockEmail
		FROM
			UserNotificationUnsubscribe U
		INNER JOIN
			#Tmp_AllOrgModules T
			ON T.OrganizationId = U.OrganizationId
			AND T.UserId = U.UserId
			AND T.ModuleCode = U.ModuleCode
		
		--======= DELETE ===========
		-- DELETE THE RECORD IF MODULE IS NOT GIVEN FROM PARAMETER
		DELETE U
		FROM
			UserNotificationUnsubscribe U
		LEFT JOIN
			#Tmp_AllOrgModules T
			ON U.OrganizationId = T.OrganizationId
			AND U.UserId = T.UserId
			AND U.ModuleCode = T.ModuleCode
		WHERE
			U.UserId = @UserId
			AND T.OrganizationId IS NULL
			
		SET @MsgType =	'OK'
		SET @MsgText = 'OK'
	END;
	ELSE -- Organization is choosed
	BEGIN
		
		MERGE 
			UserNotificationUnsubscribe U
		USING
			#Tmp_Modules T
			ON U.OrganizationId = T.OrganizationId
			AND U.UserId = T.UserId
			AND U.ModuleCode = T.ModuleCode
		WHEN MATCHED THEN
			UPDATE SET U.BlockPushNotification = T.BlockPushNotification
					,U.BlockEmail = T.BlockEmail
		WHEN NOT MATCHED BY TARGET THEN
			INSERT (OrganizationId, UserId, ModuleCode, BlockPushNotification, BlockEmail)
			VALUES(T.OrganizationId, T.UserId, T.ModuleCode, T.BlockPushNotification, T.BlockEmail);
		
		-- DELETE THE RECORD IF MODULE IS NOT GIVEN FROM PARAMETER
	/*	DELETE U
		FROM
			UserNotificationUnsubscribe U
		LEFT JOIN
			#Tmp_Modules T
			ON U.OrganizationId = T.OrganizationId
			AND U.UserId = T.UserId
			AND U.ModuleCode = T.ModuleCode
		WHERE
			U.OrganizationId = @OrganizationId
			AND U.UserId = @UserId
			AND T.OrganizationId IS NULL*/
		
		SET @MsgType =	'OK'
		SET @MsgText = 'OK'
	
	END;
	
	
	
	
END;