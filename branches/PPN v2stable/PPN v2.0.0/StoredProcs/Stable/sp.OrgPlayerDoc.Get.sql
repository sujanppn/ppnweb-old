
/*
Created by:      Vivek Shrestha
Created Date:    5/8/2015
Desc:            To Get Data From [dbo].[sp.OrgPlayerDoc.Get]
Test:

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)
EXEC [dbo].[sp.OrgPlayerDoc.Get]
@URL = 'http://localhost:5989'
,@PlayerId = 612
,@RequestingUserId = 43
,@MsgType			=	@MsgType OUTPUT
,@MsgText			=	@MsgText OUTPUT

SELECT @MsgType, @MsgText

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.OrgPlayerDoc.Get]
(
	@URL Varchar(100)
	,@PlayerId INT
	,@RequestingUserId INT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	Declare @OrganizationId INT, @UserId INT
	Select @OrganizationId = OP.OrganizationId, @UserId = OP.UserId from OrgPlayer OP 
	INNER JOIN
		VWOrgUserLatestStatus VUL
		ON OP.OrganizationId = VUL.OrganizationId
		AND OP.UserId = VUL.UserId
	where OP.PlayerId = @PlayerId
	AND  VUL.UserStatusId NOT In (Select StatusId from
			ContractStatus where UseFor ='userstatus' AND LookupName in('inactiveUserstatus','releasedUserstatus'))

	Declare @UserCategoryType VARCHAR(30), @ActiveUser INT
	Select @UserCategoryType = UR.CategoryType, @ActiveUser = IsActive from OrganizationUserRoles OUR Join UserRole UR ON OUR.UserRoleId = UR.UserRoleId 
	Where OUR.UserId = @RequestingUserId AND OUR.OrganizationId = @OrganizationId
	
	--SELECT @UserCategoryType UserCategoryType, @ActiveUser  ActiveUser, @UserCategoryType  UserCategoryType, @ActiveUser AS ActiveUser

	IF (@UserCategoryType IS NULL OR @ActiveUser IS NULL OR @UserCategoryType != 'ORGANIZATION' OR @ActiveUser != 1)
	BEGIN
		Set @MsgType = 'ERROR'
		Set @MsgText = 'User does not have sufficient permission for this action.'
		RETURN
	END

	Select OPD.OrgPlayerDocId, OPD.DocumentTypeId, DT.DocumentName as DocumentTypeName, OPD.DocumentTypeName as DocName, OPD.PhysicalDocumentName, @URL + '/' + OPD.DocumentPath as DocumentPath, OPD.FileType from OrgPlayerDoc OPD
		JOIN
		DocumentType DT on DT.DocumentTypeId = OPD.DocumentTypeId
		Where 
		OPD.OrganizationId = @OrganizationId
		AND OPD.UserId = @UserId
		AND OPD.DeletedDate IS NULL
		AND DT.DeletedDate IS NULL
		
	Set @MsgType = 'OK'
	Set @MsgText = ''
END




