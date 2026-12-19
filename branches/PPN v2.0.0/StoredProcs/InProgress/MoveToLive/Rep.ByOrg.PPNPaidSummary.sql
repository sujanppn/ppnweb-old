
/* THIS PROCEDURE IS Used to get summary of PPNpaid amount by Organization
Created by:      Manoj Kumar Shrestha
Created Date:    28-Dec-2016
Desc:            To Get Data From [dbo].[OrgPayment] 
Test: 
EXEC [dbo].[Rep.ByOrg.PPNPaidSummary]
	@OrganizationId = 0
	,@PaidFromDate  = '2016/1/1'
	,@PaidToDate  = NULL
	,@RequestingUserId  = 0
	,@IsSystemUser  = 0
	,@PageNumber  = 1
	,@PageSize  = 100
	,@ShowAll  = 0
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/


ALTER PROCEDURE [dbo].[Rep.ByOrg.PPNPaidSummary]
(
	@OrganizationId INT = 0
	,@PaidFromDate DATE = NULL
	,@PaidToDate DATE = NULL
	,@RequestingUserId INT = 0
	,@IsSystemUser BIT = 0
	,@PageNumber INT = 1
	,@PageSize INT = 100
	,@ShowAll INT = 0
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @TotalRecords INT = 0, @CurDate DATE = GETUTCDATE() ;
	
	IF @PaidFromDate IS NULL
		SET @PaidFromDate = @CurDate;
	IF @PaidToDate IS NULL
		SET @PaidToDate = @CurDate;
		
	IF @PaidFromDate > @CurDate OR @PaidToDate > @CurDate
	BEGIN
		RETURN;
	END;
	
	IF @PaidFromDate > @PaidToDate
	BEGIN
		RETURN;
	END;
	
	-- Payment Done by Credit Card
	SELECT
		ROW_NUMBER() OVER(ORDER BY OI.OrganizationName) AS RowNumber
		,OI.OrganizationId AS OrganizationId
		,OI.OrganizationName AS OrganizationName
		,COUNT(*)  AS NumberOfPayment
		, SUM(ISNULL(OP.Amount,0)) AS TotalPaidAmount
	INTO
		#Tmp_EventPayment
	FROM
		[dbo].[OrgPayment]  OP WITH (NOLOCK)
	INNER JOIN
		[dbo].[OrganizationInfo] OI WITH (NOLOCK)
		ON OP.OrganizationId = OI.OrganizationId
	WHERE
		OI.OrganizationId = (CASE WHEN ISNULL(@OrganizationId,0) = 0 THEN OI.OrganizationId ELSE @OrganizationId END)
		AND CAST(OP.PaidDate AS DATE) BETWEEN @PaidFromDate AND @PaidToDate
	GROUP BY OI.OrganizationId,OI.OrganizationName;
	
	
	--SELECTING DATA FOR FINAL RESULT
	SELECT * FROM #Tmp_EventPayment
	WHERE 
	(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
	AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	ORDER BY RowNumber
	
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #Tmp_EventPayment

	-- ONLY WHEN SHOW ALL IS 0
	IF @ShowAll <> 1 
	BEGIN
		SELECT
		@PageNumber AS PageNumber
		,@PageSize AS PageSize
		,@TotalRecords AS TotalRecords
		,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END;
	
	DROP TABLE #Tmp_EventPayment;
	
END;