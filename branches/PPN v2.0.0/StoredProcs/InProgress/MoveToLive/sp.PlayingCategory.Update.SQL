
/*
Created by:      Prashant
Created Date:    3/23/2015
Desc:            Update Data to [dbo].[PlayingCategory] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)


EXEC [dbo].[sp.PlayingCategory.Update]
@ActionType  = 'UPDATE'
,@PlayingCategoryId = 1
,@OrganizationId = 2
,@SportsId = 1
,@AgeGroupId = 13
,@TeamSkillLevelId = 7
,@PlayingCategoryName = ''
,@MaxRosterSize = '30'
,@MinRosterSize = '10'
,@IsActive = 1
,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
,@MsgType =	@MsgType OUTPUT
,@MsgText =	@MsgText OUTPUT

SELECT @MsgType msgtype, @MsgText , @ReturnPrimaryID 

*/

/*
Updated By: Vivek
Change Log Date: 4/22/2015
Desc: Changed in PlayingCategory update case and validation for max roster size > min roster size
*/

ALTER PROCEDURE [dbo].[sp.PlayingCategory.Update]
(
	@ActionType VARCHAR(10)
	,@PlayingCategoryId INT = NULL
	,@OrganizationId INT = NULL
	,@SportsId INT = NULL
	,@AgeGroupId INT = NULL
	,@TeamSkillLevelId INT = NULL
	,@PlayingCategoryName VARCHAR(60) = ''
	,@MaxRosterSize INT = 0
	,@MinRosterSize INT = 0
	,@IsActive BIT = 1
	,@CreatedBy INT = NULL
	,@CreatedDate DATETIME = ''
	,@UpdatedBy INT = NULL
	,@UpdatedDate DATETIME = ''
	,@DeletedBy INT = NULL
	,@DeletedDate DATETIME = ''
	,@RequestingUserId  INT = NULL
	,@ReturnPrimaryID	INT = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @OrganizationTypeId INT;
	DECLARE @AgeShortName VARCHAR(10), @SkillLevelName VARCHAR(12), @PlayingName VARCHAR(22);
	
	SELECT @OrganizationTypeId = OrganizationTypeId FROM [dbo].[OrganizationInfo] WITH (NOLOCK)
		WHERE OrganizationId = @OrganizationId;
		
	IF @TeamSkillLevelId = 0 
		SET @TeamSkillLevelId = NULL
		
	IF (@AgeGroupId IS NULL AND @OrganizationTypeId in (Select OrganizationTypeId from OrganizationType Where AgeLevelDisplay IS NULL))
		SET @AgeGroupId = (SELECT GroupId from AgeGroup where ShortName='All' AND DeletedDate IS NULL)
		ELSE
	IF @AgeGroupId = 0
		SET @AgeGroupId = NULL
	
	-- SELECTING SHORT NAME OF AGE GROUP , AgeLevelDisplay is 1 (represents 'Select/Club')
	IF (@AgeGroupId IS NOT NULL AND @OrganizationTypeId in (Select OrganizationTypeId from OrganizationType Where AgeLevelDisplay = 1))
	BEGIN
		SELECT @AgeShortName = ShortName FROM [dbo].[AgeGroup] WITH (NOLOCK)
			WHERE GroupId = @AgeGroupId;
	END;
	ELSE
		SET @AgeShortName = Null;
	
	-- SELECTING NAME OF TEAM SKILL LEVEL
	IF ISNULL(@TeamSkillLevelId,0) <> 0 
	BEGIN
		SELECT @SkillLevelName = TeamSkillName FROM [dbo].[TeamSkillLevel] WITH (NOLOCK)
			WHERE TeamSkillLevelId = @TeamSkillLevelId;
	END;
	ELSE
		SET @SkillLevelName = Null;
	
	IF @AgeShortName IS NULL AND @SkillLevelName IS NULL
		SET @PlayingName =  NULL;
	ELSE IF @AgeShortName IS NULL AND @SkillLevelName IS NOT NULL
		SET @PlayingName =  @SkillLevelName;
	ELSE IF @AgeShortName IS NOT NULL AND @SkillLevelName IS NULL
		SET @PlayingName =  @AgeShortName;
	ELSE
		SET @PlayingName = @AgeShortName + ' - ' + @SkillLevelName;

IF (
	(@ActionType <> 'ADD')
	AND NOT EXISTS (SELECT 1 FROM [dbo].[PlayingCategory] WHERE [PlayingCategoryId] = @PlayingCategoryId)
)
BEGIN
	
	SET @MsgType='ERROR'
	SET @MsgText='Record does not exist.'
	RETURN;
END

-- IF SAME TYPE OF PLAYING CATEGORY ALREADY EXISTS
IF @ActionType IN ('ADD')
	BEGIN
		IF EXISTS (SELECT 1 FROM [dbo].[PlayingCategory]
					WHERE OrganizationId = @OrganizationId
					AND ISNULL(AgeGroupId,0) = ISNULL(@AgeGroupId,0)
					AND ISNULL(TeamSkillLevelId,0) = ISNULL(@TeamSkillLevelId,0)
					AND DeletedDate IS NULL)
			BEGIN
				SET @MsgType='ERROR'
				SET @MsgText='Same Type of Playing Category already exist'
				SET @ReturnPrimaryID=0
				RETURN;
			END;
	END;

IF (@ActionType <> 'DELETE')
	BEGIN
		---- Validation for max roster size is greater than min roster size
		IF @MaxRosterSize < @MinRosterSize
		BEGIN
			SET @MsgType='ERROR'
			SET @MsgText='Max Roster size should be greater than Min Roster size'
			SET @ReturnPrimaryID=0
			RETURN;
		END

		IF (@ActionType = 'ADD')
			BEGIN

				IF(@SportsId = 0 AND EXISTS(SELECT 1 FROM [dbo].[OrganizationInfo] WITH(NOLOCK) WHERE DeletedDate Is NULL AND OrganizationId = @OrganizationId))
				BEGIN
					SELECT
						@SportsId = DefaultSportsId
					FROM [dbo].[OrganizationInfo]  WITH(NOLOCK)
					WHERE OrganizationId = @OrganizationId
				END
				INSERT INTO [dbo].[PlayingCategory]
				(
					[OrganizationId]
					,[SportsId]
					,[AgeGroupId]
					,[TeamSkillLevelId]
					,[PlayingCategoryName]
					,[MaxRosterSize]
					,[MinRosterSize]
					,[IsActive]
					,[CreatedBy]
					,[CreatedDate]
				)
				VALUES
				(
					@OrganizationId
					,@SportsId
					,@AgeGroupId
					,@TeamSkillLevelId
					,@PlayingName
					,@MaxRosterSize
					,@MinRosterSize
					,@IsActive
					,@CreatedBy
					,@CreatedDate
				)

				SET @ReturnPrimaryID = @@IDENTITY
				SET @MsgType='OK'
				SET @MsgText='Data added successfully.'
			END
		ELSE IF (@ActionType = 'UPDATE')
			BEGIN
				UPDATE [dbo].[PlayingCategory]
				SET
					[OrganizationId] = CASE WHEN ISNULL(@OrganizationId,0) = 0 THEN [OrganizationId] ELSE @OrganizationId END
					,[SportsId] = CASE WHEN ISNULL(@SportsId,0) = 0 THEN [SportsId] ELSE @SportsId END
					,[AgeGroupId] = CASE WHEN ISNULL(@AgeGroupId,0) = 0 THEN [AgeGroupId] ELSE @AgeGroupId END
					,[TeamSkillLevelId] = CASE WHEN ISNULL(@TeamSkillLevelId,0) = 0 THEN [TeamSkillLevelId] ELSE @TeamSkillLevelId END
					,[PlayingCategoryName] = CASE WHEN ISNULL(@PlayingName,'') = '' THEN [PlayingCategoryName] ELSE @PlayingName END
					,[MaxRosterSize] = CASE WHEN ISNULL(@MaxRosterSize,0) = 0 THEN [MaxRosterSize] ELSE @MaxRosterSize END
					,[MinRosterSize] = CASE WHEN ISNULL(@MinRosterSize,0) = 0 THEN [MinRosterSize] ELSE @MinRosterSize END
					,[IsActive] = CASE WHEN @IsActive IS NULL THEN [IsActive] ELSE @IsActive END
					,[UpdatedBy] = CASE WHEN ISNULL(@UpdatedBy,0) = 0 THEN [UpdatedBy] ELSE @UpdatedBy END
					,[UpdatedDate] = CASE WHEN ISNULL(@UpdatedDate,'') = '' THEN [UpdatedDate] ELSE @UpdatedDate END
					,[DeletedBy] = CASE WHEN ISNULL(@DeletedBy,0) = 0 THEN [DeletedBy] ELSE @DeletedBy END
					,[DeletedDate] = CASE WHEN ISNULL(@DeletedDate,'') = '' THEN [DeletedDate] ELSE @DeletedDate END
				WHERE PlayingCategoryId = @PlayingCategoryId

				SET @ReturnPrimaryID = @PlayingCategoryId
				SET @MsgType='OK'
				SET @MsgText='Data edited successfully.'
			END
	END
ELSE
	BEGIN
		UPDATE [dbo].[PlayingCategory]
		SET 
			[IsActive] = 0
			,[DeletedDate] = @DeletedDate
		WHERE PlayingCategoryId = @PlayingCategoryId
		SET @ReturnPrimaryID = @PlayingCategoryId

		Update OrgBioSettings Set DeletedDate = GETUTCDATE() where PlayingCategoryId = @PlayingCategoryId and DeletedDate IS NULL

		Update OrgStatDetail Set DeletedDate = GETUTCDATE() where OrgStatTypeId in (Select OrgStatTypeId from OrgStatType where PlayingCategoryId = @PlayingCategoryId and DeletedDate IS NULL ) AND DeletedDate IS NULL
		Update OrgStatType Set DeletedDate = GETUTCDATE() where PlayingCategoryId = @PlayingCategoryId and DeletedDate IS NULL
		
		SET @ReturnPrimaryID = @PlayingCategoryId
		SET @MsgType='OK'
		SET @MsgText='Data deleted successfully.'
	END
END



