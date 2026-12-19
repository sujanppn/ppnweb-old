-- =============================================
-- Author:		Raj Silwal
-- Create date: 2016/08/01
-- Description:	Import from excel to sql
/*Test: 
	EXEC [dbo].[Sp.PlayerImportFromExcel] 
	    @ImportNumber = 1
		,@OrganizationId  = 10
		,@SeasonId =0
		,@SerialNumber = null
		,@ImportBy = 3
		
*/
-- =============================================

ALTER PROCEDURE [dbo].[Sp.PlayerImportFromExcel]
	-- Add the parameters for the stored procedure here
	(
	@SerialNumber 	INT = 0
	,@ImportNumber	INT
	,@ImportBy INT = 0 
	,@OrganizationId INT = 0
	,@SeasonId INT=0
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

   DECLARE  @FirstName VARCHAR(50), @LastName VARCHAR(50), @PlayerEmail VARCHAR(300), @DateOfBirth DATE
	, @Gender VARCHAR(10),@PhoneNumber VARCHAR(20), @JerseyNumber INT, @JoinDate DATETIME
	,@ParentEmail VARCHAR(300),	 @SeasonIdFrmTable INT	
	,@HitDominantSide VARCHAR(10), @ThrowDominantSide VARCHAR(10), @PositionId INT, @PositionName VARCHAR(60)
	,@XclSportsId INT, @OrganizationIdfrmTable INT, @UserName VARCHAR(100)
	
	DECLARE @PlayerPositionName VARCHAR(50)
		--@PhoneNumber VARCHAR(100)
	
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
		SELECT SerialNumber,FirstName,LastName,PlayerEmail,Gender,PhoneNumber,ParentEmail,PlayerPositionName
			,SeasonId,DateOfBirth,SportsId,OrganizationId,UserName
		FROM 
			[dbo].[PlayerImport] WITH (NOLOCK)
		WHERE 
			ImportNumber = @ImportNumber
			--AND OrganizationId = (CASE WHEN ISNULL(@OrganizationId,0) = 0 THEN OrganizationId ELSE @OrganizationId END) --raj
			AND SerialNumber = (CASE WHEN ISNULL(@SerialNumber,0) = 0 THEN SerialNumber ELSE @SerialNumber END)
			AND (ImportedFlag IS NULL OR ImportedFlag = 0);
			-- OPENIGN CURSOR
		OPEN Cur_Player
		
		-- FETCHING DATA FROM CURSOR
		FETCH NEXT FROM Cur_Player
		INTO @SerialNumber, @FirstName, @LastName, @PlayerEmail, @Gender, @PhoneNumber
			, @ParentEmail, @PlayerPositionName, @SeasonIdFrmTable,@DateOfBirth, @XclSportsId,@OrganizationIdfrmTable,@UserName
		--LOOPING THE CURSOR
		WHILE @@FETCH_STATUS = 0 
		BEGIN
						
			IF @Gender IS NULL
				SET @Gender = 'M'
			IF @JoinDate IS NULL
				SET @JoinDate = GETDATE();
			IF @OrganizationId IS NULL	
			   SET @SportsId = @XclSportsId
			ELSE
			SELECT @SportsId = DefaultSportsId FROM [dbo].[OrganizationInfo] WITH (NOLOCK)
				WHERE OrganizationId = @OrganizationId;
			
			-- check player email already exists in system or not 
			IF EXISTS (SELECT 1 FROM UserInfo WHERE UserEmail = @PlayerEmail or UserName = @PlayerEmail and DeletedDate IS NULL)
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
				)
			Output inserted.UserId into @UserInfoOutput -- this will insert the currently inserted identity Userid value into @IdentityOutput Table
			VALUES
				(
					NULL
					, @UserName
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
					, 1
					, GETUTCDATE()
					,@ImportNumber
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
				   ,[CollegeUniversity]
				   ,[UserRoleId]
				   ,[OrganizationId]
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
					,@DateOfBirth   -- CAST(REPLACE(@DateOfBirth,'-','') AS DATETIME)  -- DateOfBirth should be in 'YYYY-MM-DD' FORMAT
					, NULL
					, @Gender
					, NUll
					, NULL
					, NULL
					, NULL
					, @SportsId
					, NULL
					, NULL
					, @OrganizationId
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
					,1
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
			
			/*BEGIN TRY
			-- INSERT Data Into 'SEASONPlayer'
			IF @SeasonId is not null
			BEGIN
					IF (EXISTS(SELECT 1 FROM ORGSEASON WHERE ORGANIZATIONID=@ORGANIZATIONID AND SEASONENDDATE > GetUTCDate() AND SEASONID=@Seasonid))
					BEGIN
							INSERT INTO [dbo].[SeasonPlayer]
								(
								   [SeasonId]
								   ,[PlayerId]
								   ,[CreatedBy]
								   ,[CreatedDate]
								   ,[MaxAgeGroupId]
								   ,[IsActive]
								)
								--Output inserted.PlayerId into @PlayerOutput -- this will insert the currently inserted identity PlayerId value into @PlayerOutput Table
								VALUES
								(
									@SeasonId
									, @PlayerId
									, NULL
									, GetUTCDate()
									, NULL
									, 1
									
								);
				
						END

						ELSE
						  BEGIN
								ROLLBACK TRANSACTION PlayerInsert;
								INSERT INTO ImportErrorLog (SerialNumber, ImportNumber, ErrorNumber, ErrorMessage
								, TableName, ErrorDate, ImportBy, UserId, ManualError
								)
								VALUES (@SerialNumber,@ImportNumber, ERROR_NUMBER(), ERROR_MESSAGE()
								, 'SeasonPlayer', GetUTCDate(), @ImportBy, @UserId,'Error in inserting SeasonPlayer Table,season id does not exist');
				
								GOTO FETCH_STATEMENT;
						   END
			END
				
			END TRY
			
			BEGIN CATCH
				ROLLBACK TRANSACTION PlayerInsert;
				INSERT INTO ImportErrorLog (SerialNumber, ImportNumber, ErrorNumber, ErrorMessage
				, TableName, ErrorDate, ImportBy, UserId, ManualError
				)
				VALUES (@SerialNumber,@ImportNumber, ERROR_NUMBER(), ERROR_MESSAGE()
				, 'OrgPlayer', GetUTCDate(), @ImportBy, @UserId,'Error in inserting orgPlayer Table');
				
				GOTO FETCH_STATEMENT;
			END CATCH*/
				
			UPDATE 
				[dbo].[PlayerImport]
			SET ImportedFlag = 1
			WHERE SerialNumber = @SerialNumber;
			
			COMMIT TRANSACTION PlayerInsert;
			FETCH_STATEMENT:
			-- FETCHING DATA FROM CURSOR
			FETCH NEXT FROM Cur_Player
				INTO @SerialNumber, @FirstName, @LastName, @PlayerEmail, @Gender, @PhoneNumber
				, @ParentEmail, @PlayerPositionName, @SeasonIdFrmTable,@DateOfBirth, @XclSportsId,@OrganizationIdfrmTable, @UserName
			
			
		
		END;
		
		CLOSE Cur_Player;
		DEALLOCATE Cur_Player;

		Select * from ImportErrorLog
		where ImportNumber = @ImportNumber
		--And ErrorDate = GetUTCDate()
END
