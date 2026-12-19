

/*THIS PROCEDURE IS USED TO GET User wise Roles list for the organization
@Created By: Manoj Kumar Shrestha
Created Date: 22-Mar-2015
Test: 

		DECLARE @LookupJSON VARCHAR(MAX)

	EXEC [dbo].[sp.CoachRoleList.GetJSON] 
		@UserId = 3
		,@LookupJSON = @LookupJSON OUTPUT

	SELECT @LookupJSON
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.CoachRoleList.GetJSON_BKUP]
(
	@UserId		INT
	,@RootUrl VARCHAR(60) = NULL
	,@LookupJSON VARCHAR(MAX) OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurDate DATETIME = GETUTCDATE();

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
					+ '"OrganiztionLogo":"' + (CASE WHEN ISNULL(OI.ProfilePhoto,'') = '' THEN '' ELSE @RootUrl + OI.ProfilePhoto END) + '" ,'
					+ '"ParentOrganizationId":' +  CAST( ISNULL(OI.ParentId,0) AS VARCHAR(10)) +',' 
					+ '"CoachId":' +  CAST( OC.CoachId AS VARCHAR(10)) +',' 
					+ '"City":' + '"' + [dbo].[Fn.JSONFormatter](OA.City) +  '" ,'
					+ '"RoleId":' + '"' + CAST(UR.UserRoleId AS VARCHAR(10)) +  '" ,'
					+ '"RoleName":' + '"' + UR.RoleName +  '" ,'
					+ '"RoleDisplayName":' + '"' + UR.DisplayName +  '" ,'
					+ '"HasLicenseAlready":' + CAST((CASE WHEN 
								(SELECT COUNT(*) FROM [dbo].[OrgLicense] OL WITH (NOLOCK) WHERE OL.OrganizationId = OI.OrganizationId) > 0 
									THEN 1 ELSE 0 END) AS VARCHAR(2)) + ' ,'
					+ '"HasTrialVersion":' + CAST(ISNULL(IsUsedAsTrial,0) AS VARCHAR(4)) + ' ,'
					+ '"TrialRemainingDays":'+ CAST(CASE WHEN SIGN(DATEDIFF(DAY,@CurDate, VL.EffectiveToDate)) = 1 THEN 
								DATEDIFF(DAY,@CurDate, VL.EffectiveToDate) ELSE 0 END AS VARCHAR(6)) + ' ,'
					+ '"OrgSeasons":[' + ISNULL(STUFF((SELECT  ',' +'{"SeasonId":' + CAST(OS.SeasonId AS VARCHAR(6)) + ','
										+'"SeasonColor":"'+ ISNULL(OS.SeasonColor,'') + '",'
										+'"SeasonName":"' +  [dbo].[Fn.JSONFormatter]( ISNULL(OS.SeasonName,'') )+ '" }'
										FROM [dbo].[OrgSeason] OS WITH (NOLOCK)
										WHERE OS.OrganizationId = OI.OrganizationId
										AND OS.IsActive = 1
										AND @CurDate BETWEEN OS.SeasonStartDate AND OS.SeasonEndDate
										AND OS.DeletedDate IS NULL
										ORDER BY OS.SeasonName
										FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),1,1,''),'') + '],'
					+ '"GoverningOrganization":' + '"' + isnull(OI.GoverningOrganization,'') +  '" ,'
					+ '"RoleCategoryType":' + '"' + UR.CategoryType +  '" ,'
					+ '"SportsId":' +  CAST(OI.DefaultSportsId AS VARCHAR(2)) + ','
					+ '"SportsLookupName":' + '"' + ST.DefSportsId + '" ,'
					+ '"TimeZone":' + '"' + OI.TimeZone +  '" ,'
					+ '"IsPrimary":'  + (CASE WHEN OI.UserId = OUR.UserId THEN 'true' ELSE 'false' END) +  '}'
		FROM [dbo].[OrganizationUserRoles] AS OUR WITH(NOLOCK)
		INNER JOIN 
			[dbo].[UserRole] AS UR WITH(NOLOCK)
			ON OUR.UserRoleId = UR.UserRoleId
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
		LEFT JOIN
			VWOrgLicense VL
			ON OI.OrganizationId = VL.OrganizationId
			AND @CurDate  BETWEEN VL.EffectiveFromDate AND VL.EffectiveToDate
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

		WHERE OUR.UserId = @UserId 
		AND CS.LookupName = 'activeUserstatus'
		--AND @CurDate BETWEEN VLS.EffectiveDate AND EffectiveToDate
		AND OI.DeletedDate IS NULL
		AND OUR.DeletedDate IS NULL
		AND UR.DeletedDate IS NULL
		AND OC.DeletedDate IS NULL
		ORDER BY OI.OrganizationName, UR.DisplayName 
		FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),2,200000),'');
	
	SET @LookupJSON += ']';
	
	-- Finally Add Start & End Tags to Lookup JSON
	SET @LookupJSON = '{' + @LookupJSON + '}'
END; -- END OF PROCEDURE;



