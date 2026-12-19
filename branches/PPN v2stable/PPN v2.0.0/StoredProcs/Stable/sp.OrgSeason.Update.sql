

/*
Created by:      Prashant
Created Date:    4/20/2015
Desc:            Update Data to [dbo].[OrgSeason] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[sp.OrgSeason.Update]
@ActionType  = 'UPDATE'
,@SeasonId = 0
,@OrganizationId = 0
,@SeasonName = ''
,@SeasonStartDate = ''
,@SeasonEndDate = ''
,@RegisterStartDate = ''
,@RegisterEndDate = ''
,@SeasonState = ''
,@SeasonColor = ''
,@RequestingUserId = ''
,@IsActive = 1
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

ALTER PROCEDURE [dbo].[sp.OrgSeason.Update]
(
	@ActionType VARCHAR(10)
	,@SeasonId INT = 0
	,@OrganizationId INT = NULL
	,@SeasonName VARCHAR(50) = NULL
	,@SeasonStartDate DATE = NULL
	,@SeasonEndDate DATE = NULL
	,@RegisterStartDate DATE = NULL
	,@RegisterEndDate DATE = NULL
	,@SeasonState VARCHAR(10) = NULL
	,@SeasonColor VARCHAR(8) = NULL
	,@IsActive BIT = NULL
	,@RequestingUserId INT = NULL
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurDate DATETIME = GETUTCDATE();

	IF (
		(@ActionType <> 'ADD')
		AND NOT EXISTS (SELECT 1 FROM [dbo].[OrgSeason] WHERE [SeasonId] = @SeasonId AND DeletedDate IS NULL)
	)
	BEGIN
		SET @ReturnPrimaryID = ''
		SET @MsgType='ERROR'
		SET @MsgText='Record does not exist.'
		RETURN;
	END

	IF ( @ActionType = 'ADD' AND (@SeasonStartDate IS NULL OR @SeasonEndDate IS NULL))
	BEGIN
		SET @ReturnPrimaryID = ''
		SET @MsgType='ERROR'
		SET @MsgText='Season start date and end date should not be null.'
		RETURN;	
	END;
	
	IF @ActionType = 'UPDATE'
	BEGIN
		IF @SeasonStartDate IS NULL
			SELECT @SeasonStartDate =  SeasonStartDate
			FROM 
				[dbo].[OrgSeason] WITH (NOLOCK)
			WHERE
				SeasonId = @SeasonId;
				
		IF @SeasonEndDate IS NULL
			SELECT @SeasonEndDate = SeasonEndDate
			FROM 
				[dbo].[OrgSeason] WITH (NOLOCK)
			WHERE
				SeasonId = @SeasonId;
	END;
	
	IF @ActionType <> 'DELETE' AND @SeasonStartDate > @SeasonEndDate
	BEGIN
		SET @ReturnPrimaryID = ''
		SET @MsgType='ERROR'
		SET @MsgText='Season start date is greater than end date.'
		RETURN;	
	END;
	
	IF @RequestingUserId = 0
		SET @RequestingUserId = NULL;
	
	/*DECLARE @CurrentYear VARCHAR(4)= DATEPART(YYYY,GETDATE())
	DECLARE @CurrentYearPlus VARCHAR(4)= DATEPART(YYYY,DATEADD(YYYY,1, GETDATE()))

	DECLARE @TmpSeasonStartDate DATETIME 
	DECLARE @TmpSeasonEndDate DATETIME 

	-- 
	IF (
		(@ActionType = 'ADD' 
		AND (@SeasonStartMonth IS NULL OR @SeasonStartDay IS NULL OR @SeasonEndMonth IS NULL OR @SeasonEndDay IS NULL)
		)
	OR 
		(@ActionType = 'UPDATE'
		AND (
				(@SeasonStartMonth IS NULL AND @SeasonStartDay IS NOT NULL) OR 
				(@SeasonStartMonth IS NOT NULL AND @SeasonStartDay IS NULL) OR 
				(@SeasonEndMonth IS NULL AND @SeasonEndDay IS NULL) OR 
				(@SeasonEndMonth IS NOT NULL AND @SeasonEndDay IS NULL) 
			)
		)
	)
	BEGIN
		SET @ReturnPrimaryID = ''
		SET @MsgType='ERROR'
		SET @MsgText='Invalid Start or End Date.'
		RETURN;
	END

	IF (@ActionType = 'UPDATE' AND (@SeasonStartMonth IS NULL OR @SeasonStartDay IS NULL))
	BEGIN
		SELECT 
			@SeasonStartMonth = SeasonStartMonth
			,@SeasonStartDay = SeasonStartDay
			,@OrganizationId = OrganizationId
		FROM  [dbo].[OrgSeason]
		WHERE SeasonId = @SeasonId

	END


	IF (@ActionType = 'UPDATE' AND (@SeasonEndMonth IS NULL OR @SeasonEndDay IS NULL))
	BEGIN
		SELECT 
			@SeasonEndMonth = SeasonEndMonth
			,@SeasonEndDay = SeasonEndDay
		FROM  [dbo].[OrgSeason]
		WHERE SeasonId = @SeasonId
	END


	IF (@ActionType <> 'DELETE') AND (@SeasonStartMonth IS NOT  NULL AND @SeasonStartDay IS NOT NULL)
	BEGIN
		BEGIN TRY
			IF ISDATE(CAST(@SeasonStartMonth AS VARCHAR(2)) + '/' + CAST(@SeasonStartDay AS VARChaR(2)) + '/' + @CurrentYear) = 1
			BEGIN
				SET DATEFORMAT mdy;
				SET @TmpSeasonStartDate = CAST(@SeasonStartMonth AS VARCHAR(2)) + '/' + CAST(@SeasonStartDay AS VARChaR(2)) + '/' + @CurrentYear
			END 
		END TRY
		BEGIN CATCH
			SET @TmpSeasonStartDate = NULL
		END CATCH 

		IF (@TmpSeasonStartDate Is NULL)
		BEGIN
			SET @ReturnPrimaryID = ''
			SET @MsgType='ERROR'
			SET @MsgText='Invalid Season start values.'
			RETURN;
		END
	
END


	IF (@ActionType <> 'DELETE') AND (@SeasonEndMonth IS NOT  NULL AND @SeasonEndDay IS NOT NULL)
	BEGIN
		BEGIN TRY
			IF ISDATE(CAST(@SeasonEndMonth AS VARCHAR(2)) + '/' + CAST(@SeasonEndDay AS VARChaR(2)) + '/' + @CurrentYear) = 1
			BEGIN
				SET DATEFORMAT mdy;
				SET @TmpSeasonEndDate = CAST(@SeasonEndMonth AS VARCHAR(2)) + '/' + CAST(@SeasonEndDay AS VARChaR(2)) + '/' + @CurrentYear
			END 
		END TRY
		BEGIN CATCH
			SET @TmpSeasonEndDate = NULL
		END CATCH 

		IF (@TmpSeasonEndDate Is NULL)
		BEGIN
			SET @ReturnPrimaryID = ''
			SET @MsgType='ERROR'
			SET @MsgText='Invalid Season end values.'
			RETURN;
		END
	
	END
	
	IF (
		(@ActionType <> 'ADD')
		AND NOT EXISTS (SELECT 1 FROM [dbo].[OrgSeason] WHERE [SeasonId] = @SeasonId AND DeletedDate IS NULL)
	)
	BEGIN
		SET @ReturnPrimaryID = ''
		SET @MsgType='ERROR'
		SET @MsgText='Record does not exist.'
		RETURN;
	END


IF ( @ActionType <>  'DELETE')
BEGIN

	CREATE TABLE #TMP_Season(SeasonId INT, StartDate DATE,EndDate DATE)
	
	--Fill Tmp Season with Season rows where start month is less than end month
	INSERT INTO #TMP_Season(SeasonId, StartDate, EndDate)	
		SELECT
			SeasonId
			,CAST((CAST([SeasonStartMonth] AS VARCHAR(2)) + '/' + CAST([SeasonStartDay] AS VARChaR(2)) + '/' + @CurrentYear) AS DATE) as startDate
			,CAST((CAST([SeasonEndMonth] AS VARCHAR(2)) + '/' + CAST([SeasonEndDay] AS VARChaR(2)) + '/' + @CurrentYear) AS DATE ) as endDate 
		FROM [dbo].[OrgSeason] OS WITH(NOLOCK)
		WHERE DeletedDate IS NULL
		AND [SeasonStartMonth] < [SeasonEndMonth]
		OR ([SeasonStartMonth]  =  [SeasonEndMonth] AND [SeasonStartDay]<= [SeasonEndDay])
		AND OrganizationId = @OrganizationId

	-- Fill Tmp Season with Season Rows where Start Month is greater than End month
	-- Need to break down such records in two parts. One starting from 1/1/xxx ans ending to sTartMonth/start/day
	-- And another starting from EndMonth/EndDay/xxx to 31/12/xxxx
	
	INSERT INTO #TMP_Season(SeasonId, StartDate, EndDate)	
		(
		SELECT 
			SeasonId
			,CAST((CAST([SeasonStartMonth] AS VARCHAR(2)) + '/' + CAST([SeasonStartDay] AS VARChaR(2)) + '/' + @CurrentYear) AS DATE) as startDate
			,DATEADD(DD,-1, CAST('1/1/' + CAST(DATEPART(YYYY,DATEADD(YYYY,1, GETDATE())) AS VARCHAR(4)) AS DATE)) AS endDate
		FROM [dbo].[OrgSeason] OS WITH(NOLOCK)
		WHERE 
			DeletedDate IS NULL
			AND (
					([SeasonStartMonth] > [SeasonEndMonth]) OR 
					([SeasonStartMonth] = [SeasonEndMonth] AND [SeasonEndDay] < [SeasonStartDay])
				)
			AND OrganizationId = @OrganizationId
		)
	UNION
		(
		SELECT
			seasonId
			,CAST('1/1/' + @CurrentYear AS DATE) AS startDate
			,CAST((CAST([SeasonEndMonth] AS VARCHAR(2)) + '/' + CAST([SeasonEndDay] AS VARChaR(2)) + '/' + @CurrentYear) AS DATE ) as endDate 
		FROM [dbo].[OrgSeason] OS WITH(NOLOCK)
		WHERE 
			DeletedDate IS NULL
			AND (
					([SeasonStartMonth] > [SeasonEndMonth]) OR 
					([SeasonStartMonth] = [SeasonEndMonth] AND [SeasonEndDay] < [SeasonStartDay])
				)
			AND OrganizationId = @OrganizationId
		)

	
	DECLARE @ConflictedSeason VARCHAR(50) = ''
	SELECT TOP 1
		@ConflictedSeason = OS.SeasonName 
		FROM [dbo].[OrgSeason] OS WiTH(NOLOCK)
		INNER JOIN #TMP_Season TS ON TS.SeasonId = OS.SeasonId
		WHERE 
			(
					(
						@TmpSeasonStartDate BETWEEN 
						TS.startDate
						AND 
						TS.endDate
					)
					OR 
					(
						@TmpSeasonEndDate BETWEEN 
						TS.startDate
						AND 
						TS.endDate
					)
				)
			AND OS.SeasonId <> ISNULL(@SeasonId,0)
			AND OS.OrganizationId = @OrganizationId
			AND OS.DeletedDate IS NULL

		IF (ISNULL(@ConflictedSeason,'') <> '')
			BEGIN
				SET @ReturnPrimaryID = ''
				SET @MsgType='ERROR'
				SET @MsgText='Start/End date conflicted with season "'+ @ConflictedSeason +'".'
				RETURN;
			END	

	
END
*/



	IF (@ActionType <> 'DELETE')
	BEGIN
		IF (@ActionType = 'ADD')
		BEGIN
			INSERT INTO [dbo].[OrgSeason]
			(
				[OrganizationId]
				,[SeasonName]
				,[SeasonStartDate]
				,[SeasonEndDate]
				,[RegisterStartDate]
				,[RegisterEndDate]
				,[SeasonState]
				,[SeasonColor]
				,[IsActive]
				,[CreatedBy]
				,[CreatedDate]
				
			)
			VALUES
			(
				@OrganizationId
				,@SeasonName
				,@SeasonStartDate
				,@SeasonEndDate
				,@RegisterStartDate
				,@RegisterEndDate
				,@SeasonState
				,@SeasonColor
				,@IsActive
				,@RequestingUserId
				,@CurDate
				
			)

			SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@@IDENTITY)
			SET @MsgType='OK'
			SET @MsgText='Data added successfully.'
		END
		ELSE IF (@ActionType = 'UPDATE')
		BEGIN
			UPDATE [dbo].[OrgSeason]
			SET
				[SeasonName] = CASE WHEN ISNULL(@SeasonName,'') = '' THEN [SeasonName] ELSE @SeasonName END
				,[SeasonStartDate] =  @SeasonStartDate
				,[SeasonEndDate] = @SeasonEndDate 
				,[RegisterStartDate] = CASE WHEN ISNULL(@RegisterStartDate,'') = '' THEN [RegisterStartDate] ELSE @RegisterStartDate END
				,[RegisterEndDate] = CASE WHEN ISNULL(@RegisterEndDate,'') = '' THEN [RegisterEndDate] ELSE @RegisterEndDate END
				,[SeasonState] = CASE WHEN @SeasonState IS NULL THEN [SeasonState] ELSE @SeasonState END
				,SeasonColor = @SeasonColor
				,[IsActive] = CASE WHEN @IsActive IS NULL THEN [IsActive] ELSE @IsActive END
				,[UpdatedBy] = @RequestingUserId
				,[UpdatedDate] = @CurDate				
			WHERE SeasonId = @SeasonId


			SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@SeasonId)
			SET @MsgType='OK'
			SET @MsgText='Data edited successfully.'
		END
	END
ELSE
	BEGIN
		UPDATE [dbo].[OrgSeason]
		SET 
			[IsActive] = 0
			,[DeletedBy] = @RequestingUserId
			,[DeletedDate] = @CurDate
		WHERE SeasonId = @SeasonId


		SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@SeasonId)
		SET @MsgType='OK'
		SET @MsgText='Data deleted successfully.'
	END
END




