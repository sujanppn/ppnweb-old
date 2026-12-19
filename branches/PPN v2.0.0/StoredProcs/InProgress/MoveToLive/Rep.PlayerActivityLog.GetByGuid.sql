

/*THIS PROCEDURE IS USED TO GET REPORT OF USER ACTIVITY
Created By: Amrit Nepal
Created Date: January 17, 2020
Description: To get Player Activity Log data of particular organization in Player Public Profile Page for Recruiting Coaches View publicly

Test: 

Declare @MsgType VARCHAR(20), @MsgText  VARCHAR(300)
EXEC [dbo].[Rep.PlayerActivityLog.GetByGuid]
	@UserId = 1185
	,@PlayerId 	 = 0
	,@SportsId 	 = null
	,@OrganizationId  = 2
	,@FromDate	 = '1/1/2010'
	,@ToDate 	 = '01/31/2020'
	,@PBActivityIds	 = ''
	,@RequestingUserId = 0
	,@PageNumber  = 3
	,@PageSize  = 5
	,@ShowAll  = 0
	,@MsgType = @MsgType OUTPUT
	,@MsgText = @MsgText OUTPUT
SELECT @MsgType AS MsgType , @MsgText AS MsgText

*/

ALTER PROCEDURE [dbo].[Rep.PlayerActivityLog.GetByGuid]
(@UserId                    INT=0,
 @PlayerId                  INT=0,
 @SportsId                  INT=0,
 @OrganizationId            INT=0,
 @FromDate                 DATE='',
 @ToDate                   DATE='',
 @PBActivityIds     VARCHAR(80)='',
 @RequestingUserId          INT=NULL,
 @PageNumber INT = 1,
 @PageSize INT = 1,
 @ShowAll INT = 1,
 @MsgType           VARCHAR(20) OUTPUT,
 @MsgText          VARCHAR(300) OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	SET @MsgType='OK'
	SET @MsgText='OK'

	DECLARE @TotalRecords INT;
	DECLARE @CurDate  DATETIME=GETUTCDATE(), @CanEdit BIT;
	
	-- IF PLAYER Id is given
	IF ISNULL(@PlayerId, 0) <> 0
	BEGIN
		SELECT @OrganizationId=[OrganizationId],	@UserId=[UserId]
		FROM [OrgPlayer] WITH (NOLOCK)
		WHERE [PlayerId] = @PlayerId;
	END;

	IF ISNULL(@UserId, 0) = 0
	BEGIN
		SET @MsgType='ERROR'
		SET @MsgText='Please choose the user.'
		RETURN;
	END;
		
		--=========== split the comma seperated values 
	CREATE TABLE [#Tmp_PbActivity]	([PBActivityId] INT	);

	IF @PBActivityIds IS NOT NULL
	BEGIN
		INSERT INTO [#Tmp_PbActivity]([PBActivityId])
		SELECT [Items]
			FROM [dbo].[SplitBy](@PBActivityIds, ',')
	END;

	BEGIN
		Declare @PlayerUserId int, @PlayerOrganizationId int
			  
		IF ISNULL(@PlayerId,0) <> 0 
		BEGIN
		  Select @PlayerUserId = UserId, @PlayerOrganizationId = OrganizationId from OrgPlayer where 
		  PlayerID = @PlayerId;
		END;
		ELSE
		BEGIN
			SELECT @PlayerId = PlayerId 
			FROM
				OrgPlayer 
			WHERE
				UserId = @UserId
				AND OrganizationId = @OrganizationId;
			SET @PlayerUserId = @UserId
			SET @PlayerOrganizationId = @OrganizationId
		END;

		SELECT * INTO #Temp_Final FROM
		(
		SELECT ISNULL(ISNULL([PAS1].[CreatedDate], [PAM].[CreatedDate]), @CurDate) AS [ActivityMeasuredDate],
			[E].[StartDate] AS                                                     [EventStartDate],
			[e].[eventmetaId],
			[PA].[PBActivityId] AS                                                 [PBActivityId],
			[PA].[ActivityName] AS                                                 [ActivityName],
			(CASE
				WHEN ISNULL([PTA].[MeasurementUnitId], [PA].[MeasurementUnitId]) IS NULL
				THEN NULL
				ELSE FORMAT(ISNULL([PAS1].[MeasuredValue], [PAM].[MeasuredValue]),ISNULL(MU1.UnitDataType,''))
				END) AS                                                           [MeasuredValue],
			(CASE
				WHEN ISNULL([PTA].[MeasurementUnitId2], [PA].[MeasurementUnitId2]) IS NULL
				THEN NULL
				ELSE FORMAT(ISNULL([PAS1].[MeasuredValue2], [PAM].[MeasuredValue2]),ISNULL(MU2.UnitDataType,''))
				END) AS                                                           [MeasuredValue2],
			(CASE
				WHEN ISNULL([PTA].[MeasurementUnitId3], [PA].[MeasurementUnitId3]) IS NULL
				THEN NULL
				ELSE FORMAT(ISNULL([PAS1].[MeasuredValue3], [PAM].[MeasuredValue3]),ISNULL(MU3.UnitDataType,''))
				END) AS                                                           [MeasuredValue3],
			(
				SELECT [ShortName]
				FROM [MeasurementUnit] AS [M]
				WHERE [M].[MeasurementId] = ISNULL([PTA].[MeasurementUnitId], [PA].[MeasurementUnitId])
			) AS                                                                          [MeasurementUnitShortName],
			(
				SELECT [ShortName]
				FROM [MeasurementUnit] AS [M]
				WHERE [M].[MeasurementId] = ISNULL([PTA].[MeasurementUnitId2], [PA].[MeasurementUnitId2])
			) AS                                                                          [MeasurementUnitShortName2],
			(
				SELECT [ShortName]
				FROM [MeasurementUnit] AS [M]
				WHERE [M].[MeasurementId] = ISNULL([PTA].[MeasurementUnitId3], [PA].[MeasurementUnitId3])
			) AS                                                                          [MeasurementUnitShortName3],
			(SELECT MeasurementName FROM dbo.MeasurementType MT WHERE MT.TypeId = PA.MeasurementTypeId) AS MeasurementTypeName,
			(SELECT MeasurementName FROM dbo.MeasurementType MT WHERE MT.TypeId = PA.MeasurementTypeId2) AS MeasurementTypeName2,
			(SELECT MeasurementName FROM dbo.MeasurementType MT WHERE MT.TypeId = PA.MeasurementTypeId3) AS MeasurementTypeName3,
			PTA.Duration AS ActivityDuration,
			(CASE
				WHEN [PAM].[IsSkipped] = 1
				THEN 'Skipped'
				--WHEN [PAM].[PlayerActivityMeasurementId] IS NULL
				--THEN 'Not started'
				WHEN [PAM].[IsComplete] = 1
				THEN 'Completed'
				WHEN T.IsComplete = 1
				THEN 'Completed'
				--ELSE 'Completed'
				END) AS                                                           [ActivityCompleteStatus],
			[PAS1].[Reps] AS                                                       [Reps],
			PAS1.SetOrder AS SetOrder,
			[PAS1].[PlayerActivitySetId] AS                                        [PlayerActivitySetId],
			NULL as MeasurementReps
			,@CanEdit AS CanEdit
			, 0 AS PlayerDailyActivityLogId
			,T.TryoutId
			,PTA.PBTemplateActivityId
			,MU1.UnitDataType AS UnitDataType1
			,MU2.UnitDataType AS UnitDataType2
			,MU3.UnitDataType AS UnitDataType3
		FROM [Tryouts] AS [T] WITH (NOLOCK)
		INNER JOIN 
			[EventMeta] AS [E] WITH (NOLOCK) 
			ON [E].[EventMetaId] = [T].[EventMetaId]
			AND CAST([E].[StartDate] AS DATE) BETWEEN @FromDate AND @ToDate
		INNER JOIN 
			[PBTemplate] AS [PT] WITH (NOLOCK) 
			ON [PT].[PBTemplateId] = [E].[ProgramTemplateId]
		INNER JOIN 
			[PBTemplateActivityGroup] AS [PAG] WITH (NOLOCK) 
			ON [PAG].[PBTemplateId] = [PT].[PBTemplateId]
		INNER JOIN 
			[pbtemplateActivitySection] AS [PAS] WITH (NOLOCK)
			ON [PAS].[PBTemplateActivityGroupId] = [PAG].[PBTemplateActivityGroupId]
		INNER JOIN 
			[PBTemplateActivity] AS [PTA] WITH (NOLOCK) 
			ON [PTA].[pbtemplateActivitySectionId] = [PAS].[pbtemplateActivitySectionId]
		INNER JOIN [PBActivity] AS [PA] WITH (NOLOCK) 
			ON [PA].[PBActivityId] = [PTA].[PBActivityId]
		LEFT JOIN
			MeasurementUnit MU1
			ON MU1.MeasurementId = PA.MeasurementUnitId
		LEFT JOIN
			MeasurementUnit MU2
			ON MU2.MeasurementId = PA.MeasurementUnitId2
		LEFT JOIN
			MeasurementUnit MU3
			ON MU3.MeasurementId = PA.MeasurementUnitId3
		LEFT JOIN 
			[PlayerActivityMeasurement] AS [PAM] WITH (NOLOCK) 
			ON [PAM].[PBTemplateActivityId] = [PTA].[PBTemplateActivityId]
			AND [PAM].[TryoutId] = [t].[TryoutId]
			-- AND CAST([PAM].[CreatedDate] AS DATE) BETWEEN @FromDate AND @ToDate
			AND [PAM].[DeletedDate] IS NULL
		LEFT JOIN 
			[PlayerActivitySet] AS [PAS1] WITH (NOLOCK) 
			ON [PAS1].[PBTemplateActivityId] = [PTA].[PBTemplateActivityId]
			AND [PAS1].[TryoutId] = [t].[TryoutId]
			-- AND CAST([PAS1].[CreatedDate] AS DATE) BETWEEN @FromDate AND @ToDate
			AND [PAS1].[DeletedDate] IS NULL
		WHERE [T].[UserId] = @PlayerUserId
			AND ISNULL([E].[OwnerOrganizationId], 0) = @PlayerOrganizationId
			--(CASE
			--									   WHEN ISNULL(@OrganizationId, 0) = 0
			--									   THEN ISNULL([E].[OwnerOrganizationId], 0)
			--									   ELSE @OrganizationId
			--									   END)
			AND ((ISNULL(@PBActivityIds, '') = '')
				OR ([PA].[PBActivityId] IN
				   (
					  SELECT [PBActivityId]
					  FROM [#Tmp_PbActivity]
				   )))
			AND ([PAM].[PlayerActivityMeasurementId] IS NOT NULL
				OR [PAS1].[PlayerActivitySetId] IS NOT NULL
				OR T.IsComplete = 1)
			--AND [T].[DeletedDate] IS NULL
			--AND [E].[DeletedDate] IS NULL
			AND [PT].[DeletedDate] IS NULL
			AND [PAG].[DeletedDate] IS NULL
			AND [PTA].[DeletedDate] IS NULL
			AND [PA].[DeletedDate] IS NULL
		UNION ALL
		SELECT [Date] AS        [ActivityMeasuredDate],
			[Date] AS          [EventStartDate],
			0 AS             [EventMetaId],
			ISNULL(PA.PBActivityId,0) AS             [PBActivityId],
			(CASE WHEN PDAL.PBActivityId IS NULL THEN PDAL.[Description] ELSE PA.ActivityName END) AS [ActivityName],
			FORMAT(PDAL.MeasuredValue1, ISNULL(MU1.UnitDataType,'')) AS [MeasuredValue],
			FORMAT(PDAL.MeasuredValue2, ISNULL(MU2.UnitDataType,'')) AS [MeasuredValue2],
			FORMAT(PDAL.MeasuredValue3, ISNULL(MU3.UnitDataType,'')) AS [MeasuredValue3],
			(SELECT ShortName FROM dbo.MeasurementUnit M WHERE M.MeasurementId = PA.MeasurementUnitId) AS MeasurementUnitShortName,
			(SELECT ShortName FROM dbo.MeasurementUnit M WHERE M.MeasurementId = PA.MeasurementUnitId2) AS MeasurementUnitShortName2,
			(SELECT ShortName FROM dbo.MeasurementUnit M WHERE M.MeasurementId = PA.MeasurementUnitId3) AS MeasurementUnitShortName3,
			(SELECT MeasurementName FROM dbo.MeasurementType MT WHERE MT.TypeId = PA.MeasurementTypeId) AS MeasurementTypeName,
			(SELECT MeasurementName FROM dbo.MeasurementType MT WHERE MT.TypeId = PA.MeasurementTypeId2) AS MeasurementTypeName2,
			(SELECT MeasurementName FROM dbo.MeasurementType MT WHERE MT.TypeId = PA.MeasurementTypeId3) AS MeasurementTypeName3,
			NULL AS ActivityDuration,
			'' AS            [ActivityCompleteStatus],
			0 AS             [Reps],
			0 AS SetOrder,
			0 AS             [PlayerActivitySetId],
			MeasurementRep as MeasurementReps
			,@CanEdit AS CanEdit
			, PDAL.Id AS PlayerDailyActivityLogId
			,0 AS TryoutId
			,0 AS PBTemplateActivityId
			,MU1.UnitDataType AS UnitDataType1
			,MU2.UnitDataType AS UnitDataType2
			,MU3.UnitDataType AS UnitDataType3
		FROM [PlayerDailyActivityLog] AS [PDAL]
		INNER JOIN [OrgPlayer] AS [OP] 
			ON [PDAL].[UserId] = [OP].[UserId]
			AND [PDAL].[OrgId] = [OP].[OrganizationId]
		LEFT JOIN
			dbo.PBActivity  PA
			ON PA.PBActivityId = PDAL.PBActivityId
		LEFT JOIN
			MeasurementUnit MU1
			ON MU1.MeasurementId = PA.MeasurementUnitId
		LEFT JOIN
			MeasurementUnit MU2
			ON MU2.MeasurementId = PA.MeasurementUnitId2
		LEFT JOIN
			MeasurementUnit MU3
			ON MU3.MeasurementId = PA.MeasurementUnitId3
		WHERE [OP].[PlayerId] = @PlayerId
		--[UserId] = @UserId
		--AND [OrgId] = @OrganizationId
		AND PDAL.[Date] BETWEEN @FromDate AND @ToDate
		)
		 AS Temp
	END;


	SELECT	ROW_NUMBER ( ) OVER (ORDER BY ActivityMeasuredDate DESC, ActivityName ) As ItemId, 
	ActivityMeasuredDate,EventStartDate,EventMetaId,PBActivityId,ActivityName,MeasuredValue,MeasuredValue2,
	MeasuredValue3,MeasurementUnitShortName,MeasurementUnitShortName2,MeasurementUnitShortName3, MeasurementTypeName,MeasurementTypeName2,MeasurementTypeName3,
	ActivityDuration, ActivityCompleteStatus, Reps,SetOrder,PlayerActivitySetId,TryoutId,PBTemplateActivityId, UnitDataType1,UnitDataType2,UnitDataType3    
	INTO #Tmp_FinalResultForApi 
	FROM #Temp_Final WHERE EventMetaId=0 ORDER BY ItemId
	
	ALTER TABLE #Tmp_FinalResultForApi ADD RowNumber INT IDENTITY;	

	SELECT * FROM #Tmp_FinalResultForApi
	WHERE 
		(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
		AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
		ORDER BY ActivityMeasuredDate DESC, ActivityName
	
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #Tmp_FinalResultForApi ;
	
	SET @MsgType = 'OK';
	SET @MsgText = 'OK';

	IF (ISNULL(@ShowAll,0) <> 1)
		BEGIN
			 SELECT
				 @PageNumber AS PageNumber
				 ,@PageSize AS PageSize
				 ,@TotalRecords AS TotalRecords
				 ,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
		END
	
	DROP TABLE #Temp_Final;
	DROP TABLE #Tmp_FinalResultForApi;

	

END;
