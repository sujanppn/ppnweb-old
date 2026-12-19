/*
Created by:      Vivek Shrestha
Created Date:    10/6/2015
Desc:            To Insert/Update/Delete Data in ProgramTemplate
Test: 

Declare @ReturnPrimaryId VARCHAR(20), @MsgType VARCHAR(10), @MsgText VARCHAR(100)
EXEC [dbo].[sp.ProgramTemplate.Update]
	@ActionType = 'ADD'
	,@PBTemplateId = 0
	,@PBTemplateName = 'New From SP PB1'
	,@Description = ''
	,@ProgramTypeId = 4
	,@PBTemplateCategoryId = 2
	,@PBSkillLevelId = 2
	,@MinimumAge = 10
	,@OrganizationId = 2
	,@SecurityType = 'PR'
	,@Price = 0.0
	,@CanMakeCopy  = 0
	,@SportsIds  = '1'
	,@AgeGroupIds = '13'
	,@ActivityGroupXML = '<ArrayOfActivityGroup>
<ActivityGroup>
  <TemplateActivityGroupId>0</TemplateActivityGroupId> 
  <ActivityGroupId>10</ActivityGroupId> 
  <Duration>15</Duration> 
  <ActivityCount>2</ActivityCount> 
  <SituationCount>1</SituationCount> 
<ArrayOfSituation>
<Situation>
  <SituationName>Section 1</SituationName> 
<ArrayOfActivity>
<Activity>
  <ActivityId>210</ActivityId> 
  <ActivityDuration>10</ActivityDuration> 
  <MeasurementUnitId>30</MeasurementUnitId> 
  <MeasurementTypeId>3</MeasurementTypeId> 
  <MeasurementUnitId2>0</MeasurementUnitId2> 
  <MeasurementTypeId2>0</MeasurementTypeId2> 
  <MeasurementUnitId3>0</MeasurementUnitId3> 
  <MeasurementTypeId3>0</MeasurementTypeId3> 
  <IsEvaluationRequired>false</IsEvaluationRequired> 
  <IsAccuracyRequired>false</IsAccuracyRequired> 
  <UseSet>true</UseSet> 
  <TotalSets>3</TotalSets> 
  <TotalReps>5</TotalReps> 
  <Tempo /> 
  <DisplayOrder>0</DisplayOrder> 
  </Activity>
<Activity>
  <ActivityId>73</ActivityId> 
  <ActivityDuration>5</ActivityDuration> 
  <MeasurementUnitId>16</MeasurementUnitId> 
  <MeasurementTypeId>5</MeasurementTypeId> 
  <MeasurementUnitId2>0</MeasurementUnitId2> 
  <MeasurementTypeId2>0</MeasurementTypeId2> 
  <MeasurementUnitId3>0</MeasurementUnitId3> 
  <MeasurementTypeId3>0</MeasurementTypeId3> 
  <IsEvaluationRequired>false</IsEvaluationRequired> 
  <IsAccuracyRequired>false</IsAccuracyRequired> 
  <UseSet>false</UseSet> 
  <TotalSets>1</TotalSets> 
  <TotalReps>1</TotalReps> 
  <Tempo /> 
  <DisplayOrder>1</DisplayOrder> 
  </Activity>
  </ArrayOfActivity>
  </Situation>
  </ArrayOfSituation>
  </ActivityGroup>
<ActivityGroup>
  <TemplateActivityGroupId>0</TemplateActivityGroupId> 
  <ActivityGroupId>11</ActivityGroupId> 
  <Duration>0</Duration> 
  <ActivityCount>0</ActivityCount> 
  <SituationCount>0</SituationCount> 
  <ArrayOfSituation /> 
  </ActivityGroup>
  </ArrayOfActivityGroup>'
	,@Notes = ''
	,@IsPublished = 1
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
*/

