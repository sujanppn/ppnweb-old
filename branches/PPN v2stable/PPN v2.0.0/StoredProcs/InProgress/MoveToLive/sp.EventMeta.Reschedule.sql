
/*
DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)
EXEC [dbo].[sp.EventMeta.Reschedule]
	
	,@EventMetaId = 447
	,@RequestingUserID  = 3
	,@StartDate = NULL
	,@EndDate = NULL
	,@MsgType =	@MsgType OUTPUT
	,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText, @ReturnPrimaryID, @ReturnGUID 

*/

/*
Updated By: Manoj Kumar Shrestha		
Change Log Date: 26-May-2015
Desc: Remove the Email queue insert statement (Email queue Insert from front part )

Updated By : Manoj Kumar Shrestha
Change Log Date: 25-Aug-2015
Desc: If EventType is 'Game' Then insert into game roster table at the time of eventMeta Insert
*/


ALTER PROCEDURE [dbo].[sp.EventMeta.Reschedule]
(
	@RequestingUserId INT
	,@EventMetaId INT = 0
	,@EventTypeId INT = NULL
	,@StartDate DATETIME = NULL
	,@EndDate DATETIME = NULL
	,@EventTimeZone VARCHAR(100) = NULL
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	

	-- Check if the requesting user is event owner. Restrict if user is not the owner.
	DECLARE @EventOwnerUserId INT ;
	DECLARE @OwnerOrganizationId INT ;
	DECLARE @ActualEventTimeZone VARCHAR(255) ;
	SELECT @EventOwnerUserId = OwnerUserId, @OwnerOrganizationId = OwnerOrganizationId, @ActualEventTimeZone = EventTimeZone FROM [dbo].[EventMeta]
	WHERE EventMetaId = @EventMetaId;
			
	-- Checked Organization admin in parent organization also
	IF @RequestingUserID <> @EventOwnerUserId 		
	AND ([dbo].[Fn.IsOrgExecutive] (@RequestingUserId,@OwnerOrganizationId)) <> 1 AND 
		([dbo].[Fn.AdminUserRole.check] (@RequestingUserId,@OwnerOrganizationId,'NAME')) <> 'Org_Admin'
	BEGIN
		SET @MsgType='ERROR'
		SET @MsgText='You do not have permission to reschedule the Event'
		RETURN;
	END;

	IF @EventTimeZone IS NULL OR @EventTimeZone = ''
	BEGIN
		SET @EventTimeZone = @ActualEventTimeZone
	END

	-- CHANGE DATETIME TO UTC
	SET @EventTimeZone = [TSqlToolbox].[DateTimeUtil].[Fn.CheckTimeZone](@EventTimeZone);

	DECLARE @CurrentDate DATETIME = GETUTCDATE();
	
	DECLARE @StartDateUTC DATETIME = [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier](@EventTimeZone,@StartDate) 
	DECLARE @EndDateUTC DATETIME = [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier](@EventTimeZone,@EndDate)  

	UPDATE [dbo].[EventMeta]
		SET
			[EventTypeId] = CASE WHEN ISNULL(@EventTypeId,0) = 0 THEN [EventTypeId] ELSE @EventTypeId END
			,[StartDate] = CASE WHEN ISNULL(@StartDate,'') = '' THEN [StartDate] ELSE @StartDateUTC END
			,[EndDate] = CASE WHEN ISNULL(@EndDate,'') = '' THEN [EndDate] ELSE @EndDateUTC END
			--,[EventTimeZone] = CASE WHEN ISNULL(@EventTimeZone,'') = '' THEN [EventTimeZone] ELSE @EventTimeZone END
		WHERE EventMetaId = @EventMetaId
		AND OwnerUserID = @RequestingUserId;

	SET @MsgType='OK'
	SET @MsgText='Data edited successfully.'
END;
