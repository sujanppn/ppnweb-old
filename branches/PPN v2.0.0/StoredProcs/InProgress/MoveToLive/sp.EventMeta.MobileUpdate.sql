
/*
DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25), @ReturnGUID VARCHAR(50)
EXEC [dbo].[sp.EventMeta.MobileUpdate]
	@EventMetaId = 817548
	,@EventTitle  = 'amrit pvt2'
	,@StartDate  = '2020-02-13 06:00:00.000'
	,@EndDate  = '2020-02-14 06:00:00.000'
	,@EventTimeZone  = 'Central Standard Time'
	,@EventStatusId = 3
	,@LocationId  = NULL
	,@Location  = NULL
	,@IsPublicEvent  = 1
	,@CheckAttendance = 1
	,@RequestingUserID  = 3
	,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
	,@ReturnGUID = @ReturnGUID OUTPUT
	,@MsgType =	@MsgType OUTPUT
	,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText, @ReturnPrimaryID, @ReturnGUID 
*/

/*
Updated By: Amrit Nepal
Change Log Date: February 12, 2020
Desc: Can change event to Public i.e IsPublicEvent parameter added
*/

ALTER PROCEDURE [dbo].[sp.EventMeta.MobileUpdate]
(
	@EventMetaId INT = 0
	,@EventTitle VARCHAR(100) = NULL
	,@StartDate DATETIME = NULL
	,@EndDate DATETIME = NULL
	,@EventTimeZone VARCHAR(100) = NULL
	,@LocationId BIGINT = NULL
	,@IsPublicEvent BIT = NULL
	,@CheckAttendance BIT = NULL
	,@Location VARCHAR(600) = NULL
	,@UpdateSeriesIndividual BIT = 0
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
	
	
	SELECT @EventTimeZone = EventTimeZone FROM EventMeta WHERE EventMetaId = @EventMetaId;
	
	DECLARE @EventOwnerUserId INT, @OwnerOrganizationId INT, @CurrentDate DATETIME = GETUTCDATE();
	DECLARE @StartDateUTC DATETIME = [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier](@EventTimeZone,@StartDate) 
	DECLARE @EndDateUTC DATETIME = [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier](@EventTimeZone,@EndDate) 
	
	IF NOT EXISTS (SELECT 1 FROM [dbo].[EventMeta] WHERE [EventMetaId] = @EventMetaId)
	BEGIN
		SET @ReturnPrimaryID = ''
		SET @MsgType='ERROR'
		SET @MsgText='Record does not exist.'
		RETURN;
	END
	
	SET @EventTimeZone = [TSqlToolbox].[DateTimeUtil].[Fn.CheckTimeZone](@EventTimeZone);
	
	SELECT @EventOwnerUserId = OwnerUserId, @OwnerOrganizationId = OwnerOrganizationId
	FROM 
		[dbo].[EventMeta]
	WHERE 
		EventMetaId = @EventMetaId;

	IF @RequestingUserId <> @EventOwnerUserId 
		AND ([dbo].[Fn.IsOrgExecutive] (@RequestingUserId,@OwnerOrganizationId)) <> 1 
		AND ([dbo].[Fn.AdminUserRole.check] (@RequestingUserId,@OwnerOrganizationId,'NAME')) <> 'Org_Admin'	
	BEGIN	
		SET @ReturnPrimaryID = ''
		SET @MsgType='ERROR'
		SET @MsgText='You do not have permission to edit the Event'
		RETURN;
		
	END;
	
	BEGIN TRANSACTION EventUpdate
	--======= want to update on all the series
	IF @UpdateSeriesIndividual = 1
	BEGIN
		EXEC [dbo].[sp.EventMetaSeries.MobileUpdate]
		@EventMetaId = @EventMetaId
		,@EventTitle  = @EventTitle
		,@StartDate  = @StartDate
		,@EndDate  = @EndDate 
		,@EventTimeZone  = @EventTimeZone
		,@LocationId  = @LocationId
		,@Location  = @Location
		,@EventStatusId = @EventStatusId 
		,@RequestingUserID  = @RequestingUserID
		,@ReturnPrimaryID	= @ReturnPrimaryID
		,@ReturnGUID		= @ReturnGUID
		,@MsgType	= @MsgType
		,@MsgText	= @MsgText
		
		IF @MsgType = 'ERROR' --OR @MsgType IS NULL
		BEGIN
			--declare @b int = @@TRANCOUNT;
			IF @@TRANCOUNT > 0
				ROLLBACK ;
			
			INSERT INTO ERRORLOG (errornumber, errorMessage, errorLine,errorProc, ErrorDate)
			values (Error_number(), Error_message(), Error_line(), 'EventMeta.MobileUpdate',@currentDate);
			/*INSERT INTO ERRORLOG (errorManual) values ('LAST1 @@TRANCOUNT : '+ cast(@@TRANCOUNT as varchar(10)) 
				+ '   b @@TRANCOUNT : '+ cast(@b as varchar(10)));*/
			RETURN;
		END;
	END;
	
	UPDATE [dbo].[EventMeta]
	SET
		[EventTitle] = CASE WHEN ISNULL(@EventTitle,'') = '' THEN [EventTitle] ELSE @EventTitle END
		,EventStatusId = CASE WHEN ISNULL(@EventStatusId,0) = 0 THEN EventStatusId ELSE @EventStatusId END
		,[StartDate] = CASE WHEN ISNULL(@StartDate,'') = '' THEN [StartDate] ELSE @StartDateUTC END
		,[EndDate] = CASE WHEN ISNULL(@EndDate,'') = '' THEN [EndDate] ELSE @EndDateUTC END
		,[Location] = @Location
		,[IsPublicEvent] = @IsPublicEvent
		,[CheckAttendance] = @CheckAttendance
	WHERE EventMetaId = @EventMetaId
		AND DeletedDate IS NULL;
		
	--====== UPDATE LOCATION
	IF(@LocationId > 0)
	BEGIN
		DECLARE @ExistingLocationID BIGINT

		IF(EXISTS (SELECT 1 from [dbo].[EventMetaLocation] where EventMetaId = @EventMetaId and deleteddate is null))
			BEGIN
				Select @ExistingLocationID = LocationId 
				from [dbo].[EventMetaLocation] where EventMetaId = @EventMetaId and deleteddate is null

				IF(@ExistingLocationID != @LocationId)
				BEGIN
					EXEC [dbo].[sp.EventMetaLocation.Update]
					 @ActionType  = 'UPDATE'
					,@EventMetaId = @EventMetaId
					,@LocationId = @LocationId
					,@RequestingUserId = @RequestingUserId
				END
			END
		ELSE
			BEGIN
				EXEC [dbo].[sp.EventMetaLocation.Update]
					@ActionType  = 'ADD'
					,@EventMetaId = @EventMetaId
					,@LocationId = @LocationId
					,@RequestingUserId = @RequestingUserId
			END
	END
	ELSE
	BEGIN
		EXEC [dbo].[sp.EventMetaLocation.Update]
			@ActionType  = 'DELETE'
		,@EventMetaId = @EventMetaId
		,@LocationId = @LocationId
		,@RequestingUserId = @RequestingUserId
	END
	
	SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@EventMetaId)
	SET @MsgType='OK'
	SET @MsgText='Data edited successfully.'
	COMMIT;	
	
	
END;