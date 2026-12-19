/*
Created by:      Vivek
Created Date:    3/30/2016
Desc:            To Get User's Contract doc files From [dbo].[OrgPlayerContractDoc] 
Test: 
Select * from OrgPlayerContractStatus
Select * from OrgPlayerContractDoc

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)
EXEC [dbo].[sp.OrgPlayerContractDoc.Get]
@OrgPlayerContractStatusId = 16
,@RequestingUserID = 3
,@IsSent = null
,@PageNumber = 1
,@PageSize = 20
,@ShowDeleted = 0
,@ShowAll = 1
,@MsgType =	@MsgType OUTPUT
,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.OrgPlayerContractDoc.Get]
(
	@OrgPlayerContractStatusId INT
	,@RequestingUserId INT
	,@IsSent BIT = NULL
	,@ContractDocCode UNIQUEIDENTIFIER = NULL
	,@PageNumber INT = 1
	,@ShowDeleted SMALLINT = 0
	,@PageSize INT = 20
	,@ShowAll INT = 0
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	SET @MsgType = 'OK'
	SET @MsgText = ''
	DECLARE @HasReadPermission BIT = 0, @HasWritePermission BIT = 0
	Declare @organizationId INT, @createdBy INT, @contractedUser INT, @isOrgAdmin BIT
	SELECT @organizationId= OrganizationId, @createdBy = CreatedBy, @contractedUser = UserId FROM OrgPlayerContractStatus WHERE OrgPlayerContractStatusId = @OrgPlayerContractStatusId AND DeletedDate IS NULL
	
	EXEC [sp.OrganizationInfo.IfAdmin] @organizationId, @requestingUserId, @isOrgAdmin OUTPUT

	IF (@createdBy = @RequestingUserId OR @isOrgAdmin = 1)
	BEGIN
		SET @HasReadPermission = 1
		SET @HasWritePermission = 1
	END
	ELSE IF (@contractedUser = @RequestingUserId)
	BEGIN
		SET @HasReadPermission = 1
		SET @HasWritePermission = 0
	END
	
	IF (@HasReadPermission = 0 AND @HasWritePermission = 0)
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'You do not have sufficient permission to do this action.'
		RETURN
	END

	DECLARE @TotalRecords INT = 0;
	WITH TMP_TBL AS
	(
	SELECT
	(ROW_NUMBER() OVER(ORDER BY O.[OrgPlayerContractDocId]))  AS RowNumber
	,O.OrgPlayerContractDocId
	FROM
	[dbo].[OrgPlayerContractDoc] O WITH(NOLOCK)
	WHERE
		(ISNULL(@OrgPlayerContractStatusId,0) = 0 OR O.OrgPlayerContractStatusId = @OrgPlayerContractStatusId)
		AND (ISNULL(@IsSent,1) = 1 OR O.IsSent = @IsSent)
		AND (@ContractDocCode IS NULL OR O.ContractDocCode = @ContractDocCode)
		AND (O.DeletedOnUtc IS NULL OR (@ShowDeleted = 1))
	)

	SELECT
		RowNumber
		,ISNULL(O.[OrgPlayerContractDocId],0) AS OrgPlayerContractDocId
		,ISNULL(O.[OrgPlayerContractStatusId],0) AS OrgPlayerContractStatusId
		--,ISNULL(O.[ContractFile],'') AS ContractFile
		,ISNULL(O.[Notes],'') AS Notes
		,ISNULL(O.[SignedNotes],'') AS SignedNotes
		,ISNULL(UI.FirstName + ' ' + UI.LastName,'') AS SentBy
		,ISNULL(O.[UpdateOnUtc], O.[CreatedOnUtc]) AS SentOn
		,ISNULL(O.[IsSent], 0) AS IsSigned
		,O.[ContractDocCode] AS ContractDocCode
		,O.[SignedContractDocCode] AS SignedContractDocCode
		,O.SignedOn AS SignedOn
	
	INTO #TBL_OrgPlayerContractDoc
	FROM 
	TMP_TBL T
	 INNER JOIN
	[dbo].[OrgPlayerContractDoc] O  WITH(NOLOCK) ON O.OrgPlayerContractDocId = T.OrgPlayerContractDocId
	INNER JOIN
	[dbo].[UserInfo] UI ON O.CreatedBy = UI.UserId AND UI.DeletedDate IS NULL

	 SELECT * FROM #TBL_OrgPlayerContractDoc
	 WHERE 
	 (@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
	 AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	 -- Finally Bind Pagination Info
	 SELECT @TotalRecords = COUNT(1) FROM #TBL_OrgPlayerContractDoc

	 SELECT
	 @PageNumber AS PageNumber
	 ,@PageSize AS PageSize
	 ,@TotalRecords AS TotalRecords
	 ,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
END
