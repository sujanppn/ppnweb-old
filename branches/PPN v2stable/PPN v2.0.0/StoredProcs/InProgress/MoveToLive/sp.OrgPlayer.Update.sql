
/*
Created by:      Prashant
Created Date:    3/2/2015
Desc:            Update Data to [dbo].[OrgPlayer] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[sp.OrgPlayer.Update]
@ActionType  = 'UPDATE'
,@PlayerId = 0
,@UserId = 0
,@OrganizationId = 0
,@SportsId = 0
,@ContractStatusId = 0
,@MemberStatusId = 0
,@JoinDate = ''
,@JoinStatus = ''
,@LastStatus = ''
,@ReleaseDate = ''
,@ReferredBy = 0
,@LastRosterDate = ''
,@MemberTypeId = ''
,@IsActive = 1
,@CreatedBy = 0
,@CreatedDate = ''
,@UpdatedBy = 0
,@UpdatedDate = ''
,@DeletedBy = 0
,@DeletedDate = ''
,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
,@MsgType =	@MsgType OUTPUT
,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText, @ReturnPrimaryID 

*/

/*
Updated By: Manoj Shrestha
Change Log Date: 09-Sep-2015
Desc: Check the User Edition Category and check if user already join into the given organization.
Updated By: Manoj Shrestha
Change Log Date: 15-Feb-2016
Desc: For New Player, make UserStatus 'Active' by default
*/

