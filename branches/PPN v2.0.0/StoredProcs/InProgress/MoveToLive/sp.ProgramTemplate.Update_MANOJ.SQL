
/*
Created by:      Vivek Shrestha
Created Date:    10/6/2015
Desc:            To Insert/Update/Delete Data in ProgramTemplate
Test: 

Declare @ReturnPrimaryId VARCHAR(20), @MsgType VARCHAR(10), @MsgText VARCHAR(100)
EXEC [dbo].[sp.ProgramTemplate.Update]
	@ActionType = 'UPDATE'
	,@PBTemplateId = 285
	,@PBTemplateName = 'Program Test'
	,@Description = 'test'
	,@ProgramTypeId = 4
	,@PBTemplateCategoryId = 1
	,@PBSkillLevelId = 2
	,@MinimumAge = 10
	,@OrganizationId = 2
	,@SecurityType = 'OR'
	,@Price = 0
	,@CanMakeCopy  = 0
	,@SportsIds  = ''
	,@AgeGroupIds = '12'
	,@ActivityGroupXML = '<ArrayOfActivityGroup><ActivityGroup>
			 <TemplateActivityGroupId>607</TemplateActivityGroupId>
			 <ActivityGroupId>58</ActivityGroupId>
			 <Duration>3000</Duration>
			 <DisplayOrder>0</DisplayOrder>
			 <ActivityCount>3</ActivityCount>
			 <SituationCount>2</SituationCount>
			 <ArrayOfSituation><Situation><SituationId>717</SituationId>
				<SituationName>Section - 4</SituationName>
				<DisplayOrder>1</DisplayOrder>
				<ArrayOfActivity><Activity><PBTemplateActivityId></PBTemplateActivityId>
				<ActivityId>1293</ActivityId><ActivityDuration>0</ActivityDuration><IsEvaluationRequired>false</IsEvaluationRequired>
				<IsAccuracyRequired>false</IsAccuracyRequired><UseSet>false</UseSet><TotalSets>1</TotalSets><TotalReps>1</TotalReps>
				<AllowMultiRepsMeasurement>0</AllowMultiRepsMeasurement><Tempo /><DisplayOrder>0</DisplayOrder>
				</Activity>
				<Activity><PBTemplateActivityId></PBTemplateActivityId>
				<ActivityId>151</ActivityId><ActivityDuration>0</ActivityDuration><IsEvaluationRequired>false</IsEvaluationRequired>
				<IsAccuracyRequired>false</IsAccuracyRequired><UseSet>false</UseSet><TotalSets>1</TotalSets><TotalReps>1</TotalReps>
				<AllowMultiRepsMeasurement>0</AllowMultiRepsMeasurement><Tempo /><DisplayOrder>1</DisplayOrder>
				</Activity>
			
			</ArrayOfActivity>
			</Situation>
			</ArrayOfSituation></ActivityGroup></ArrayOfActivityGroup>'
	,@Notes = ''
	,@IsPublished = 1
	,@UseScore = 0
	,@RequestingUserId  = 3
	,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
	,@MsgType =	@MsgType OUTPUT
	,@MsgText =	@MsgText OUTPUT
Select @ReturnPrimaryId , @MsgType , @MsgText
*/

/*
Updated By: Manoj Kumar Shrestha
Change Log Date: 13-Dec-2015
Desc: Fields added in 'PBTemplateActivity' table (TotalSets, TotalReps, Tempo)

Updated By: Manoj Kumar Shrestha
Change Log Date: 29-Dec-2015
Desc: If Template is already used then inactivate the template instead of delete (on 'DELETE' ACTION TYPE)

Updated By: Manoj Kumar Shrestha
Change Log Date: 03-Jul-2017
Desc: Fields 'AllowMultiRepsMeasurement' is added in 'PBTemplateActivity' table
	Allowed to add new activity for used template.
*/

