
/*
Created by:      Manoj Kumar Shrestha
Created Date:    30-May-2017
Desc:            To Get Data From [dbo].[PPNPackage] 
Test: 
EXEC [dbo].[sp.PPNPackage.Get]
@PPNPackageId = 0
,@PackageName = ''

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.PPNPackage.Get]
(
	@PPNPackageId INT = 0
	,@PackageName VARCHAR(300) = ''
	,@IsActive BIT = 1
	,@RequestingUserId INT = 0 
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @TotalRecords INT = 0;
	
	WITH TMP_TBL AS
	(
	SELECT
	(ROW_NUMBER() OVER(ORDER BY P.[PackageName]))  AS RowNumber
	,P.PPNPackageId
	FROM
	[dbo].[PPNPackage] P WITH(NOLOCK)
	WHERE 
		(ISNULL(@PPNPackageId,0) = 0 OR P.PPNPackageId = @PPNPackageId)
		AND (ISNULL(@PackageName,'') = '' OR P.PackageName Like '%'+ @PackageName + '%')
		AND ISNULL(P.IsActive,0) = (CASE WHEN ISNULL(@IsActive,0) = 0 THEN ISNULL(P.IsActive,0) ELSE @IsActive END)
	)
	SELECT
		RowNumber
		,ISNULL(P.[PPNPackageId],0) AS PPNPackageId
		,ISNULL(P.[PackageName],'') AS PackageName
		,ISNULL(P.[MonthlyFee],0) AS MonthlyFee
		,ISNULL(P.[YearlyFee],0) AS YearlyFee
		,ISNULL(P.[IsActive],1) AS IsActive
		,P.[CreatedDate] AS CreatedDate
		,ISNULL(P.[LookUpName],'') AS LookUpName	
	INTO #TBL_PPNPackage
	FROM 
		TMP_TBL T
	INNER JOIN 
		[dbo].[PPNPackage] P  WITH(NOLOCK) 
		ON P.PPNPackageId = T.PPNPackageId

	SELECT * FROM #TBL_PPNPackage;
	
END
