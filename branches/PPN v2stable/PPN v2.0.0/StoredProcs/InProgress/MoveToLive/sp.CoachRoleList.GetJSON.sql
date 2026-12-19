

/*THIS PROCEDURE IS USED TO GET User wise Roles list for the organization
@Created By: Manoj Kumar Shrestha
Created Date: 22-Mar-2015
Test: 

		DECLARE @LookupJSON VARCHAR(MAX)

	EXEC [dbo].[sp.CoachRoleList.GetJSON] 
		@UserId = 550
		,@LookupJSON = @LookupJSON OUTPUT

	SELECT @LookupJSON
*/

/*
Updated By: Suraj Raj Shrestha
Change Log Date: 06/26/2017
Desc: Added @OrganizationId parameter for public Station to get role list for the user of the specific organization.
*/

ALTER PROCEDURE [dbo].[sp.CoachRoleList.GetJSON]
(
	@UserId		INT
	,@RootUrl VARCHAR(60) = NULL
	,@OrganizationId int = NULL
	,@LookupJSON VARCHAR(MAX) OUTPUT
	,@IsSuperUser BIT = NULL OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurDate DATETIME = GETUTCDATE();
	
	IF  EXISTS (SELECT 1
					FROM
						[dbo].[SystemUser] WITH (NOLOCK)
					WHERE
						UserId = @UserId
						AND @CurDate BETWEEN EffectiveDate AND ISNULL(EffectiveToDate, @CurDate))
	BEGIN
		SET @IsSuperUser = 1;
	END;
	ELSE
	BEGIN
		SET @IsSuperUser = 0;
	END;
	

	-- SETTIN DEFAULT RootUrl
	IF ISNULL(@RootUrl,'') = ''
		SET @RootUrl = '' --'http://api.pnnsports.com'
	
	SET @LookupJSON = '';
	SET @LookupJSON += '"ROLELIST" : [';
	
	SELECT 		
	@LookupJSON  +=  ISNULL(SUBSTRING(
		(SELECT ',' 
					+ '{"OrganizationId":' +  CAST( OI.OrganizationId AS VARCHAR(10)) +',' 
					+ '"OrganizationName":' + '"' + [dbo].[Fn.JSONFormatter](OI.OrganizationName) +  '" ,'
					+ '"IsOrganizationOwner":' +  (CASE WHEN OI.UserId = @UserId THEN 'true' ELSE 'false' END) +  ' ,'
					+ '"OrganiztionLogo":"' + (CASE WHEN ISNULL(OI.ProfilePhoto,'') = '' THEN '' ELSE @RootUrl + OI.ProfilePhoto END) + '" ,'
					+ '"ParentOrganizationId":' +  CAST( ISNULL(OI.ParentId,0) AS VARCHAR(10)) +',' 
					+ '"OrganizationBrandImage":"' + (CASE WHEN ISNULL(OI.BrandImage,'') = '' THEN '' ELSE @RootUrl + OI.BrandImage END) + '" ,'
					+ '"OrganizationPhoneNumber":' + '"' + ISNULL(OI.PhoneNumber, '') +  '" ,'
					+ '"OrganizationPrimaryColor":' + '"' + ISNULL(OI.PrimaryColor, '') +  '" ,'
					+ '"OrganizationSecondaryColor":' + '"' + ISNULL(OI.SecondaryColor, '') +  '" ,'
					
					+ '"CoachId":' +  CAST( OC.CoachId AS VARCHAR(10)) +',' 
					+ '"City":' + '"' + [dbo].[Fn.JSONFormatter](ISNULL(OA.City,'')) +  '" ,'
					+ '"RoleId":' + '"' + CAST(UR.UserRoleId AS VARCHAR(10)) +  '" ,'
					+ '"RoleName":' + '"' + UR.RoleName +  '" ,'
					+ '"RoleDisplayName":' + '"' + UR.DisplayName +  '" ,'
					+ '"HasLicenseAlready":' + CAST((CASE WHEN 
								(SELECT COUNT(*) FROM [dbo].[OrgLicense] OL WITH (NOLOCK) WHERE OL.OrganizationId = OI.OrganizationId) > 0 
									THEN 1 ELSE 0 END) AS VARCHAR(2)) + ' ,'
					+ '"HasTrialVersion":' + CAST(ISNULL(VL.IsTrial,0) AS VARCHAR(4)) + ' ,'
					+ '"TrialRemainingDays":'+ CAST(CASE WHEN SIGN(DATEDIFF(DAY,@CurDate, VL.BillToDate)) = 1 THEN 
								DATEDIFF(DAY,@CurDate, DATEADD(DD,1,VL.BillToDate)) ELSE 0 END AS VARCHAR(6)) + ' ,'
					+ '"OrgSeasons":[' + ISNULL(STUFF((SELECT  ',' +'{"SeasonId":' + CAST(OS.SeasonId AS VARCHAR(6)) + ','
										+'"SeasonStartDate":"'+ ISNULL(CONVERT(VARCHAR(20),OS.SeasonStartDate,101),'') + '",'
										+'"SeasonEndDate":"'+ ISNULL(CONVERT(VARCHAR(20),OS.SeasonEndDate,101),'') + '",'
										+'"SeasonColor":"'+ ISNULL(OS.SeasonColor,'') + '",'
										+'"SeasonName":"' +  [dbo].[Fn.JSONFormatter]( ISNULL(OS.SeasonName,'') )+ '" }'
										FROM [dbo].[OrgSeason] OS WITH (NOLOCK)
										WHERE OS.OrganizationId = OI.OrganizationId
										AND OS.IsActive = 1
										--AND @CurDate BETWEEN OS.SeasonStartDate AND OS.SeasonEndDate
										AND @CurDate <= OS.SeasonEndDate
										AND OS.DeletedDate IS NULL
										ORDER BY OS.SeasonName
										FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),1,1,''),'') + '],'
					+ '"GoverningOrganization":' + '"' + isnull(OI.GoverningOrganization,'') +  '" ,'
					+ '"OrgTypeLookupName":' + '"' + ISNULL(OT.LookUpName,'') +  '" ,'
					+ '"RoleCategoryType":' + '"' + UR.CategoryType +  '" ,'
					+ '"SportsId":' +  CAST(OI.DefaultSportsId AS VARCHAR(2)) + ','
					+ '"SportsLookupName":' + '"' + ST.DefSportsId + '" ,'
					+ '"TimeZone":' + '"' + OI.TimeZone +  '" ,'
					+ '"EnableLicenseFee":' + '"' + CAST(ISNULL(OPS.EnableLicenseFee,0) AS VARCHAR(1)) +  '" ,'
					+ '"EnableOrgMembershipFee":' + '"' + CAST(ISNULL(OPS.EnableOrgMembershipFee,0) AS VARCHAR(1)) +  '" ,'
					+ '"EnableEventFee":' + '"' + CAST(ISNULL(OPS.EnableEventFee,0) AS VARCHAR(1)) +  '" ,'
					+ '"EnableStationReservation":' + '"' + CAST(ISNULL(OPS.EnableStationReservation,0) AS VARCHAR(1)) +  '" ,'
					+ '"EnableCashNCheque":' + '"' + CAST(ISNULL(OPS.EnableCashNCheque,0) AS VARCHAR(1)) +  '" ,'
					--+ '"DefaultOrganizationId":' + '"' + CAST(ISNULL(UP.DefaultOrganizationId,0) AS VARCHAR(10)) +  '" ,'
					+ '"IsPrimary":'  + (CASE WHEN OI.UserId = OUR.UserId THEN 'true' ELSE 'false' END) +  '}'
					/*+ ISNULL((CASE WHEN [dbo].[Fn.IsOrgAdmin] (@UserId,OI.OrganizationId) = 1 
						AND OI.OrganizationId IN (SELECT * FROM [dbo].[Fn.ParentOrgwithAdminRole] (@UserId))
					THEN
					--====
					(SELECT ',' 
					+ '{"OrganizationId":' +  CAST( OI1.OrganizationId AS VARCHAR(10)) +',' 
					+ '"OrganizationName":' + '"' + [dbo].[Fn.JSONFormatter](OI1.OrganizationName) +  '" ,'
					+ '"IsOrganizationOwner":' +  (CASE WHEN OI1.UserId = @UserId THEN 'true' ELSE 'false' END) +  ' ,'
					+ '"OrganiztionLogo":"' + (CASE WHEN ISNULL(OI1.ProfilePhoto,'') = '' THEN '' ELSE @RootUrl + OI1.ProfilePhoto END) + '" ,'
					+ '"ParentOrganizationId":' +  CAST( ISNULL(OI1.ParentId,0) AS VARCHAR(10)) +',' 
					+ '"CoachId":' +  CAST( 0 AS VARCHAR(10)) +',' 
					+ '"City":' + '"' + [dbo].[Fn.JSONFormatter] (ISNULL(OA1.City,'')) +  '" ,'
					+ '"RoleId":' + '"' + [dbo].[Fn.AdminUserRole.check] (@UserId,OI.OrganizationId,'ID') +  '" ,'
					+ '"RoleName":' + '"' + [dbo].[Fn.AdminUserRole.check] (@UserId,OI.OrganizationId,'NAME') +  '" ,'
					+ '"RoleDisplayName":' + '"' + [dbo].[Fn.AdminUserRole.check] (@UserId,OI.OrganizationId,'DISPLAY') +  '" ,'
					+ '"HasLicenseAlready":' + CAST((CASE WHEN 
								(SELECT COUNT(*) FROM [dbo].[OrgLicense] OL WITH (NOLOCK) WHERE OL.OrganizationId = OI1.OrganizationId) > 0 
									THEN 1 ELSE 0 END) AS VARCHAR(2)) + ' ,'
					+ '"HasTrialVersion":' + CAST(ISNULL(VL1.IsUsedAsTrial,0) AS VARCHAR(4)) + ' ,'
					+ '"TrialRemainingDays":'+ CAST(CASE WHEN SIGN(DATEDIFF(DAY,@CurDate, VL1.EffectiveToDate)) = 1 THEN 
								DATEDIFF(DAY,@CurDate, VL1.EffectiveToDate) ELSE 0 END AS VARCHAR(6)) + ' ,'
					+ '"OrgSeasons":[' + ISNULL(STUFF((SELECT  ',' +'{"SeasonId":' + CAST(OS.SeasonId AS VARCHAR(6)) + ','
										+'"SeasonStartDate":"'+ ISNULL(CONVERT(VARCHAR(20),OS.SeasonStartDate,101),'') + '",'
										+'"SeasonEndDate":"'+ ISNULL(CONVERT(VARCHAR(20),OS.SeasonEndDate,101),'') + '",'
										+'"SeasonColor":"'+ ISNULL(OS.SeasonColor,'') + '",'
										+'"SeasonName":"' +  [dbo].[Fn.JSONFormatter]( ISNULL(OS.SeasonName,'') )+ '" }'
										FROM [dbo].[OrgSeason] OS WITH (NOLOCK)
										WHERE OS.OrganizationId = OI1.OrganizationId
										AND OS.IsActive = 1
										--AND @CurDate BETWEEN OS.SeasonStartDate AND OS.SeasonEndDate
										AND @CurDate <= OS.SeasonEndDate
										AND OS.DeletedDate IS NULL
										ORDER BY OS.SeasonName
										FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),1,1,''),'') + '],'
					+ '"GoverningOrganization":' + '"' + isnull(OI1.GoverningOrganization,'') +  '" ,'
					+ '"RoleCategoryType":' + '"' + UR.CategoryType +  '" ,'
					+ '"SportsId":' +  CAST(OI1.DefaultSportsId AS VARCHAR(2)) + ','
					+ '"SportsLookupName":' + '"' + ST.DefSportsId + '" ,'
					+ '"TimeZone":' + '"' + OI1.TimeZone +  '" ,'
					+ '"IsPrimary":'  + 'false'  +  '}'
					FROM 
						[dbo].[OrganizationInfo] OI1 WITH (NOLOCK)
					LEFT JOIN
						VWOrgLicense VL1
						ON OI1.OrganizationId = VL1.OrganizationId
						AND @CurDate  BETWEEN VL1.EffectiveFromDate AND VL1.EffectiveToDate
					LEFT JOIN
						[dbo].[Address] OA1 WITH (NOLOCK)
						ON OA1.OrganizationId = OI1.OrganizationId
						AND OA1.AddressType IS NULL
						AND OA1.DeletedDate IS NULL	
					WHERE OI1.OrganizationId IN ( SELECT * FROM [dbo].[Fn.GetChildOrg] (OI.OrganizationId))
					AND OI1.OrganizationId NOT IN ( SELECT OI2.OrganizationId FROM
														[dbo].[OrganizationUserRoles] AS OUR2 WITH(NOLOCK)
													INNER JOIN 
														[dbo].[UserRole] AS UR2 WITH(NOLOCK)
														ON OUR2.UserRoleId = UR2.UserRoleId
													INNER JOIN 
														[dbo].[OrganizationInfo] OI2 WITH (NOLOCK)
														ON OUR2.OrganizationId = OI2.OrganizationId
													INNER JOIN 
														[dbo].[OrganizationCoach] OC2 WITH (NOLOCK)
														ON OUR2.OrganizationId = OC2.OrganizationId
														AND OUR2.UserId = OC2.UserId
													INNER  JOIN
														VWOrgUserLatestStatus VUL2
														ON OC2.OrganizationId = VUL2.OrganizationId
														AND OC2.UserId = VUL2.UserId
													INNER JOIN 
														ContractStatus CS2 
														ON VUL2.UserStatusId = CS2.StatusId 
														AND CS2.DeletedDate IS NULL
													WHERE OUR2.UserId = @UserId 
														AND CS2.LookupName = 'activeUserstatus'
														--AND @CurDate BETWEEN VLS.EffectiveDate AND EffectiveToDate
														AND OI2.DeletedDate IS NULL
														AND OUR2.DeletedDate IS NULL
														AND UR2.DeletedDate IS NULL
														AND OC2.DeletedDate IS NULL)
					AND OI1.DeletedDate IS NULL
					ORDER BY OI1.OrganizationName
					FOR XML PATH(''), root('MyString'), type 
								 ).value('/MyString[1]','varchar(max)')
					--====
					ELSE '' END),'')*/
		FROM [dbo].[OrganizationUserRoles] AS OUR WITH(NOLOCK)
		INNER JOIN 
			[dbo].[UserRole] AS UR WITH(NOLOCK)
			ON OUR.UserRoleId = UR.UserRoleId
		INNER JOIN
			[dbo].[UserProfile] UP
			ON UP.UserId = OUR.UserId
		INNER JOIN 
			[dbo].[OrganizationInfo] OI WITH (NOLOCK)
			ON OUR.OrganizationId = OI.OrganizationId
		INNER JOIN 
			[dbo].[OrganizationCoach] OC WITH (NOLOCK)
			ON OUR.OrganizationId = OC.OrganizationId
			AND OUR.UserId = OC.UserId
		INNER  JOIN
			VWOrgUserLatestStatus VUL
			ON OC.OrganizationId = VUL.OrganizationId
			AND OC.UserId = VUL.UserId
		INNER JOIN 
			ContractStatus CS 
			ON VUL.UserStatusId = CS.StatusId 
			AND CS.DeletedDate IS NULL
		INNER JOIN OrganizationType OT WITH (NOLOCK)
			ON OT.OrganizationTypeId = OI.OrganizationTypeId
		LEFT JOIN
			VWOrgLicenseWithLastBill VL
			ON OI.OrganizationId = VL.OrganizationId
			ANd ISNULL(VL.InactivatedDate, @CurDate) >= @CurDate
			AND @CurDate  BETWEEN VL.BillFromDate AND VL.BillToDate
		LEFT JOIN
			[dbo].[SportsType] ST WITH (NOLOCK)
			ON OI.DefaultSportsId = ST.SportsId
			AND ST.IsActive = 1
			AND ST.DeletedDate IS NULL
		LEFT JOIN
			[dbo].[Address] OA WITH (NOLOCK)
			ON OA.OrganizationId = OI.OrganizationId
			AND OA.AddressType IS NULL
			AND OA.DeletedDate IS NULL	
		LEFT JOIN
			[dbo].[OrgPaymentSettingByPPN] OPS WITH (NOLOCK)
			ON OPS.OrganizationId = OI.OrganizationId
		WHERE OUR.UserId = @UserId 
		AND ((OI.OrganizationId = @OrganizationId AND ISNULL(OI.OrganizationId, 0) <> 0) OR ISNULL(@OrganizationId, 0) = 0)
		AND CS.LookupName = 'activeUserstatus'
		--AND @CurDate BETWEEN VLS.EffectiveDate AND EffectiveToDate
		AND OI.DeletedDate IS NULL
		AND OUR.DeletedDate IS NULL
		AND UR.DeletedDate IS NULL
		AND OC.DeletedDate IS NULL
		ORDER BY (CASE WHEN /*UR.RoleName NOT IN ('Org_Admin', 'Org_Executive') AND*/ OI.UserId = @UserId THEN 1 ELSE 0 END) DESC
			,ISNULL(OI.ParentId,0), OI.OrganizationName, UR.DisplayName 
		FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),2,200000),'');
	
	SET @LookupJSON += ']' + (SELECT ',"DefaultCalendarView":"' +ISNULL(DefaultCalendarView,'month') + '" ' +
								',"DefaultOrganizationId":' + CAST(ISNULL(DefaultOrganizationId,0) AS VARCHAR(10))
								FROM UserProfile WHERE UserId = @UserId) ;
	
	-- Finally Add Start & End Tags to Lookup JSON
	SET @LookupJSON = '{' + @LookupJSON + '}'
END; -- END OF PROCEDURE;



