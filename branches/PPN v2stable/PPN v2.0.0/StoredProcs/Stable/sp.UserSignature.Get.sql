/* This procedure is used to get User's signature
Created by:      Manoj Kumar Shrestha
Created Date:    12-Jan-2016
Desc:            To Get Data From [dbo].[UserSignature] 
Test: 
EXEC [dbo].[sp.UserSignature.Get]
@UserSignatureId = 0
,@OrganizationId = 0
,@UserId = 0
,@Signature = ''
,@RequestingUserId = 0
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.UserSignature.Get]
(
	@UserSignatureId INT = 0
	,@OrganizationId INT = 0
	,@UserId INT = 0
	,@Signature NVARCHAR(2000) = ''
	,@RequestingUserId INT = 0
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @TotalRecords INT = 0;
	WITH TMP_TBL AS
	(
	SELECT
	(ROW_NUMBER() OVER(ORDER BY U.[UserSignatureId]))  AS RowNumber
	,U.UserSignatureId
	FROM
	[dbo].[UserSignature] U WITH(NOLOCK)
	WHERE 
		(ISNULL(@UserSignatureId,0) = 0 OR U.UserSignatureId = @UserSignatureId)
		AND (ISNULL(@OrganizationId,0) = 0 OR U.OrganizationId = @OrganizationId)
		AND (ISNULL(@UserId,0) = 0 OR U.UserId = @UserId)
		AND (ISNULL(@Signature,'') = '' OR U.Signature = @Signature)
		AND (U.DeletedDate IS NULL )
	)
	SELECT
		RowNumber
		,ISNULL(U.[UserSignatureId],0) AS UserSignatureId
		,ISNULL(U.[OrganizationId],0) AS OrganizationId
		,ISNULL(U.[UserId],0) AS UserId
		,ISNULL(U.[Signature],'') AS Signature
		,ISNULL(U.UseSignature,0) AS UseSignature
	INTO #TBL_UserSignature
	FROM 
		TMP_TBL T
	INNER JOIN 
		[dbo].[UserSignature] U  WITH(NOLOCK) 
		ON U.UserSignatureId = T.UserSignatureId

	SELECT * FROM #TBL_UserSignature
		
END
