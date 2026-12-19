



/*THIS PROCEDURE IS USED TO GET PLAYER ALL EVALUATION RESULT FOR PERFORMANCE CENTER
@Created By: Manoj Kumar Shrestha
Created Date: 05-Oct-2015
Test: 

EXEC [dbo].[PB.PlayerAllEvaluation.Get]
	@UserId = 318
	,@OrganizationId = 2
	,@RequestingUserId = NULL
	,@TimeZone = 'Nepal Standard Time'
	,@IsOffered = 0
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

ALTER PROCEDURE [dbo].[PB.PlayerAllEvaluation.Get]
(
	@UserId		INT
	,@OrganizationId 	INT
	,@RequestingUserId INT = NULL
	,@TimeZone VARCHAR (100) = 'Central Standard Time'
	,@IsOffered BIT = 0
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
	
	-- UNAUTHORIZED USER TRIES TO CHECK DATA
	IF ISNULL(@OrganizationId,0)=0 AND @UserId <> @RequestingUserId
	BEGIN
		SET @MsgType = 'ERROR';
		SET @MsgText = 'Unauthorized user'
		RETURN;		
	END;
	
	IF ISNULL(@OrganizationId,0) <> 0
	BEGIN
		--IF REQUESTING USER IS ORGANIZATION COACH
		IF NOT EXISTS(SELECT 1
					FROM 
						[dbo].[OrganizationCoach] WITH (NOLOCK)
					WHERE
						OrganizationId = @OrganizationId
						AND UserId = @RequestingUserId
						AND ISNULL(ContractStatusId,0) NOT IN (SELECT StatusId FROM [dbo].[ContractStatus] WITH (NOLOCK)
													WHERE LookupName = 'releasedUserStatus' AND DeletedDate IS NULL)
						AND DeletedDate IS NULL)
		BEGIN
			SET @MsgType = 'ERROR';
			SET @MsgText = 'Unauthorized user'
			RETURN;
		END;
	END;
	

	-- GET LATEST TRYOUT FOR WHICH EVALUATION POINT IS ALREADY INSERTED
	--DECLARE  @tryoutId INT
	Select 
		(ROW_NUMBER() OVER(ORDER BY EM.StartDate DESC))  AS RowNumber
		,T.TryoutId
		, T.EventMetaId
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
		EventStatus ES 
		ON ES.EventStatusId = EM.EventStatusId
	INNER JOIN
		(SELECT DISTINCT TryoutId FROM PlayerActivityAccuracy WITH (NOLOCK)
			WHERE DeletedDate IS NULL) PAA 
		ON PAA.TryoutId = T.TryoutId
	LEFT JOIN
		TryoutContract TC 
		ON TC.TryoutId = T.TryoutId 
		AND TC.DeletedDate IS NULL
	LEFT JOIN
		ContractStatus CS 
		ON TC.ContractStatusId = CS.StatusId 
		AND CS.DeletedDate IS NULL 
	WHERE UI.DeletedDate IS NULL
	AND T.DeletedDate IS NULL
	AND EM.DeletedDate IS NULL
	--AND PAA.DeletedDate IS NULL
	AND UI.UserId = @UserId
	AND EM.OwnerOrganizationId = (CASE WHEN ISNULL(@OrganizationId,0) = 0 THEN EM.OwnerOrganizationId ELSE @OrganizationId END)
	AND ES.LookUpName != 'cancelled'
	AND (ISNULL(@IsOffered, 0) = 0 OR (CS.StatusName = 'Offer' AND CS.UseFor = 'evaluation'))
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
		T.TryoutId as TryoutId
		,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZone,EM.[StartDate] ) AS StartDate
		,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZone,TC.[ContractChangedDate]) AS OfferedDate
		,EM.EventTitle AS EventTitle
		,OI.OrganizationName AS OrgName
		,ISNULL(A.City,'') AS OrgCity
		,ISNULL(SP.StateName, '') AS OrgState
		,'['+ ISNULL((SELECT STUFF((SELECT ',' 
						+ '{"Id":"' + CAST(PAG.ActivityGroupId AS VARCHAR(15)) + '",' 
						+ '"Name":"' +  AG.ActivityGroupName + '",' 
						+ '"Value":' + '"' + CAST(CAST(ROUND (AVG( CAST (PAA.EvaluationPoint AS DECIMAL (8,2))), 2) AS float) AS VARCHAR(20)) + '" }'
			from 
				PlayerActivityAccuracy PAA 
			INNER JOIN 
				PBTemplateActivity PTA 
				ON PTA.PBTemplateActivityId = PAA.PBTemplateActivityId 
			INNER JOIN
				PBTemplateActivityGroup PAG WITH (NOLOCK)
				ON PTA.PBTemplateActivityGroupId = PAG.PBTemplateActivityGroupId
			LEFT JOIN
				ActivityGroup AG ON PAG.ActivityGroupId = AG.ActivityGroupId AND AG.DeletedDate IS NULL
			where 
				PAA.TryoutId = T.TryoutId
				AND PTA.DeletedDate IS NULL
				AND PAA.DeletedDate IS NULL
				AND PAG.DeletedDate IS NULL
				AND PAA.EvaluationPoint != 0
				AND PAA.EvaluationPoint IS NOT NULL
			Group by PAG.PBTemplateId, PAG.ActivityGroupId, AG.ActivityGroupName
			FOR XML PATH('')),1,1,'')),'') + ']' AS EvaluationAverage
		,ISNULL(T.TotalScore, 0) AS TotalScore
		,ISNULL(T.AverageScore, 0) AS AverageScore
	 from #Tbl_Tryout T 
			JOIN
		EventMeta EM ON T.EventMetaId = EM.EventMetaId
			JOIN
		OrganizationInfo OI ON OI.OrganizationId = EM.OwnerOrganizationId
			LEFT JOIN
		TryoutContract TC ON T.TryoutId = TC.TryoutId AND TC.DeletedDate IS NULL
			LEFT JOIN
		Address A ON OI.OrganizationId = A.OrganizationId AND A.DeletedDate IS NULL
			LEFT JOIN
		StateProvince SP ON A.StateId = SP.StateId AND SP.DeletedDate IS NULL
		WHERE EM.DeletedDate IS NULL
		AND OI.DeletedDate IS NULL
		AND ISNULL(T.AverageScore, 0) <> 0
		AND	(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
		AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	
	
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #Tbl_Tryout
	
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

END
