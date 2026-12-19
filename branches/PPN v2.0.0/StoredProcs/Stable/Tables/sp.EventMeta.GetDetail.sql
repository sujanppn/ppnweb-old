
--select * from Eventmeta where eventmetaid = 1823

/*
Created by:      Vivek Shrestha
Created Date:    6/30/2015
Desc:            To Get Data From [dbo].[EventMeta] 
Test:

EXEC [dbo].[sp.EventMeta.GetDetail]
@EventMetaId = 1823
,@UserID = 323
,@OwnerOrganizationId = 8
,@TimeZoneIdentifier  = '345'

*/
/*
Updated By:
Change Log Date: 
Desc: 

*/

ALTER PROCEDURE [dbo].[sp.EventMeta.GetDetail]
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
		print 'manoj'
		SELECT
			(ROW_NUMBER() OVER(ORDER BY E.[EventMetaId])) AS RowNumber
			,ISNULL(E.[EventMetaId],0) AS EventMetaId
			,E.EventMetaGuid AS EventMetaGuid
			,ISNULL(E.[OwnerOrganizationId],0) AS OwnerOrganizationId
			,ISNULL(E.[OwnerUserID],0) AS OwnerUserID
			,(SELECT UserName FROM UserInfo WITH (NOLOCK) WHERE UserId = E.OwnerUserId) AS OwnerUserName
			,(SELECT FirstName +'  '+LastName FROM UserInfo WITH (NOLOCK) WHERE UserId = E.OwnerUserId) AS OwnerFullName
			,ISNULL(E.[EventTypeId],0) AS EventTypeId
			,ISNULL(E.[EventTitle],'') AS EventTitle
			,(CASE WHEN @UserId = E.OwnerUserID THEN 
			[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (E.EventTimeZone,E.[StartDate] )
				ELSE 
			[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[StartDate] )  END) AS StartDate
			,(CASE WHEN @UserId = E.OwnerUserID THEN 
			[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (E.EventTimeZone,E.[EndDate] )
				ELSE
			[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[EndDate] ) END) AS EndDate
			,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (E.EventTimeZone,E.[StartDate]) AS StartDateWithTimeZone
			,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (E.EventTimeZone,E.[EndDate] ) AS EndDateWithTimeZone
			,ISNULL(E.[AllDayFlag],1) AS AllDayFlag
			,ISNULL(E.[RecurrenceRule],'') AS RecurrenceRule
			,ISNULL(E.[RecurrenceID],0) AS RecurrenceID
			,ISNULL(E.[RecurrenceException],'') AS RecurrenceException
			,ISNULL(E.[Description],'') AS [Description]
			,ISNULL(E.[Remarks],'') AS Remarks
			,ISNULL(E.[Location],'') AS Location
			,ISNULL(E.[IsTeamEvent],1) AS IsTeamEvent
			,ISNULL(E.[EventStatusId],0) AS EventStatusId
			, (Select EventStatusName FROM [dbo].[EventStatus] WITH (NOLOCK) WHERE EventStatusId = E.EventStatusId AND DeletedDate IS NULL) AS EventStatusName
			,ISNULL(E.[CheckAttendance],1) AS CheckAttendance
			,ISNULL(E.[IsActive],1) AS IsActive
			,ISNULL(E.[CreatedBy],0) AS CreatedBy
			,ISNULL(E.[DeletedBy],0) AS DeletedBy
			,ISNULL(CONVERT(VARCHAR(10),E.[DeletedDate],1),'') AS DeletedDate
			--,ISNULL(E.[IsPublicEvent],1) AS IsPublicEvent
			,ISNULL(E.[IsFeeRequired],1) AS IsFeeRequired
			,ISNULL(E.[IsSignUpRequired],1) AS IsSignUpRequired
			,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[SignUpDueDate]) AS SignUpDueDate
			,ISNULL(E.[IsPublished],1) AS IsPublished
			--,ISNULL(CONVERT(VARCHAR(10),E.[PublishedDate],1),'') AS PublishedDate
			,ISNULL(E.[FeeAmount],0.0) AS FeeAmount
			,ISNULL(E.[MaxMemberAllowed],0) AS MaxMemberAllowed
			,ISNULL(E.[ReminderTime],'') AS ReminderTime
			,ISNULL(E.[IsOrganizationEvent],1) AS IsOrganizationEvent
			,ISNULL(E.[WaitingListAllowed],1) AS WaitingListAllowed
			,ISNULL(E.[VisibilityFlag],1) AS VisibilityFlag
			,ISNULL(E.[ReminderFlag],1) AS ReminderFlag
			, (SELECT  [dbo].[Fn.EventInvitee.Get] (E.EventMetaId)) AS EventAttendees 
			,(select  [dbo].[Fn.EventCoach.Get] (E.EventMetaId)) AS Coaches
			, CAST((CASE WHEN @UserId = E.OwnerUserID THEN 1 ELSE 0 END) AS BIT) AS AllowAddEdit
			, (CASE WHEN ISNULL(@AcceptEvent,0) > 0 THEN @AcceptEvent ELSE  ISNULL(@IsSignUped,0) END)   AS EventAcceptedFlag
			,ISNULL(E.[Opponent],'') AS Opponent
			,ISNULL(E.[SeasonTeamId],0) AS SeasonTeamId
			,ISNULL([dbo].[Fn.EventInvitees] (@EventMetaId, NULL),'[]') AS Invitees
			,ISNULL([dbo].[Fn.EventEmailInvitee.Get] (@EventMetaId, NULL), '') AS InviteesByEmail
			,@SignupCnt AS SignupCount
			, ISNULL(PT.ProgramTypeId,0) AS ProgramTypeId
			,ISNULL(E.ProgramTypeCode,'') AS ProgramTypeCode
			,E.ProgramTemplateId AS ProgramTemplateId
			,PTM.PBTemplateName AS ProgramTemplateName
			,E.AgeGroupId AS AgeGroupId
			, (SELECT GroupName FROM [dbo].[AgeGroup] WHERE GroupId = E.AgeGroupId) AS AgeGroupName
			, E.EventTimeZone As EventTimeZone
			,(SELECT DisplayName FROM  [TSqlToolbox].[DateTimeUtil].[Timezone] a
				WHERE a.Identifier = E.EventTimeZone ) AS TimeZoneDisplayName
			,ISNULL(E.IsPrivate, 1) AS IsPrivate
			,ISNULL(E.ImportanceLevel,'L') AS ImportanceLevel
			,(Select TOP 1 ISNULL(EI.AllPlayerFlag, 0) FROM [dbo].[EventInvitees] EI Where EI.EventMetaId = E.EventMetaId AND EI.DeletedDate IS NULL AND EI.AllPlayerFlag = 1) AS AllPlayerFlag
			,CAST((CASE WHEN (SELECT GameRosterId FROM [dbo].[GameRoster] WITH (NOLOCK)
						WHERE GameRosterId = E.EventMetaId AND DeletedDate IS NULL) IS NULL THEN 0 ELSE 1 END) AS BIT) AS IsGameRoster
			,CAST((CASE WHEN (SELECT GameRosterStatus FROM [dbo].[GameRoster] WITH (NOLOCK)
						WHERE GameRosterId = E.EventMetaId AND DeletedDate IS NULL) = 'A' THEN 1 ELSE 0 END) AS BIT) AS ISRosterApproved
		INTO
			#TmpEventMeta
		FROM 
			[dbo].[EventMeta] E  WITH(NOLOCK) 
		/*LEFT JOIN
				(SELECT EI.EventMetaId, IA.AcceptEvent, IA.IsSignUped 
				FROM
					[dbo].[EventInvitees] EI WITH (NOLOCK)
				INNER JOIN
					[dbo].[InviteesAttendance] IA WITH (NOLOCK)
					ON EI.EventInviteesId = IA.EventInviteesId
				WHERE EI.EventMetaId = @EventMetaId
					AND IA.UserId = @UserId
					AND IA.DeletedDate IS NULL
					AND EI.DeletedDate IS NULL
				) IA
				ON E.EventMetaId = IA.EventMetaId*/
		LEFT JOIN
			[dbo].[ProgramType] PT WITH(NOLOCK) 
			ON E.EventTypeId = PT.EventTypeId 
			AND E.ProgramTypeCode = PT.ProgramTypeCode
			AND PT.DeletedDate IS NULL
		LEFT JOIN
			[dbo].[PBTemplate] PTM WITH(NOLOCK) 
			ON PTM.PBTemplateId = E.ProgramTemplateId 
			AND PTM.DeletedDate IS NULL
		LEFT JOIN
			[dbo].[OrgPlayer] OP ON OP.UserId = @UserId AND OP.OrganizationId = @OwnerOrganizationId AND OP.DeletedDate IS NULL
		--LEFT JOIN 
		--	[dbo].[EventInvitees] EI WITH (NOLOCK) ON E.EventMetaId = EI.EventMetaId AND EI.AllPlayerFlag = 1 AND EI.InviteeCode = OP.PlayerId AND EI.DeletedDate IS NULL
		WHERE 
			E.EventMetaId = @EventMetaId
			AND E.DeletedDate IS NULL;
				
		SELECT * FROM #TmpEventMeta;		
			
		DROP TABLE #TmpEventMeta
	END
END