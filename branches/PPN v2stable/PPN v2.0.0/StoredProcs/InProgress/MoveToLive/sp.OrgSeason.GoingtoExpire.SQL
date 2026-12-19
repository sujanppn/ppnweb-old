/*THIS PROCEDURE IS USED TO List Seasons which are going to expire
@Created By: Manoj Kumar Shrestha
Created Date: 07-Dec-2018
Test: 
EXEC  [dbo].[sp.OrgSeason.GoingtoExpire] 
*/

/*
Updated By: 
Change Log Date: 
Desc: 
*/
ALTER PROCEDURE [dbo].[sp.OrgSeason.GoingtoExpire]
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @CurDateTime DATETIME = GETUTCDATE(),@CurDate DATE = GETUTCDATE();
	
	SELECT OS.SeasonId, OS.SeasonName, OI.OrganizationId, OI.OrganizationName, OS.SeasonEndDate,	
	STUFF((SELECT ',' + OC.UserId FROM [dbo].[OrganizationUserRoles] OUR WITH (NOLOCK)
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
					WHERE OUR.OrganizationId = ISNULL(OI.OrganizationId,0)
					AND CS.LookupName = 'activeUserstatus'
					AND OC.DeletedDate IS NULL
					AND UserRoleId IN (SELECT UserRoleId FROM [dbo].[UserRole] WITH (NOLOCK)
										WHERE CategoryType = 'ORGANIZATION'
										AND ShortName IN ('OA')
										AND DeletedDate IS NULL)
					AND OUR.DeletedDate IS NULL
					FOR XML PATH(''), root('MyString'), type 						
								 ).value('/MyString[1]','varchar(max)'), 1, 1, '') AS OrgAdminIds
	
	FROM
		dbo.OrgSeason OS
	INNER JOIN
		dbo.OrganizationInfo OI
		ON OI.OrganizationId = OS.OrganizationId
	WHERE 
		@CurDate BETWEEN DATEADD(DD,-3,OS.SeasonEndDate) AND OS.SeasonEndDate
		AND OS.DeletedDate IS NULL
		AND OI.DeletedDate IS NULL;
		
END;

