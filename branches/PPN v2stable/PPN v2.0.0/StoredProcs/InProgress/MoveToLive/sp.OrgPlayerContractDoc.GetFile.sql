/*
Created by:      Vivek Shrestha
Created Date:    3/25/2016
Desc:            To Get Data From [dbo].[OrgPlayerContractDoc] 
Test: 
EXEC [dbo].[sp.OrgPlayerContractDoc.GetSignedFile]
@Code = 0
,@RequestingUserId = 3
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.OrgPlayerContractDoc.GetFile]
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
	WHERE OD.ContractDocCode = @Code
	
	DECLARE @isAdmin BIT = 0;
	Exec [sp.OrganizationInfo.IfAdmin] @organizationId, @RequestingUserId, @isAdmin OUTPUT
	IF (@isAdmin = 1 OR @RequestingUserId = @contractedUserId)
	BEGIN
		SELECT 
			@FilePath = OD.ContractFile
		FROM
		[dbo].[OrgPlayerContractDoc] OD
		WHERE
		OD.ContractDocCode = @Code
	END
END


