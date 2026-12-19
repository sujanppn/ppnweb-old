

/* THIS PROCEDURE IS USED TO LIST THE EVENT OF USER WHICH HAVE SURVEY ATTACHED
Created by:      Manoj Kumar Shrestha
Created Date:    06-APR-2016
Desc:            To Get Data From [dbo].[EventMeta], [Survey], [UserSurvey]
Test: 

EXEC [dbo].[sp.EventMetaWithSurvey.GetList]
@EventMetaId  = null
,@OrganizationId = 10
,@SeasonId = 103
,@UserID  = 488
,@EventTitle = null
,@StartDate = '2015-06-24 12:07:53.010'
,@EndDate = '2015-07-01 12:07:53.010'
,@EventStatusId = null
,@TimeZoneIdentifier = 'Nepal Standard Time'
,@Dir		=''
,@Field 	=''
,@PageNumber  = 1
,@ShowDeleted  = 0
,@PageSize  = 1
,@ShowAll  = 1



EXEC [dbo].[sp.EventMetaWithSurvey.GetList]
@EventMetaId  = null
,@OrganizationId = 0
,@SeasonId = 0
,@UserID  = 487
,@EventTitle = null
,@StartDate = '2015-06-24 12:07:53.010'
,@EndDate = '2015-07-01 12:07:53.010'
,@EventStatusId = null
,@TimeZoneIdentifier = 'Nepal Standard Time'
,@Dir		=''
,@Field 	=''
,@PageNumber  = 1
,@ShowDeleted  = 0
,@PageSize  = 1
,@ShowAll  = 1

*/

/*
Updated By:
Change Log Date: 
Desc: 

*/

