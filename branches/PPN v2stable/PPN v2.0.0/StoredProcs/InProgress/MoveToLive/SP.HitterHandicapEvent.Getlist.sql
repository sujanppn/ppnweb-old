
/* This procedure is used to get list of hitterhandicap events
Created by:      Manoj Kumar Shrestha
Created Date:    1-Feb-2019
Desc:            To Get Data From [dbo].[EventMeta] 
Test: 

	EXEC [dbo].[SP.HitterHandicapEvent.Getlist]
	@StartDate ='8/2/2018 12:00:00 AM '
	,@EndDate = '8/3/2019 11:59:00 PM'
	,@SearchText = ''
	,@OrganizationId = 0
	,@SportsId = 1
	,@RequestingUserId	= 1185
	,@PageNumber  = 1
	,@PageSize  = 20
	,@ShowAll  = 1
	,@TimeZoneIdentifier= "-300"
	
	
*/

/*
Updated By: 
Change Log Date: 
Desc: 
*/

ALTER PROCEDURE [dbo].[SP.HitterHandicapEvent.Getlist]
(
	
	@StartDate DATETIME = NULL
	,@EndDate DATETIME = NULL
	,@SearchText	VARCHAR(100) = ''
	,@OrganizationId	INT = NULL
	,@SportsId			INT = NULL
	,@TimeZoneIdentifier NVARCHAR(100) = 'Central Standard Time'
	,@RequestingUserId	INT = NULL
	--,@Field 	VARCHAR(40) = ''
	--,@Dir		VARCHAR(5) = ''
	,@PageNumber INT = 1
	,@PageSize INT = 20
	,@ShowAll INT = 0
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @TotalRecords INT = 0;

	IF @ShowAll IS NULL
		SET @ShowAll  = 0
	--==time zone checking
	SET @TimeZoneIdentifier = [TSqlToolbox].[DateTimeUtil].[Fn.CheckTimeZone](@TimeZoneIdentifier);
	
	CREATE TABLE #Tmp_HHEvent
	(
		RowNumber INT
		,EventMetaId BIGINT
		,StartDate DATETIME
		,EndDate DATETIME
		,EventTitle VARCHAR(100)
		,Location VARCHAR(1000)
		,SeasonName VARCHAR(500)
	);
	
	IF ISNULL(@OrganizationId,0) <> 0
	BEGIN
		INSERT INTO #Tmp_HHEvent
		(RowNumber,EventMetaId,StartDate,EndDate, EventTitle, Location, SeasonName)
		SELECT 
			ROW_NUMBER() OVER ( ORDER BY EM.EventTitle)
			,EM.EventMetaId AS EventMetaId
			,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,CAST(EM.StartDate AS DATETIME) ) AS StartDate
			,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,CAST(EM.EndDate AS DATETIME) ) AS EndDate
			,EM.EventTitle AS EventTitle
			,([dbo].[Fn.EventLocation.Get](EM.EventMetaId)) AS Location
			,ISNULL(OS.SeasonName,'') AS SeasonName
		FROM 
			EventMeta EM
		INNER JOIN
			EventType ET
			ON EM.EventTypeId = ET.EventTypeId
		INNER JOIN
			OrganizationCoach OC
			ON OC.OrganizationId = EM.OwnerOrganizationId
			AND OC.UserId = @RequestingUserId
		LEFT JOIN
			[dbo].[OrgSeason] OS WITH (NOLOCK)
			ON OS.SeasonId = EM.SeasonId
		WHERE
			EM.OwnerOrganizationId = @OrganizationId
			AND ET.LookupName = 'hitterhandicap'
			AND [TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,CAST(EM.StartDate AS DATETIME) )  BETWEEN @StartDate AND @EndDate
			AND (EM.EventTitle LIKE '%'+@SearchText+'%')
			AND EM.DeletedDate IS NULL ;
	END;	
	ELSE IF ISNULL(@SportsId,0) <> 0
	BEGIN
		INSERT INTO #Tmp_HHEvent
		(RowNumber,EventMetaId,StartDate,EndDate, EventTitle, Location, SeasonName)
		SELECT 
			ROW_NUMBER() OVER ( ORDER BY EM.EventTitle)
			,EM.EventMetaId AS EventMetaId
			,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,CAST(EM.StartDate AS DATETIME) ) AS StartDate
			,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,CAST(EM.EndDate AS DATETIME) ) AS EndDate
			,EM.EventTitle AS EventTitle
			,([dbo].[Fn.EventLocation.Get](EM.EventMetaId)) AS Location
			,ISNULL(OS.SeasonName,'') AS SeasonName
		FROM 
			EventMeta EM
		INNER JOIN
			EventType ET
			ON EM.EventTypeId = ET.EventTypeId
		INNER JOIN
			OrgPlayer OP
			ON OP.OrganizationId = EM.OwnerOrganizationId
			AND OP.UserId = @RequestingUserId
		INNER JOIN
			InviteesAttendance IA
			ON EM.EventMetaId = IA.EventMetaId
			AND IA.UserID = @RequestingUserId
		INNER JOIN
			OrganizationInfo OI
			ON OI.OrganizationId = EM.OwnerOrganizationId
			AND OI.DefaultSportsId = @SportsId
		LEFT JOIN
			[dbo].[OrgSeason] OS WITH (NOLOCK)
			ON OS.SeasonId = EM.SeasonId
		LEFT JOIN
			VWTerminatedUser VTU
			ON VTU.OrganizationId = OP.OrganizationId
			AND VTU.UserId = OP.OrganizationId
		WHERE
			ET.LookupName = 'hitterhandicap'
			AND [TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,CAST(EM.StartDate AS DATETIME) )  BETWEEN @StartDate AND @EndDate
			AND (EM.EventTitle LIKE '%'+@SearchText+'%')
			AND VTU.OrgUserStatusId IS NULL
			AND EM.DeletedDate IS NULL ;
	END;
		
				
	SELECT * FROM #Tmp_HHEvent
	WHERE 
		(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
		AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
		order by RowNumber
	
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #Tmp_HHEvent

	-- ONLY WHEN SHOW ALL IS 0
	IF @ShowAll <> 1 
	BEGIN
		SELECT
		@PageNumber AS PageNumber
		,@PageSize AS PageSize
		,@TotalRecords AS TotalRecords
		,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END;
	
	DROP TABLE #Tmp_HHEvent;
	
	
END;