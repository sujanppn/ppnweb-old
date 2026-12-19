
GO
/****** Object:  StoredProcedure [dbo].[PER.usp_ModulePermission.JsonGet]    Script Date: 10/30/2017 10:01:30 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

/*
declare @JsonOutput varchar(max)
Exec [dbo].[PER.usp_ModulePermission.JsonGet]
@JsonOutput = @JsonOutPut OUTPUT,
@GroupId=1,
@RequestingUserId=3
select @JsonOutput as JsonOutPut

*/
-- =============================================
-- Author:		Suraj R. Shrestha
-- Create date: 18th Sept, 2017
-- Description:	Get Permission and Module Listing as Json
-- =============================================
ALTER PROCEDURE [dbo].[PER.usp_ModulePermission.JsonGet](
@JsonOutput varchar(Max) = '' OUTPUT,
@GroupId INT,
@RequestingUserId                          INT=0
)
AS
BEGIN


	DECLARE @OrgId INT;
	SET @OrgId= (SELECT OrganizationId from PermissionGroup WHERE GroupId=@GroupId)

	IF([dbo].[Fn.AdminUserRole.check] (@RequestingUserId,@OrgId,'NAME')) <> 'Org_Admin'
	BEGIN
		 SET @GroupId=0;
	END

	SET NOCOUNT ON;
	SET @JsonOutput = (
	SELECT STUFF(
		(
			SELECT ', {"ModuleId": ' + CAST([M].[Id]AS VARCHAR)
			 + ', ' + '"ModuleName": "' + IsNull([M].[Name], '')
			 + '", ' + '"Permission": [' + (STUFF((
						SELECT ', {' +
						'"PermissionId":' + CAST([P].[Id]AS VARCHAR)
						 + ','+
						 '"IsChecked":' + CAST ((CASE WHEN MPM.Id IS NULL THEN 0 ELSE 1 END )AS VARCHAR(1) )
						 + ',' + '"PermissionName":"' + [P].[Name] + '"}'
						FROM [Permission]AS [P] WITH (NOLOCK)
						LEFT JOIN 
							ModulePermissionMap MPM
							ON [P].Id=MPM.PermissionId
							AND MPM.ModuleId=M.Id
							AND MPM.GroupId=@GroupId
						FOR XML PATH('')), 1, 1, '')) + ']}'
			FROM [PPNModule]AS[M]FOR XML PATH('')), 1, 1, ''))

			SET @JsonOutput = ' [ ' + ISNULL(@JsonOutput, '') + ']'
END



