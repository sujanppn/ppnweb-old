
/*
Created by:      Vivek Shrestha
Created Date:    5/8/2015
Desc:            To Get Data From [dbo].[sp.OrgPlayerDoc.Get]
Test:

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)
EXEC [dbo].[sp.OrgPlayerDoc.Get]
@URL = ''
,@UserId = 483
,@OrganizationId = 15
,@RequestingUserId = 483
,@ShowAll  = 1
,@PageNumber = 1
,@PageSize = 20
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
	,@PageNumber INT = 1
	,@PageSize INT = 1
	,@ShowAll INT = 1
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	

	Declare @UserCategoryType VARCHAR(30), @ActiveUser INT
	DECLARE @TotalRecords INT = 0;
	
	-- IF COACH IS REQUESTING organizationId should not be null
	IF ISNULL(@OrganizationId,0) <> 0
	BEGIN
		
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
		
		
		Select @UserId = OP.UserId 
		FROM 
			OrgPlayer OP WITH (NOLOCK) 
		WHERE OP.PlayerId = @PlayerId
		
		Select @UserCategoryType = UR.CategoryType, @ActiveUser = IsActive 
		from 
			OrganizationUserRoles OUR 
		Join 
			UserRole UR 
			ON OUR.UserRoleId = UR.UserRoleId 
		Where 
			OUR.UserId = @RequestingUserId 
			AND OUR.OrganizationId = @OrganizationId
		
		--SELECT @UserCategoryType UserCategoryType, @ActiveUser  ActiveUser, @UserCategoryType  UserCategoryType, @ActiveUser AS ActiveUser

		IF (@UserCategoryType IS NULL OR @ActiveUser IS NULL OR @UserCategoryType != 'ORGANIZATION' OR @ActiveUser != 1)
		BEGIN
			
			Set @MsgType = 'ERROR'
			Set @MsgText = 'User does not have sufficient permission for this action.'
			RETURN
		END
		
		--==========
		SELECT 
			ROW_NUMBER() OVER (ORDER BY OPD.DocumentTypeName) AS RowNumber
			,OPD.OrgPlayerDocId, OPD.DocumentTypeId, DT.DocumentName as DocumentTypeName
			, OPD.DocumentTypeName as DocName, OPD.PhysicalDocumentName
			, @URL + '/' + OPD.DocumentPath as DocumentPath, OPD.FileType , OPD.UserDocId 
		INTO #TmpDoc
		FROM 
			OrgPlayerDoc OPD
		INNER JOIN
			DocumentType DT 
			on DT.DocumentTypeId = OPD.DocumentTypeId
		Where 
			OPD.OrganizationId = @OrganizationId 
			AND OPD.UserId = @UserId
			AND OPD.DeletedDate IS NULL
			AND DT.DeletedDate IS NULL;
			
		IF (ISNULL(@ShowAll,0) <> 1)
		BEGIN
			
			SELECT @TotalRecords = COUNT(1) FROM #TmpDoc
			
			
			SELECT * 
			FROM #TmpDoc
			WHERE 
				(@ShowAll = 1 OR (RowNumber > ((@PageNumber-1) * @PageSize))) AND 
				((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) + @PageSize))
			ORDER BY RowNumber

			SELECT
				@PageNumber AS PageNumber
				,@PageSize AS PageSize
				,@TotalRecords AS TotalRecords
				,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
		END
		ELSE
		BEGIN
			SELECT * 
			FROM #TmpDoc ORDER BY RowNumber
		END;
			
		Set @MsgType = 'OK'
		Set @MsgText = ''
		
		DROP TABLE #TmpDoc;
		
	END;
	ELSE -- IF PLAYER SELF CAN CHECK HIS/HER DOCUMENT
	BEGIN
		IF @UserId <> @RequestingUserId
		BEGIN
			SET @MsgType = 'ERROR'
			SET @MsgText = 'User does not have sufficient permission for this action.'
			RETURN
		END;
		
		
		--==================
		SELECT 
			ROW_NUMBER() OVER (ORDER BY ISNULL(UD.IsSystemDoc,0) DESC, UD.DocumentTypeName) AS RowNumber
			,UD.UserDocId , UD.DocumentTypeId, DT.DocumentName AS DocumentTypeName
			, UD.DocumentTypeName AS DocName, UD.PhysicalDocumentName
			, @URL + '/' + UD.DocumentPath AS DocumentPath, UD.FileType , NULL AS OrgPlayerDocId 
		INTO #TmpDoc1
		FROM 
			Userdoc UD
		INNER JOIN
			DocumentType DT 
			on DT.DocumentTypeId = UD.DocumentTypeId
		Where 
			(UD.UserId = @UserId OR UD.IsSystemDoc = 1)
			AND UD.DeletedDate IS NULL
			AND DT.DeletedDate IS NULL;
			
		IF (ISNULL(@ShowAll,0) <> 1)
		BEGIN
			SELECT @TotalRecords = COUNT(1) FROM #TmpDoc1
			
			
			SELECT * 
			FROM #TmpDoc1
			WHERE 
				(@ShowAll = 1 OR (RowNumber > ((@PageNumber-1) * @PageSize))) AND 
				((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) + @PageSize))
			ORDER BY RowNumber

			SELECT
				@PageNumber AS PageNumber
				,@PageSize AS PageSize
				,@TotalRecords AS TotalRecords
				,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
		END
		ELSE
		BEGIN
			SELECT * 
			FROM #TmpDoc1 ORDER BY RowNumber
		END;
			
		Set @MsgType = 'OK'
		Set @MsgText = ''
		
		DROP TABLE #TmpDoc1;
	END;	
END;




