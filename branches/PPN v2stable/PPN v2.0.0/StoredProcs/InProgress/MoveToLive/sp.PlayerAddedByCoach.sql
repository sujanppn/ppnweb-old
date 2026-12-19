

-- =============================================
-- Author:		Raj Silwal
-- Create date: 2016/08/01
-- Description:	Import from excel to sql
/*Test: 
	EXEC [dbo].[sp.PlayerAddedByCoach] 
	   @OrganizationId = 25
	  ,@SeasonId = NULL
	  ,@FirstName='Ritesh'
	  ,@LastName = 'Bhardwaj'
	  ,@PlayerEmail='Ritesh999@email.com'
	  ,@OrgGroupId = NULL
	  ,@Height=60
	  ,@weight=70
	  ,@weightUnitId=10
	  ,@DateOfBirth = '1998/08/09'
	  ,@RequestingUserId = NULL
	  
*/
/*
	UserRoleId,GuestPositionId, TeamId column dropped from table 'UserProfile'	
*/
-- =============================================

ALTER PROCEDURE [dbo].[sp.PlayerAddedByCoach]
	-- Add the parameters for the stored procedure here
	(
	@OrganizationId INT = 0
	,@SeasonId INT= NULL
	,@FirstName VARCHAR(300)
	,@LastName  VARCHAR(300)
	,@PlayerEmail VARCHAR(300)
	,@Height INT = NULL
	,@Weight Decimal(9,2) = Null
	,@weightUnitId INT = NULL
	,@PhoneNumber VARCHAR(30) = Null
	,@ParentEmail1 VARCHAR(300) = Null
	,@ParentEmail2 VARCHAR(300) = Null
	,@DateOfBirth DATETIME
	,@JoinDate DATETIME = NULL
	,@Gender VARCHAR(5) = NULL
	,@UserStatusId INT = NULL
	,@HighSchoolGraduation SMALLINT = NULL
	,@OrgGroupId		INT = NULL
	,@RequestingUserId INT = NULL
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(300) =	NULL OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

 
	
	DECLARE @UserId INT, @SportsId INT, @StatusId INT, @MemberTypeId INT, @TeamRosterId INT, @PlayerId INT;
	
	
	--====
	SELECT @MemberTypeId = MemberTypeId FROM MemberType 
	WHERE
		ShortName = 'PL' 
		AND DeletedDate IS NULL;
	
    IF @Gender IS NULL
    SET @Gender = 'M'
	IF @JoinDate IS NULL
	   SET @JoinDate = GETUTCDATE();
			--IF @OrganizationId IS NULL	
			--   SET @SportsId = @XclSportsId
			--ELSE
	SELECT @SportsId = DefaultSportsId FROM [dbo].[OrganizationInfo] WITH (NOLOCK)
		WHERE OrganizationId = @OrganizationId;
			
			-- check player email already exists in system or not 
	IF EXISTS (SELECT 1 FROM UserInfo WHERE UserEmail = @PlayerEmail or UserName = @PlayerEmail and DeletedDate IS NULL)
	BEGIN 
	     
		    SET @ReturnPrimaryID=''
			SET @MsgType='ERROR'
			SET @MsgText='Email already exists in system'
			RETURN;
	END;

	IF EXISTS (SELECT 1 FROM UserProfile UP INNER JOIN UserInfo UI on UP.UserId=UI.UserId
				 WHERE UP.BirthDate = @DateOfBirth 
				 AND UI.FirstName = @FirstName 
				 AND UI.LastName=@lastName
				 AND UI.DeletedDate IS NULL)
	BEGIN 
	     
		    SET @ReturnPrimaryID=''
			SET @MsgType='ERROR'
			SET @MsgText='Player already exist with same name and Date of Birth'
			RETURN;
	END;

	IF @UserStatusId is NULL
	  SET @UserStatusId = 1

	DECLARE @UserInfoOutput table ( ID int )
	DECLARE @PlayerOutput TABLE (ID INT)
	DECLARE @RosterOutput TABLE (ID INT);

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
			, 1
			, GETUTCDATE()
			,null
		);
			
	SET @UserId = (select TOP 1 ID from @UserInfoOutput ORDER BY ID DESC);
			
	END TRY
			
	BEGIN CATCH
		Rollback TRANSACTION PlayerInsert;
		SET @ReturnPrimaryID=''
		SET @MsgType='ERROR'
		SET @MsgText='Error while performing user insert operation'
		RETURN;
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
			,[PhoneNumber]
			,[ParentEmail1]
			,[ParentEmail2]
			,[Biography]
			,[UserProfileImage]
			,[SportsId]
			,[CollegeUniversity]
			,[OrganizationId]
			,[Height]
			,[Weight]
			,[WeightUnitId]
			,[DailyCalorie]
			,[AvailableId]
			,[UnAvailableNote]
			,[IsActive]
			,[CreatedDate]
			,HighSchoolGraduation
		)
			VALUES
		(
			@UserId
			,@DateOfBirth   -- CAST(REPLACE(@DateOfBirth,'-','') AS DATETIME)  -- DateOfBirth should be in 'YYYY-MM-DD' FORMAT
			, 1
			, @Gender
			, NUll
			, NULL
			,@PhoneNumber
			,@ParentEmail1
			,@ParentEmail2
			, NULL
			, NULL
			, @SportsId
			, NULL
			, @OrganizationId
			, @Height
			, @Weight
			, @WeightUnitId
			, NULL
			, 1 
			, NULL
			, NULL
			, getUTCdate()
			,@HighSchoolGraduation
		);
	END TRY
			
	BEGIN CATCH
		ROLLBACK TRANSACTION PlayerInsert;
		SET @ReturnPrimaryID=''
		SET @MsgType='ERROR'
		SET @MsgText='Error while performing profile insert operation '
		RETURN;
	END CATCH

	BEGIN TRY
		-- inserting into OrgUserStatus
		INSERT INTO OrgUserStatus
			(OrganizationId, UserId, UserStatusId, EffectiveDate, CreatedBy, CreatedDate)
			values(@OrganizationId, @UserId, @UserStatusId
			,getutcdate(), @RequestingUserId, getutcdate())
	END TRY
	BEGIN CATCH
		ROLLBACK TRANSACTION PlayerInsert;
		SET @ReturnPrimaryID=''
		SET @MsgType='ERROR'
		SET @MsgText='Error while performing status insert operation'
		RETURN;
	END CATCH
	
	IF ISNULL(@OrgGroupId,1) <> 1 
		AND EXISTS (SELECT 1 FROM dbo.OrgGroup
					WHERE
						OrgGroupId = @OrgGroupId
						AND OrganizationId = @OrganizationId
						AND DeletedDate IS NULL)
	BEGIN
		INSERT INTO dbo.OrgGroupMember
		(OrgGroupId,  UserId, CreatedBy, CreatedDate )
		VALUES
		(@OrgGroupId, @UserId,  @RequestingUserId, GetUTCDate() );
	END;
	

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
			, @RequestingUserId
			, GetUTCDate()
		);
				
		SET @PlayerId = (select TOP 1 ID from @PlayerOutput ORDER BY ID DESC);
				
	END TRY
			
	BEGIN CATCH
		ROLLBACK TRANSACTION PlayerInsert;
	    SET @ReturnPrimaryID=''
		SET @MsgType='ERROR'
		SET @MsgText='Error while performing player insert operation'
		RETURN;
	END CATCH
			
	BEGIN TRY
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
						SET @ReturnPrimaryID=''
						SET @MsgType='ERROR'
						SET @MsgText='Error while performing season insert operation'
						RETURN;
					END
	END
				
	END TRY
			
	BEGIN CATCH
		ROLLBACK TRANSACTION PlayerInsert;
		SET @ReturnPrimaryID=''
		SET @MsgType='ERROR'
		SET @MsgText='Error while performing season insert operation'
		RETURN;
	END CATCH
	COMMIT TRANSACTION PlayerInsert;
	    --SET @ReturnPrimaryID=''
		SET @MsgType='OK'
		SET @MsgText='Data inserted successfully.'
		RETURN;			
		
END;
		

