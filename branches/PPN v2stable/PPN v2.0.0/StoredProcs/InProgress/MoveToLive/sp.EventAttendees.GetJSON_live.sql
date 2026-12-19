
/*THIS Procedure is used to get Attendees List
@Created By: Manoj Kumar Shrestha
Created Date: 05-APR-2015
Test:

	DECLARE @LookupJSON VARCHAR(MAX)

	EXEC [dbo].[sp.EventAttendees.GetJSON] 
		@EventMetaId = 1306
		,@LookupJSON = @LookupJSON OUTPUT

	SELECT @LookupJSON

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/


ALTER PROCEDURE [dbo].[sp.EventAttendees.GetJSON]
(
	@EventMetaId	INT
	,@RootURL VARCHAR(200) = ''
	,@RequestingUserId	INT = NULL
	,@TimeZoneIdentifier NVARCHAR(100) = NULL
	,@LookupForCSV VARCHAR(500) = 'ALL'
	,@LookupJSON VARCHAR(MAX) OUTPUT
)
AS

BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @OrganizationId  INT
	
	SELECT @OrganizationId = OwnerOrganizationId FROM [dbo].[EventMeta] WITH (NOLOCK)
		WHERE EventMetaId = @EventMetaId
		AND DeletedDate IS NULL;
		
	-- if timezone identifier is null then take from event time zone
	IF ISNULL(@TimeZoneIdentifier,'') = ''
	BEGIN
		SELECT @TimeZoneIdentifier = EventTimeZone 
		FROM 
			[dbo].[EventMeta] WITH (NOLOCK)
		WHERE EventMetaId = @EventMetaId
		AND DeletedDate IS NULL;
	END;
	
	-- converting offset into identifier
	SET @TimeZoneIdentifier = [TSqlToolbox].[DateTimeUtil].[Fn.CheckTimeZone](@TimeZoneIdentifier);
	
	
	SET @LookupJSON = '';	
		
	-- Fill for Season List
	SET @LookupJSON += '"ATTENDEES" : ['
	
	SELECT 		
		@LookupJSON  +=  ISNULL(SUBSTRING(
			(SELECT ',' 
						+ '{"Id":' +  CAST( IA.InviteesAttendanceId AS VARCHAR(10)) +',' 
						+ '"Value":' + '"' + [dbo].[Fn.JSONFormatter](UI.FirstName) + ' '+ [dbo].[Fn.JSONFormatter](UI.LastName) +  '",'
						+ '"EventInviteesId":' + '"' + CAST( ISNULL(IA.EventInviteesId,0) AS VARCHAR(10))+ '",'
						+ '"UserName":' + '"' + CAST(UI.UserName AS VARCHAR(100))+ '",'
						+ '"UserId":' + '"' + CAST(IA.UserId AS VARCHAR(10))+ '",'
						+ '"UserProfileImage":' + '"' +(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END)+ '",'
						+ '"TeamName":' + '"' + '' + '",'
						--+ '"TeamName":' + '"' + ISNULL(ST.SeasonTeamName,'') + '",'
						+ '"SignupDate":' + '"' + CONVERT( VARCHAR(30),([TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,IA.SignUpDate)),127) + '",'
						/*+ '"SignupDate":' + '"' + CAST([TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,IA.SignUpDate) AS VARCHAR(50)) + '",'	*/					
						+ '"AttendanceFlag":' + '"' + CAST(IA.AttendanceFlag AS VARCHAR(1)) + '",'
						--+ '"PaidDate":' + '"' + CONVERT(VARCHAR(30), EP.PaidDate ,127) + '",'
						--+ '"PaidAmount":' + '"' + CAST(EP.TotalAmount AS VARCHAR(14))  + '",'
						+ '"IsInWaitingList":' + '"' + CAST(ISNULL(IA.IsInWaitingList, 0) AS VARCHAR(1))+ '" }'
			FROM 
				[dbo].[InviteesAttendance] IA WITH(NOLOCK)
			INNER JOIN
				[dbo].[UserInfo] UI WITH (NOLOCK)
				ON IA.UserId = UI.UserId
			LEFT JOIN
				[dbo].[UserProfile] UP WITH (NOLOCK)
				ON IA.UserId = UP.UserId
				AND UP.DeletedDate IS NULL
			LEFT JOIN
				VWTerminatedUser VTU
				ON UI.UserId = VTU.UserId
				AND VTU.OrganizationId = @OrganizationId
			/*LEFT JOIN
				(SELECT EP.EventMetaId, EP.TotalAmount, EP.PaidDate, EP.PaidBy
				FROM
					[dbo].[EventPayment] EP  WITH (NOLOCK)
				INNER JOIN
					[dbo].[PaymentStatus] PS WITH (NOLOCK)
					ON EP.PaymentStatusId = PS.PaymentStatusId
				WHERE
					EP.EventMetaId = @EventMetaId
					AND PS.LookupName = 'paid') EP
				ON IA.EventMetaId = EP.EventMetaId
				AND IA.UserId = EP.PaidBy*/
				 
			/*LEFT JOIN
				[dbo].[OrgPlayer] P WITH (NOLOCK)
				ON IA.UserId = P.UserId
				AND P.DeletedDate IS NULL
			LEFT JOIN
				[dbo].[OrgSeasonTeamRoster] STR WITH (NOLOCK)
				ON P.PlayerId = STR.PlayerId
				AND STR.DeletedDate IS NULL
			LEFT JOIN
				[dbo].[OrgSeasonTeam] ST WITH (NOLOCK)
				ON ST.SeasonTeamId = STR.SeasonTeamId
				AND ST.DeletedDate IS NULL*/
			WHERE 
			--IA.DeletedDate IS NULL
			--AND IA.EventInviteesId IN 
			--		(SELECT EventInviteesId 
			--		FROM 
			--			[dbo].[EventInvitees]
			--		WHERE EventMetaId = @EventMetaId)
			--AND (IA.IsSignuped = 1 OR IA.AcceptEvent = 1)
			( IA.EventMetaId = @EventMetaId 
			OR IA.EventInviteesId IN (SELECT EventInviteesId FROM [dbo].[EventInvitees]  WITH (NOLOCK)
									WHERE EventMetaId = @EventMetaId AND DeletedDate IS NULL))
			AND (IA.IsSignuped = 1 OR IA.AcceptEvent = 1)
			AND VTU.OrgUserStatusId IS NULL
			AND IA.DeletedDate IS NULL
			AND UI.DeletedDate IS NULL
			
			ORDER BY IA.InviteesAttendanceId
			FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),2,200000),'');
			
	SET @LookupJSON += ']';

	
	SET @LookupJSON = '{' + @LookupJSON + '}'

END; 
-- END OF PROCEDURE