ALTER PROCEDURE [dbo].[sp.OrgPlayer.Update]
(
	@ActionType			VARCHAR(10)
	,@PlayerId			INT = 0
	,@UserId			INT = 0
	,@OrganizationId	INT = 0
	,@SportsId			INT = 0
	,@ContractStatusId	INT = NULL
	,@MemberStatusId	INT = NULL
	,@JoinDate			DATE = NULL
	,@JoinStatus		VARCHAR(2) = NULL
	,@LastStatus		VARCHAR(1) = NULL
	,@ReleaseDate		DATE = NULL
	,@ReferredBy		INT = NULL
	,@LastRosterDate	DATE = NULL
	,@MemberTypeId		SMALLINT = NULL
	,@IsActive			BIT = NULL
	,@CreatedBy			INT = NULL
	,@CreatedDate		DATETIME = NULL
	,@UpdatedBy			INT = NULL
	,@UpdatedDate		DATETIME = NULL
	,@DeletedBy			INT = NULL
	,@DeletedDate		DATETIME = NULL
	,@ReturnPrimaryID	VARCHAR(25)  = NULL  OUTPUT
	,@MsgType			VARCHAR(10)  =	NULL OUTPUT
	,@MsgText			VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @CurDate DATETIME = GETUTCDATE();
	DECLARE @PlayerIdOutput TABLE (Id INT);
		
	--SELECTING SportsId
	IF ISNULL(@SportsId,0) = 0
	BEGIN
		SELECT @SportsId = DefaultSportsId 
		FROM
			[dbo].[OrganizationInfo] OI WITH (NOLOCK)
		WHERE
			OI.OrganizationId = @OrganizationId;
	END;

IF (
	(@ActionType <> 'ADD')
	AND NOT EXISTS (SELECT 1 FROM [dbo].[OrgPlayer] WHERE [PlayerId] = @PlayerId)
)
BEGIN
	SET @ReturnPrimaryID = ''
	SET @MsgType='ERROR'
	SET @MsgText='Record does not exist.'
	RETURN;
END
IF (@ActionType <> 'DELETE')
	BEGIN
		IF (@ActionType = 'ADD')
		BEGIN
			-- IF USER CHOOSE EDITION CATEGORY OTHER THAN PLAYER THEN CAN'T JOIN AS PLAYER
			IF NOT EXISTS (SELECT * FROM [dbo].[UserInfo] UI WITH (NOLOCK)
						INNER JOIN [dbo].[EditionCategory] EC WITH (NOLOCK)
							ON UI.EditionCategoryId = EC.EditionCategoryId
						WHERE
							UI.UserId = @UserId
							AND EC.ShortName = 'PL'
							AND UI.DeletedDate IS NULL)
			BEGIN
				SET @ReturnPrimaryID = ''
				SET @MsgType='ERROR'
				SET @MsgText='Edition of user is not player.'
				RETURN;			
			END;
			
			--=== IF USER IS ALREADY  JOINED TO THE GIVEN ORGANIZATION THEN THROW ERROR MESSAGE
			IF EXISTS (SELECT 1 FROM [dbo].[OrgPlayer] WITH (NOLOCK)
						WHERE UserId = @UserId
						AND OrganizationId = @OrganizationId
						AND DeletedDate IS NULL)
			BEGIN
				SET @ReturnPrimaryID = ''
				SET @MsgType='ERROR'
				SET @MsgText='User already joined to the organization'
				RETURN;
			END;
			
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
			VALUES
			(
				@UserId
				,@OrganizationId
				,@SportsId
				,@ContractStatusId
				,@MemberStatusId
				,@JoinDate
				,@JoinStatus
				,@LastStatus
				,@ReleaseDate
				,@ReferredBy
				,@LastRosterDate
				,@MemberTypeId
				,@IsActive
				,@CreatedBy
				,@CurDate
			)
			
		-- userStatus Active to all new player
		INSERT INTO  [dbo].[OrgUserStatus]
		(OrganizationId, UserId, UserStatusId, EffectiveDate, CreatedBy, CreatedDate)
		VALUES
		(@OrganizationId, @UserId, (SELECT StatusId FROM [dbo].[ContractStatus] WITH (NOLOCK) WHERE LookUpName = 'activeUserstatus')
		,@CreatedDate, @CreatedBy, @CreatedDate)
		
		IF NOT EXISTS (SELECT 1 FROM [dbo].[PlayerDraft] WITH (NOLOCK)
					WHERE UserId = @UserId
					AND SportsId = @SportsId
					AND DeletedDate IS NULL)
		BEGIN
			INSERT INTO [dbo].[PlayerDraft]
			(UserId, SportsId, IsActive, CreatedBy, CreatedDate)
			VALUES
			(@UserId, @SportsId, 1, NULL,  @CurDate)
		END;

			SET @ReturnPrimaryID = (SELECT Id FROM @PlayerIdOUTPUT);
			SET @MsgType='OK'
			SET @MsgText='Data added successfully.'
			
		END
		ELSE IF (@ActionType = 'UPDATE')
		BEGIN
			UPDATE [dbo].[OrgPlayer]
			SET
				[ContractStatusId] = CASE WHEN ISNULL(@ContractStatusId,0) = 0 THEN [ContractStatusId] ELSE @ContractStatusId END
				,[MemberStatusId] = CASE WHEN ISNULL(@MemberStatusId,0) = 0 THEN [MemberStatusId] ELSE @MemberStatusId END
				,[JoinDate] = CASE WHEN ISNULL(@JoinDate,'') = '' THEN [JoinDate] ELSE @JoinDate END
				,[JoinStatus] = CASE WHEN ISNULL(@JoinStatus,'') = '' THEN [JoinStatus] ELSE @JoinStatus END
				,[LastStatus] = CASE WHEN ISNULL(@LastStatus,'') = '' THEN [LastStatus] ELSE @LastStatus END
				,[ReleaseDate] = CASE WHEN ISNULL(@ReleaseDate,'') = '' THEN [ReleaseDate] ELSE @ReleaseDate END
				,[ReferredBy] = CASE WHEN ISNULL(@ReferredBy,0) = 0 THEN [ReferredBy] ELSE @ReferredBy END
				,[LastRosterDate] = CASE WHEN ISNULL(@LastRosterDate,'') = '' THEN [LastRosterDate] ELSE @LastRosterDate END
				,[MemberTypeId] = CASE WHEN ISNULL(@MemberTypeId,'') = '' THEN [MemberTypeId] ELSE @MemberTypeId END
				,[IsActive] = CASE WHEN ISNULL(@IsActive,1) = 1 THEN [IsActive] ELSE @IsActive END
				,[UpdatedBy] = CASE WHEN ISNULL(@UpdatedBy,0) = 0 THEN [UpdatedBy] ELSE @UpdatedBy END
				,[UpdatedDate] = @CurDate
			WHERE PlayerId = @PlayerId


			SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@PlayerId)
			SET @MsgType='OK'
			SET @MsgText='Data edited successfully.'
		END
	END
ELSE
	BEGIN
		UPDATE [dbo].[OrgPlayer]
		SET 
			[IsActive] = 0
			,[DeletedDate] = @CurDate
		WHERE PlayerId = @PlayerId
		SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@PlayerId)
		SET @MsgType='OK'
		SET @MsgText='Data deleted successfully.'
	END
END




