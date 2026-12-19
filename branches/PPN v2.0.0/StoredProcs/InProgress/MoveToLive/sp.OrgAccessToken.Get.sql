
/*
Created by:      Manoj Kumar Shrestha
Created Date:    30-Nov-2017
Desc:            To Get Data From [dbo].[OrgAccessToken] 
Test: 
EXEC [dbo].[sp.OrgAccessToken.Get]
	@OrganizationId = 2
	,@RequestingUserId = 488
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.OrgAccessToken.Get]
(
	@OrganizationId INT = 0
	,@RequestingUserId INT = 0
	
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	-- ONLY Organization owner can get the token guid
	IF EXISTS (SELECT 1 FROM dbo.OrganizationInfo
				WHERE OrganizationId = @OrganizationId
				AND UserId = @RequestinguserId)
	BEGIN
		SELECT
			O.OrgAccessTokenId AS OrgAccessTokenId
			,CAST(O.TokenGUID AS VARCHAR(40)) AS TokenGUID
			,O.IpAddress AS IpAddress
			,O.DomainName AS DomainName
			,O.IsActive AS IsActive
		FROM
			[dbo].[OrgAccessToken] O WITH(NOLOCK)
		WHERE
			O.OrganizationId = @OrganizationId
			AND ISNULL(O.IsActive, 0) = 1;
	END;
	ELSE
	BEGIN
		SELECT
			O.OrgAccessTokenId
			,O.TokenGUID
			,O.IpAddress
			,O.DomainName
		FROM
			[dbo].[OrgAccessToken] O WITH(NOLOCK)
		WHERE
			1 = 0;
	END;
	
	
END
