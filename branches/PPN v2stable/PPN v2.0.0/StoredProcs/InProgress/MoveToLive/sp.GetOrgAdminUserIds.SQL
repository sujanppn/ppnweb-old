
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
/*
   TEST:
  EXEC [dbo].[sp.GetOrgAdminUserIds] 2
  select * from OrganizationCoach
*/
-- =============================================
ALTER PROCEDURE [dbo].[sp.GetOrgAdminUserIds]
  @OrganizationId INT
AS
	BEGIN
		-- SET NOCOUNT ON added to prevent extra result sets from
		-- interfering with SELECT statements.
		SET NOCOUNT ON;

		SELECT  OC.UserId AS AdminUserId,
            CONCAT(UI.FirstName, ' ', UI.LastName) AS Fullname,
            UI.UserEmail  AS Email
			, CAST((CASE WHEN OI.OrganizationId  IS NULL THEN 0 ELSE 1 END) AS BIT) AS IsOwner
		FROM   
			OrganizationCoach OC
        INNER JOIN UserInfo AS UI
            ON UI.UserId = OC.UserId
	   INNER  JOIN
			VWOrgUserLatestStatus VUL
			ON OC.OrganizationId = VUL.OrganizationId
			AND OC.UserId = VUL.UserId
		INNER JOIN 
			ContractStatus CS WITH (NOLOCK) 
			ON VUL.UserStatusId = CS.StatusId 
			AND CS.DeletedDate IS NULL		  
		LEFT JOIN
			Organizationinfo OI
			ON OC.OrganizationId = OI.OrganizationId
			AND OC.UserId = OI.UserId				
		WHERE  
			OC.OrganizationId = @OrganizationId
			AND CS.LookupName = 'activeUserstatus'
			AND (( [dbo].[Fn.IsOrgExecutive] (OC.UserId, @OrganizationId) ) = 1
              OR ( [dbo].[Fn.AdminUserRole.check] (OC.UserId, @OrganizationId, 'NAME') ) = 'Org_Admin')
  END 