ALTER PROCEDURE [dbo].[sp.EventMetaWithSurvey.GetList]
(
	@EventMetaId BIGINT = 0
	,@OrganizationId INT = NULL
	,@SeasonId	INT	= NULL		
	,@UserID INT = NULL
	,@EventTitle VARCHAR(512) = ''
	,@StartDate DATETIME = NULL
	,@EndDate DATETIME = NULL
	,@EventStatusId INT= NULL
	,@TimeZoneIdentifier NVARCHAR(100) = 'Central Standard Time'
	,@Field 	VARCHAR(40)=''
	,@Dir		VARCHAR(5)=''
	,@PageNumber INT = 1
	,@ShowDeleted SMALLINT = 0
	,@PageSize INT = 1
	,@ShowAll INT = 1
	
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;


	SET @TimeZoneIdentifier = [TSqlToolbox].[DateTimeUtil].[Fn.CheckTimeZone](@TimeZoneIdentifier);

	DECLARE @TotalRecords INT = 0;
	DECLARE @MaxNumber INT;	
	DECLARE @CurrentDate DATE = GETUTCDATE();
	DECLARE @CoachId INT;

	
	Set @StartDate = [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (@TimeZoneIdentifier, @StartDate )
	Set @EndDate = [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (@TimeZoneIdentifier, @EndDate )

	/*	
	-- If @StartDate and @EndDate is null, then select @EndDate as current date and start date as 7 days before @EndDate
	IF @EndDate IS NULL
		Set @EndDate = DATEADD(SS,-1,GETUTCDATE() + 1) --GETUTCDATE() + 1 - (1/(3600*24) )
	IF @StartDate IS NULL	
		Set @StartDate = DATEADD(DY,-7,@EndDate)
	*/
	
	-- CREATING Temporary Table
	CREATE TABLE #TBL_SurveyEvent
			(  EventMetaId BIGINT,OrganizationId INT , OwnerUserID INT 
			,EventStatusId INT, EventTitle VARCHAR(100), StartDate DATETIME, EndDate DATETIME
			,IsActive BIT, AllowAddEdit BIT, SurveyId INT, SurveyName VARCHAR(100), SurveyCode VARCHAR(30));

	-- FOR COACH
	IF ISNULL(@OrganizationId,0) <> 0  AND ISNULL(@UserId,0) <> 0 
	BEGIN
		IF EXISTS (SELECT 1 FROM [dbo].[OrganizationCoach] OC WITH (NOLOCK)
					WHERE OC.OrganizationId = @OrganizationId
					AND OC.UserId = @UserId
					AND OC.DeletedDate IS NULL)
		BEGIN
				
			INSERT INTO #TBL_SurveyEvent
			(  EventMetaId,OrganizationId, OwnerUserID, EventStatusId, EventTitle, StartDate, EndDate,  IsActive, AllowAddEdit, SurveyId, SurveyName,SurveyCode)
			SELECT
				ISNULL(E.[EventMetaId],0) AS EventMetaId
				,ISNULL(E.[OwnerOrganizationId],0) AS OrganizationId
				,ISNULL(E.[OwnerUserID],0) AS OwnerUserID
				,ISNULL(E.[EventStatusId],0) AS EventStatusId
				,ISNULL(E.[EventTitle],'') AS EventTitle
				,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[StartDate] ) AS StartDate
				,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[EndDate] ) AS EndDate
				,CAST(ISNULL(E.[IsActive],1) AS BIT) AS IsActive
				, [dbo].[Fn.AllowEventEdit](E.EventMetaId, @UserId) AS AllowAddEdit
				,ISNULL(E.[SurveyId], 0) AS SurveyId
				,ISNULL(S.[SurveyName],'') AS SurveyName
				,ISNULL(S.SurveyCode, 1) AS SurveyCode
			FROM 
				[dbo].[EventMeta] E  WITH(NOLOCK)
			INNER JOIN
				[dbo].[Survey] S WITH (NOLOCK)
				ON E.SurveyId = S.SurveyId
			WHERE 
				(ISNULL(@EventMetaId,0) = 0 OR E.EventMetaId = @EventMetaId)
				AND  E.OwnerOrganizationId = (CASE WHEN ISNULL(@OrganizationId,0) = 0 THEN E.OwnerOrganizationId ELSE @OrganizationId END)
				AND ISNULL(E.SeasonId,0) = (CASE WHEN ISNULL(@SeasonId,0) = 0 THEN ISNULL(E.SeasonId,0) ELSE @SeasonId END)
				/*AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate)
						AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR ISNULL(E.RecurrenceRule,'') <> '' )*/
				AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
				AND (E.DeletedDate IS NULL)	
				AND S.DeletedDate IS NULL
			
		END;
	END;
	ELSE IF ISNULL(@OrganizationId,0) = 0  AND ISNULL(@UserId,0) <> 0 
	BEGIN
		INSERT INTO #TBL_SurveyEvent
		(  EventMetaId,OrganizationId, OwnerUserID, EventStatusId, EventTitle, StartDate, EndDate
		,  IsActive, AllowAddEdit, SurveyId, SurveyName,SurveyCode)
		SELECT
			ISNULL(E.[EventMetaId],0) AS EventMetaId
			,ISNULL(E.[OwnerOrganizationId],0) AS OrganizationId
			,ISNULL(E.[OwnerUserID],0) AS OwnerUserID
			,ISNULL(E.[EventStatusId],0) AS EventStatusId
			,ISNULL(E.[EventTitle],'') AS EventTitle
			,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[StartDate] ) AS StartDate
			,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[EndDate] ) AS EndDate
			,CAST(ISNULL(E.[IsActive],1) AS BIT) AS IsActive
			, [dbo].[Fn.AllowEventEdit](E.EventMetaId, @UserId) AS AllowAddEdit
			,ISNULL(E.[SurveyId], 0) AS SurveyId
			,ISNULL(S.[SurveyName],'') AS SurveyName
			,ISNULL(S.SurveyCode, 1) AS SurveyCode
		FROM 
			[dbo].[EventMeta] E  WITH(NOLOCK)
		INNER JOIN
			[dbo].[Survey] S WITH (NOLOCK)
			ON E.SurveyId = S.SurveyId
		INNER JOIN
			[dbo].[UserSurvey] US WITH (NOLOCK)
			ON US.SurveyId = E.SurveyId
			AND US.EventMetaId = E.EventMetaId
		WHERE 
			(ISNULL(@EventMetaId,0) = 0 OR E.EventMetaId = @EventMetaId)
			AND US.UserId = @UserId
			AND  E.OwnerOrganizationId = (CASE WHEN ISNULL(@OrganizationId,0) = 0 THEN E.OwnerOrganizationId ELSE @OrganizationId END)
			AND ISNULL(E.SeasonId,0) = (CASE WHEN ISNULL(@SeasonId,0) = 0 THEN ISNULL(E.SeasonId,0) ELSE @SeasonId END)
			/*AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate)
					AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR ISNULL(E.RecurrenceRule,'') <> '' )*/
			AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
			AND (E.DeletedDate IS NULL)	
			AND S.DeletedDate IS NULL
			AND US.DeletedDate IS NULL
	
	END;
		

	--==========
	SELECT * INTO #TBL_SurveyEvent1 FROM #TBL_SurveyEvent WHERE 1 = 0;
	
	ALTER TABLE #TBL_SurveyEvent1 ADD RowNumber INT ;
	
	
	DECLARE @SQL NVARCHAR(MAX) = N'INSERT INTO #TBL_SurveyEvent1(RowNumber, EventMetaId, OrganizationId, OwnerUserId, EventStatusId
											,EventTitle,
											StartDate, EndDate, IsActive, AllowAddEdit, SurveyId, SurveyName, SurveyCode)
									SELECT (ROW_NUMBER() OVER( ORDER BY '
										+ (CASE WHEN ISNULL(@Field,'') = '' THEN 'EventMetaId' ELSE @Field END) + ' '+
										(CASE WHEN ISNULL(@Dir,'') = '' THEN 'ASC' ELSE @Dir END) +
										')) AS RowNumber, EventMetaId, OrganizationId, OwnerUserId, EventStatusId,EventTitle,
											StartDate, EndDate, IsActive, AllowAddEdit, SurveyId, SurveyName, SurveyCode
									FROM #TBL_SurveyEvent '
									

	--print @sql
									
	EXECUTE sp_executeSQL      -- Dynamic T-SQL
            @SQL	

	
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #TBL_SurveyEvent;
	
	
	--PAGINATION AS PER GIVEN PARAMETER
	SELECT * FROM #TBL_SurveyEvent1
	WHERE (@ShowAll= 1 OR (RowNumber > ((@PageNumber - 1) * @PageSize))) 
		AND (@ShowAll = 1 OR ( RowNumber <= (@PageNumber * @PageSize)));

	IF (ISNULL(@ShowAll,0) <> 1)
	BEGIN
		 SELECT
			 @PageNumber AS PageNumber
			 ,@PageSize AS PageSize
			 ,@TotalRecords AS TotalRecords
			 ,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END

	DROP TABLE #TBL_SurveyEvent;
	DROP TABLE #TBL_SurveyEvent1;
		 
END
