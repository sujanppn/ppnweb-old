
/*

Exec [dbo].[PER.usp_Group_GetList]
@OrganizationId=2,
@GroupId=0

*/
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
ALTER PROCEDURE [dbo].[PER.usp_Group_GetList]
(@OrganizationId INT,
 @GroupId         INT=0
)
AS
	    BEGIN
		   SET NOCOUNT ON;
		   IF NOT EXISTS
		   (
			  SELECT 1
			  FROM [OrganizationInfo]
			  WHERE [OrganizationId] = @OrganizationId
		   )
			  BEGIN
				 RETURN
			  END

		   SELECT [OrganizationId],
				[GroupId],
				[GroupName],
				[IsActive]
		   FROM [PermissionGroup]
		   WHERE [OrganizationId] = @OrganizationId
			   AND ([GroupId] = @GroupId OR ISNULL(@GroupId, 0) = 0)
				    
	    END


	