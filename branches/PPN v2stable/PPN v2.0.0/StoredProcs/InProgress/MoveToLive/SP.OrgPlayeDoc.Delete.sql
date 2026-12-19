
/* THIS PROCEDURE IS USED TO Delete document shared for organization by coach
@Created By: Manoj Kumar Shrestha
Created Date: 25-Jul-2018

Test: 
DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)
Exec [dbo].[SP.OrgPlayeDoc.Delete]
	@OrganizationId	= 2
	,@UserDocId = 12
	,@RequestingUserId = 3834

SELECT @MsgType, @MsgText, @ReturnPrimaryID 
*/

/*	
@Updated By : 
Updated Date : 	
Changed Remarks : 

*/

ALTER PROCEDURE [dbo].[SP.OrgPlayeDoc.Delete]
(
	@OrganizationId INT ,
	@UserDocId INT ,
	@RequestingUserId INT 
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurDate DATETIME = GETUTCDATE();
	
	-- ONLY Organization Admin Coach can delete the shared document
	IF ([dbo].[Fn.AdminUserRole.check] (@RequestingUserId,@OrganizationId,'NAME')) <> 'Org_Admin' 
	BEGIN
		SET @MsgType='ERROR'
		SET @MsgText='Unauthorized action. Only admin coach can delete the shared document'
		RETURN;	
	END;
	
	-- DELETE FROM DocSharedWith
	UPDATE 
		DocSharedWith
	SET
		DeletedBy = @RequestingUserId
		,DeletedDate = @CurDate
	WHERE
		UserDocId = @UserDocId
		AND OrganizationId = @OrganizationId
		AND DeletedDate IS NULL;
	
	-- DELETE FROM OrgPlayerDoc
	UPDATE 
		OrgPlayerDoc
	SET
		DeletedBy = @RequestingUserId
		,DeletedDate = @CurDate
	WHERE
		UserDocId = @UserDocId
		AND OrganizationId = @OrganizationId
		AND DeletedDate IS NULL;
		
	-- IF COACH HIMSELF CREATED THE DOC AND SHARED ONLY
	UPDATE 
		UserDoc
	SET
		DeletedBy = @RequestingUserId
		,DeletedDate = @CurDate
	WHERE
		UserDocId = @UserDocId
		AND CreatedBy = @RequestingUserId
		AND DeletedDate IS NULL;
		
	SET @MsgType='OK'
	SET @MsgText='Document deleted successfully.'	
		
END;