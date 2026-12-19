


/*THIS PROCEDURE IS USED TO Insert data into UserInfo, UserProfile and OrgPlayer Table
@Created By: Manoj Kumar Shrestha
Created Date: 15-Jul-2016
Test: 
	EXEC [dbo].[sp.xlPlayer.Import] 
		@SerialNumber = 1
		,@ImportNumber = 1
		,@ImportBy = 3144
		,@OrganizationId  = 22

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.xlPlayer.Import]
(
	@SerialNumber 	INT = 0
	,@ImportNumber	INT
	,@ImportBy INT = 0 
	,@OrganizationId INT = 0
)
AS
BEGIN

	DECLARE  @FirstName VARCHAR(50), @LastName VARCHAR(50), @PlayerEmail VARCHAR(300), @Dob DATE
	, @Gender VARCHAR(10),@PhoneNumber VARCHAR(20), @JerseyNumber INT, @JoinDate DATETIME
	,@ParentEmail VARCHAR(300),	 @SeasonTeamId INT	
	,@HitDominantSide VARCHAR(10), @ThrowDominantSide VARCHAR(10), @PositionId INT, @PositionName VARCHAR(60)
	
	DECLARE @PositionShortName1 VARCHAR(50), @PositionShortname2 VARCHAR(50), @ParentName VARCHAR(100)
		,@ParentPhone VARCHAR(100),@ParentEmail2 VARCHAR(300), @CellPhone VARCHAR(30),@MiddleName VARCHAR(200)
	
	IF @ImportBy = 0 
		SET @ImportBy = NULL;
	
	DECLARE @UserInfoOutput table ( ID int )
	DECLARE @PlayerOutput TABLE (ID INT)
	DECLARE @RosterOutput TABLE (ID INT);
	
	DECLARE @UserId INT, @SportsId INT, @StatusId INT, @MemberTypeId INT, @TeamRosterId INT, @PlayerId INT;
	
	--== select Active Status Id
	SELECT @StatusId = StatusId FROM ContractStatus 
	WHERE 
		Usefor = 'contract' 
		AND StatusName = 'Active' 
		AND DeletedDate IS NULL;
		
	--====
	SELECT @MemberTypeId = MemberTypeId FROM MemberType 
	WHERE
		ShortName = 'PL' 
		AND DeletedDate IS NULL;
	
	-- DECLARING CURSOR
	DECLARE Cur_Player CURSOR FOR
		SELECT SerialNumber,FirstName,[LastName],PlayerEmail,[Gender],[ParentPhone],[ParentEmail],PositionShortName1
			,PositionShortname2,ParentName,DOB, ParentEmail2, CellPhone, MiddleName
		FROM 
			[dbo].[XLPlayer] WITH (NOLOCK)
		WHERE 
			ImportNumber = @ImportNumber
			AND SerialNumber = (CASE WHEN ISNULL(@SerialNumber,0) = 0 THEN SerialNumber ELSE @SerialNumber END)
			AND (ImportedFlag IS NULL OR ImportedFlag = 0);
		
		-- OPENIGN CURSOR
		OPEN Cur_Player
		
		-- FETCHING DATA FROM CURSOR
		FETCH NEXT FROM Cur_Player
		INTO @SerialNumber, @FirstName, @LastName, @PlayerEmail, @Gender, @ParentPhone
			, @ParentEmail, @PositionShortName1, @PositionShortname2, @ParentName,@DOB,@ParentEmail2, @CellPhone,@MiddleName
		--LOOPING THE CURSOR
		WHILE @@FETCH_STATUS = 0 
		BEGIN
						
			IF @Gender IS NULL
				SET @Gender = 'M'
			IF @JoinDate IS NULL
				SET @JoinDate = GETDATE();
				
			SELECT @SportsId = DefaultSportsId FROM [dbo].[OrganizationInfo] WITH (NOLOCK)
				WHERE OrganizationId = @OrganizationId;
			
			-- check player email already exists in system or not 
			IF EXISTS (SELECT 1 FROM UserInfo WHERE UserEmail = @PlayerEmail and DeletedDate IS NULL)
			BEGIN 
				INSERT INTO ImportErrorLog (SerialNumber, ImportNumber, ErrorNumber, ErrorMessage
				, TableName, ErrorDate, ImportBy,ManualError)
				VALUES (@SerialNumber,@ImportNumber, ERROR_NUMBER(), ERROR_MESSAGE()
				, 'UserInfo', GetUTCDate(), @ImportBy, 'Email already exists in system');
				GOTO FETCH_STATEMENT;
			END;
			
			BEGIN TRANSACTION PlayerInsert
			--== INSERTING DATA IN 'UserInfo' Table
			BEGIN TRY
			INSERT INTO [dbo].[UserInfo]
				(
					[DefUserId]
				   ,[UserName]
				   ,[FirstName]
				   ,[LastName]
				   ,[UserEmail]
				   ,[UserPassword]
				   ,[EditionCategoryId]
				   ,[EmailVerified]
				   ,[ReceiveInfo]
				   ,[ReferenceFrom]
				   ,[RegisterDate]
				   ,[PreventLogin]
				   ,[InitialPasswordChange]
				   ,[PreventLoginNote]
				   ,[LastLogin]
				   ,[UserStatus]
				   ,[CreatedDate]
				   ,ImportId
				   ,MiddleName
				)
			Output inserted.UserId into @UserInfoOutput -- this will insert the currently inserted identity Userid value into @IdentityOutput Table
			VALUES
				(
					NULL
					, @PlayerEmail
					, @FirstName
					, @LastName
					, @PlayerEmail
					, 'COd9PeCwQpu6jge8zvTbfw=='  -- Default Password 123456
					, 1
					, 1
					, 1
					, 'Internet'
					, GETUTCDATE()
					, 0
					, 0
					, NULL
					, NULL
					, 0
					, GETUTCDATE()
					,@ImportNumber
					,@MiddleName
				);
			
			SET @UserId = (select TOP 1 ID from @UserInfoOutput ORDER BY ID DESC);
			
			END TRY
			
			BEGIN CATCH
				Rollback TRANSACTION PlayerInsert;
				INSERT INTO ImportErrorLog (SerialNumber, ImportNumber, ErrorNumber, ErrorMessage
				, TableName, ErrorDate, ImportBy, ManualError)
				VALUES (@SerialNumber,@ImportNumber, ERROR_NUMBER(), ERROR_MESSAGE()
				, 'UserInfo', GetUTCDate(), @ImportBy, 'Error in inserting Userinfo table');
				GOTO FETCH_STATEMENT;
			END CATCH
			
			
			BEGIN TRY
			-- INSERTING DATA INTO UserProfile	
			INSERT INTO [dbo].[UserProfile]
				(
					[UserId]
				   ,[BirthDate]
				   ,[EthnicityId]
				   ,[Gender]
				   ,[SocialSecurityNumber]
				   ,[MaritalStatusId]
				   ,[Biography]
				   ,[UserProfileImage]
				   ,[SportsId]
				   ,[GuestPositionId]
				   ,[CollegeUniversity]
				   ,[UserRoleId]
				   ,[OrganizationId]
				   ,[TeamId]
				   ,[Height]
				   ,[Weight]
				   ,[WeightUnitId]
				   ,[DailyCalorie]
				   ,[AvailableId]
				   ,[UnAvailableNote]
				   ,[IsActive]
				   ,[CreatedDate]
				   ,PhoneNumber
				   ,CellNumber
				   ,ParentEmail1
				   ,ParentEmail2
				)
				 VALUES
				(
					@UserId
					,@DOB   -- CAST(REPLACE(@DateOfBirth,'-','') AS DATETIME)  -- DateOfBirth should be in 'YYYY-MM-DD' FORMAT
					, 1
					, @Gender
					, NUll
					, NULL
					, NULL
					, NULL
					, @SportsId
					, NULL
					, NULL
					, NULL
					, @OrganizationId
					, NULL
					, NULL
					, NULL
					, NULL
					, NULL
					, 1 
					, NULL
					, NULL
					, getUTCdate()
					,@ParentPhone
					,@CellPhone
					,@ParentEmail
					,@ParentEmail2
				);
			END TRY
			
			BEGIN CATCH
				ROLLBACK TRANSACTION PlayerInsert;
				INSERT INTO ImportErrorLog (SerialNumber, ImportNumber, ErrorNumber, ErrorMessage
				, TableName, ErrorDate, ImportBy,UserId,ManualError)
				VALUES (@SerialNumber,@ImportNumber, ERROR_NUMBER(), ERROR_MESSAGE()
				, 'UserProfile', GetUTCDate(), @ImportBy, @UserId,'Error in inserting UserProfile table');
				
				GOTO FETCH_STATEMENT;
			END CATCH
			
			BEGIN TRY
				-- inserting into OrgUserStatus
				INSERT INTO OrgUserStatus
					(OrganizationId, UserId, UserStatusId, EffectiveDate, CreatedBy, CreatedDate)
					values(@OrganizationId, @UserId, (select StatusId FROM ContractStatus WHERE LookupName = 'activeUserstatus')
					,getutcdate(), @ImportBy, getutcdate())
			END TRY
			BEGIN CATCH
				ROLLBACK TRANSACTION PlayerInsert;
				INSERT INTO ImportErrorLog (SerialNumber, ImportNumber, ErrorNumber, ErrorMessage, TableName, ErrorDate, ImportBy,UserId)
				VALUES (@SerialNumber,@ImportNumber, ERROR_NUMBER(), ERROR_MESSAGE(), 'OrgUserstatus', GetUTCDate(), @ImportBy, @UserId);
				
				GOTO FETCH_STATEMENT;
			END CATCH


			
			BEGIN TRY
			-- INSERT Date Into 'OrgPlayer'
			INSERT INTO [dbo].[OrgPlayer]
				(
				   [UserId]
				   ,[OrganizationId]
				   ,[SportsId]
				   ,[ContractStatusId]
				   ,[MemberStatusId]
				   ,[JoinDate]
				   ,[JoinStatus]
				   ,[LastStatus]
				   ,[ReleaseDate]
				   ,[ReferredBy]
				   ,[LastRosterDate]
				   ,[MemberTypeId]
				   ,[IsActive]
				   ,[CreatedBy]
				   ,[CreatedDate]
				)
				Output inserted.PlayerId into @PlayerOutput -- this will insert the currently inserted identity PlayerId value into @PlayerOutput Table
				VALUES
				(
					@UserId
					, @OrganizationId
					, @SportsId
					, @StatusId
					, NULL
					, @JoinDate
					, 'M'
					, 'M'
					, NULL
					, NULL
					, NULL
					, @MemberTypeId
					, 1
					, @ImportBy
					, GetUTCDate()
				);
				
				SET @PlayerId = (select TOP 1 ID from @PlayerOutput ORDER BY ID DESC);
				
			END TRY
			
			BEGIN CATCH
				ROLLBACK TRANSACTION PlayerInsert;
				INSERT INTO ImportErrorLog (SerialNumber, ImportNumber, ErrorNumber, ErrorMessage
				, TableName, ErrorDate, ImportBy, UserId, ManualError
				)
				VALUES (@SerialNumber,@ImportNumber, ERROR_NUMBER(), ERROR_MESSAGE()
				, 'OrgPlayer', GetUTCDate(), @ImportBy, @UserId,'Error in inserting orgPlayer Table');
				
				GOTO FETCH_STATEMENT;
			END CATCH
				
			UPDATE 
				[dbo].[XLPlayer]
			SET ImportedFlag = 1
			WHERE ImportNumber = @ImportNumber
			AND SerialNumber = isnull(@SerialNumber,SerialNumber);
			
			COMMIT TRANSACTION PlayerInsert;
			FETCH_STATEMENT:
			-- FETCHING DATA FROM CURSOR
			FETCH NEXT FROM Cur_Player
			INTO @SerialNumber, @FirstName, @LastName, @PlayerEmail, @Gender, @ParentPhone
			, @ParentEmail, @PositionShortName1, @PositionShortname2, @ParentName,@DOB,@ParentEmail2, @CellPhone,@MiddleName;
			
			
		
		END;
		
		CLOSE Cur_Player;
		DEALLOCATE Cur_Player;
		

END;