ALTER PROC [dbo].[sp.ProgramTemplate.Update]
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
				VALUES
					(@PBTemplateName, @Description, @ProgramTypeId, @PBSkillLevelId, @PBTemplateCategoryId, @MinimumAge, @SecurityType, @Price, @CanMakeCopy, @Notes, @OrganizationId, @IsPublished,@UseScore, @RequestingUserId, @CurrentDate)

				Set @PBTemplateId = @@IDENTITY

				SELECT CAST(items AS INT) SportsId INTO #TMP_SportsArray from dbo.SplitBy(@SportsIds,',')
				INSERT INTO PBTemplateSports(PBTemplateId, SportsId, CreatedBy, CreatedDate)
				SELECT
					@PBTemplateId, PBTS.SportsId, @RequestingUserId, @CurrentDate from #TMP_SportsArray PBTS

				INSERT INTO PBTemplateAgeGroup(PBTemplateId, AgeGroupId, CreatedBy, CreatedDate)
				SELECT
					@PBTemplateId, CAST(items AS INT), @RequestingUserId, @CurrentDate from dbo.SplitBy(@AgeGroupIds,',')
				
				-- inserting xml data into table format
				SELECT
					ROW_NUMBER() OVER(ORDER BY T.C.value('TemplateActivityGroupId[1]','INT')) AS RowId
					,T.C.value('TemplateActivityGroupId[1]','INT') AS TemplateActivityGroupId
					,T.C.value('ActivityGroupId[1]','INT') AS ActivityGroupId
					,T.C.value('Duration[1]','INT') * 60 AS Duration
					,T.C.value('ActivityCount[1]','INT') AS ActivityCount
					,T.C.value('SituationCount[1]','INT') AS SituationCount
				INTO
					#Tmp_PBTemplateActivityGroups
				FROM
					@ActivityGroupXML.nodes('/ArrayOfActivityGroup/ActivityGroup') T(C)

				INSERT INTO PBTemplateActivityGroup(PBTemplateId, ActivityGroupId, Duration, ActivityCount, SituationCount, CreatedBy, CreatedDate)
				SELECT @PBTemplateId, ActivityGroupId, Duration, ActivityCount, SituationCount, @RequestingUserId, @CurrentDate FROM #Tmp_PBTemplateActivityGroups

				SELECT
					ROW_NUMBER() OVER(ORDER BY T.C.value('../../../../ActivityGroupId[1]','INT'),T.C.value('../../SituationName[1]','VARCHAR(200)') ,T.C.value('DisplayOrder[1]','INT')) AS RowId
					, @PBTemplateId AS TemplateId
					,T.C.value('../../../../TemplateActivityGroupId[1]','INT') AS TemplateActivityGroupId
					,T.C.value('../../../../ActivityGroupId[1]','INT') AS ActivityGroupId
					,T.C.value('../../SituationName[1]','VARCHAR(200)') AS SituationName
					,T.C.value('ActivityId[1]','INT') AS ActivityId 
					,T.C.value('ActivityDuration[1]','INT') * 60 AS ActivityDuration
					,T.C.value('MeasurementTypeId[1]','INT') AS MeasurementTypeId
					,T.C.value('MeasurementUnitId[1]','INT') AS MeasurementUnitId
					,T.C.value('MeasurementTypeId2[1]','INT') AS MeasurementTypeId2
					,T.C.value('MeasurementUnitId2[1]','INT') AS MeasurementUnitId2
					,T.C.value('MeasurementTypeId3[1]','INT') AS MeasurementTypeId3
					,T.C.value('MeasurementUnitId3[1]','INT') AS MeasurementUnitId3
					,T.C.value('IsEvaluationRequired[1]','BIT') AS IsEvaluationRequired
					,T.C.value('IsAccuracyRequired[1]','BIT') AS IsAccuracyRequired
					,T.C.value('UseSet[1]','BIT') AS UseSet
					,T.C.value('TotalSets[1]','INT') AS TotalSets
					,T.C.value('TotalReps[1]','INT') AS TotalReps
					,T.C.value('Tempo[1]','VARCHAR(10)') AS Tempo
					,T.C.value('DisplayOrder[1]','INT') AS DisplayOrder
				INTO
					#Tmp_PBTemplateActivity
				FROM
					@ActivityGroupXML.nodes('/ArrayOfActivityGroup/ActivityGroup/ArrayOfSituation/Situation/ArrayOfActivity/Activity') T(C)
				
				Update #Tmp_PBTemplateActivity Set ActivityId = NULL
				WHERE ActivityId = 0
				Update #Tmp_PBTemplateActivity Set MeasurementUnitId = NULL
				WHERE MeasurementUnitId = 0
				Update #Tmp_PBTemplateActivity Set MeasurementTypeId = NULL
				WHERE MeasurementTypeId = 0
				
				Update #Tmp_PBTemplateActivity Set MeasurementUnitId2 = NULL
				WHERE MeasurementUnitId2 = 0
				Update #Tmp_PBTemplateActivity Set MeasurementTypeId2 = NULL
				WHERE MeasurementTypeId2 = 0
				
				Update #Tmp_PBTemplateActivity Set MeasurementUnitId3 = NULL
				WHERE MeasurementUnitId3 = 0
				Update #Tmp_PBTemplateActivity Set MeasurementTypeId3 = NULL
				WHERE MeasurementTypeId3 = 0

				Update #Tmp_PBTemplateActivity 
				Set TemplateActivityGroupId = PBTemplateActivityGroupId 
				from PBTemplateActivityGroup PBTAG WITH (NOLOCK) 
				WHERE 
				TemplateId = @PBTemplateId 
				AND PBTAG.PBTemplateId = #Tmp_PBTemplateActivity.TemplateId
				AND PBTAG.ActivityGroupId = #Tmp_PBTemplateActivity.ActivityGroupId

				INSERT INTO PBTemplateActivity (PBTemplateActivityGroupId, PBActivityId, SituationName, MeasurementTypeId, MeasurementUnitId, MeasurementTypeId2, MeasurementUnitId2, MeasurementTypeId3, MeasurementUnitId3, IsEvaluationRequired, IsAccuracyRequired, UseSet, TotalSets, TotalReps, Tempo, DisplayOrder, Duration, CreatedBy, CreatedDate)
				SELECT TemplateActivityGroupId, ActivityId, SituationName, MeasurementTypeId, MeasurementUnitId, MeasurementTypeId2, MeasurementUnitId2, MeasurementTypeId3, MeasurementUnitId3, IsEvaluationRequired, IsAccuracyRequired, UseSet, TotalSets, TotalReps, Tempo, DisplayOrder, ActivityDuration, @RequestingUserId, @CurrentDate FROM #Tmp_PBTemplateActivity
			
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
			BEGIN TRY
				DECLARE @isValidSecurityType BIT = 0
				Declare @templateSecurityType VARCHAR(3) = ''
				-- IF TEMPLATE IS ALREADY USED IN ANY EVENT
				IF EXISTS (SELECT 1 FROM [dbo].[PlayerActivityMeasurement] PAM WITH (NOLOCK)
							JOIN PBTemplateActivity PTA ON PTA.PBTemplateActivityId = PAM.PBTemplateActivityId
							JOIN PBTemplateActivityGroup PTAG ON PTA.PBTemplateActivityGroupId = PTAG.PBTemplateActivityGroupId
							WHERE PTAG.PBTemplateId = @PBTemplateId
							AND PAM.DeletedDate IS NULL
							AND PTA.DeletedDate IS NULL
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
					SET @ReturnPrimaryID = @PBTemplateId
					SET @MsgType='OK'
					SET @MsgText = 'Only some fields are updated because the template is already used for an event'
					--SET @MsgText='Program Template cannot be updated as it is already used for an event. Please create another Program Template.'
				END
				ELSE
				BEGIN
					BEGIN Transaction UpdateTemplate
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
				
					--Select * from PBTemplateActivityGroup
				
					-- inserting xml data into table format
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
						@ActivityGroupXML.nodes('/ArrayOfActivityGroup/ActivityGroup') T(C)

					Update PBTemplateActivity Set DeletedBy = @RequestingUserId, DeletedDate = @CurrentDate 
					Where PBTemplateActivityGroupId IN (
						Select PBTemplateActivityGroupId 
						FROM PBTemplateActivityGroup 
							WHERE PBTemplateId = @PBTemplateId 
							AND ActivityGroupId NOT IN (Select ActivityGroupId from #Tmp_PBTemplateActivityGroups1)
							AND DeletedDate IS NULL
					)

					Update PBTemplateActivityGroup Set DeletedBy = @RequestingUserId, DeletedDate = @CurrentDate 
					Where
						PBTemplateId = @PBTemplateId AND ActivityGroupId NOT IN (Select ActivityGroupId from #Tmp_PBTemplateActivityGroups1)
						AND DeletedDate IS NULL

					Update PBTemplateActivityGroup Set 
					Duration = T.Duration
					,ActivityCount = T.ActivityCount
					,SituationCount = T.SituationCount
					,UpdatedBy = @RequestingUserId
					,UpdatedDate = @CurrentDate
					FROM #Tmp_PBTemplateActivityGroups1 T
						LEFT JOIN
						PBTemplateActivityGroup PBTAG WITH (NOLOCK) ON T.ActivityGroupId = PBTAG.ActivityGroupId AND PBTAG.PBTemplateId = @PBTemplateId
						WHERE 
						PBTAG.DeletedDate IS NULL

					INSERT INTO PBTemplateActivityGroup(PBTemplateId, ActivityGroupId, Duration, ActivityCount, SituationCount, CreatedBy, CreatedDate)
					SELECT @PBTemplateId, T.ActivityGroupId, T.Duration, T.ActivityCount, T.SituationCount, @RequestingUserId, @CurrentDate 
					FROM #Tmp_PBTemplateActivityGroups1 T
						LEFT JOIN
						PBTemplateActivityGroup PBTAG WITH (NOLOCK) ON T.ActivityGroupId = PBTAG.ActivityGroupId AND PBTAG.PBTemplateId = @PBTemplateId
						WHERE 
						PBTAG.PBTemplateActivityGroupId IS NULL AND PBTAG.DeletedDate IS NULL
					SELECT
						ROW_NUMBER() OVER(ORDER BY T.C.value('../../../../ActivityGroupId[1]','INT'),T.C.value('../../SituationName[1]','VARCHAR(200)') ,T.C.value('DisplayOrder[1]','INT')) AS RowId
						, @PBTemplateId AS TemplateId
						,T.C.value('../../../../TemplateActivityGroupId[1]','INT') AS TemplateActivityGroupId
						,T.C.value('../../../../ActivityGroupId[1]','INT') AS ActivityGroupId
						,T.C.value('../../SituationName[1]','VARCHAR(200)') AS SituationName
						,T.C.value('ActivityId[1]','INT') AS ActivityId 
						,T.C.value('ActivityDuration[1]','INT') * 60  AS ActivityDuration
						,T.C.value('MeasurementTypeId[1]','INT') AS MeasurementTypeId
						,T.C.value('MeasurementUnitId[1]','INT') AS MeasurementUnitId
						,T.C.value('MeasurementTypeId2[1]','INT') AS MeasurementTypeId2
						,T.C.value('MeasurementUnitId2[1]','INT') AS MeasurementUnitId2
						,T.C.value('MeasurementTypeId3[1]','INT') AS MeasurementTypeId3
						,T.C.value('MeasurementUnitId3[1]','INT') AS MeasurementUnitId3
						,T.C.value('IsEvaluationRequired[1]','BIT') AS IsEvaluationRequired
						,T.C.value('IsAccuracyRequired[1]','BIT') AS IsAccuracyRequired
						,T.C.value('UseSet[1]','BIT') AS UseSet
						,T.C.value('TotalSets[1]','INT') AS TotalSets
						,T.C.value('TotalReps[1]','INT') AS TotalReps
						,T.C.value('Tempo[1]','VARCHAR(10)') AS Tempo
						,T.C.value('DisplayOrder[1]','INT') AS DisplayOrder
					INTO
						#Tmp_PBTemplateActivity1
					FROM
						@ActivityGroupXML.nodes('/ArrayOfActivityGroup/ActivityGroup/ArrayOfSituation/Situation/ArrayOfActivity/Activity') T(C)

					-- Update TemplateActivityGroupId in temp table from db table
					Update #Tmp_PBTemplateActivity1 
					Set TemplateActivityGroupId = PBTemplateActivityGroupId 
					from PBTemplateActivityGroup PBTAG WITH (NOLOCK) 
					WHERE 
					TemplateId = @PBTemplateId 
					AND PBTAG.PBTemplateId = #Tmp_PBTemplateActivity1.TemplateId
					AND PBTAG.ActivityGroupId = #Tmp_PBTemplateActivity1.ActivityGroupId

					Update #Tmp_PBTemplateActivity1 Set ActivityId = NULL
					WHERE ActivityId = 0
					Update #Tmp_PBTemplateActivity1 Set MeasurementUnitId = NULL
					WHERE MeasurementUnitId = 0
					Update #Tmp_PBTemplateActivity1 Set MeasurementTypeId = NULL
					WHERE MeasurementTypeId = 0
					
					Update #Tmp_PBTemplateActivity1 Set MeasurementUnitId2 = NULL
					WHERE MeasurementUnitId2 = 0
					Update #Tmp_PBTemplateActivity1 Set MeasurementTypeId2 = NULL
					WHERE MeasurementTypeId2 = 0
					
					Update #Tmp_PBTemplateActivity1 Set MeasurementUnitId3 = NULL
					WHERE MeasurementUnitId3 = 0
					Update #Tmp_PBTemplateActivity1 Set MeasurementTypeId3 = NULL
					WHERE MeasurementTypeId3 = 0

					-- Update existing activity situation name, display order and duration from temp table that are existing in db table also
					Update PBTemplateActivity Set
					SituationName = T.SituationName
					,MeasurementTypeId = T.MeasurementTypeId
					,MeasurementUnitId = T.MeasurementUnitId
					,MeasurementTypeId2 = T.MeasurementTypeId2
					,MeasurementUnitId2 = T.MeasurementUnitId2
					,MeasurementTypeId3 = T.MeasurementTypeId3
					,MeasurementUnitId3 = T.MeasurementUnitId3
					,IsEvaluationRequired= T.IsEvaluationRequired
					,IsAccuracyRequired = T.IsAccuracyRequired
					,UseSet = T.UseSet
					,TotalSets = T.TotalSets
					,TotalReps = T.TotalReps
					,Tempo = T.Tempo
					,DisplayOrder = T.DisplayOrder
					,Duration = T.ActivityDuration
					,UpdatedBy = @RequestingUserId
					,UpdatedDate = @CurrentDate
					FROM #Tmp_PBTemplateActivity1 T
					INNER JOIN
					PBTemplateActivity PBTA WITH (NOLOCK) ON PBTA.PBActivityId = T.ActivityId AND PBTA.PBTemplateActivityGroupId = T.TemplateActivityGroupId AND PBTA.SituationName = T.SituationName
					WHERE
					PBTA.DeletedDate IS NULL

					-- Delete activities that are not in temp table but exist in db table
					Update PBTA Set
					PBTA.DeletedBy = @RequestingUserId
					,PBTA.DeletedDate = @CurrentDate
					FROM 
						PBTemplateActivity PBTA WITH (NOLOCK)
					LEFT JOIN
						#Tmp_PBTemplateActivity1 T 
						ON PBTA.PBActivityId = T.ActivityId 
						AND PBTA.PBTemplateActivityGroupId = T.TemplateActivityGroupId 
						AND PBTA.SituationName = T.SituationName
					Where
						T.ActivityId IS NULL
						AND PBTA.DeletedDate IS NULL
						AND PBTA.PBTemplateActivityGroupId IN (SELECT PBTemplateActivityGroupId 
																FROM PBTemplateActivityGroup 
																WHERE PBTemplateId = @PBTemplateId
																AND DeletedDate IS NULL)
								
						--AND PBTA.PBTemplateActivityGroupId IN (Select TemplateActivityGroupId from #Tmp_PBTemplateActivity1)

					-- Add new activities that are in temp table but not in db table.
					INSERT INTO PBTemplateActivity (PBTemplateActivityGroupId, PBActivityId, SituationName, MeasurementTypeId, MeasurementUnitId, MeasurementTypeId2, MeasurementUnitId2, MeasurementTypeId3, MeasurementUnitId3, IsEvaluationRequired, IsAccuracyRequired, UseSet, TotalSets, TotalReps, Tempo, DisplayOrder, Duration, CreatedBy, CreatedDate)
					SELECT T.TemplateActivityGroupId, T.ActivityId, T.SituationName, T.MeasurementTypeId, T.MeasurementUnitId, T.MeasurementTypeId2, T.MeasurementUnitId2, T.MeasurementTypeId3, T.MeasurementUnitId3, T.IsEvaluationRequired, T.IsAccuracyRequired, T.UseSet, T.TotalSets, T.TotalReps, T.Tempo, T.DisplayOrder, T.ActivityDuration, @RequestingUserId, @CurrentDate 
					FROM #Tmp_PBTemplateActivity1 T
						LEFT JOIN
					PBTemplateActivity PBTA WITH (NOLOCK) ON PBTA.PBActivityId = T.ActivityId 
						AND PBTA.PBTemplateActivityGroupId = T.TemplateActivityGroupId 
						AND PBTA.SituationName = T.SituationName 
						AND PBTA.DeletedDate IS NULL
					WHERE
					PBTA.PBTemplateActivityId IS NULL

					Commit Transaction UpdateTemplate
					SET @ReturnPrimaryID = CAST( @PBTemplateId AS VARCHAR(25))
					SET @MsgType='OK'
					SET @MsgText='Data updated successfully.'
				END
			END TRY
			BEGIN CATCH
				Rollback Transaction UpdateTemplate
				-- Put error log
				SET @ReturnPrimaryID = '0'
				SET @MsgType='ERROR'
				SET @MsgText='An error occurred while saving.'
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

			Update PBTemplateActivity Set 
			DeletedBy = @RequestingUserId
			,DeletedDate = @CurrentDate
			Where 
			PBTemplateActivityGroupId IN (Select PBTemplateActivityGroupId from #TMP_DeletingTemplateActivityGroup)
			AND DeletedDate IS NULL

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