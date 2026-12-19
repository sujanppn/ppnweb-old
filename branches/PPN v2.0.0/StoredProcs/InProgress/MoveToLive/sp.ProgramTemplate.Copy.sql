
/*
Created By: Manoj Kumar Shrestha
Created On: 11-Sep-2018
Desc: Copy Program Template from One Organization to Another Organization but both have same default sports 

DECLARE @MsgType VARCHAR(10) = '', @MsgText VARCHAR(100) = ''

EXEC [dbo].[sp.ProgramTemplate.Copy]
	@PBTemplateIds =''
	,@FromOrganizationId = 2
	,@ToOrganizationId	= 10
	,@RequestingUserId = 385
	,@MsgType = @MsgType OUTPUT
	,@MsgText = @MsgText OUTPUT

SELECT @MsgType, @MsgText

*/
/*
Updated By: 
Updated On: 
Desc: 
*/

ALTER PROC [dbo].[sp.ProgramTemplate.Copy]
(
	@PBTemplateIds VARCHAR(MAX)=''
	,@FromOrganizationId INT
	,@ToOrganizationId	INT
	,@RequestingUserId INT
	,@MsgType VARCHAR(10) = NULL OUTPUT
	,@MsgText VARCHAR(100) = NULL OUTPUT
)
AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @CurDate DATETIME = GETUTCDATE(),@FromDefaultSportsId INT, @ToDefaultSportsId INT;
	
	--===
	IF @FromOrganizationId IS NULL OR @FromOrganizationId = ''
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Please select the source Organization.'
		RETURN;
	END;
	
	--===
	IF @ToOrganizationId IS NULL OR @ToOrganizationId = ''
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Please select the destination Organization.'
		RETURN;
	END;
	
	SELECT @FromDefaultSportsId = DefaultSportsId
	FROM
		OrganizationInfo 
	WHERE
		OrganizationId = @FromOrganizationId;
		
	SELECT @ToDefaultSportsId = DefaultSportsId
	FROM
		OrganizationInfo 
	WHERE
		OrganizationId = @ToOrganizationId;
		
	IF @FromDefaultSportsId = @ToDefaultSportsId
	BEGIN
	
		--==== get multiple pbtemplateIds in tabular form
		--=== only Security Type 'Organization' of the FromOrganizationId is selected
		SELECT 
			items AS PBTemplateId
		INTO #TmpPBTemplateIds
		FROM [dbo].[SplitBy](@PBTemplateIds,',') a
		INNER JOIN
			PBTemplate PT
			ON PT.PBTemplateId = a.Items
		WHERE
			PT.OrganizationId = @FromOrganizationId
			AND PT.SecurityType = 'OR';
			
		IF NOT EXISTS (SELECT 1 FROM #TmpPBTemplateIds)
		BEGIN
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Please select the program template.'
			RETURN;
		END;
		
		-- copy pbtemplate
		INSERT INTO PBTemplate(PBTemplateName, Description, ProgramTypeId, PBSkillLevelId, PBTemplateCategoryId, MinimumAge, SecurityType, Price, CanMakeCopy
		  , Notes, OrganizationId, IsPublished, UseScore, CreatedBy, CreatedDate,CopiedFromId)
		SELECT PBTemplateName, Description, ProgramTypeId, PBSkillLevelId, PBTemplateCategoryId, MinimumAge, SecurityType, Price, CanMakeCopy, Notes
		, @ToOrganizationId, IsPublished, UseScore, @RequestingUserId, @CurDate,PBTemplateId
		FROM PBTemplate
		WHERE
			PBTemplateId IN (SELECT PBTemplateId FROM #TmpPBTemplateIds)
			
		--Set @NewPBTemplateId = (SELECT TOP 1 Id FROM @TblPBTemplateId ORDER BY Id DESC);
		
		--=== COPY PBTemplateSports
		INSERT INTO PBTemplateSports(PBTemplateId, SportsId, CreatedBy, CreatedDate)
		SELECT (SELECT TOP 1 PBTemplateId FROM PBTemplate WHERE CopiedFromId = PS.PBTemplateId Order By CreatedDate DESC), SportsId,@RequestingUserId, @CurDate
		FROM 
			PBTemplateSports PS
		WHERE
			PBTemplateId IN (SELECT PBTemplateId FROM #TmpPBTemplateIds);
			
		--=== COPY PBTemplateAgeGroup	
		INSERT INTO PBTemplateAgeGroup(PBTemplateId, AgeGroupId, CreatedBy, CreatedDate)
		SELECT (SELECT TOP 1 PBTemplateId FROM PBTemplate WHERE CopiedFromId = PG.PBTemplateId Order By CreatedDate DESC)
		, AgeGroupId, @RequestingUserId, @CurDate
		FROM 
			PBTemplateAgeGroup PG
		WHERE
			PBTemplateId IN (SELECT PBTemplateId FROM #TmpPBTemplateIds);
		
		--=== COPY PBTemplateActivityGroup		
		INSERT INTO PBTemplateActivityGroup(PBTemplateId, ActivityGroupId,DisplayOrder, Duration, ActivityCount
			, SituationCount, CreatedBy, CreatedDate,CopiedFromId)
		SELECT (SELECT TOP 1 PT.PBTemplateId FROM PBTemplate AS PT WHERE PT.CopiedFromId = PG.PBTemplateId Order By PT.CreatedDate DESC)
		, PG.ActivityGroupId,PG.DisplayOrder, PG.Duration, PG.ActivityCount
		, PG.SituationCount, @RequestingUserId, @CurDate, PG.PBTemplateActivityGroupId
		FROM 
			PBTemplateActivityGroup PG
		WHERE
			PG.PBTemplateId IN (SELECT PBTemplateId FROM #TmpPBTemplateIds);
		
		--=== COPY PBTemplateActivitySection
		INSERT INTO PBTemplateActivitySection
		(PBTemplateActivityGroupId, SectionName, DisplayOrder, CreatedBy, CreatedDate,CopiedFromId)
		SELECT (SELECT TOP 1 PG1.PBTemplateActivityGroupId FROM PBTemplateActivityGroup PG1 
					WHERE PG1.CopiedFromId = PS.PBTemplateActivityGroupId Order By PG1.CreatedDate DESC )
		, PS.SectionName, PS.DisplayOrder, @RequestingUserId, @CurDate,PS.PBTemplateActivitySectionId
		FROM
			PBTemplateActivitySection PS
		INNER JOIN
			PBTemplateActivityGroup PG
			ON PG.PBTemplateActivityGroupId = PS.PBTemplateActivityGroupId
		INNER JOIN
			PBTemplate PT
			ON PT.PBTemplateId = PG.PBTemplateId
		WHERE
			PT.PBTemplateId IN (SELECT PBTemplateId FROM #TmpPBTemplateIds)
			AND PS.DeletedDate IS NULL
			AND PG.DeletedDate IS NULL
			AND PT.DeletedDate IS NULL;
			
		--=== COPY PBTemplateActivity
		INSERT INTO PBTemplateActivity (PBActivityId, IsEvaluationRequired, IsAccuracyRequired, UseSet, TotalSets, TotalReps, Tempo, DisplayOrder,
			Duration, CreatedBy, CreatedDate, PBTemplateActivitySectionId, AllowMultiRepsMeasurement, CopiedFromId)
		SELECT PA.PBActivityId, PA.IsEvaluationRequired, PA.IsAccuracyRequired, PA.UseSet, PA.TotalSets, PA.TotalReps, PA.Tempo, PA.DisplayOrder,
			PA.Duration, @RequestingUserId, @CurDate
			, (SELECT TOP 1 PS1.PBTemplateActivitySectionId FROM PBTemplateActivitySection PS1 
				WHERE PS1.CopiedFromId = PA.PBTemplateActivitySectionId Order By PS1.CreatedDate DESC)
			, PA.AllowMultiRepsMeasurement, PA.PBTemplateActivityId
		FROM
			PBTemplateActivity PA
		INNER JOIN
			PBTemplateActivitySection PS
			ON PS.PBTemplateActivitySectionId = PA.PBTemplateActivitySectionId
		INNER JOIN
			PBTemplateActivityGroup PG
			ON PG.PBTemplateActivityGroupId = PS.PBTemplateActivityGroupId
		INNER JOIN
			PBTemplate PT
			ON PT.PBTemplateId = PG.PBTemplateId
		WHERE
			PT.PBTemplateId IN (SELECT PBTemplateId FROM #TmpPBTemplateIds)
			AND PA.DeletedDate IS NULL
			AND PS.DeletedDate IS NULL
			AND PG.DeletedDate IS NULL
			AND PT.DeletedDate IS NULL;
			
		SET @MsgType = 'OK'
		SET @MsgText = 'OK'
	END;
	ELSE
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Organization with different Sports is not allowed.'
		RETURN;
	END;
	
END;