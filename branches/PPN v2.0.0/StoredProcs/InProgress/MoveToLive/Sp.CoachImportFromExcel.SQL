-- =============================================
-- Author:		Raj Silwal
-- Create date: 2016/08/03
-- Description:	Import from excel to sql
/*Test: 
	EXEC [dbo].[Sp.CoachImportFromExcel] 
	    @ImportNumber = 3
		,@OrganizationId  = 25
		,@SeasonId =110
		,@SerialNumber = 2
		,@ImportBy = 3144
		
*/
-- =============================================

ALTER PROCEDURE [dbo].[Sp.CoachImportFromExcel]
	-- Add the parameters for the stored procedure here
	(
	@SerialNumber 	INT = 0
	,@ImportNumber	INT
	,@ImportBy INT = 0 
	,@OrganizationId INT = 0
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
	DECLARE @CoachOutput TABLE (ID INT)
	DECLARE @RosterOutput TABLE (ID INT);
	
	DECLARE @UserId INT, @SportsId INT, @StatusId INT, @MemberTypeId INT, @TeamRosterId INT, @CoachId INT;
	
	--== select Active Status Id
	SELECT @StatusId = StatusId FROM ContractStatus 
	WHERE 
		Usefor = 'contract' 
		AND StatusName = 'Active' 
		AND DeletedDate IS NULL;
		
	--====
	SELECT @MemberTypeId = MemberTypeId FROM MemberType 
	WHERE
		ShortName = 'CO' 
		AND DeletedDate IS NULL;
	
	-- DECLARING CURSOR
	DECLARE Cur_Coach CURSOR FOR
		SELECT SerialNumber,FirstName,LastName,PlayerEmail,Gender,PhoneNumber,ParentEmail,PlayerPositionName
			,SeasonId,DateOfBirth,SportsId,OrganizationId,joindate,UserName
		FROM 
			[dbo].[PlayerImport] WITH (NOLOCK)
		WHERE 
			ImportNumber = @ImportNumber
			AND SerialNumber = (CASE WHEN ISNULL(@SerialNumber,0) = 0 THEN SerialNumber ELSE @SerialNumber END)
			AND (ImportedFlag IS NULL OR ImportedFlag = 0);
			-- OPENIGN CURSOR
		OPEN Cur_Coach
		
		-- FETCHING DATA FROM CURSOR
		FETCH NEXT FROM Cur_Coach
		INTO @SerialNumber, @FirstName, @LastName, @PlayerEmail, @Gender, @PhoneNumber
			, @ParentEmail, @PlayerPositionName, @SeasonIdFrmTable,@DateOfBirth, @XclSportsId,@OrganizationIdfrmTable,@JoinDate,@UserName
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
			IF EXISTS (SELECT 1 FROM UserInfo WHERE UserEmail = @PlayerEmail or UserName= @playerEmail and DeletedDate IS NULL)
			BEGIN 
				INSERT INTO ImportErrorLog (SerialNumber, ImportNumber, ErrorNumber, ErrorMessage
				, TableName, ErrorDate, ImportBy,ManualError)
				VALUES (@SerialNumber,@ImportNumber, ERROR_NUMBER(), ERROR_MESSAGE()
				, 'UserInfo', GetUTCDate(), @ImportBy, 'Email already exists in system');
				GOTO FETCH_STATEMENT;
			END;
			
			BEGIN TRANSACTION CoachInsert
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
					, 2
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
				);

				

			
			SET @UserId = (select TOP 1 ID from @UserInfoOutput ORDER BY ID DESC);

			insert into OrganizationUserRoles values (@OrganizationId,@UserId,4,null,null,null)
			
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
			-- INSERT Date Into 'OrganizationCoach'
			INSERT INTO [dbo].[OrganizationCoach]
				(
				   [UserId]
				   ,[OrganizationId]
				   ,[SportsId]
				   ,[AvailableId]
				   ,[ReportTo]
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
				   ,[CoachNote]
				)
				Output inserted.CoachId into @CoachOutput -- this will insert the currently inserted identity CoachId value into @CoachOutput Table
				VALUES
				(
					@UserId
					, @OrganizationId
					, @SportsId
					--, @StatusId
					, 1 --default active availablestate
					, NULL
					, 1 -- default active contractstatus
					, 1 -- defult active memberstatus
					, @JoinDate
					, NULL
					, NULL
					, NULL
					, NULL
					, NULL
					, @MemberTypeId
					, 1
					, @ImportBy
					, GetUTCDate()
					, NULL
				);
				
				SET @CoachId = (select TOP 1 ID from @CoachOutput ORDER BY ID DESC);
				
			END TRY
			
			BEGIN CATCH
				ROLLBACK TRANSACTION PlayerInsert;
				INSERT INTO ImportErrorLog (SerialNumber, ImportNumber, ErrorNumber, ErrorMessage
				, TableName, ErrorDate, ImportBy, UserId, ManualError
				)
				VALUES (@SerialNumber,@ImportNumber, ERROR_NUMBER(), ERROR_MESSAGE()
				, 'OrgPlayer', GetUTCDate(), @ImportBy, @UserId,'Error in inserting OrganizationCoach Table');
				
				GOTO FETCH_STATEMENT;
			END CATCH
				
			UPDATE 
				[dbo].[PlayerImport]
			SET ImportedFlag = 1
			WHERE SerialNumber = @SerialNumber;
			
			COMMIT TRANSACTION PlayerInsert;
			FETCH_STATEMENT:
			-- FETCHING DATA FROM CURSOR
			FETCH NEXT FROM Cur_Coach
				INTO @SerialNumber, @FirstName, @LastName, @PlayerEmail, @Gender, @PhoneNumber
				, @ParentEmail, @PlayerPositionName, @SeasonIdFrmTable,@DateOfBirth, @XclSportsId,@OrganizationIdfrmTable,@JoinDate, @UserName
			
			
		
		END;
		
		CLOSE Cur_Coach;
		DEALLOCATE Cur_Coach;

		Select * from ImportErrorLog
		where ImportNumber = @ImportNumber
		--And ErrorDate = GetUTCDate()
END
