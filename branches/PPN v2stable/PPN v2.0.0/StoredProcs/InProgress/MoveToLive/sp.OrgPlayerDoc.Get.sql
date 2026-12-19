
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
	,@PlayerId INT = 0
	,@OrganizationId INT = 0
	,@UserId INT = 0
	,@RequestingUserId INT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	

	--Declare @OrganizationId INT, @UserId INT
	
	IF ISNULL(@PlayerId,0) = 0
	BEGIN
		SELECT @PlayerId = PlayerId 
		FROM
			OrgPlayer OP
		WHERE 
			OP.OrganizationId = @OrganizationId
			AND OP.UserId = @UserId
			AND OP.DeletedDate IS NULL;
	END;
	
	
	Select @OrganizationId = OP.OrganizationId, @UserId = OP.UserId 
	FROM 
		OrgPlayer OP WITH (NOLOCK) 
	INNER  JOIN
		VWOrgUserLatestStatus VUL
		ON OP.OrganizationId = VUL.OrganizationId
		AND OP.UserId = VUL.UserId
	INNER JOIN 
		ContractStatus CS WITH (NOLOCK) 
		ON VUL.UserStatusId = CS.StatusId 
		AND CS.DeletedDate IS NULL
	WHERE OP.PlayerId = @PlayerId
		AND CS.LookupName = 'activeUserstatus'
		--AND @CurDate BETWEEN VLS.EffectiveDate AND EffectiveToDate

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

	Select OPD.OrgPlayerDocId, OPD.DocumentTypeId, DT.DocumentName as DocumentTypeName, OPD.DocumentTypeName as DocName, OPD.PhysicalDocumentName
	   , @URL + '/' + OPD.DocumentPath as DocumentPath, OPD.FileType , OPD.UserDocId 
	   from OrgPlayerDoc OPD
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




