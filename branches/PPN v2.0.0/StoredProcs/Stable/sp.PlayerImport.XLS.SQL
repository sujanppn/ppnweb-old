

/*THIS PROCEDURE IS USED TO Insert data into UserInfo, UserProfile and OrgPlayer Table
@Created By: Manoj Kumar Shrestha
Created Date: 28-Dec-2015
Test: 
	EXEC [dbo].[sp.PlayerImport.XLS] 
		@SerialNumber = 1
		@ImportNumber = 1
		,@ImportBy = 3144


*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.PlayerImport.XLS]
(
	@SerialNumber 	INT = 0
	,@ImportNumber	INT
	,@ImportBy INT = 0
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE  @FirstName VARCHAR(50), @LastName VARCHAR(50), @PlayerEmail VARCHAR(300), @Dob DATETIME
	, @Gender VARCHAR(10),@PhoneNumber VARCHAR(20), @JerseyNumber INT, @JoinDate DATETIME
	,@ParentEmail VARCHAR(300),	@OrganizationId	INT, @SeasonTeamId INT	
	,@HitDominantSide VARCHAR(10), @ThrowDominantSide VARCHAR(10), @PositionId INT, @PositionName VARCHAR(60)
	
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
		SELECT [FirstName],[LastName],[PlayerEmail],[DateOfBirth],[Gender],[PhoneNumber],[JoinDate]
           ,[JerseyNumber],[ParentEmail],[OrganizationId],[SeasonTeamId],[HitDominantSide],[ThrowDominantSide]
		   ,[PlayerPositionId], [PlayerPositionName]
		FROM 
			[dbo].[PlayerImport] WITH (NOLOCK)
		WHERE 
			ImportNumber = @ImportNumber
			AND SerialNumber = (CASE WHEN ISNULL(@SerialNumber,0) = 0 THEN SerialNumber ELSE @SerialNumber END)
			AND (ImportedFlag IS NULL OR ImportedFlag = 0);
		
		-- OPENIGN CURSOR
		OPEN Cur_Player
		
		-- FETCHING DATA FROM CURSOR
		FETCH NEXT FROM Cur_Player
		INTO @FirstName, @LastName, @PlayerEmail, @Dob, @Gender, @PhoneNumber, @JoinDate
		,@JerseyNumber, @ParentEmail, @OrganizationId, @SeasonTeamId, @HitDominantSide, @ThrowDominantSide
		,@PositionId, @PositionName;
		
		--LOOPING THE CURSOR
		WHILE @@FETCH_STATUS = 0 
		BEGIN
						
			IF @Gender IS NULL
				SET @Gender = 'M'
			IF @JoinDate IS NULL
				SET @JoinDate = GETDATE();
				
			SELECT @SportsId = DefaultSportsId FROM [dbo].[OrganizationInfo] WITH (NOLOCK)
				WHERE OrganizationId = @OrganizationId;
			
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
				);
			
			SET @UserId = (select TOP 1 ID from @UserInfoOutput ORDER BY ID DESC);
			
			END TRY
			
			BEGIN CATCH
				INSERT INTO ImportErrorLog (SerialNumber, ImportNumber, ErrorNumber, ErrorMessage, TableName, ErrorDate, ImportBy)
				VALUES (@SerialNumber,@ImportNumber, ERROR_NUMBER(), ERROR_MESSAGE(), 'UserInfo', GetUTCDate(), @ImportBy);
				GOTO FETCH_STATEMENT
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
				)
				 VALUES
				(
					@UserId
					,@Dob   -- CAST(REPLACE(@DateOfBirth,'-','') AS DATETIME)  -- DateOfBirth should be in 'YYYY-MM-DD' FORMAT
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
				);
			END TRY
			
			BEGIN CATCH
				INSERT INTO ImportErrorLog (SerialNumber, ImportNumber, ErrorNumber, ErrorMessage, TableName, ErrorDate, ImportBy,UserId)
				VALUES (@SerialNumber,@ImportNumber, ERROR_NUMBER(), ERROR_MESSAGE(), 'UserProfile', GetUTCDate(), @ImportBy, @UserId);
				
				GOTO FETCH_STATEMENT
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
					, NULL
					, GetUTCDate()
				);
				
				SET @PlayerId = (select TOP 1 ID from @PlayerOutput ORDER BY ID DESC);
				
			END TRY
			
			BEGIN CATCH
				INSERT INTO ImportErrorLog (SerialNumber, ImportNumber, ErrorNumber, ErrorMessage, TableName, ErrorDate, ImportBy, UserId)
				VALUES (@SerialNumber,@ImportNumber, ERROR_NUMBER(), ERROR_MESSAGE(), 'OrgPlayer', GetUTCDate(), @ImportBy, @UserId);
				
				GOTO FETCH_STATEMENT;
			END CATCH
			
			--=== INSERT INTO Season Team Roster
			BEGIN TRY
				
				INSERT INTO [dbo].[OrgSeasonTeamRoster]
				   (
					[SeasonTeamId]
				   ,[PlayerId]
				   ,[JerseyNumber]
				   ,[AvailableId]
				   ,[UnavailableNote]
				   ,[IsActive]
				   ,[CreatedBy]
				   ,[CreatedDate]
				   ,[ContractStatusId]
				   )
				OUTPUT Inserted.TeamRosterId INTO @RosterOutput  -- this will insert the currently inserted identity TeamRosterId value into @RosterOutput Table
				VALUES
				( 
				@SeasonTeamId
				, @PlayerId
				, @JerseyNumber
				, 1
				, NULL
				, 1
				, @ImportBy
				, GetUTCDate()
				, @StatusId
				)
				
				SET @TeamRosterId = (select TOP 1 ID from @RosterOutput ORDER BY ID DESC);
			
			END TRY
			BEGIN CATCH
				INSERT INTO ImportErrorLog (SerialNumber, ImportNumber, ErrorNumber, ErrorMessage
				, TableName, ErrorDate, ImportBy, UserId)
				VALUES (@SerialNumber,@ImportNumber, ERROR_NUMBER(), ERROR_MESSAGE()
				, 'OrgSeasonTeamRoster', GetUTCDate(), @ImportBy, @UserId);
				
				GOTO FETCH_STATEMENT;
			END CATCH
			
			--======= SELECTING POSITION
			IF ISNULL(@PositionId,0) = 0
			BEGIN
				SET @PositionId = (SELECT PositionId FROM [dbo].[Position]
				WHERE
					SportsId = @SportsId
					AND PositionName = @PositionName);
			END;
				
			-- Insert into SeasonTeamRoster Player Position
			BEGIN TRY
				INSERT INTO [dbo].[OrgSeasonTeamRosterPlayerPosition]
					(
					[TeamRosterId]
					,[PlayerId]
					,[PositionId]
					,[PositionPriority]
					,[PositionColor]
					,[PositionScore]
					,[IsActive]
					,[CreatedBy]
					,[CreatedDate]
					)
				VALUES
					(
					@TeamRosterId
					,@PlayerId
					,@PositionId
					,0
					,NULL
					,NULL
					,1
					,@ImportBy
					,GETUTCDATE()
					)
			END TRY
			
			BEGIN CATCH
				INSERT INTO ImportErrorLog (SerialNumber, ImportNumber, ErrorNumber, ErrorMessage, TableName
					, ErrorDate, ImportBy, UserId)
				VALUES (@SerialNumber,@ImportNumber, ERROR_NUMBER(), ERROR_MESSAGE(), 'OrgSeasonTeamRosterPlayerPosition'
					, GetUTCDate(), @ImportBy, @UserId);
				
				GOTO FETCH_STATEMENT;
			END CATCH
				
			UPDATE 
				[dbo].[PlayerImport]
			SET ImportedFlag = 1
			WHERE SerialNumber = @SerialNumber;
			
			
			FETCH_STATEMENT:
			-- FETCHING DATA FROM CURSOR
			FETCH NEXT FROM Cur_Player
			INTO @FirstName, @LastName, @PlayerEmail, @Dob, @Gender, @PhoneNumber, @JoinDate
			,@JerseyNumber, @ParentEmail, @OrganizationId, @SeasonTeamId, @HitDominantSide, @ThrowDominantSide
			,@PositionId, @PositionName;
			
			
		
		END;
		
		CLOSE Cur_Player;
		DEALLOCATE Cur_Player;
		

END;