ALTER PROC [dbo].[sp.ProgramTemplate.Update_MANOJ]
(
	@ActionType VARCHAR(10)
	,@PBTemplateId INT
	,@PBTemplateName VARCHAR(200) = NULL
	,@Description varchar(max) = NULL
	,@ProgramTypeId INT = NULL
	,@PBSkillLevelId INT = NULL
	,@PBTemplateCategoryId INT = NULL
	,@MinimumAge int = NULL
	,@SecurityType char(2) = 'PR'
	,@Price MONEY = 0.0
	,@CanMakeCopy bit = 0
	,@SportsIds VARCHAR(200) = ''
	,@AgeGroupIds VARCHAR(200) = ''
	,@ActivityGroupXML XML = ''
	,@Notes VARCHAR(MAX) = NULL
	,@UseScore BIT = 1
	,@RequestingUserId INT
	,@OrganizationId INT = NULL
	,@IsPublished BIT = 0
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
)
AS
BEGIN
	IF (
		(@ActionType <> 'ADD')
		AND NOT EXISTS (SELECT 1 FROM [dbo].[PBTemplate] WHERE [PBTemplateId] = @PBTemplateId AND DeletedDate IS NULL)
	)
	BEGIN
		SET @ReturnPrimaryID = ''
		SET @MsgType='ERROR'
		SET @MsgText='Record does not exist.'
		RETURN;
	END

	DECLARE @CurrentDate DATETIME = GETUTCDATE()
	DECLARE @TblPBTemplateId AS TABLE (Id INT);
	IF (@ProgramTypeId = 0)
		Set @ProgramTypeId = NULL
	IF (@PBSkillLevelId = 0)
		Set @PBSkillLevelId = NULL
	IF (@PBTemplateCategoryId = 0)
		Set @PBTemplateCategoryId = NULL
	IF (@OrganizationId = 0)
		Set @OrganizationId = NULL

	IF (@ActionType <> 'DELETE') /* Add/Update Case */
	BEGIN
		IF (@ActionType = 'ADD') /* Add Case */
		BEGIN
			BEGIN TRY
				BEGIN Transaction SaveTemplate
				INSERT INTO PBTemplate(PBTemplateName, Description, ProgramTypeId, PBSkillLevelId, PBTemplateCategoryId, MinimumAge, SecurityType, Price, CanMakeCopy, Notes, OrganizationId, IsPublished, UseScore, CreatedBy, CreatedDate)
				OUTPUT inserted.PBTemplateId INTO @TblPBTemplateId
				VALUES
					(@PBTemplateName, @Description, @ProgramTypeId, @PBSkillLevelId, @PBTemplateCategoryId, @MinimumAge, @SecurityType, @Price, @CanMakeCopy, @Notes, @OrganizationId, @IsPublished,@UseScore, @RequestingUserId, @CurrentDate)

				Set @PBTemplateId = (SELECT TOP 1 Id FROM @TblPBTemplateId ORDER BY Id DESC);

				SELECT CAST(items AS INT) SportsId INTO #TMP_SportsArray from dbo.SplitBy(@SportsIds,',')
				INSERT INTO PBTemplateSports(PBTemplateId, SportsId, CreatedBy, CreatedDate)
				SELECT
					@PBTemplateId, PBTS.SportsId, @RequestingUserId, @CurrentDate from #TMP_SportsArray PBTS

				INSERT INTO PBTemplateAgeGroup(PBTemplateId, AgeGroupId, CreatedBy, CreatedDate)
				SELECT
					@PBTemplateId, CAST(items AS INT), @RequestingUserId, @CurrentDate from dbo.SplitBy(@AgeGroupIds,',')
				
				-- inserting xml data into table format
				--VALUES FOR Template Activity Group
				SELECT
					ROW_NUMBER() OVER(ORDER BY T.C.value('TemplateActivityGroupId[1]','INT')) AS RowId
					,T.C.value('TemplateActivityGroupId[1]','INT') AS TemplateActivityGroupId
					,T.C.value('DisplayOrder[1]','INT') AS ActivityGroupDisplayOrder
					,T.C.value('ActivityGroupId[1]','INT') AS ActivityGroupId
					,T.C.value('Duration[1]','INT') * 60 AS Duration
					,T.C.value('ActivityCount[1]','INT') AS ActivityCount
					,T.C.value('SituationCount[1]','INT') AS SituationCount
				INTO
					#Tmp_PBTemplateActivityGroups
				FROM
					@ActivityGroupXML.nodes('/ArrayOfActivityGroup/ActivityGroup') T(C)

				INSERT INTO PBTemplateActivityGroup(PBTemplateId, ActivityGroupId,DisplayOrder, Duration, ActivityCount, SituationCount, CreatedBy, CreatedDate)
				SELECT @PBTemplateId, ActivityGroupId, ActivityGroupDisplayOrder, Duration, ActivityCount, SituationCount, @RequestingUserId, @CurrentDate FROM #Tmp_PBTemplateActivityGroups
				
				SELECT
					ROW_NUMBER() OVER(ORDER BY T.C.value('DisplayOrder[1]','INT'),T.C.value('../../ActivityGroupId[1]','INT')) AS RowId
					,T.C.value('SituationId[1]','INT') AS SectionId
					, @PBTemplateId AS TemplateId
					,T.C.value('../../TemplateActivityGroupId[1]','INT') AS TemplateActivityGroupId
					,T.C.value('SituationName[1]','VARCHAR(200)') AS SituationName
					,T.C.value('../../ActivityGroupId[1]','INT') AS ActivityGroupId
					,T.C.value('DisplayOrder[1]','INT') AS DisplayOrder
				INTO
					#Tmp_PBTemplateActivitySection
				FROM
					@ActivityGroupXML.nodes('/ArrayOfActivityGroup/ActivityGroup/ArrayOfSituation/Situation') T(C)
				
				
				SELECT
					ROW_NUMBER() OVER(ORDER BY T.C.value('../../../../ActivityGroupId[1]','INT'),T.C.value('../../SituationName[1]','VARCHAR(200)') ,T.C.value('DisplayOrder[1]','INT')) AS RowId
					, @PBTemplateId AS TemplateId
					,T.C.value('../../../../TemplateActivityGroupId[1]','INT') AS TemplateActivityGroupId
					,T.C.value('../../../../ActivityGroupId[1]','INT') AS ActivityGroupId
					,T.C.value('../../SituationName[1]','VARCHAR(200)') AS SituationName
					,T.C.value('ActivityId[1]','INT') AS ActivityId 
					,T.C.value('PBTemplateActivityId[1]','INT') AS PBTemplateActivityId 
					,T.C.value('ActivityDuration[1]','INT') * 60 AS ActivityDuration
					,T.C.value('IsEvaluationRequired[1]','BIT') AS IsEvaluationRequired
					,T.C.value('IsAccuracyRequired[1]','BIT') AS IsAccuracyRequired
					,T.C.value('UseSet[1]','BIT') AS UseSet
					,T.C.value('TotalSets[1]','INT') AS TotalSets
					,T.C.value('TotalReps[1]','INT') AS TotalReps
					,ISNULL(T.C.value('AllowMultiRepsMeasurement[1]','BIT'),0) AS AllowMultiRepsMeasurement
					,T.C.value('Tempo[1]','VARCHAR(10)') AS Tempo
					,T.C.value('DisplayOrder[1]','INT') AS DisplayOrder
				INTO
					#Tmp_PBTemplateActivity
				FROM
					@ActivityGroupXML.nodes('/ArrayOfActivityGroup/ActivityGroup/ArrayOfSituation/Situation/ArrayOfActivity/Activity') T(C)
				
				Update #Tmp_PBTemplateActivity Set ActivityId = NULL
				WHERE ActivityId = 0
				Update #Tmp_PBTemplateActivity Set PBTemplateActivityId = NULL
				WHERE PBTemplateActivityId = 0
			
				INSERT INTO PBTemplateActivitySection
					(PBTemplateActivityGroupId, SectionName, DisplayOrder, CreatedBy, CreatedDate)
				SELECT PBTAG.PBTemplateActivityGroupId, TAS.SituationName, TAS.DisplayOrder, @RequestingUserId, @CurrentDate
				FROM 
					#Tmp_PBTemplateActivitySection TAS
				INNER JOIN
					PBTemplateActivityGroup PBTAG WITH (NOLOCK) 
					ON PBTAG.PBTemplateId = TAS.TemplateId
					AND PBTAG.ActivityGroupId = TAS.ActivityGroupId
				WHERE 
					TAS.TemplateId = @PBTemplateId

				INSERT INTO PBTemplateActivity (PBActivityId, IsEvaluationRequired, IsAccuracyRequired, UseSet, TotalSets, TotalReps, Tempo, DisplayOrder,
				Duration, CreatedBy, CreatedDate, PBTemplateActivitySectionId, AllowMultiRepsMeasurement)
				SELECT TA.ActivityId, TA.IsEvaluationRequired, TA.IsAccuracyRequired, TA.UseSet, TA.TotalSets, TA.TotalReps, TA.Tempo, TA.DisplayOrder
				, TA.ActivityDuration, @RequestingUserId, @CurrentDate, TAS.PBTemplateActivitySectionId, TA.AllowMultiRepsMeasurement
				FROM 
					#Tmp_PBTemplateActivity TA 
				INNER JOIN
					PBTemplateActivityGroup PBTAG WITH (NOLOCK) 
					ON PBTAG.PBTemplateId = TA.TemplateId
					AND PBTAG.ActivityGroupId = TA.ActivityGroupId
				INNER JOIN
					PBTemplateActivitySection TAS WITH (NOLOCK)
					ON PBTAG.PBTemplateActivityGroupId = TAS.PBTemplateActivityGroupId
					AND TA.SituationName = TAS.SectionName
					
			
				Commit Transaction SaveTemplate
				SET @ReturnPrimaryID = CAST( @PBTemplateId AS VARCHAR(25))
				SET @MsgType='OK'
				SET @MsgText='Data added successfully.'
				RETURN;
			END TRY
			BEGIN CATCH
				Rollback Transaction SaveTemplate

				SET @ReturnPrimaryID = '0'
				SET @MsgType='ERROR'
				SET @MsgText='An error occurred while saving.'
				--select error_message(), error_line(), error_number()
				RETURN;
				-- Put error log
			END CATCH
			
		END
		ELSE IF (@ActionType = 'UPDATE') /* Update Case */
		BEGIN
			BEGIN Transaction UpdateTemplate
			BEGIN TRY
				DECLARE @isValidSecurityType BIT = 0
				Declare @templateSecurityType VARCHAR(3) = ''
				
				--================== 
				SELECT
					ROW_NUMBER() OVER(ORDER BY T.C.value('TemplateActivityGroupId[1]','INT')) AS RowId
					,T.C.value('TemplateActivityGroupId[1]','INT') AS TemplateActivityGroupId
					,T.C.value('DisplayOrder[1]','INT') AS ActivityGroupDisplayOrder
					,T.C.value('ActivityGroupId[1]','INT') AS ActivityGroupId
					,T.C.value('Duration[1]','INT') * 60 AS Duration
					,T.C.value('ActivityCount[1]','INT') AS ActivityCount
					,T.C.value('SituationCount[1]','INT') AS SituationCount
				INTO
					#Tmp_PBTemplateActivityGroups1
				FROM
					@ActivityGroupXML.nodes('/ArrayOfActivityGroup/ActivityGroup') T(C)
					
				
				--===== Pushing TemplateSections from XML into temp table
				SELECT
					ROW_NUMBER() OVER(ORDER BY T.C.value('DisplayOrder[1]','INT'),T.C.value('../../ActivityGroupId[1]','INT')) AS RowId
					,T.C.value('SituationId[1]','INT') AS SectionId
					, @PBTemplateId AS TemplateId
					,T.C.value('../../TemplateActivityGroupId[1]','INT') AS TemplateActivityGroupId
					,T.C.value('SituationName[1]','VARCHAR(200)') AS SituationName
					,T.C.value('../../ActivityGroupId[1]','INT') AS ActivityGroupId
					,T.C.value('DisplayOrder[1]','INT') AS DisplayOrder
				INTO
					#Tmp_PBTemplateActivitySection1
				FROM
					@ActivityGroupXML.nodes('/ArrayOfActivityGroup/ActivityGroup/ArrayOfSituation/Situation') T(C)
					
				--========	Pushing TemplateActivities from XML into temp table
				SELECT
					ROW_NUMBER() OVER(ORDER BY T.C.value('../../../../ActivityGroupId[1]','INT'),T.C.value('../../SituationId[1]','INT') ,T.C.value('DisplayOrder[1]','INT')) AS RowId
					, @PBTemplateId AS TemplateId
					,T.C.value('../../../../TemplateActivityGroupId[1]','INT') AS TemplateActivityGroupId
					,T.C.value('../../../../ActivityGroupId[1]','INT') AS ActivityGroupId
					,T.C.value('../../SituationId[1]','INT') AS SectionId
					,T.C.value('../../SituationName[1]','VARCHAR(200)') AS SituationName
					,T.C.value('ActivityId[1]','INT') AS ActivityId 
					,T.C.value('PBTemplateActivityId[1]','INT') AS PBTemplateActivityId 
					,T.C.value('ActivityDuration[1]','INT') * 60  AS ActivityDuration
					,T.C.value('IsEvaluationRequired[1]','BIT') AS IsEvaluationRequired
					,T.C.value('IsAccuracyRequired[1]','BIT') AS IsAccuracyRequired
					,T.C.value('UseSet[1]','BIT') AS UseSet
					,T.C.value('TotalSets[1]','INT') AS TotalSets
					,T.C.value('TotalReps[1]','INT') AS TotalReps
					,ISNULL(T.C.value('AllowMultiRepsMeasurement[1]','BIT'),0) AS	AllowMultiRepsMeasurement
					,T.C.value('Tempo[1]','VARCHAR(10)') AS Tempo
					,T.C.value('DisplayOrder[1]','INT') AS DisplayOrder
				INTO
					#Tmp_PBTemplateActivity1
				FROM
					@ActivityGroupXML.nodes('/ArrayOfActivityGroup/ActivityGroup/ArrayOfSituation/Situation/ArrayOfActivity/Activity') T(C)

					
				--select * from #Tmp_PBTemplateActivityGroups1
				
				-- UPDATE THE ORDER OF ACTIVITY GROUP
				UPDATE 
					TAG
				SET
					TAG.DisplayOrder = T.ActivityGroupDisplayOrder
				FROM
					[dbo].[PBTemplateActivityGroup] TAG WITH (NOLOCK)
				INNER JOIN
					#Tmp_PBTemplateActivityGroups1 T
					ON TAG.ActivityGroupId = T.ActivityGroupId
				WHERE
					TAG.PBTemplateId = @PBTemplateId
