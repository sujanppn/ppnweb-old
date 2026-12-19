
/* THIS PROCEDURE IS USED TO get all the bill list of Player License
Created by:      Manoj Kumar Shrestha
Created Date:    05-Aug-2016
Desc:            get data from [dbo].[PlayerLicense] , PlayerLicenseBill
Test: 
EXEC [dbo].[Lc.PlayerLicenseBill.GetList]
	@UserId = 3
	,@DueBillOnly	= 0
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

CREATE PROCEDURE [dbo].[Lc.PlayerLicenseBill.GetList]
(
	@UserId	INT = 0
	,@DueBillOnly	BIT = 0
	,@RequestingUserId	INT = 0
	,@PageNumber INT = 1
	,@PageSize INT = 20
	,@ShowAll INT = 0
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @TotalRecords INT = 0;
	
	CREATE TABLE #Tmp_LicenseBill 
	(RowNumber INT, PlayerLicenseBillId INT, PlayerLicenseId INT, EffectiveFromDate DATE, EffectiveToDate DATE, TotalMonth INT
		, TotalLicensePrice MONEY, Remarks VARCHAR(1000), BillState VARCHAR(30))
	
	IF ISNULL(@DueBillOnly,0) = 0
	BEGIN
		
		INSERT INTO #Tmp_LicenseBill 
		( RowNumber,PlayerLicenseBillId, PlayerLicenseId, EffectiveFromDate, EffectiveToDate
			,TotalMonth, TotalLicensePrice, Remarks,BillState)
		SELECT ROW_NUMBER() OVER (ORDER BY PLB.EffectiveFromDate DESC) AS RowNumber
			,PLB.PlayerLicenseBillId AS BillId, PLB.PlayerLicenseId, PLB.EffectiveFromDate, PLB.EffectiveToDate
			,PLB.TotalMonth, PLB.TotalLicensePrice, PLB.Remarks, ISNULL(PLB.BillState,'NEW') BillState
		FROM
			[dbo].[PlayerLicenseBill] PLB WITH (NOLOCK)
		INNER JOIN
			[dbo].[PlayerLicense] PL WITH (NOLOCK)
			ON PLB.PlayerLicenseId = PL.PlayerLicenseId
		WHERE 
			PL.UserId = @UserId;
		
	END;
	ELSE
	BEGIN
		INSERT INTO #Tmp_LicenseBill 
		( RowNumber,PlayerLicenseBillId, PlayerLicenseId, EffectiveFromDate, EffectiveToDate
			,TotalMonth, TotalLicensePrice, Remarks,BillState)
		SELECT ROW_NUMBER() OVER (ORDER BY PLB.EffectiveFromDate DESC) AS RowNumber
			,PLB.PlayerLicenseBillId AS BillId, PLB.PlayerLicenseId, PLB.EffectiveFromDate, PLB.EffectiveToDate
			,PLB.TotalMonth, PLB.TotalLicensePrice, PLB.Remarks, ISNULL(PLB.BillState,'NEW') BillState
		FROM
			[dbo].[PlayerLicenseBill] PLB WITH (NOLOCK)
		INNER JOIN
			[dbo].[PlayerLicense] PL WITH (NOLOCK)
			ON PLB.PlayerLicenseId = PL.PlayerLicenseId
		WHERE 
			PL.UserId = @UserId
			AND ISNULL(PLB.BillState,'NEW') <> 'PAID';
			
	END;
	-- Paging
	SELECT * FROM #Tmp_LicenseBill
	WHERE 
		(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
		AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	ORDER BY RowNumber
	
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #Tmp_LicenseBill

	IF (ISNULL(@ShowAll,0) <> 1)
	BEGIN
		 SELECT
			 @PageNumber AS PageNumber
			 ,@PageSize AS PageSize
			 ,@TotalRecords AS TotalRecords
			 ,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END
	
	DROP TABLE #Tmp_LicenseBill;
	
END;
	
	