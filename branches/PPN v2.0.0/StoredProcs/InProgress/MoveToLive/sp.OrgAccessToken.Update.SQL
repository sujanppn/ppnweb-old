
/*
Created by:      Manoj Kumar Shrestha
Created Date:    29-Nov-2017
Desc:            Update Data to [dbo].[OrgAccessToken] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[sp.OrgAccessToken.Update]
@ActionType  = 'UPDATE'
,@OrgAccessTokenId = 0
,@TokenGUID = ''
,@OrganizationId = 0
,@IPAddress = ''
,@DomainName = ''
,@IsActive = 1
,@Remarks = ''
,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
,@MsgType =	@MsgType OUTPUT
,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText, @ReturnPrimaryID 

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.OrgAccessToken.Update]
(
	@OrgAccessTokenId INT = 0
	,@TokenGUID VARCHAR(50) = NULL
	,@OrganizationId INT = 0
	,@IPAddress VARCHAR(15) = ''
	,@DomainName VARCHAR(60) = ''
	,@IsActive BIT = NULL
	,@Remarks VARCHAR(500) = ''
	,@RequestingUserId	INT = 0
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurDate DATETIME = GETUTCDATE(), @IsSystemAdmin BIT = 0, @IsOrgAdmin BIT = 0;
	DECLARE @TokenOutputId AS TABLE (Id INT);
	
	SET @ReturnPrimaryID = ''
	--======== check user is system admin or not
	IF EXISTS (SELECT 1
				FROM
					dbo.UserInfo
				WHERE
					UserId = @RequestingUserId
					AND DefUserId = 'Admin')
	BEGIN
		SET @IsSystemAdmin = CAST(1 AS BIT);
	END;
	
	-- CHECK Requesting user is organization admin or not
	IF ([dbo].[Fn.IsOrgExecutive] (@RequestingUserId,@OrganizationId)) = 1 OR 
	([dbo].[Fn.AdminUserRole.check] (@RequestingUserId,@OrganizationId,'NAME')) = 'Org_Admin' 
	BEGIN
		SET @IsOrgAdmin = cast(1 AS BIT);
	END;
	
	
	   IF @IsOrgAdmin = 1 OR @IsSystemAdmin = 1
	   BEGIN
		  UPDATE [dbo].[OrgAccessToken]
		  SET
			 [TokenGUID] = CASE WHEN @IsSystemAdmin = 1 THEN [TokenGUID] ELSE @TokenGUID END
			 ,[IPAddress] = @IPAddress 
			 ,IsActive = (CASE WHEN @IsActive IS NULL THEN IsActive ELSE @IsActive END)
			 ,[DomainName] = @DomainName 
			 ,[UpdatedDate] = @CurDate
			 ,[Remarks] = @Remarks
		  WHERE OrgAccessTokenId = @OrgAccessTokenId;


		  SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@OrgAccessTokenId)
		  SET @MsgType='OK'
		  SET @MsgText='Data edited successfully.'
	   END;
	   ELSE
	   BEGIN
		  SET @MsgType =	'ERROR'
		  SET @MsgText =	'You are not authorized person to change access token'
		  RETURN(1);
	   END;
	
	
END
