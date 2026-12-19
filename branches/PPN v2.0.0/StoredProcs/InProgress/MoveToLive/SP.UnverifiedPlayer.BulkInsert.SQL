
/* TO BULK INSERT THE UNVERIFIED PLAYERS
Created by:      Manoj Kumar Shrestha
Created Date:    22-APR-2019
Desc:            To Get Data From UT_UnverifiedPlayer, UnverifiedPlayer
Test: 
DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)
EXEC [dbo].[SP.UnverifiedPlayer.BulkInsert]
	@OrganizationId = 496
	,@UnverifiedPlayer  = 0
	,@RequestingUserId = 625
	,@MsgType	= @MsgType	 OUTPUT
	,@MsgText	= @MsgText	 OUTPUT

SELECT  @MsgType AS MsgType,@MsgText AS MsgText
*/

/*
Updated By: 
Change Log Date: 
Desc: 
*/

ALTER PROCEDURE [dbo].[SP.UnverifiedPlayer.BulkInsert]
(
	@OrganizationId INT = 0
	,@SeasonId 		INT = 0
	,@OrgGroupId	INT = 0
	,@UnverifiedPlayer  UT_UnverifiedPlayer READONLY
	,@RequestingUserId INT = 0
	,@MsgType				VARCHAR(10) =	NULL OUTPUT
	,@MsgText				VARCHAR(200) =	NULL OUTPUT
) AS 
BEGIN

	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurDate DATETIME = GETUTCDATE(), @DOB DATE = DATEADD(YEAR, -8, GETUTCDATE());
	DECLARE @SportsId INT, @StatusId INT, @MemberTypeId INT, @PlayerId INT;
	DECLARE @PlayerIdOutput TABLE (PlayerId INT)
	DECLARE @UserInfoOutput TABLE ( UserId int )
	
	IF EXISTS (SELECT 1
					FROM
						@UnverifiedPlayer
					GROUP BY UserName
					HAVING COUNT(*) > 1)
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Duplicate username found from the given player list';
		
		SELECT UserName, COUNT(*) UserCnt
		FROM
			@UnverifiedPlayer
		GROUP BY UserName
		HAVING COUNT(*) > 1;
		
		RETURN;
	END;
	
	
	
	IF EXISTS (SELECT 1
					FROM
						@UnverifiedPlayer U
					INNER JOIN
						UserInfo UI
					ON UI.UserName = U.UserName)
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Username already exists in the system';
		
		SELECT U.UserName, U.FirstName
		FROM
			@UnverifiedPlayer U
		INNER JOIN
			UserInfo UI
		ON UI.UserName = U.UserName;
		
		RETURN;
	END;
	
	IF EXISTS (SELECT 1
					FROM
						@UnverifiedPlayer U
					INNER JOIN
						UnverifiedPlayer UI
					ON UI.UserName = U.UserName)
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Username already exists in the system';
		
		SELECT U.UserName, U.FirstName
		FROM
			@UnverifiedPlayer U
		INNER JOIN
			UnverifiedPlayer UI
		ON UI.UserName = U.UserName;
		
		RETURN;
	END;
	
	INSERT INTO UnverifiedPlayer
	(FirstName, UserName, OrganizationId, SeasonId, CreatedDate)
	SELECT FirstName, UserName, @OrganizationId, @SeasonId,  @CurDate
	FROM
		@UnverifiedPlayer;
		
		
	--*****************
	--=======*****
	SELECT @StatusId = StatusId FROM ContractStatus 
	WHERE 
		Usefor = 'contract' 
		AND StatusName = 'Active' 
		AND DeletedDate IS NULL;
		
	SELECT @SportsId = DefaultSportsId FROM [dbo].[OrganizationInfo] WITH (NOLOCK)
		WHERE OrganizationId = @OrganizationId;
		
	--====
	SELECT @MemberTypeId = MemberTypeId FROM MemberType 
	WHERE
		ShortName = 'PL' 
		AND DeletedDate IS NULL;
	---**************
	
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
	SELECT
			NULL
			, UserName
			, FirstName
			, NULL
			, 'noemail@ppnsports.com'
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
			,NULL
	FROM
		@UnverifiedPlayer;
			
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
	   --,[UserRoleId]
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
	SELECT
		UserId
		,@DOB
		, NULL
		, 'M'
		, NUll
		, NULL
		, NULL
		, NULL
		, @SportsId
		, NULL
		--, NULL
		, @OrganizationId
		, NULL
		, NULL
		, NULL
		, NULL
		, 1 
		, NULL
		, NULL
		, @CurDate
	FROM
		@UserInfoOutput;
	
	-- add to orgplayer table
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
	OUTPUT inserted.PlayerId INTO @PlayerIdOUTPUT
	SELECT 
		UserId
		,@OrganizationId
		,@SportsId
		,@StatusId
		,NULL
		,@CurDate
		,'M'
		,'M'
		,NULL
		,NULL
		,NULL
		,@MemberTypeId
		,1
		,@RequestingUserId
		,@CurDate
	FROM
		@UserInfoOutput;
		
	-- userStatus Active to all new player
	INSERT INTO  [dbo].[OrgUserStatus]
	(OrganizationId, UserId, UserStatusId, EffectiveDate, CreatedBy, CreatedDate)
	SELECT
		@OrganizationId, UserId
		, (SELECT StatusId FROM [dbo].[ContractStatus] WITH (NOLOCK) WHERE LookUpName = 'activeUserstatus')
		,@CurDate, @RequestingUserId, @CurDate
	FROM
		@UserInfoOutput;
	
	
	INSERT INTO [dbo].[PlayerDraft]
	(UserId, SportsId, IsActive, CreatedBy, CreatedDate)
	SELECT
		UserId, @SportsId, 1, NULL,  @CurDate
	FROM
		@UserInfoOutput;
	
	
	--SET @PlayerId = (SELECT Id FROM @PlayerIdOUTPUT);
	
	-- Player into seasonPlayer
	IF ISNULL(@SeasonId ,0) <> 0
	BEGIN
		INSERT INTO [dbo].[SeasonPlayer]
		(SeasonId, PlayerId, CreatedBy, CreatedDate, IsActive)
		SELECT
			@SeasonId, PlayerId, @RequestingUserId, @CurDate,1
		FROM	
			@PlayerIdOUTPUT;
	END;
	
	IF ISNULL(@OrgGroupId,0) <> 0
	BEGIN
		INSERT INTO OrgGroupMember
		(OrgGroupId, UserId, CreatedBy, CreatedDate)
		SELECT
			@OrgGroupId, UserId, @RequestingUserId, @Curdate
		FROM
		@UserInfoOutput;
	END;
		
END;