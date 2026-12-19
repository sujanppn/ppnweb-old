/*THIS PROCEDURE IS USED TO GET PLAYER ALL EVALUATION RESULT FOR PERFORMANCE CENTER
@Created By: Manoj Kumar Shrestha
Created Date: 05-Oct-2015
Test: 

Declare @MsgType VARCHAR(20), @MsgText  VARCHAR(300)
EXEC [dbo].[PB.PlayerAllEvaluation.Get]
	@UserId = 335
	,@OrganizationId = 0
	,@SportsId = 1
	,@RequestingUserId = 3
	,@StartDate  = '2018-01-30 19:45:00'
	,@EndDate  = NULL
	,@SearchText	 = 'Program'
	,@TimeZone = 'Nepal Standard Time'
	,@IsOffered = 0
	,@Field 	=''
	,@Dir		 =''
	,@PageNumber  = 1
	,@ShowDeleted  = 0
	,@PageSize  = 1
	,@ShowAll  = 1
	,@MsgType = @MsgType OUTPUT
	,@MsgText = @MsgText OUTPUT
SELECT @MsgType, @MsgText
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[PB.PlayerAllEvaluation.Get]
(
	@UserId		INT
	,@OrganizationId 	INT
	,@StartDate DATETIME = NULL
	,@EndDate DATETIME = NULL
	,@SearchText	VARCHAR(100) = ''
	,@SportsId 	INT
	,@RequestingUserId INT = NULL
	,@TimeZone VARCHAR (100) = 'Central Standard Time'
	,@IsOffered BIT = 0
	,@Field 	VARCHAR(40)=''
	,@Dir		VARCHAR(5) =''
	,@PageNumber INT = 1
	,@ShowDeleted SMALLINT = 0
	,@PageSize INT = 1
	,@ShowAll INT = 1
	,@MsgType	VARCHAR(20) OUTPUT
	,@MsgText	VARCHAR(300) OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @TotalRecords INT, @CoachId INT;
	
	-- IF REQUESTING USER IS UNKNOWN
	IF ISNULL(@RequestingUserId,0) = 0 
	BEGIN
		SET @MsgType = 'ERROR';
		SET @MsgText = 'Requesting User is unknown'
		RETURN;
	END;

	DECLARE @RootUrl VARCHAR(30) = (SELECT Value from ServerSetting WHERE Name = 'RootUrl');
	
	-- UNAUTHORIZED USER TRIES TO CHECK DATA
	/*IF ISNULL(@OrganizationId,0)=0 AND @UserId <> @RequestingUserId
	BEGIN
		SET @MsgType = 'ERROR';
		SET @MsgText = 'Unauthorized user'
		RETURN;		
	END;*/
	
	/*IF ISNULL(@OrganizationId,0) <> 0
	BEGIN
		--IF REQUESTING USER IS ORGANIZATION COACH
		IF NOT EXISTS(SELECT 1
					FROM 
						[dbo].[OrganizationCoach] OC WITH (NOLOCK)
					LEFT JOIN
						VWTerminatedUser VTU
						ON OC.OrganizationId = VTU.OrganizationId
						AND OC.UserId = VTU.UserId
					WHERE
						OC.OrganizationId = @OrganizationId
						AND OC.UserId = @RequestingUserId
						AND VTU.OrgUserStatusId IS NULL
						AND OC.DeletedDate IS NULL)
		BEGIN
			SET @MsgType = 'ERROR';
			SET @MsgText = 'Unauthorized user'
			RETURN;
		END;
	END;*/
	
	SET @TimeZone = [TSqlToolbox].[DateTimeUtil].[Fn.CheckTimeZone](@TimeZone);
	--====== selecting sports type if @sportsid is null
	IF ISNULL(@SportsId,0) = 0
	BEGIN
		SELECT @SportsId = DefaultSportsId 
		FROM [dbo].[OrganizationInfo] WITH (NOLOCK)
		WHERE
			OrganizationId = @OrganizationId;
	END;
	SET @EndDate = ISNULL(@EndDate, [TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZone,CAST(@StartDate AS DATETIME)));
	SET @EndDate = DATEADD(day, 1, @EndDate); 

	-- GET LATEST TRYOUT FOR WHICH EVALUATION POINT IS ALREADY INSERTED
	--DECLARE  @tryoutId INT
	Select 
		--(ROW_NUMBER() OVER(ORDER BY (case when @Field = 'EventTitle' THEN EM.EventTitle ELSE cast(EM.StartDate as varchar(20)) END) DESC))  AS RowNumber
		T.TryoutId
		, T.EventMetaId
		,VL.LocationName AS EventLocation
		,ISNULL(T.TotalScore, 0) AS TotalScore
		,ISNULL(T.AverageScore, 0) AS AverageScore
	INTO #Tbl_Tryout 
	from 
		UserInfo UI
	INNER JOIN
		Tryouts T 
		ON UI.UserId = T.UserId
	INNER JOIN
		EventMeta EM 
		ON EM.EventMetaId = T.EventMetaId
	INNER JOIN
		[dbo].[OrganizationInfo] OI WITH (NOLOCK)
		ON EM.OwnerOrganizationid = OI.OrganizationId
	INNER JOIN
		EventStatus ES 
		ON ES.EventStatusId = EM.EventStatusId
	INNER JOIN
		(SELECT DISTINCT TryoutId FROM PlayerActivityMeasurement WITH (NOLOCK)
			WHERE DeletedDate IS NULL) PAA 
		ON PAA.TryoutId = T.TryoutId
	LEFT JOIN
		VWEventLocation VL
		ON EM.EventMetaId = VL.EventMetaId
	LEFT JOIN
		TryoutContract TC 
		ON TC.TryoutId = T.TryoutId 
		AND TC.DeletedDate IS NULL
	LEFT JOIN
		ContractStatus CS 
		ON TC.ContractStatusId = CS.StatusId 
		AND CS.DeletedDate IS NULL 
	WHERE UI.UserId = @UserId
	AND OI.DefaultSportsId = @SportsId
	AND ES.LookUpName != 'cancelled'
	AND (ISNULL(@IsOffered, 0) = 0 OR (CS.StatusName = 'Offer' AND CS.UseFor = 'evaluation'))
	AND OI.OrganizationId = (CASE WHEN ISNULL(@OrganizationId,0) = 0 THEN OI.OrganizationId ELSE @OrganizationId END)
	AND T.DeletedDate IS NULL
	AND EM.DeletedDate IS NULL
	--AND PAA.DeletedDate IS NULL
	AND UI.DeletedDate IS NULL
	--AND EM.OwnerOrganizationId = (CASE WHEN ISNULL(@OrganizationId,0) = 0 THEN EM.OwnerOrganizationId ELSE @OrganizationId END)	
	AND [TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZone,CAST(EM.StartDate AS DATETIME) )  
		BETWEEN (CASE WHEN @StartDate IS NULL THEN  [TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZone,CAST(EM.StartDate AS DATETIME) ) ELSE @StartDate END )
		AND (CASE WHEN @EndDate IS NULL THEN [TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZone,CAST(EM.StartDate AS DATETIME) ) ELSE @EndDate END)
	AND (EM.EventTitle LIKE '%'+@SearchText+'%')
	--ORDER BY EM.StartDate DESC
	
	
	--select * from #Tbl_Tryout

	SET @TimeZone = [TSqlToolbox].[DateTimeUtil].[Fn.CheckTimeZone](@TimeZone);
