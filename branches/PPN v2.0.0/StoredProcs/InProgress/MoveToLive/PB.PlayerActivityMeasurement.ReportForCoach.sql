
/*
Created by:      Vivek Shrestha
Created Date:    1/5/2016
Desc:            THIS SP IS USED TO GET PLAYER ACTIVITY MEASUREMENT REPORT FOR PLAYER
Test: 

DECLARE @MsgType VARCHAR(10) = '', @MsgText VARCHAR(100) = ''
Exec [dbo].[PB.PlayerActivityMeasurement.ReportForCoach]
	@RequestingUserId = 3
	,@OrganizationId = 2
	,@PBActivityTypeId = NULL
	,@PBActivityId = NULL
	,@FromDate = '1-1-2015'
	,@ToDate = '1-1-2016'
	,@Field = 'ActivityName'
	,@Dir = 'ASC'
	,@PageNumber = 1
	,@PageSize = 20
	,@MsgType =	@MsgType OUTPUT
	,@MsgText =	@MsgText OUTPUT
SELECT @MsgType, @MsgText


*/

/*
Updated By:
Change Log Date:
Desc:
*/

ALTER PROCEDURE [dbo].[PB.PlayerActivityMeasurement.ReportForCoach]
(
	@RequestingUserId INT
	,@TeamId INT = 0
	,@OrganizationId INT
	,@PlayerUserId INT = 0
	,@PBActivityTypeId INT = 0
	,@PBActivityId INT = NULL
	,@FromDate DATETIME = NULL
	,@ToDate DATETIME = NULL
	,@Field 	VARCHAR(40)
	,@Dir		VARCHAR(5)
	,@PageNumber INT = 1
	,@PageSize INT = 20
	,@ShowDeleted SMALLINT = 0
	,@ShowAll INT = 0
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @TotalRecords INT = 0;
	SET @MsgType = 'OK'
	SET @MsgText = 'Success'
	
	Select OP.UserId INTO #Tmp_SeasonTeamPlayers from OrgSeasonTeamRoster OSTR 
		JOIN
	OrgPlayer OP ON OP.PlayerId = OSTR.PlayerId
	LEFT JOIN
		VWTerminatedUser VTU
		ON OP.OrganizationId = VTU.OrganizationId
		AND OP.UserId = VTU.UserId
	Where OSTR.SeasonTeamId = 89 
	AND VTU.OrgUserStatusId IS NULL
	AND OP.OrganizationId = @OrganizationId 
	AND	OSTR.DeletedDate IS NULL
	AND	OP.DeletedDate IS NULL
	--Get tryoutId of the player for different events
	--Select All activity and its measured values of all templates according to filter parameters
	SELECT UI.UserId, UI.FullName AS FullName, PAM.PlayerActivityMeasurementId, PBA.PBActivityId, PBAT.PBActivityTypeId, PAM.PBTemplateActivityId, COUNT(PAM.PlayerActivityMeasurementId) AS ActivityCount, SUM(ISNULL(PAS.Reps,0)) AS Reps,
		CASE WHEN COUNT(PAM.PlayerActivityMeasurementId) > 1 THEN SUM(PAS.MeasuredValue)/(COUNT(PAM.PlayerActivityMeasurementId)) ELSE PAM.MeasuredValue END AS MeasuredValue,
		ISNULL(PBTA.MeasurementUnitId, PBA.MeasurementUnitId) AS MeasurementUnitId
	into #Tmp_ActivityMeasurements
	 FROM 
		EventMeta EM 
		JOIN
		Tryouts T ON T.EventMetaId = EM.EventMetaId
		JOIN
		VW_UserProfile UI ON T.UserId = UI.UserId
		JOIN
		PlayerActivityMeasurement PAM ON T.TryoutId = PAM.TryoutId
		JOIN
		PBTemplateActivity PBTA ON PBTA.PBTemplateActivityId = PAM.PBTemplateActivityId
		INNER JOIN	
			PBTemplateActivitySection PAS1
			ON PBTA.PBTemplateActivitySectionId = PAS1.PBTemplateActivitySectionId					
		JOIN
		PBTemplateActivityGroup PBTAG ON PBTAG.PBTemplateActivityGroupId = PAS1.PBTemplateActivityGroupId
		JOIN
		PBActivity PBA ON PBA.PBActivityId = PBTA.PBActivityId
		JOIN
		PBActivityType PBAT ON PBAT.PBActivityTypeId = PBA.PBActivityTypeId
		LEFT JOIN
		PlayerActivitySet PAS ON PBTA.PBTemplateActivityId = PAS.PBTemplateActivityId
		WHERE
		(ISNULL(@PlayerUserId,0) = 0 OR T.UserId = @PlayerUserId)
		AND EM.OwnerOrganizationId = @OrganizationId
		AND T.DeletedDate IS NULL
		AND EM.DeletedDate IS NULL
		AND PAM.DeletedDate IS NULL
		AND PBTA.DeletedDate IS NULL
		AND PBTAG.DeletedDate IS NULL
		AND PBA.DeletedDate IS NULL
		AND PBAT.DeletedDate IS NULL
		AND (ISNULL(@PBActivityId,0) = 0 OR PBA.PBActivityId = @PBActivityId)
		AND (ISNULL(@PBActivityTypeId,0) = 0 OR PBAT.PBActivityTypeId = @PBActivityTypeId)
		AND ISNULL(PAM.UpdatedDate, PAM.CreatedDate) >= @FromDate
		AND ISNULL(PAM.UpdatedDate, PAM.CreatedDate) <= @ToDate
		--AND T.CompletedDate IS NOT NULL
		Group By UI.UserId, UI.FullName, PAM.PlayerActivityMeasurementId, PBA.PBActivityId, PAM.PBTemplateActivityId, PBAT.PBActivityTypeId, PAM.MeasuredValue, PBTA.MeasurementUnitId, PBA.MeasurementUnitId

		--Select * from #Tmp_ActivityMeasurements order by PBActivityId

		Select AM.UserId,
			AM.FullName,
			AM.PBActivityId, 
			PBA.ActivityName,
			AM.PBActivityTypeId,
			PBAT.ActivityTypeName,
			Count(AM.PBActivityId) as TimesPerformed, 
			Sum(Reps) as TotalReps, 
			Sum(Reps)/Count(AM.PBActivityId) as AverageReps, 
			Sum(CAST(ISNULL(MeasuredValue,0.0) AS NUMERIC))/Count(AM.PBActivityId) as AverageMeasurement,
			ISNULL(MU.ShortName, '') AS UnitShortName
		into #Tmp_ActivityMeasurementsWithPaging
		from 
		#Tmp_ActivityMeasurements AM
			JOIN
		PBActivity PBA ON AM.PBActivityId = PBA.PBActivityId AND PBA.DeletedDate IS NULL
			JOIN
		PBActivityType PBAT ON AM.PBActivityTypeId = PBAT.PBActivityTypeId AND PBAT.DeletedDate IS NULL
			LEFT JOIN
		MeasurementUnit MU ON MU.MeasurementId = AM.MeasurementUnitId AND MU.DeletedDate IS NULL AND MU.IsActive = 1
		Group By AM.UserId, AM.FullName, AM.PBActivityId, PBA.ActivityName, AM.PBActivityTypeId, PBAT.ActivityTypeName, MU.ShortName
		--ORDER BY AM.FullName
		
		
		-- ADDED FOR SORTING PURPOSE ONLY ======	
		CREATE TABLE #Tmp_ActivityMeasurementsWithPagingOrdering
		(
			RowNumber INT
			,UserId INT
			,FullName VARCHAR(255)
			,PBActivityId INT
			,ActivityName VARCHAR(300)
			,PBActivityTypeId INT
			,ActivityTypeName VARCHAR(100)
			,TimesPerformed INT
			,TotalReps INT
			,AverageReps INT
			,AverageMeasurement NUMERIC
			,UnitShortName VARCHAR(20)

		);
		DECLARE @SQL NVARCHAR(MAX) = N'INSERT INTO #Tmp_ActivityMeasurementsWithPagingOrdering (RowNumber, UserId, FullName, PBActivityId, ActivityName, PBActivityTypeId, ActivityTypeName, TimesPerformed, TotalReps, AverageReps, AverageMeasurement, UnitShortName) 
										Select ROW_NUMBER() OVER(ORDER BY '
										+ (CASE WHEN ISNULL(@Field,'') = '' THEN 'ActivityName, FullName' ELSE @Field END) + ' '+
									(CASE WHEN ISNULL(@Dir,'') = '' THEN 'ASC' ELSE @Dir END) +
										') AS RowNumber, UserId, FullName, PBActivityId, ActivityName, PBActivityTypeId, ActivityTypeName, TimesPerformed, TotalReps, AverageReps, AverageMeasurement, UnitShortName
										FROM #Tmp_ActivityMeasurementsWithPaging'
		
		--N'INSERT INTO #Tmp_Tryout2 (RowNumber1, EventMetaId, StartDate,EndDate,Location, EventTitle)
		--								SELECT 
		--								(ROW_NUMBER() OVER( ORDER BY '
		--								+ (CASE WHEN ISNULL(@Field,'') = '' THEN 'EventMetaId' ELSE @Field END) + ' '+
		--								(CASE WHEN ISNULL(@Dir,'') = '' THEN 'ASC' ELSE @Dir END) +
		--								')) AS RowNumber1, *
		--								FROM #Tmp_Tryout '
										 

		print @sql
										
		EXECUTE sp_executeSQL @SQL     -- Dynamic T-SQL
				
		SELECT * FROM #Tmp_ActivityMeasurementsWithPagingOrdering
		WHERE 
		(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
		AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
		order by RowNumber
		-- Finally Bind Pagination Info
		Select @TotalRecords = COUNT(1) FROM #Tmp_ActivityMeasurementsWithPaging

		-- ONLY WHEN SHOW ALL IS 0
		IF @ShowAll <> 1 
		BEGIN
			SELECT
			@PageNumber AS PageNumber
			,@PageSize AS PageSize
			,@TotalRecords AS TotalRecords
			,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
		END
END;