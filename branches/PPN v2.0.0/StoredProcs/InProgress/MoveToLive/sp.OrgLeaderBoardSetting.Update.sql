

/*
Created by:      Manoj Kumar Shresth
Created Date:    28-Dec-2017
Desc:            Update Data to [dbo].[OrgLeaderBoardSetting] 
Test: 
-- @IsActivityOrStat : 'A' For Activity, 'S' For 'Stat' 
	,GameStatisticsId:	-- is not null if IsActivityOrStat ='S'
	,PBActivityId:	-- is not null if IsActivityOrStat ='A'

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[sp.OrgLeaderBoardSetting.Update]
@ActionType  = 'UPDATE'
,@OrgLeaderBoardSettingId = 0
,@OrganizationId = 0
,@IsActivityOrStat = ''
,@GameStatisticsId = 0
,@PBActivityId = 0
,@IsActive = 1
,@RequestingUserId = 0
,@CreatedDate = ''
,@UpdatedBy = 0
,@UpdatedDate = ''
,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
,@MsgType =	@MsgType OUTPUT
,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText, @ReturnPrimaryID 

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.OrgLeaderBoardSetting.Update]
(
	@ActionType VARCHAR(10)
	,@OrgLeaderBoardSettingId INT = 0
	,@OrganizationId INT = 0
	,@IsActivityOrStat CHAR(1) = ''
	,@GameStatisticsId INT = 0
	,@PBActivityId INT = 0
	,@IsActive BIT = 1
	,@RequestingUserId INT = 0
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @TblLeaderBoard AS TABLE (Id INT);
	DECLARE @CurDate DATETIME = GETUTCDATE();
	
	
	SET @ReturnPrimaryId = ''
	SET @MsgType=''
	SET @MsgText=''
		
	IF (
		(@ActionType <> 'ADD')
		AND NOT EXISTS (SELECT 1 FROM [dbo].[OrgLeaderBoardSetting] WHERE [OrgLeaderBoardSettingId] = @OrgLeaderBoardSettingId)
	)
	BEGIN
		SET @ReturnPrimaryId = ''
		SET @MsgType='ERROR'
		SET @MsgText='Record does not exist.'
		RETURN;
	END
	
	IF @OrganizationId = 0
		SET @OrganizationId = NULL
	IF @GameStatisticsId = 0
		SET @GameStatisticsId = NULL
	IF @PBActivityId = 0
		SET @PBActivityId = NULL
	IF @RequestingUserId = 0
		SET @RequestingUserId = NULL
	
	-- only 5 active Items are allowed in Leader board
	IF (@ActionType = 'ADD')
	BEGIN
		-- do not allow to add more than 10 items
		IF (SELECT COUNT(1) FROM [dbo].[OrgLeaderBoardSetting]
			WHERE 
				OrganizationId= @OrganizationId
				AND IsActive = 1) >= 10
		BEGIN
			SET @MsgType='ERROR'
			SET @MsgText='Limit 10 items only'
			RETURN;
		END;
	
		INSERT INTO [dbo].[OrgLeaderBoardSetting]
		(
			[OrganizationId]
			,[IsActivityOrStat]
			,[GameStatisticsId]
			,[PBActivityId]
			,[IsActive]
			,[CreatedBy]
			,[CreatedDate]
		)
		OUTPUT inserted.OrgLeaderBoardSettingId INTO @TblLeaderBoard
		VALUES
		(
			@OrganizationId
			,@IsActivityOrStat
			,@GameStatisticsId
			,@PBActivityId
			,@IsActive
			,@RequestingUserId
			,@CurDate
		)

		SET @ReturnPrimaryID = (SELECT Id FROM @TblLeaderBoard);
		SET @MsgType='OK'
		SET @MsgText='Data added successfully.'
	END
	ELSE IF (@ActionType = 'UPDATE')
	BEGIN
		-- do not allowed to activate more than 10 items
		IF (SELECT COUNT(1) FROM [dbo].[OrgLeaderBoardSetting]
			WHERE 
				OrganizationId= @OrganizationId
				AND IsActive = 1) >= 10
			AND @IsActive = 1
			AND NOT EXISTS (SELECT 1 FROM [dbo].[OrgLeaderBoardSetting]
						WHERE
							OrgLeaderBoardSettingId = @OrgLeaderBoardSettingId
							AND IsActive = 1)
		BEGIN
			SET @MsgType='ERROR'
			SET @MsgText='Limit 10 items only'
			RETURN;
		END;
		
		UPDATE [dbo].[OrgLeaderBoardSetting]
		SET
			[IsActivityOrStat] = CASE WHEN ISNULL(@IsActivityOrStat,'') = '' THEN [IsActivityOrStat] ELSE @IsActivityOrStat END
			,[GameStatisticsId] = CASE WHEN ISNULL(@GameStatisticsId,0) = 0 THEN [GameStatisticsId] ELSE @GameStatisticsId END
			,[PBActivityId] = CASE WHEN ISNULL(@PBActivityId,0) = 0 THEN [PBActivityId] ELSE @PBActivityId END
			,[IsActive] = CASE WHEN ISNULL(@IsActive,1) = 1 THEN [IsActive] ELSE @IsActive END
			,[UpdatedBy] = @RequestingUserId
			,[UpdatedDate] = @CurDate
		WHERE OrgLeaderBoardSettingId = @OrgLeaderBoardSettingId


		SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@OrgLeaderBoardSettingId)
		SET @MsgType='OK'
		SET @MsgText='Data edited successfully.'
	END
	ELSE IF (@ActionType = 'DELETE')
	BEGIN
		DELETE FROM [dbo].[OrgLeaderBoardSetting]
		WHERE OrgLeaderBoardSettingId = @OrgLeaderBoardSettingId
		
		SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@OrgLeaderBoardSettingId)
		SET @MsgType='OK'
		SET @MsgText='Data deleted successfully.'
	END;
	
END