--GET EVALUATION AVERAGES FOR EACH ACTIVITY GROUP
/*DECLARE @JsonResult VARCHAR(MAX) = '['
SELECT 		
	@JsonResult  +=  ISNULL(SUBSTRING(
		(SELECT ',' 
					+ '{"Id":"' + CAST(PTA.ActivityGroupId AS VARCHAR(15)) + '",' 
					+ '"Name":"' +  AG.ActivityGroupName + '",' 
					+ '"Value":' + '"' + CAST(CAST(ROUND (AVG( CAST (PAA.EvaluationPoint AS DECIMAL (8,2))), 2) AS float) AS VARCHAR(20)) + '" }'
		from 
			PlayerActivityAccuracy PAA 
		INNER JOIN 
			#Tbl_Tryout T
			ON PAA.TyryoutId = T.TryoutId
		ProgramTemplateActivity PTA ON PTA.ProgramTemplateActivityId = PAA.ProgramTemplateActivityId 
			LEFT JOIN
		ActivityGroup AG ON PTA.ActivityGroupId = AG.ActivityGroupId AND AG.DeletedDate IS NULL
		where PTA.DeletedDate IS NULL
			AND PAA.DeletedDate IS NULL
			AND PAA.EvaluationPoint != 0
			AND PAA.EvaluationPoint IS NOT NULL
		Group by PTA.ProgramTemplateId, PTA.ActivityGroupId, AG.ActivityGroupName
		FOR XML PATH('')),2,200000),'');
	SET @JsonResult += ']';*/


	Select 
		T.EventMetaId AS EventMetaId
		,T.TryoutId as TryoutId
		,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZone,EM.[StartDate] ) AS StartDate
		,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (EM.EventTimeZone,EM.[StartDate]) AS StartDateWithTimeZone
		,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZone,TC.[ContractChangedDate]) AS OfferedDate
		,EM.EventTitle AS EventTitle
		,OI.OrganizationId AS OrganizationId
		,OI.OrganizationName AS OrgName
		,CASE WHEN ISNULL(OI.ProfilePhoto, '') = '' THEN @RootUrl + OI.ProfilePhoto ELSE '' END AS OrgLogo
		,T.EventLocation
		,ISNULL(A.City,'') AS OrgCity
		,ISNULL(SP.StateName, '') AS OrgState
		,'['+ ISNULL((SELECT STUFF((SELECT ',' 
						+ '{"Id":"' + CAST(PAG.ActivityGroupId AS VARCHAR(15)) + '",' 
						+ '"Name":"' +  AG.ActivityGroupName + '",' 
						+ '"Value":' + '"' + 
						/*CASE WHEN CAST(CAST(ROUND (AVG( CAST (ISNULL(PAM.EvaluationPoint,0) AS DECIMAL (8,2))), 2) AS float) AS VARCHAR(20))='0'
						                     THEN ' ' 
											 ELSE
											 CAST(CAST(ROUND (AVG( CAST (ISNULL(PAM.EvaluationPoint,0) AS DECIMAL (8,2))), 2) AS float) AS VARCHAR(20)) END*/
							CAST(CAST((CAST(ISNULL(SUM(PAM.EvaluationPoint),0) AS DECIMAL (8,2))/ 
							CAST((CASE WHEN COUNT(PAM.EvaluationPoint)= 0 THEN 1 ELSE COUNT(PAM.EvaluationPoint) END) AS DECIMAL (8,2) )) AS DECIMAL (8,2))
							 AS VARCHAR(20))
						 + '" }'
			from 
				PlayerActivityMeasurement PAM 
			INNER JOIN 
				PBTemplateActivity PTA 
				ON PTA.PBTemplateActivityId = PAM.PBTemplateActivityId
			INNER JOIN
				PBTemplateActivitySection PBTAS ON 
				PBTAS.PBTemplateActivitySectionId = PTA.PBTemplateActivitySectionId
			INNER JOIN
				PBTemplateActivityGroup PAG WITH (NOLOCK)
				ON PBTAS.PBTemplateActivityGroupId = PAG.PBTemplateActivityGroupId
			LEFT JOIN
				ActivityGroup AG ON PAG.ActivityGroupId = AG.ActivityGroupId AND AG.DeletedDate IS NULL
			where 
				PAM.TryoutId = T.TryoutId
				--AND PAM.EvaluationPoint > 0  -- In tryout Evaluation point is not used
				AND PTA.DeletedDate IS NULL
				AND PBTAS.DeletedDate IS NULL
				AND PAM.DeletedDate IS NULL
				AND PAG.DeletedDate IS NULL
				--AND PAA.EvaluationPoint != 0
				--AND PAA.EvaluationPoint IS NOT NULL
			Group by PAG.PBTemplateId, PAG.ActivityGroupId, AG.ActivityGroupName
			FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),1,1,'')),'') + ']' AS EvaluationAverage
		,CASE WHEN ISNULL(T.TotalScore, 0) = 0 THEN NULL ELSE T.TotalScore END AS TotalScore
		,CASE WHEN ISNULL(T.AverageScore, 0) = 0 THEN NULL ELSE T.AverageScore END AS AverageScore
	INTO #Tbl_Tryout2
	 from #Tbl_Tryout T 
			JOIN
		EventMeta EM ON T.EventMetaId = EM.EventMetaId
			JOIN
		OrganizationInfo OI ON OI.OrganizationId = EM.OwnerOrganizationId
			LEFT JOIN
		TryoutContract TC ON T.TryoutId = TC.TryoutId AND TC.DeletedDate IS NULL
			LEFT JOIN
		Address A ON OI.OrganizationId = A.OrganizationId AND A.AddressType IS NULL AND A.DeletedDate IS NULL
			LEFT JOIN
		StateProvince SP ON A.StateId = SP.StateId AND SP.DeletedDate IS NULL
		WHERE EM.DeletedDate IS NULL
		AND OI.DeletedDate IS NULL
		--AND ISNULL(T.AverageScore, 0) <> 0
		--AND	(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
		--AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
		--ORDER BY RowNumber
		
	-- ADDED FOR SORTING PURPOSE ONLY ======
	SELECT * INTO #Tbl_Tryout3 FROM #Tbl_Tryout2 WHERE 1 = 0;
		
	ALTER TABLE #Tbl_Tryout3 ADD RowNumber INT IDENTITY;	
	
	DECLARE @SQL NVARCHAR(MAX) = N'INSERT INTO #Tbl_Tryout3
									SELECT * FROM #Tbl_Tryout2 ORDER BY  '
									+ (CASE WHEN ISNULL(@Field,'') = '' THEN 'StartDate' ELSE @Field END) + ' '+
									(CASE WHEN ISNULL(@Dir,'') = '' AND ISNULL(@Field,'') = '' THEN 'DESC'
										 WHEN ISNULL(@Dir,'') = '' AND ISNULL(@Field,'') <> '' THEN 'ASC' ELSE @Dir END) 
									
	EXECUTE sp_executeSQL      -- Dynamic T-SQL
            @SQL	
	-- ADDED FOR SORTING PURPOSE ONLY ====== END
	
	
	SELECT * FROM #Tbl_Tryout3
	WHERE 
		(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
		AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize));

	
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #Tbl_Tryout3 ;
	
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
	
	DROP TABLE #Tbl_Tryout3;	
	DROP TABLE #Tbl_Tryout2;
	DROP TABLE #Tbl_Tryout;

END