--======================================================================== START BLOCK ==============	
				--====== TemplateActivity that is already used ==
				SELECT DISTINCT PAM.PBTemplateActivityId
				INTO #Tmp_UsedActivity
				FROM
					PlayerActivityMeasurement PAM
				INNER JOIN
					PBTemplateActivity PTA 
					ON PTA.PBTemplateActivityId = PAM.PBTemplateActivityId
				INNER JOIN
					PBTemplateActivitySection PBTAS 
					ON PBTAS.PBTemplateActivitySectionId = PTA.PBTemplateActivitySectionId
				INNER JOIN
					PBTemplateActivityGroup PTAG 
					ON PBTAS.PBTemplateActivityGroupId = PTAG.PBTemplateActivityGroupId
				WHERE PTAG.PBTemplateId = @PBTemplateId
					AND PAM.DeletedDate IS NULL
					AND PTA.DeletedDate IS NULL
					AND PBTAS.DeletedDate IS NULL
					AND PTAG.DeletedDate IS NULL;
				
				INSERT INTO #Tmp_UsedActivity
				(PBTemplateActivityId)
				SELECT DISTINCT PAS.PBTemplateActivityId
				FROM
					PlayerActivitySet PAS
				INNER JOIN
					PBTemplateActivity PTA 
					ON PTA.PBTemplateActivityId = PAS.PBTemplateActivityId
				INNER JOIN
					PBTemplateActivitySection PBTAS 
					ON PBTAS.PBTemplateActivitySectionId = PTA.PBTemplateActivitySectionId
				INNER JOIN
					PBTemplateActivityGroup PTAG 
					ON PBTAS.PBTemplateActivityGroupId = PTAG.PBTemplateActivityGroupId
				WHERE PTAG.PBTemplateId = @PBTemplateId
					AND PAS.DeletedDate IS NULL
					AND PTA.DeletedDate IS NULL
					AND PBTAS.DeletedDate IS NULL
					AND PTAG.DeletedDate IS NULL;	
				
				--====== Template Section that is already used ==				
				SELECT DISTINCT PBTAS.PBTemplateActivitySectionId
				INTO #Tmp_UsedSection
				FROM
					PlayerActivityMeasurement PAM
				INNER JOIN
					PBTemplateActivity PTA 
					ON PTA.PBTemplateActivityId = PAM.PBTemplateActivityId
				INNER JOIN
					PBTemplateActivitySection PBTAS 
					ON PBTAS.PBTemplateActivitySectionId = PTA.PBTemplateActivitySectionId
				INNER JOIN
					PBTemplateActivityGroup PTAG 
					ON PBTAS.PBTemplateActivityGroupId = PTAG.PBTemplateActivityGroupId
				WHERE PTAG.PBTemplateId = @PBTemplateId
					AND PAM.DeletedDate IS NULL
					AND PTA.DeletedDate IS NULL
					AND PBTAS.DeletedDate IS NULL
					AND PTAG.DeletedDate IS NULL;
				
				INSERT INTO #Tmp_UsedSection (PBTemplateActivitySectionId)
				SELECT DISTINCT PBTAS.PBTemplateActivitySectionId
				FROM
					PlayerActivitySet PAS
				INNER JOIN
					PBTemplateActivity PTA 
					ON PTA.PBTemplateActivityId = PAS.PBTemplateActivityId
				INNER JOIN
					PBTemplateActivitySection PBTAS 
					ON PBTAS.PBTemplateActivitySectionId = PTA.PBTemplateActivitySectionId
				INNER JOIN
					PBTemplateActivityGroup PTAG 
					ON PBTAS.PBTemplateActivityGroupId = PTAG.PBTemplateActivityGroupId
				WHERE PTAG.PBTemplateId = @PBTemplateId
					AND PAS.DeletedDate IS NULL
					AND PTA.DeletedDate IS NULL
					AND PBTAS.DeletedDate IS NULL
					AND PTAG.DeletedDate IS NULL;
				
				--====== Template Group that is already used ==
				SELECT DISTINCT PTAG.PBTemplateActivityGroupId
				INTO #Tmp_UsedGroup
				FROM
					PlayerActivityMeasurement PAM
				INNER JOIN
					PBTemplateActivity PTA 
					ON PTA.PBTemplateActivityId = PAM.PBTemplateActivityId
				INNER JOIN
					PBTemplateActivitySection PBTAS 
					ON PBTAS.PBTemplateActivitySectionId = PTA.PBTemplateActivitySectionId
				INNER JOIN
					PBTemplateActivityGroup PTAG 
					ON PBTAS.PBTemplateActivityGroupId = PTAG.PBTemplateActivityGroupId
				WHERE PTAG.PBTemplateId = @PBTemplateId
					AND PAM.DeletedDate IS NULL
					AND PTA.DeletedDate IS NULL
					AND PBTAS.DeletedDate IS NULL
					AND PTAG.DeletedDate IS NULL;	
				
				INSERT INTO #Tmp_UsedGroup (PBTemplateActivityGroupId)
				SELECT DISTINCT  PTAG.PBTemplateActivityGroupId
				FROM
					PlayerActivitySet PAS
				INNER JOIN
					PBTemplateActivity PTA 
					ON PTA.PBTemplateActivityId = PAS.PBTemplateActivityId
				INNER JOIN
					PBTemplateActivitySection PBTAS 
					ON PBTAS.PBTemplateActivitySectionId = PTA.PBTemplateActivitySectionId
				INNER JOIN
					PBTemplateActivityGroup PTAG 
					ON PBTAS.PBTemplateActivityGroupId = PTAG.PBTemplateActivityGroupId
				WHERE PTAG.PBTemplateId = @PBTemplateId
					AND PAS.DeletedDate IS NULL
					AND PTA.DeletedDate IS NULL
					AND PBTAS.DeletedDate IS NULL
					AND PTAG.DeletedDate IS NULL;
					
					
				
