
/*THIS PROCEDURE IS USED TO GET User wise Roles list for the organization
@Created By: Manoj Kumar Shrestha
Created Date: 22-Mar-20015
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

ALTER PROCEDURE [dbo].[sp.CoachRoleList.GetJSON]
(
	@UserId		INT
	,@LookupJSON VARCHAR(MAX) OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurDate DATE = GETUTCDATE();
	
	SET @LookupJSON = '';
	SET @LookupJSON += '"ROLELIST" : [';
	
	SELECT 		
	@LookupJSON  +=  ISNULL(SUBSTRING(
		(SELECT ',' 
					+ '{"OrganizationId":' +  CAST( OI.OrganizationId AS VARCHAR(10)) +',' 
					+ '"OrganizationName":' + '"' + OI.OrganizationName +  '" ,'
					+ '"RoleId":' + '"' + CAST(UR.UserRoleId AS VARCHAR(10)) +  '" ,'
					+ '"RoleName":' + '"' + UR.RoleName +  '" ,'
					+ '"RoleDisplayName":' + '"' + UR.DisplayName +  '" ,'
					+ '"OrgSeasons":[' + ISNULL(STUFF((SELECT  ',' +'{"SeasonId":' + CAST(OS.SeasonId AS VARCHAR(6)) + ','
										+'"SeasonColor":"'+ ISNULL(OS.SeasonColor,'') + '",'
										+'"SeasonName":"' + ISNULL(OS.SeasonName,'') + '" }'
										FROM [dbo].[OrgSeason] OS WITH (NOLOCK)
										WHERE OS.OrganizationId = OI.OrganizationId
										AND OS.IsActive = 1
										AND @CurDate BETWEEN OS.SeasonStartDate AND OS.SeasonEndDate
										AND OS.DeletedDate IS NULL
										FOR XML PATH('')),1,1,''),'') + '],'
					+ '"GoverningOrganization":' + '"' + isnull(OI.GoverningOrganization,'') +  '" ,'
					+ '"RoleCategoryType":' + '"' + UR.CategoryType +  '" ,'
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
		WHERE OUR.UserId = @UserId 
		AND  ISNULL(OC.ContractStatusId,0) NOT IN (SELECT ISNULL(StatusId,0) FROM [dbo].[ContractStatus] WITH (NOLOCK) 
											WHERE UseFor = 'userstatus' AND StatusName IN ('inactiveUserstatus','releasedUserstatus'))
		AND OUR.DeletedDate IS NULL
		FOR XML PATH('')),2,200000),'');
	
	SET @LookupJSON += ']';
	
	-- Finally Add Start & End Tags to Lookup JSON
	SET @LookupJSON = '{' + @LookupJSON + '}'
END; -- END OF PROCEDURE;



