

/* This procedure is used to get list of Tryout Events
Created by:      RAJ SILWAL
Created Date:    30-Dec-2015
Desc:            To Get Data From [dbo].[EventMeta] 
Test: 

	EXEC [dbo].[sp.EventFeeCollected.Getlist]
	@StartDate ='8/2/2016 12:00:00 AM '
	,@EndDate = '10/31/2016 11:59:00 PM'
	--,@SearchText = ''
	,@OrganizationId = 2
	,@TimeZoneIdentifier= "-300"
	,@RequestingUserId	= 3
	,@Field 	= ''
	,@Dir	= ''
	,@PageNumber  = 1
	,@ShowDeleted  = 0
	,@PageSize  = 20
	,@ShowAll  = 1
	
	
	
*/

/*
Updated By: 
Change Log Date: 
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.EventFeeCollected.Getlist]
(
	
	@StartDate DATETIME
	,@EndDate DATETIME
	--,@SearchText	VARCHAR(100) = ''
	,@OrganizationId	INT=NULL
	,@TimeZoneIdentifier NVARCHAR(100) = 'Central Standard Time'
	,@RequestingUserId	INT=NULL
	--,@Field 	VARCHAR(40)
	--,@Dir		VARCHAR(5)
	--,@PageNumber INT = 1
	--,@ShowDeleted SMALLINT = 0
	--,@PageSize INT = 20
	--,@ShowAll INT = 0
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @TotalRecords INT = 0;
	--==time zone checking
	SET @TimeZoneIdentifier = [TSqlToolbox].[DateTimeUtil].[Fn.CheckTimeZone](@TimeZoneIdentifier);
	-- for Sorting purpose only
	-- creating Temp table for sorting

	--CREATE TABLE #Tmp_Events
	--(
	--	RowNumber1 INT
	--	,EventMetaId BIGINT
	--	,StartDate DATETIME
	--	,EndDate DATETIME
	--	,EventTitle VARCHAR(100)
	--	,ProgramTemplateId INT
	--	,Location VARCHAR(1000)
	--	,FeeAmount DECIMAL(10,4)
	--	,AmountCollected Decimal(10,2)
	--	,SignedUp INT
	--	,InWaitingList INT
	--	,Interested INT
	--);
	
	--== CHECKING FOR ORGANIZATION ADMIN

	--IF EXISTS (SELECT 1 FROM [dbo].[OrganizationUserRoles] WITH (NOLOCK)
	--			WHERE OrganizationId = @OrganizationId
	--			AND UserId = @RequestingUserId
	--			AND UserRoleId IN (SELECT UserRoleId FROM [dbo].[UserRole] WITH (NOLOCK)
	--								WHERE CategoryType = 'ORGANIZATION'
	--								AND ShortName IN ('OA','RC')
	--								AND DeletedDate IS NULL)
	--			AND DeletedDate IS NULL) 
	--BEGIN
	
		-- SELECTING TryOutEvent
		SELECT 
			
			EM.EventMetaId AS EventMetaId
			,EM.EventTitle AS EventTitle
			,([dbo].[Fn.EventLocation.Get](EM.EventMetaId)) AS Location
			,EM.FeeAmount AS FeeAmount
			,(SELECT SUM(TotalAmount) FROM [dbo].[EventPayment] WITH (NOLOCK) WHERE EventMetaId=EM.EventMetaId) AS AmountCollected
		INTO #Tmp_EventMeta
		FROM 
			[dbo].[EventMeta] EM WITH (NOLOCK)
		WHERE

			(ISNULL(@OrganizationId,0) = 0 OR OwnerOrganizationId = @OrganizationId)
			AND [TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,CAST(StartDate AS DATETIME) )  BETWEEN @StartDate AND @EndDate
			--AND (EventTitle LIKE '%'+@SearchText+'%')
			AND (FeeAmount > 0)
			AND EM.DeletedDate IS NULL
		--END;

		--DECLARE @SQL NVARCHAR(MAX) = N'INSERT INTO #Tmp_Events (RowNumber1, EventMetaId, StartDate,EndDate,Location, EventTitle,ProgramTemplateId,FeeAmount, AmountCollected,SignedUp,InWaitingList,Interested)
		--								SELECT 
		--								(ROW_NUMBER() OVER( ORDER BY '
		--								+ (CASE WHEN ISNULL(@Field,'') = '' THEN 'EventMetaId' ELSE @Field END) + ' '+
		--								(CASE WHEN ISNULL(@Dir,'') = '' THEN 'ASC' ELSE @Dir END) +
		--								')) AS RowNumber1, EventMetaId, StartDate,EndDate,Location, EventTitle,ProgramTemplateId,FeeAmount, AmountCollected,SignedUp,InWaitingList,Interested
		--								FROM #Tmp_EventMeta '
										 

		----print @sql
										
		--EXECUTE sp_executeSQL      -- Dynamic T-SQL
		--		@SQL
		
		--DROP TABLE #Tmp_EventMeta;
	
	
			
	SELECT * FROM #Tmp_EventMeta
	
	DROP TABLE #Tmp_EventMeta;
	
	
END;