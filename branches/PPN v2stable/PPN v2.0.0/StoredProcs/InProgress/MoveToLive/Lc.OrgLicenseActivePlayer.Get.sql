
/* THIS PROCEDURE IS USED TO Get orgLicense Active Player List
Created by:      Manoj Kumar Shrestha
Created Date:    09-Aug-2016
Desc:            get data from [dbo].[OrgLicense] , OrgLicenseForPlayer
Test: 
EXEC [dbo].[Lc.OrgLicenseActivePlayer.Get]
	@OrgLicenseId = 2
	,@RequestingUserId	 = 0
	,@PageNumber  = 1
	,@PageSize  = 20
	,@ShowAll  = 0


*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[Lc.OrgLicenseActivePlayer.Get]
(
	@OrgLicenseId	INT = 0
	,@RequestingUserId	INT = 0
	,@PageNumber INT = 1
	,@PageSize INT = 20
	,@ShowAll INT = 0
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @CurDateTime DATETIME = GETUTCDATE();
	DECLARE @TotalRecords INT = 0;
	
	SELECT ROW_NUMBER() OVER(ORDER BY UI.FirstName) AS RowNumber
		,OLP.OrgLicenseForPlayerId, OLP.UserId
		,(UI.FirstName + ' ' + UI.LastName) AS PlayerName
		, OLP.EffectiveFromDate, OLP.Remarks
	INTO #Tmp_ActivePlayer
	FROM
		[dbo].[OrgLicenseForPlayer] OLP WITH (NOLOCK)
	INNER JOIN
		[dbo].[UserInfo] UI WITH (NOLOCK)
		ON OLP.UserId = UI.UserId
	WHERE
		OLP.OrgLicenseId = @OrgLicenseId
		AND @CurDateTime BETWEEN OLP.EffectiveFromDate AND ISNULL(OLP.EffectiveToDate,@CurDateTime)
		AND UI.DeletedDate IS NULL;
	
	-- Paging
	SELECT * FROM #Tmp_ActivePlayer
	WHERE 
		(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
		AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #Tmp_ActivePlayer

	IF (ISNULL(@ShowAll,0) <> 1)
	BEGIN
		 SELECT
			 @PageNumber AS PageNumber
			 ,@PageSize AS PageSize
			 ,@TotalRecords AS TotalRecords
			 ,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END
	
	DROP TABLE #Tmp_ActivePlayer;
	
END;