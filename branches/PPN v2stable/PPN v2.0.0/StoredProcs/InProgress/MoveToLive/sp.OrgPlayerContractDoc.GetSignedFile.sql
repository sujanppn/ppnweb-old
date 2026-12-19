/*
Created by:      Vivek Shrestha
Created Date:    3/25/2016
Desc:            To Get Data From [dbo].[OrgPlayerContractDoc] 
Test:
DECLARE @filePath VARCHAR(1024)
EXEC [dbo].[sp.OrgPlayerContractDoc.GetSignedFile]
@Code = 'B5CA68D0-09BA-4895-A5E7-03F916E19F0A'
,@RequestingUserId = 3
,@filePath = @FilePath OUTPUT

Select @filePath

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.OrgPlayerContractDoc.GetSignedFile]
(
	@Code UNIQUEIDENTIFIER
	,@RequestingUserId INT = 0
	,@FilePath VARCHAR(1000) = '' OUTPUT
) AS 
BEGIN
	SET @FilePath = ''
	DECLARE @contractDocId INT, @organizationId INT, @contractedUserId INT
	SELECT @contractDocId = OD.OrgPlayerContractDocId, @organizationId = OS.OrganizationId, @contractedUserId = OS.UserId
	FROM [OrgPlayerContractDoc] OD JOIN OrgPlayerContractStatus OS ON OD.OrgPlayerContractStatusId = OS.OrgPlayerContractStatusId
	WHERE OD.SignedContractDocCode = @Code
	
	DECLARE @isAdmin BIT = 0;
	Exec [sp.OrganizationInfo.IfAdmin] @organizationId, @RequestingUserId, @isAdmin = @isAdmin OUTPUT
	
	IF (@isAdmin = 1 OR @RequestingUserId = @contractedUserId)
	BEGIN
		SELECT 
			@FilePath = OD.SignedContractFile
		FROM
		[dbo].[OrgPlayerContractDoc] OD
		WHERE
		OD.SignedContractDocCode = @Code
	END
END


