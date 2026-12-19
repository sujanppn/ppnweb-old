/*
Created by:      Vivek Shrestha
Created Date:    2/5/2016
Desc:            To Get Detail From [dbo].[EventMeta] for mobile devices
Test:

EXEC [dbo].[sp.EventMeta.GetDetailForDevice]
@EventMetaId = 2119
,@UserID = 3
,@OwnerOrganizationId = 0
,@TimeZoneIdentifier  = '345'

*/
/*
Updated By:
Change Log Date: 
Desc: 

*/

ALTER PROCEDURE [dbo].[sp.EventMeta.GetDetailForDevice]
(
	@EventMetaId INT
	,@UserID INT
	,@OwnerOrganizationId INT = NULL
	,@TimeZoneIdentifier NVARCHAR(100) = 'Central Standard Time'

) AS 
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	Declare @HasAccess BIT = NULL, @HasReadAccess BIT = NULL

	IF (ISNULL(@OwnerOrganizationId,0) = 0)
	BEGIN
		SELECT @OwnerOrganizationId = OwnerOrganizationId FROM EventMeta WHERE EventMetaId = @EventMetaId AND DeletedDate IS NULL
	END
	IF (ISNULL(@TimeZoneIdentifier,'') = '')
	BEGIN
		SELECT @TimeZoneIdentifier = EventTimeZone FROM EventMeta WHERE EventMetaId = @EventMetaId AND DeletedDate IS NULL
	END

	EXEC [dbo].[sp.EventMeta.CheckPermission]
	@EventMetaId = @EventMetaId
	,@UserID = @UserID
	,@OwnerOrganizationId = @OwnerOrganizationId
	,@HasPermission  = @HasAccess OUTPUT
	,@HasReadPermission = @HasReadAccess OUTPUT

	print @HasAccess
	print @HasReadAccess

	--Select @HasAccess AS HasPermission
	SET @TimeZoneIdentifier = [TSqlToolbox].[DateTimeUtil].[Fn.CheckTimeZone](@TimeZoneIdentifier);
	IF (@HasAccess = 1 Or @HasReadAccess = 1)
	BEGIN
		DECLARE @AcceptEvent BIT, @IsSignuped BIT, @SignupCnt INT 

		IF EXISTS (SELECT 1 FROM [InviteesAttendance] WITH (NOLOCK)
					WHERE EventMetaId = @EventMetaId
					AND UserId = @UserId
					AND DeletedDate IS NULL)
		BEGIN

			SELECT @AcceptEvent = AcceptEvent, @IsSignuped = IsSignuped
			FROM 
				[InviteesAttendance] WITH (NOLOCK)
			WHERE EventMetaId = @EventMetaId
				AND UserId = @UserId
				AND DeletedDate IS NULL;
		END;
		ELSE
		BEGIN

			SELECT  @AcceptEvent =IA.AcceptEvent, @IsSignuped = IA.IsSignUped 
			FROM
				[dbo].[EventInvitees] EI WITH (NOLOCK)
			INNER JOIN
				[dbo].[InviteesAttendance] IA WITH (NOLOCK)
				ON EI.EventInviteesId = IA.EventInviteesId
			WHERE EI.EventMetaId = @EventMetaId
				AND IA.UserId =@UserId
				AND IA.DeletedDate IS NULL
				AND EI.DeletedDate IS NULL;
		END;

		SELECT @SignupCnt = COUNT(*) FROM [dbo].[InviteesAttendance] WITH (NOLOCK)
		WHERE 
		( EventMetaId = @EventMetaId 
			OR EventInviteesId IN (SELECT EventInviteesId FROM [dbo].[EventInvitees]  WITH (NOLOCK)
									WHERE EventMetaId = @EventMetaId AND DeletedDate IS NULL))
		AND IsSignuped = 1
		AND DeletedDate IS NULL;

		SELECT
			ISNULL(E.[EventMetaId],0) AS EventMetaId
			,ISNULL(E.[Description] ,'') AS [Description]
			,ISNULL(E.[EventTypeId],0) AS EventTypeId
			,ISNULL(ET.EventTypeName,'') AS EventType
			,ISNULL(E.[EventTitle],'') AS EventTitle
			,ISNULL(E.[AllDayFlag],1) AS AllDayFlag
			,CONVERT(VARCHAR(12),[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[StartDate] ),101) AS StartDate
			,CONVERT(VARCHAR(12),[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[EndDate] ),101) AS EndDate
			,CONVERT(VARCHAR(12),[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[StartDate] ),108) AS StartTime
			,CONVERT(VARCHAR(12),[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[EndDate] ),108) AS EndTime
			,E.RecurrenceRule AS RecurrenceRule
			,ISNULL(E.[Location],'') AS Location
			,ISNULL(E.ReminderTime,'') AS ReminderTime
			,ISNULL(E.[IsActive],1) AS IsActive
			,[dbo].[Fn.AllowEventEdit](E.EventMetaId, @UserId) AS AllowAddEdit
			,ISNULL(E.[IsSignUpRequired],1) AS IsSignUpRequired
			,E.EventMetaGUID AS EventMetaGuid
			,(CASE WHEN ISNULL([dbo].[Fn.EventInviteesId.Get] (E.EventMetaId, @UserId),0) = 0 THEN CAST(0 AS BIT) ELSE CAST(1 AS BIT) END) AS IsInvited
			,(CASE WHEN ISNULL(@IsSignUped,0) <> 0 THEN @IsSignUped ELSE  ISNULL(@AcceptEvent,0) END) AS EventAcceptedFlag
			,(CASE WHEN ISNULL(PT.ProgramTypeName,'') NOT IN ('','TRYOUT') AND ISNULL(E.RecurrenceRule, '') = '' AND ( EXISTS( SELECT 1 FROM Tryouts TR WHERE TR.EventMetaId = E.EventMetaId AND TR.UserId = @UserID) OR E.OwnerUserID = @UserID) THEN CAST(1 AS BIT) ELSE CAST(0 AS BIT) END) AS CanExecute
			,ISNULL(E.ProgramTypeCode,'') AS ProgramTypeCode

		INTO
			#TmpEventMeta
		FROM 
			[dbo].[EventMeta] E  WITH(NOLOCK) 
		LEFT JOIN
			[dbo].[ProgramType] PT WITH(NOLOCK) 
			ON E.EventTypeId = PT.EventTypeId 
			AND E.ProgramTypeCode = PT.ProgramTypeCode
			AND PT.DeletedDate IS NULL
		LEFT JOIN
			[dbo].[EventType] ET WITH (NOLOCK)
			ON E.EventTypeId = ET.EventTypeId
		WHERE 
			E.EventMetaId = @EventMetaId
			AND E.DeletedDate IS NULL;
				
		SELECT * FROM #TmpEventMeta;		
			
		DROP TABLE #TmpEventMeta
	END
END