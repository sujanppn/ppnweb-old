
/*THIS Procedure is used to get Attendees List
@Created By: Manoj Kumar Shrestha
Created Date: 05-APR-2015
Test:

	DECLARE @LookupJSON VARCHAR(MAX)

	EXEC [dbo].[sp.EventAttendees.GetJSON] 
		@EventMetaId = 817310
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
	
	DECLARE @OrganizationId  INT, @SportsId INT
	DECLARE @IsSeriesIndividual BIT
	
	SET @RootURL = (SELECT Value from ServerSetting WHERE Name = 'RootUrl');
	
	EXEC [dbo].[sp.IsSeriesIndividualEvent.check]
		 @EventMetaId  = @EventMetaId
		,@IsSeriesIndividual = @IsSeriesIndividual OUTPUT
	
	SELECT @OrganizationId = OwnerOrganizationId FROM [dbo].[EventMeta] WITH (NOLOCK)
		WHERE EventMetaId = @EventMetaId
		AND DeletedDate IS NULL;
		
	SELECT @SportsId = DefaultSportsId FROM OrganizationInfo 
		WHERE OrganizationId = @OrganizationId;
		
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
						+ '"Value":' + '"' + [dbo].[Fn.JSONFormatter](VUI.FullName)  +  '",'
						+ '"EventInviteesId":' + '"' + CAST( ISNULL(IA.EventInviteesId,0) AS VARCHAR(10))+ '",'
						+ '"UserName":' + '"' + CAST(UI.UserName AS VARCHAR(100))+ '",'
						+ '"UserId":' + '"' + CAST(IA.UserId AS VARCHAR(10))+ '",'
						+ '"DateOfBirth":"' + ISNULL(CAST(FORMAT(VUI.BirthDate,'d','en-US') AS VARCHAR(30)),'') + '",'  
						--***********
						+ '"Age":"' + ISNULL(CAST(([dbo].[Fn.UserAge] (UI.UserId,@SportsId)) AS VARCHAR(3)),'') + '",'
						+'"GraduationYear":"'+ ISNULL(CAST(UP.HighSchoolGraduation AS VARCHAR(10)),'') + '",'
						+'"UserEmail":"' + UI.UserEmail + '",'
						+'"UserWeight":"'+ ISNULL(CAST(UP.Weight AS VARCHAR(10)),'') + '",'
						+'"WeightUnitName":"'+ ISNULL(M.UnitName,'') + '",'
						+'"HeightFeet":"'+ ISNULL(CAST(UP.Height / 12  AS VARCHAR(10)),'') + '",'
						+'"HeightInch":"'+ ISNULL(CAST(UP.Height % 12 AS VARCHAR(10)),'') + '",'
						+'"PhoneNumber":"'+ ISNULL(UP.PhoneNumber,'')+ '",'
						
						--****************
						+  '"UserType":' + '"' + ISNULL(EC.ShortName,'') + '",'
						+ '"UserProfileImage":' + '"' +(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN UP.[UserProfileImage] ELSE '' END)+ '",'
						+ '"ProfileUpdateOnUtc":"' + ISNULL(CAST(FORMAT(ISNULL(UP.UpdatedDate,UP.CreatedDate),'d','en-US') AS VARCHAR(30)),'') +'",'  
						+ '"TeamName":' + '"' + '' + '",'
						--+ '"TeamName":' + '"' + ISNULL(ST.SeasonTeamName,'') + '",'
						+ '"SignupDate":' + '"' + CONVERT( VARCHAR(30),([TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,IA.SignUpDate)),127) + '",'
						/*+ '"SignupDate":' + '"' + CAST([TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,IA.SignUpDate) AS VARCHAR(50)) + '",'	*/					
						+ '"AttendanceFlag":' + '"' + CAST(IA.AttendanceFlag AS VARCHAR(1)) + '",'
						+ '"PaidDate":' + '"' + ISNULL(CONVERT( VARCHAR(30),([TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,EP.PaidDate )),127),'') + '",'
						+ '"PaidAmount":' + '"' + ISNULL(CAST(ISNULL(CAST(EP.CheckOutPrice AS NUMERIC(16,2)),0.00) AS VARCHAR(14)),0.00)  + '",'
						+ '"PaymentMethodDisplayName":' + '"' + ISNULL(EP.PaymentMethodDisplayName,'')   + '",'
						+ '"PaymentStatusName":' + '"' + ISNULL(EP.PaymentStatusName ,'')   + '",'
						+ '"PaymentGUID":"' + ISNULL(CAST(EP.PaymentGUID AS VARCHAR(100)),'') + '",'
						+ '"IsInWaitingList":' + '"' + CAST(ISNULL(IA.IsInWaitingList, 0) AS VARCHAR(1))+ '" }'
			FROM 
				[dbo].[InviteesAttendance] IA WITH(NOLOCK)
			INNER JOIN
				[dbo].[UserInfo] UI WITH (NOLOCK)
				ON IA.UserId = UI.UserId	
			INNER JOIN
				[dbo].[VW_UserProfile] VUI WITH (NOLOCK)
				ON VUI.UserId = UI.UserId	
			INNER JOIN
				[dbo].[EditionCategory] EC WITH (NOLOCK)
				ON EC.EditionCategoryId = UI.EditionCategoryId	
			LEFT JOIN
				[dbo].[UserProfile] UP WITH (NOLOCK)
				ON IA.UserId = UP.UserId
				AND UP.DeletedDate IS NULL
			LEFT JOIN
				[dbo].[MeasurementUnit] M WITH (NOLOCK)
				ON UP.WeightUnitId = M.MeasurementId
			LEFT JOIN
				VWTerminatedUser VTU
				ON UI.UserId = VTU.UserId
				AND VTU.OrganizationId = @OrganizationId
			LEFT JOIN
				(SELECT ( CASE WHEN @IsSeriesIndividual = 1 THEN EPD.EventMetaId ELSE EP.EventMetaId END) AS EventMetaId
				, EP.CheckOutPrice, EP.PaidDate, EP.PaidBy, EP.NetPayAmt, PS.PaymentStatusName, EP.PaymentGUID
				,(CASE WHEN EP.PaymentMethodSystemName = 'cashcheck' THEN 'Cash/Check'  
					WHEN EP.PaymentMethodSystemName = 'creditcard' THEN 'Credit Card' END) AS PaymentMethodDisplayName
				FROM
					[dbo].[EventPayment] EP WITH (NOLOCK)
				INNER JOIN
					[dbo].[PaymentStatus] PS WITH (NOLOCK)
					ON EP.PaymentStatusId = PS.PaymentStatusId
				LEFT JOIN
					[dbo].[EventPaymentDtl] EPD WITH (NOLOCK)
					ON EP.EventPaymentId = EPD.EventPaymentId				
				WHERE
					(CASE WHEN @IsSeriesIndividual = 1 THEN EPD.EventMetaId ELSE EP.EventMetaId END) = @EventMetaId
					AND (PS.LookupName = (CASE WHEN EP.PaymentMethodSystemName = 'creditcard' THEN 'paid' END)
						OR PS.LookupName IN (CASE WHEN EP.PaymentMethodSystemName = 'cashcheck' THEN 'paid' END)
						OR PS.LookupName IN (CASE WHEN EP.PaymentMethodSystemName = 'cashcheck' THEN 'pending' END))
					AND IsReversed IS NULL) EP
				ON IA.EventMetaId = EP.EventMetaId
				AND IA.UserId = EP.PaidBy
			/*LEFT JOIN
				(SELECT EP2.EventMetaId, EP2.CheckOutPrice, EP2.PaidDate, EP2.PaidBy, EP2.NetPayAmt
				,(CASE WHEN EP2.PaymentMethodSystemName = 'cashcheck' THEN 'Cash/Check'  
					WHEN EP2.PaymentMethodSystemName = 'creditcard' THEN 'Credit Card' END) AS PaymentMethodDisplayName
				FROM
					[dbo].[EventPayment] EP2 WITH (NOLOCK)
				INNER JOIN
					[dbo].[PaymentStatus] PS WITH (NOLOCK)
					ON EP2.PaymentStatusId = PS.PaymentStatusId
				WHERE
					EP2.EventMetaId = @EventMetaId
					AND (PS.LookupName = (CASE WHEN EP2.PaymentMethodSystemName = 'creditcard' THEN 'paid' END)
						OR PS.LookupName IN (CASE WHEN EP2.PaymentMethodSystemName = 'cashcheck' THEN 'paid' END)
						OR PS.LookupName IN (CASE WHEN EP2.PaymentMethodSystemName = 'cashcheck' THEN 'pending' END))
					AND IsReversed IS NULL) EP1
				ON IA.EventMetaId = EP1.EventMetaId
				AND IA.UserId = EP1.PaidBy*/
				 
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
			
			ORDER BY VUI.FullName
			FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),2,200000),'');
			
	SET @LookupJSON += ']';

	
	SET @LookupJSON = '{' + @LookupJSON + '}'

END; 
-- END OF PROCEDURE