--======================================================================== END BLOCK ==============				
				-- IF TEMPLATE IS ALREADY USED IN ANY EVENT
				IF EXISTS (SELECT 1 FROM [dbo].[PlayerActivityMeasurement] PAM WITH (NOLOCK)
							JOIN PBTemplateActivity PTA ON PTA.PBTemplateActivityId = PAM.PBTemplateActivityId
							JOIN PBTemplateActivitySection PBTAS ON PBTAS.PBTemplateActivitySectionId = PTA.PBTemplateActivitySectionId
							JOIN PBTemplateActivityGroup PTAG ON PBTAS.PBTemplateActivityGroupId = PTAG.PBTemplateActivityGroupId
							WHERE PTAG.PBTemplateId = @PBTemplateId
							AND PAM.DeletedDate IS NULL
							AND PTA.DeletedDate IS NULL
							AND PBTAS.DeletedDate IS NULL
							AND PTAG.DeletedDate IS NULL)
				BEGIN
					Select @templateSecurityType = SecurityType From PBTemplate Where PBTemplateId = @PBTemplateId AND DeletedDate IS NULL
					IF (@templateSecurityType !=  @SecurityType)
					BEGIN
						IF (@templateSecurityType = 'PR')
						BEGIN
							IF(@SecurityType IN ('PR','OR','PU'))
							BEGIN
								Set @isValidSecurityType = 1
							END
						END
						ELSE IF (@templateSecurityType = 'OR')
						BEGIN
							IF(@SecurityType IN ('OR','PU'))
							BEGIN
								Set @isValidSecurityType = 1
							END
						END
					END
					Update PBTemplate Set 
					PBTemplateName = @PBTemplateName
					,Description = @Description
					,PBSkillLevelId = @PBSkillLevelId
					,MinimumAge = @MinimumAge
					,SecurityType = (CASE WHEN @isValidSecurityType = 1 THEN @SecurityType ELSE SecurityType END)
					,Price = @Price
					,CanMakeCopy = @CanMakeCopy
					,Notes = @Notes
					,OrganizationId = @OrganizationId
					,UseScore = @UseScore
					,UpdatedBy = @RequestingUserId
					,UpdatedDate = @CurrentDate
					Where PBTemplateId = @PBTemplateId
					
					-- Add New Activity group but can not delete (ADD IF NEW DATA FOUND)
					INSERT INTO PBTemplateActivityGroup(PBTemplateId, ActivityGroupId,DisplayOrder, Duration
						, ActivityCount, SituationCount, CreatedBy, CreatedDate)
					SELECT @PBTemplateId, T.ActivityGroupId, T.ActivityGroupDisplayOrder, T.Duration
						, T.ActivityCount, T.SituationCount, @RequestingUserId, @CurrentDate 
					FROM 
						#Tmp_PBTemplateActivityGroups1 T
					LEFT JOIN
						PBTemplateActivityGroup PTAG
						ON PTAG.ActivityGroupId = T.ActivityGroupId
						AND PTAG.PBTemplateId = @PBTemplateId
					WHERE 
						PTAG.PBTemplateActivityGroupId IS NULL;
						
					--======= UPDATE IF DATA MATCHED
					UPDATE
						PTAG
					SET 
						PTAG.ActivityCount = T.ActivityCount
						,PTAG.SituationCount = T.SituationCount
					FROM
						PBTemplateActivityGroup PTAG
					INNER JOIN
						#Tmp_PBTemplateActivityGroups1 T
						ON PTAG.ActivityGroupId = T.ActivityGroupId
					WHERE
						PTAG.PBTemplateId = @PBTemplateId
						
					-- VALIDATING vales
					Update #Tmp_PBTemplateActivity1 Set ActivityId = NULL
					WHERE ActivityId = 0
					
					Update #Tmp_PBTemplateActivity1 Set PBTemplateActivityId = NULL
					WHERE PBTemplateActivityId = 0
				
					-- Add New Activity section but can not delete
					INSERT INTO PBTemplateActivitySection
						(PBTemplateActivityGroupId, SectionName, DisplayOrder, CreatedBy, CreatedDate)
					SELECT PBTAG.PBTemplateActivityGroupId, TAS.SituationName, TAS.DisplayOrder, @RequestingUserId, @CurrentDate
					FROM 
						#Tmp_PBTemplateActivitySection1 TAS
					INNER JOIN
						PBTemplateActivityGroup PBTAG WITH (NOLOCK) 
						ON PBTAG.PBTemplateId = TAS.TemplateId
						AND PBTAG.ActivityGroupId = TAS.ActivityGroupId
					LEFT JOIN
						PBTemplateActivitySection PTAS
						ON PTAS.PBTemplateActivityGroupId = PBTAG.PBTemplateActivityGroupId
						AND PTAS.SectionName = TAS.SituationName
					WHERE 
						TAS.TemplateId = @PBTemplateId
						AND PTAS.PBTemplateActivitySectionId IS NULL
					
					--========  New Activity ============
					SELECT TA.TemplateId,TA.TemplateActivityGroupId, TA.ActivityGroupId,TA.SectionId,TA.SituationName, TA.ActivityId,TA.PBTemplateActivityId
						,TA.ActivityDuration,TA.IsEvaluationRequired, TA.IsAccuracyRequired, TA.UseSet, TA.TotalSets, TA.TotalReps
						, TA.AllowMultiRepsMeasurement,TA.Tempo, TA.DisplayOrder
					INTO 
						#Tmp_NewPBTemplateActivity
					FROM 
						#Tmp_PBTemplateActivity1 TA 
					INNER JOIN
						PBTemplateActivityGroup PBTAG WITH (NOLOCK) 
						ON PBTAG.PBTemplateId = TA.TemplateId
						AND PBTAG.ActivityGroupId = TA.ActivityGroupId
					INNER JOIN
						PBTemplateActivitySection TAS WITH (NOLOCK)
						ON PBTAG.PBTemplateActivityGroupId = TAS.PBTemplateActivityGroupId
						AND TA.SituationName = TAS.SectionName
					LEFT JOIN
						PBTemplateActivity PTA
						ON PTA.PBTemplateActivitySectionId = TAS.PBTemplateActivitySectionId
						AND PTA.PBActivityId = TA.ActivityId
						AND PTA.DisplayOrder = TA.DisplayOrder
					WHERE
						PTA.PBTemplateActivityId IS NULL
						
					-- IF Same display order already exists
					IF EXISTS (SELECT 1 FROM 
								#Tmp_NewPBTemplateActivity TA 
							INNER JOIN
								PBTemplateActivityGroup PBTAG WITH (NOLOCK) 
								ON PBTAG.PBTemplateId = TA.TemplateId
								AND PBTAG.ActivityGroupId = TA.ActivityGroupId
							INNER JOIN
								PBTemplateActivitySection TAS WITH (NOLOCK)
								ON PBTAG.PBTemplateActivityGroupId = TAS.PBTemplateActivityGroupId
								AND TA.SituationName = TAS.SectionName
							INNER JOIN
								PBTemplateActivity PTA
								ON PTA.PBTemplateActivitySectionId = TAS.PBTemplateActivitySectionId
								--AND PTA.PBTemplateActivityId <> TA.PBTemplateActivityId
								AND PTA.DisplayOrder = TA.DisplayOrder)
					BEGIN 
						SET @ReturnPrimaryID = @PBTemplateId
						SET @MsgType='ERROR'
						SET @MsgText = 'This Program template is already in use. You can only add a new section or activity.'
						ROLLBACK TRANSACTION UpdateTemplate;
						RETURN;
					
					END;
					
					-- Add New Template Activity but can not delete					
					INSERT INTO PBTemplateActivity (PBActivityId, IsEvaluationRequired, IsAccuracyRequired, UseSet, TotalSets, TotalReps, Tempo, DisplayOrder,
					Duration, CreatedBy, CreatedDate, PBTemplateActivitySectionId, AllowMultiRepsMeasurement)
					SELECT TA.ActivityId, TA.IsEvaluationRequired, TA.IsAccuracyRequired, TA.UseSet, TA.TotalSets, TA.TotalReps, TA.Tempo, TA.DisplayOrder
					, TA.ActivityDuration, @RequestingUserId, @CurrentDate, TAS.PBTemplateActivitySectionId, TA.AllowMultiRepsMeasurement
					FROM 
						#Tmp_PBTemplateActivity1 TA 
					INNER JOIN
						PBTemplateActivityGroup PBTAG WITH (NOLOCK) 
						ON PBTAG.PBTemplateId = TA.TemplateId
						AND PBTAG.ActivityGroupId = TA.ActivityGroupId
					INNER JOIN
						PBTemplateActivitySection TAS WITH (NOLOCK)
						ON PBTAG.PBTemplateActivityGroupId = TAS.PBTemplateActivityGroupId
						AND TA.SituationName = TAS.SectionName
					LEFT JOIN
						PBTemplateActivity PTA
						ON PTA.PBTemplateActivitySectionId = TAS.PBTemplateActivitySectionId
						AND PTA.PBActivityId = TA.ActivityId
						AND PTA.DisplayOrder = TA.DisplayOrder
					WHERE
						PTA.PBTemplateActivityId IS NULL


					SET @ReturnPrimaryID = @PBTemplateId
					SET @MsgType='OK'
					SET @MsgText = 'Only some fields are updated because the template is already used for an event'
					--SET @MsgText='Program Template cannot be updated as it is already used for an event. Please create another Program Template.'
				END
				ELSE
				BEGIN
					Update PBTemplate Set 
					PBTemplateName = @PBTemplateName
					,Description = @Description
					,ProgramTypeId = @ProgramTypeId
					,PBSkillLevelId = @PBSkillLevelId
					,PBTemplateCategoryId = @PBTemplateCategoryId
					,MinimumAge = @MinimumAge
					,SecurityType = @SecurityType
					,Price = @Price
					,CanMakeCopy = @CanMakeCopy
					,Notes = @Notes
					,OrganizationId = @OrganizationId
					,IsPublished = @IsPublished
					,UseScore = @UseScore
					,UpdatedBy = @RequestingUserId
					,UpdatedDate = @CurrentDate
					Where PBTemplateId = @PBTemplateId

					-- Sync multiple sports
					SELECT CAST(items AS INT) SportsId INTO #TMP_SportsArray1 from dbo.SplitBy(@SportsIds,',')
					Update PBTemplateSports Set DeletedBy = @RequestingUserId, DeletedDate = @CurrentDate 
					Where
						PBTemplateId = @PBTemplateId AND SportsId NOT IN (Select SportsId from #TMP_SportsArray1)
						AND DeletedDate IS NULL
					INSERT INTO PBTemplateSports(PBTemplateId, SportsId, CreatedBy, CreatedDate)
					SELECT
						@PBTemplateId, T.SportsId, @RequestingUserId, @CurrentDate 
						from #TMP_SportsArray1 T
							LEFT JOIN
						PBTemplateSports PBTS ON T.SportsId = PBTS.SportsId AND PBTS.PBTemplateId = @PBTemplateId
						Where
						 PBTS.PBTemplateSportsId IS NULL

					--Sync multiple age groups
					Update PBTemplateAgeGroup Set DeletedBy = @RequestingUserId, DeletedDate = @CurrentDate 
					Where
						PBTemplateId = @PBTemplateId AND AgeGroupId NOT IN (Select items from dbo.SplitBy(@AgeGroupIds,','))
						AND DeletedDate IS NULL
					INSERT INTO PBTemplateAgeGroup(PBTemplateId, AgeGroupId, CreatedBy, CreatedDate)
					SELECT
						@PBTemplateId, CAST(items AS INT), @RequestingUserId, @CurrentDate 
						from dbo.SplitBy(@AgeGroupIds,',') T
							LEFT JOIN
						PBTemplateAgeGroup PBTAG ON T.items = PBTAG.AgeGroupId AND PBTAG.PBTemplateId = @PBTemplateId
						Where
						 PBTAG.PBTemplateAgeGroupId IS NULL
				
					/*-- inserting xml data into table format
					SELECT
						ROW_NUMBER() OVER(ORDER BY T.C.value('TemplateActivityGroupId[1]','INT')) AS RowId
						,T.C.value('TemplateActivityGroupId[1]','INT') AS TemplateActivityGroupId
						,T.C.value('ActivityGroupId[1]','INT') AS ActivityGroupId
						,T.C.value('Duration[1]','INT') * 60  AS Duration
						,T.C.value('ActivityCount[1]','INT') AS ActivityCount
						,T.C.value('SituationCount[1]','INT') AS SituationCount
					INTO
						#Tmp_PBTemplateActivityGroups1
					FROM
						@ActivityGroupXML.nodes('/ArrayOfActivityGroup/ActivityGroup') T(C)*/

					-- Deleting TemplateActivities that are related to deleted TemplateActivityGroup
					Update PBTemplateActivity Set DeletedBy = @RequestingUserId, DeletedDate = @CurrentDate 
					Where PBTemplateActivitySectionId IN (
						Select PBTemplateActivitySectionId from PBTemplateActivitySection Where PBTemplateActivityGroupId IN (
							Select PBTemplateActivityGroupId 
								FROM PBTemplateActivityGroup 
								WHERE PBTemplateId = @PBTemplateId 
								AND ActivityGroupId NOT IN (Select ActivityGroupId from #Tmp_PBTemplateActivityGroups1)
								AND DeletedDate IS NULL
							)
						)
					
					-- Deleting Sections that are related to deleted TemplateActivityGroup
					UPDATE PBTemplateActivitySection
					SET
						DeletedBy = @RequestingUserId
						, DeletedDate = @CurrentDate 
					WHERE 
						PBTemplateActivityGroupId IN (
							Select PBTemplateActivityGroupId 
							FROM PBTemplateActivityGroup 
								WHERE PBTemplateId = @PBTemplateId 
								AND ActivityGroupId NOT IN (Select ActivityGroupId from #Tmp_PBTemplateActivityGroups1)
								AND DeletedDate IS NULL)
					
					-- Deleting TemplateGroups that are not present in XML
					Update PBTemplateActivityGroup Set DeletedBy = @RequestingUserId, DeletedDate = @CurrentDate 
					Where
						PBTemplateId = @PBTemplateId AND ActivityGroupId NOT IN (Select ActivityGroupId from #Tmp_PBTemplateActivityGroups1)
						AND DeletedDate IS NULL

					--=========
					--Updating other properties of existing TemplateActivityGroup
					Update PBTAG Set 
					PBTAG.Duration = T.Duration
					,PBTAG.ActivityCount = T.ActivityCount
					,PBTAG.SituationCount = T.SituationCount
					,PBTAG.UpdatedBy = @RequestingUserId
					,PBTAG.UpdatedDate = @CurrentDate
					FROM 
						#Tmp_PBTemplateActivityGroups1 T
					INNER JOIN
						PBTemplateActivityGroup PBTAG WITH (NOLOCK) 
						ON T.ActivityGroupId = PBTAG.ActivityGroupId 
						AND PBTAG.PBTemplateId = @PBTemplateId
					WHERE 
						PBTAG.DeletedDate IS NULL

					-- Inserting new ActivityGroups in TemplateActivityGroups
					INSERT INTO PBTemplateActivityGroup(PBTemplateId, ActivityGroupId, Duration, ActivityCount, SituationCount, CreatedBy, CreatedDate)
					SELECT @PBTemplateId, T.ActivityGroupId, T.Duration, T.ActivityCount, T.SituationCount, @RequestingUserId, @CurrentDate 
					FROM #Tmp_PBTemplateActivityGroups1 T
						LEFT JOIN
						PBTemplateActivityGroup PBTAG WITH (NOLOCK) ON T.ActivityGroupId = PBTAG.ActivityGroupId AND PBTAG.PBTemplateId = @PBTemplateId
						WHERE 
						PBTAG.PBTemplateActivityGroupId IS NULL AND PBTAG.DeletedDate IS NULL

					/*--===== Pushing TemplateSections from XML into temp table
					SELECT
						ROW_NUMBER() OVER(ORDER BY T.C.value('DisplayOrder[1]','INT'),T.C.value('../../ActivityGroupId[1]','INT')) AS RowId
						,T.C.value('SituationId[1]','INT') AS SectionId
						, @PBTemplateId AS TemplateId
						,T.C.value('../../TemplateActivityGroupId[1]','INT') AS TemplateActivityGroupId
						,T.C.value('SituationName[1]','VARCHAR(200)') AS SituationName
						,T.C.value('../../ActivityGroupId[1]','INT') AS ActivityGroupId
						,T.C.value('DisplayOrder[1]','INT') AS DisplayOrder
					INTO
						#Tmp_PBTemplateActivitySection1
					FROM
						@ActivityGroupXML.nodes('/ArrayOfActivityGroup/ActivityGroup/ArrayOfSituation/Situation') T(C)
					*/
					-- Update references of TemplateActivityGroupId in TemplateActivitySection Temp table
					Update T
						SET TemplateActivityGroupId = PBTAG.PBTemplateActivityGroupId
						FROM #Tmp_PBTemplateActivitySection1 T
							JOIN 
							PBTemplateActivityGroup PBTAG
							ON T.ActivityGroupId = PBTAG.ActivityGroupId 
							AND T.TemplateId = PBTAG.PBTemplateId 
							AND PBTAG.DeletedDate IS NULL

					-- Updating existing section name, display order etc of 'PBTemplateActivitySection'
					UPDATE TAS
					SET
						TAS.SectionName = T.SituationName
						,TAS.DisplayOrder =  T.DisplayOrder
						, TAS.UpdatedBy = @RequestingUserId
						, TAS.UpdatedDate = @CurrentDate
					FROM 
						[dbo].[PBTemplateActivitySection] TAS WITH (NOLOCK)
					INNER JOIN
						#Tmp_PBTemplateActivitySection1 T
						ON TAS.PBTemplateActivitySectionId = T.SectionId
					WHERE
						TAS.DeletedDate IS NULL
						
						

					PRINT 2
					--===== DELETE Activity of deleted section
					UPDATE TA 
					SET 
						DeletedBy = @RequestingUserId
						, DeletedDate = @CurrentDate 
					FROM 
						[dbo].[PBTemplateActivity] TA WITH (NOLOCK)
					LEFT JOIN
						#Tmp_PBTemplateActivitySection1 T
						ON TA.PBTemplateActivitySectionId = T.SectionId
					LEFT JOIN 
						PBTemplateActivitySection PBTAS
						ON PBTAS.PBTemplateActivitySectionId = T.SectionId
						AND PBTAS.DeletedDate IS NULL
					WHERE
						PBTAS.PBTemplateActivityGroupId IN (
							SELECT PBTemplateActivityGroupId 
							FROM PBTemplateActivityGroup 
								WHERE PBTemplateId = @PBTemplateId 
								AND DeletedDate IS NULL)
						AND T.SectionId IS NULL
						AND TA.DeletedDate IS NULL;
						
					PRINT 3
					-- delete the section that is not present in XML
					UPDATE TAS
					SET
						 TAS.DeletedBy = @RequestingUserId
						, TAS.DeletedDate = @CurrentDate
					FROM 
						[dbo].[PBTemplateActivitySection] TAS WITH (NOLOCK)
					LEFT JOIN
						#Tmp_PBTemplateActivitySection1 T
						ON TAS.PBTemplateActivitySectionId = T.SectionId
					WHERE
						TAS.PBTemplateActivityGroupId IN 
							( SELECT PBTemplateActivityGroupId FROM 
								[dbo].[PBTemplateActivityGroup] WITH (NOLOCK)
								WHERE PBTemplateId = @PBTemplateId
								AND DeletedDate IS NULL)
						AND T.SectionId IS NULL
						AND TAS.DeletedDate IS NULL

					-- INSERT THE NEW SECTION
					INSERT INTO PBTemplateActivitySection
						(PBTemplateActivityGroupId, SectionName, DisplayOrder, CreatedBy, CreatedDate)
					SELECT TemplateActivityGroupId, SituationName, DisplayOrder, @RequestingUserId, @CurrentDate
					FROM #Tmp_PBTemplateActivitySection1 Where ISNULL(SectionId,0) = 0


					
					-- Update SectionId in temp table TemplateActivitySection1 from DB table
					Update T
					SET T.SectionId = PBTAS.PBTemplateActivitySectionId
					FROM #Tmp_PBTemplateActivitySection1 T
					JOIN PBTemplateActivitySection PBTAS 
					ON PBTAS.PBTemplateActivityGroupId = T.TemplateActivityGroupId
						AND PBTAS.SectionName = T.SituationName
					WHERE ISNULL(T.SectionId,0) = 0
						AND PBTAS.DeletedDate IS NULL

					-- Update SectionId in temp table TemplateActivity1 from DB table
					Update TA
					SET TA.SectionId = TS.SectionId
					FROM 
					#Tmp_PBTemplateActivity1 TA
					JOIN
					#Tmp_PBTemplateActivitySection1 TS
					ON TA.SituationName = TS.SituationName
					WHERE ISNULL(TA.SectionId,0) = 0
					--Update #Tmp_PBTemplateActivity1 
					--Set TemplateActivityGroupId = PBTemplateActivityGroupId 
					--from PBTemplateActivityGroup PBTAG WITH (NOLOCK) 
					--WHERE 
					--TemplateId = @PBTemplateId 
					--AND PBTAG.PBTemplateId = #Tmp_PBTemplateActivity1.TemplateId
					--AND PBTAG.ActivityGroupId = #Tmp_PBTemplateActivity1.ActivityGroupId

					Update #Tmp_PBTemplateActivity1 Set ActivityId = NULL
					WHERE ActivityId = 0
					Update #Tmp_PBTemplateActivity1 Set PBTemplateActivityId = NULL
					WHERE PBTemplateActivityId = 0
					
					---- Updatin existing section name, display order etc of 'PBTemplateActivitySection'
					--UPDATE TAS
					--SET
					--	TAS.SectionName = T.SituationName
					--	,TAS.DisplayOrder =  T.DisplayOrder
					--	, TAS.UpdatedBy = @RequestingUserId
					--	, TAS.UpdatedDate = @CurrentDate
					--FROM 
					--	[dbo].[PBTemplateActivitySection] TAS WITH (NOLOCK)
					--INNER JOIN
					--	#Tmp_PBTemplateActivitySection1 T
					--	ON TAS.PBTemplateActivitySectionId = T.SectionId
					--WHERE
					--	TAS.DeletedDate IS NOT NULL
						
					----===== DELETE Activity of deleted section
					--UPDATE TA 
					--SET 
					--	DeletedBy = @RequestingUserId
					--	, DeletedDate = @CurrentDate 
					--FROM 
					--	[dbo].[PBTemplateActivity] TA WITH (NOLOCK)
					--LEFT JOIN
					--	#Tmp_PBTemplateActivitySection1 T
					--	ON TA.PBTemplateActivitySectionId = T.SectionId
					--WHERE
					--	TA.PBTemplateActivityGroupId IN (
					--		SELECT PBTemplateActivityGroupId 
					--		FROM PBTemplateActivityGroup 
					--			WHERE PBTemplateId = @PBTemplateId 
					--			AND DeletedDate IS NULL)
					--	AND T.TemplateActivityGroupId IS NULL
					--	AND TA.DeletedDate IS NULL;
						
					
					---- delete the section 
					--UPDATE TAS
					--SET
					--	 TAS.DeletedBy = @RequestingUserId
					--	, TAS.DeletedDate = @CurrentDate
					--FROM 
					--	[dbo].[PBTemplateActivitySection] TAS WITH (NOLOCK)
					--LEFT JOIN
					--	#Tmp_PBTemplateActivitySection1 T
					--	ON TAS.PBTemplateActivitySectionId = T.SectionId
					--WHERE
					--	TAS.PBTemplateActivityGroupId IN 
					--		( SELECT PBTemplateActivityGroupId FROM 
					--			[dbo].[PBTemplateActivityGroup] WITH (NOLOCK)
					--			WHERE PBTemplateId = @PBTemplateId
					--			AND DeletedDate IS NULL)
					--	AND T.TemplateActivityGroupId IS NULL
					--	AND TAS.DeletedDate IS NOT NULL
						
					
						
					---- INSERT THE NEW SECTION
					--INSERT INTO PBTemplateActivitySection
					--	(PBTemplateActivityGroupId, SectionName, DisplayOrder, CreatedBy, CreatedDate)
					--SELECT PBTAG.PBTemplateActivityGroupId, TAS.SituationName, TAS.DisplayOrder, @RequestingUserId, @CurrentDate
					--FROM 
					--	#Tmp_PBTemplateActivitySection1 TAS
					--INNER JOIN
					--	[dbo].[PBTemplateActivityGroup] PBTAG WITH (NOLOCK) 
					--	ON PBTAG.PBTemplateId = TAS.TemplateId
					--	AND PBTAG.ActivityGroupId = TAS.ActivityGroupId
					--WHERE 
					--	TAS.SectionId IS NULL
					--	AND TAS.TemplateId = @PBTemplateId
						
				
					-- Update existing PBTemplateActivity in DB table from temp table #TemplateActivity
					Update PBTA Set
					IsEvaluationRequired= T.IsEvaluationRequired
					,IsAccuracyRequired = T.IsAccuracyRequired
					,UseSet = T.UseSet
					,TotalSets = T.TotalSets
					,TotalReps = T.TotalReps
					,AllowMultiRepsMeasurement = T.AllowMultiRepsMeasurement
					,Tempo = T.Tempo
					,DisplayOrder = T.DisplayOrder
					,Duration = T.ActivityDuration
					,UpdatedBy = @RequestingUserId
					,UpdatedDate = @CurrentDate
					FROM #Tmp_PBTemplateActivity1 T
					INNER JOIN
					PBTemplateActivity PBTA WITH (NOLOCK) 
					ON PBTA.PBActivityId = T.ActivityId 
					AND PBTA.PBTemplateActivityId = T.PBTemplateActivityId 
					AND PBTA.PBTemplateActivitySectionId = T.SectionId
					WHERE
					PBTA.DeletedDate IS NULL

					-- Delete activities that are not in temp table but exist in db table
					Update PBTA Set
					PBTA.DeletedBy = @RequestingUserId
					,PBTA.DeletedDate = @CurrentDate
					FROM 
						PBTemplateActivity PBTA WITH (NOLOCK)
					JOIN
						PBTemplateActivitySection PBTAS WITH (NOLOCK)
						ON PBTAS.PBTemplateActivitySectionId = PBTA.PBTemplateActivitySectionId
					JOIN
						PBTemplateActivityGroup PBTAG WITH (NOLOCK)
						ON PBTAG.PBTemplateActivityGroupId = PBTAS.PBTemplateActivityGroupId
					LEFT JOIN
						#Tmp_PBTemplateActivity1 T 
						ON ISNULL(PBTA.PBActivityId, 0) = ISNULL(T.ActivityId, 0)
						AND PBTA.PBTemplateActivityId = T.PBTemplateActivityId 
						AND PBTA.PBTemplateActivitySectionId = T.SectionId
					Where
						PBTAG.PBTemplateId = @PBTemplateId
						AND T.ActivityId IS NULL
						AND T.PBTemplateActivityId IS NULL
						AND PBTA.PBActivityId IS NOT NULL
						AND PBTA.DeletedDate IS NULL
						AND PBTAS.DeletedDate IS NULL
						AND PBTAG.DeletedDate IS NULL

					-- Add new activities that are in temp table but not in db table.
					INSERT INTO PBTemplateActivity (PBActivityId, PBTemplateActivitySectionId, IsEvaluationRequired, IsAccuracyRequired, UseSet, TotalSets, TotalReps,AllowMultiRepsMeasurement, Tempo, DisplayOrder, Duration, CreatedBy, CreatedDate)
					SELECT T.ActivityId, T.SectionId, T.IsEvaluationRequired, T.IsAccuracyRequired, T.UseSet, T.TotalSets, T.TotalReps,T.AllowMultiRepsMeasurement, T.Tempo, T.DisplayOrder, T.ActivityDuration, @RequestingUserId, @CurrentDate 
					FROM #Tmp_PBTemplateActivity1 T
						LEFT JOIN
					PBTemplateActivity PBTA WITH (NOLOCK) ON PBTA.PBActivityId = T.ActivityId 
						AND PBTA.PBTemplateActivityId = T.PBTemplateActivityId 
						AND PBTA.PBTemplateActivitySectionId = T.SectionId
						AND PBTA.DeletedDate IS NULL
					WHERE
					PBTA.PBTemplateActivityId IS NULL

					PRINT 5
				END
				Commit Transaction UpdateTemplate
				SET @ReturnPrimaryID = CAST( @PBTemplateId AS VARCHAR(25))
				SET @MsgType='OK'
				SET @MsgText='Data updated successfully.'
			END TRY
			BEGIN CATCH
				Rollback Transaction UpdateTemplate
				-- Put error log
				SET @ReturnPrimaryID = '0'
				SET @MsgType='ERROR'
				SET @MsgText='An error occurred while saving.'
				
				INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
				Values(Error_number(),Error_Message(),'sp.ProgramTemplate.Update', 'Data Update error in ProgramTemplate.Update', Error_Line(), GetUtcDate(),@RequestingUserId);
				--select error_message(), error_line(), error_number()
			END CATCH
		END
	END
	ELSE /* Delete case */
	BEGIN
		IF EXISTS (SELECT 1 FROM EventMeta EM Where ProgramTemplateId = @PBTemplateId AND EM.DeletedDate IS NULL)
		BEGIN
			/*SET @ReturnPrimaryID = @PBTemplateId
			SET @MsgType='ERROR'
			SET @MsgText='Program Template cannot be updated as it is already used for an event. Please create another template.'
			RETURN;*/
			
			-- Inactivate the Program Template
			Update PBTemplate Set 
				InactivatedBy = @RequestingUserId
				,IsActive = 0
			Where 
				PBTemplateId = @PBTemplateId 
				AND DeletedDate IS NULL
			
			SET @ReturnPrimaryID = @PBTemplateId
			SET @MsgType = 'OK'
			SET @MsgText = 'Template inactivated';
			
		END
		BEGIN TRY
			Begin Transaction DeleteTemplate
			Update PBTemplateSports Set 
			DeletedBy = @RequestingUserId
			,DeletedDate = @CurrentDate
			Where 
			PBTemplateId = @PBTemplateId AND DeletedDate IS NULL

			Update PBTemplateAgeGroup Set 
			DeletedBy = @RequestingUserId
			,DeletedDate = @CurrentDate
			Where 
			PBTemplateId = @PBTemplateId AND DeletedDate IS NULL

			Select PBTemplateActivityGroupId into #TMP_DeletingTemplateActivityGroup from PBTemplateActivityGroup WITH (NOLOCK)
			WHERE 
			PBTemplateId = @PBTemplateId AND DeletedDate IS NULL

			Update PTA Set 
			PTA.DeletedBy = @RequestingUserId
			,PTA.DeletedDate = @CurrentDate
			FROM 
				PBTemplateActivity PTA
			INNER JOIN
				PBTemplateActivitySection PTAS
				ON PTAS.PBTemplateActivitySectionId = PTA.PBTemplateActivitySectionId
			Where 
				PTAS.PBTemplateActivityGroupId IN (Select PBTemplateActivityGroupId from #TMP_DeletingTemplateActivityGroup)
				AND PTA.DeletedDate IS NULL
			
			-- DELETE THE SECTION
			UPDATE [dbo].[PBTemplateActivitySection]
			SET
				DeletedBy = @RequestingUserId
				,DeletedDate = @CurrentDate
			WHERE
				PBTemplateActivityGroupId IN (Select PBTemplateActivityGroupId from #TMP_DeletingTemplateActivityGroup)

			Update PBTemplateActivityGroup Set
			DeletedBy = @RequestingUserId
			,DeletedDate = @CurrentDate
			Where 
			PBTemplateActivityGroupId IN (Select PBTemplateActivityGroupId from #TMP_DeletingTemplateActivityGroup)

			Update PBTemplate Set 
			DeletedBy = @RequestingUserId
			,DeletedDate = @CurrentDate
			Where 
			PBTemplateId = @PBTemplateId AND DeletedDate IS NULL

			Commit Transaction DeleteTemplate
			SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@PBTemplateId)
			SET @MsgType='OK'
			SET @MsgText='Data deleted successfully.'
		END TRY
		BEGIN CATCH
			Rollback Transaction DeleteTemplate
			SET @ReturnPrimaryID = '0'
			SET @MsgType='ERROR'
			SET @MsgText='An error occurred while processing.'
		END CATCH
	END
END