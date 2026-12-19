
/*
DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25), @ReturnGUID VARCHAR(50)
EXEC [dbo].[sp.EventMetaSeries.MobileUpdate]
	@EventMetaId = 2785
	,@EventTitle  = 'ABC'
	,@StartDate  = NULL
	,@EndDate  = NULL
	,@EventTimeZone  = NULL
	,@LocationId  = NULL
	,@Location  = NULL
	,@RequestingUserID  = 3
	,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
	,@ReturnGUID = @ReturnGUID OUTPUT
	,@MsgType =	@MsgType OUTPUT
	,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText, @ReturnPrimaryID, @ReturnGUID 
*/

/*
Updated By: 
Change Log Date: 
Desc: 
*/
ALTER PROCEDURE [dbo].[sp.EventMetaSeries.MobileUpdate]
(
	@EventMetaId INT = 0
	,@EventTitle VARCHAR(100) = NULL
	,@StartDate DATETIME = NULL
	,@EndDate DATETIME = NULL
	,@EventTimeZone VARCHAR(100) = NULL
	,@LocationId BIGINT = NULL
	,@Location VARCHAR(600) = NULL
	,@EventStatusId INT = NULL
	,@RequestingUserId INT = NULL
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@ReturnGUID		VARCHAR(50) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @PreLocationId INT, @IsLocationIdChanged BIT = 1,@StartTimeDiff INT, @EndTimeDiff INT,@PreStartDate DATETIME, @PreEndDate DATETIME
	   ,@ParentEventId  BIGINT, @CurrentDate DATETIME = GETUTCDATE();
	
	DECLARE @StartDateUTC DATETIME = [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier](@EventTimeZone,@StartDate) 
	DECLARE @EndDateUTC DATETIME = [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier](@EventTimeZone,@EndDate)
	
	SELECT @PreStartDate = StartDate
	,@PreEndDate = EndDate
	FROM
		[dbo].[EventMeta] WITH (NOLOCK)
	WHERE EventMetaId = @EventMetaId
	AND DeletedDate IS NULL;
	
	SET @StartTimeDiff = DATEDIFF(MINUTE,@PreStartDate, @StartDateUTC)
		
	SET @EndTimeDiff = DATEDIFF(MINUTE,@PreEndDate, @EndDateUTC)

--======== FIND OUT INDIVIDUAL SERIES EVENTS
	CREATE TABLE #TmpSeriesEvents (EventMetaId BIGINT);
		
	SELECT @ParentEventId = ParentEventId FROM [dbo].[EventMeta] WITH (NOLOCK) WHERE EventMetaId = @EventMetaId;
	IF @ParentEventId IS NULL 
	BEGIN
		INSERT INTO #TmpSeriesEvents (EventMetaId)
		SELECT EventMetaId FROM [dbo].[EventMeta] WITH (NOLOCK) WHERE ParentEventId = @EventMetaId;
	END;
	ELSE
	BEGIN
		INSERT INTO #TmpSeriesEvents (EventMetaId)
		SELECT EventMetaId FROM [dbo].[EventMeta] WITH (NOLOCK) 
		WHERE ParentEventId = @ParentEventId 
		AND EventMetaId <> @EventMetaId
		AND DeletedDate IS NULL;
		
		INSERT INTO #TmpSeriesEvents (EventMetaId)
		VALUES
		(@ParentEventId);
	END;
	
	UPDATE [dbo].[EventMeta]
	SET
		[EventTitle] = CASE WHEN ISNULL(@EventTitle,'') = '' THEN [EventTitle] ELSE @EventTitle END
		,EventStatusId = CASE WHEN ISNULL(@EventStatusId,0) = 0 THEN EventStatusId ELSE @EventStatusId END
		,[StartDate] = DATEADD(MINUTE,@StartTimeDiff,StartDate)
		,[EndDate] = DATEADD(MINUTE,@EndTimeDiff,EndDate)
		,[Location] = @Location
	FROM
			[dbo].[EventMeta] EM
		INNER JOIN
			#TmpSeriesEvents T
			ON EM.EventMetaId = T.EventMetaId
		WHERE EM.DeletedDate IS NULL;
		
	--====== UPDATE LOCATION
	SELECT @PreLocationId = LocationId from [dbo].[EventMetaLocation] WHERE EventMetaId = @EventMetaId AND deleteddate IS NULL;
	
	IF ISNULL(@PreLocationId,0) = ISNULL(@LocationId,0)
		SET @IsLocationIdChanged = 0
			
	IF @IsLocationIdChanged = 1
	BEGIN
		IF(@LocationId > 0)
		BEGIN
			BEGIN TRY
				MERGE
					EventMetaLocation EL
				USING
					#TmpSeriesEvents T
					ON EL.EventMetaId = T.EventMetaId
				WHEN MATCHED THEN
					UPDATE SET EL.LocationId = (CASE WHEN @IsLocationIdChanged = 0 THEN EL.LocationId ELSE @LocationId END)
							,EL.UpdatedBy = @RequestingUserId
							,EL.UpdatedDate = @CurrentDate
				WHEN NOT MATCHED  BY TARGET THEN
					INSERT (EventMetaId	,[LocationId],[CreatedBy],[CreatedDate])
					VALUES (T.EventMetaId, @LocationId,@RequestingUserId, @CurrentDate);
			END TRY			
			BEGIN CATCH
				SET @ReturnPrimaryID = ''
				SET @MsgType = 'ERROR'
				SET @MsgText='Error in updating Location'
				--IF @@TRANCOUNT > 0
					--ROLLBACK TRANSACTION EventUpdate
				RETURN;
			END CATCH
			
		END
		ELSE
		BEGIN
			DELETE [dbo].[EventMetaLocation] WHERE EventMetaId IN (SELECT EventMetaId FROM #TmpSeriesEvents)
		
		END;
	END;
	
	SET @MsgType='OK'
	SET @MsgText='OK'
	
END;
	