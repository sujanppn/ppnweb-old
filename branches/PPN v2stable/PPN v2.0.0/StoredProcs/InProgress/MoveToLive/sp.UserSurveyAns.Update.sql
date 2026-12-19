/* THIS PROCEDURE IS USED TO SAVE PLAYER SURVEY ANSWER
@Created By: Manoj Kumar Shrestha
Created Date: 31-Mar-2016

Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)
Exec  [dbo].[sp.UserSurveyAns.Update]
	@SurveyUserId = 0 
	,@SurveyId	 =0
	,@EventMetaId  =0
	,@IsSubmitted	 =0
	,@SurveyAnsXML = 
		'<ArrayOfSurveyAns> 
			<SurveyAns> 
				<QuestionId>1</QuestionId> 
				<AnsOptionId> </AnsOptionId>
				<AnsText> </AnsText>
				<Bodyparts> 
					<Bodypart>
						<BodypartId>1</BodypartId>
						<BodyPainTypeId>1</BodyPainTypeId>
						<Severity>4</Severity>
					</Bodypart>
					<Bodypart>
						<BodypartId> </BodypartId>
						<BodyPainTypeId>1</BodyPainTypeId>
						<Severity>4</Severity>
					</Bodypart>
				</Bodyparts>
				
			</SurveyAns>
			<SurveyAns> 
				<QuestionId>2</QuestionId> 
				<AnsOptionId> </AnsOptionId>
				<AnsText> </AnsText>
				<Bodyparts> 
					<Bodypart>
						<BodypartId>1</BodypartId>
						<BodyPainTypeId>1</BodyPainTypeId>
						<Severity>4</Severity>
					</Bodypart>
					<Bodypart>
						<BodypartId> </BodypartId>
						<BodyPainTypeId>1</BodyPainTypeId>
						<Severity>4</Severity>
					</Bodypart>
				</Bodyparts>
			</SurveyAns>
		</ArrayOfSurveyAns>'
	,@RequestingUserId = NULL
	,@MsgType = @MsgType OUTPUT
	,@MsgText = @MsgText OUTPUT
	
SELECT @MsgType, @MsgText
	

*/
/*	
@Updated By : 
Updated Date : 
Changed Remarks : 
*/


ALTER PROCEDURE [dbo].[sp.UserSurveyAns.Update]
(
	@UserSurveyId	INT =0
	,@SurveyId	INT =0
	,@EventMetaId BIGINT =0
	,@IsSubmitted	BIT =0
	,@SurveyAnsXML	XML
	,@UserId		INT 
	,@RequestingUserId	INT = NULL
	,@MsgType		VARCHAR(10) =	NULL OUTPUT
	,@MsgText		VARCHAR(200) =	NULL OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	
	DECLARE @CurrentDate DATETIME = GETUTCDATE();
	
	IF EXISTS (SELECT 1 FROM [dbo].[UserSurvey] WITH (NOLOCK)
				WHERE UserSurveyId = @UserSurveyId
				AND DeletedDate IS NULL)
	BEGIN
	
		--======== Survey Ans ======
		SELECT
			ROW_NUMBER() OVER(ORDER BY doc.col.value('QuestionId[1]','int')) AS ID
			, @UserSurveyId AS UserSurveyId
			, doc.col.value('QuestionId[1]','INT') As QuestionId
			, doc.col.value('AnsOptionId[1]','INT') As AnsOptionId
			, doc.col.value('AnsText[1]','NVARCHAR(MAX)') As AnsText
		INTO #SuveyAns
		FROM @SurveyAnsXML.nodes('/ArrayOfSurveyAns/SurveyAns') doc(col)
		
		SELECT  T.Id,T.UserSurveyId,T.QuestionId, T.AnsOptionId, T.AnsText INTO #CheckboxSurveyAns
		FROM
			#SuveyAns T
		INNER JOIN	
			SurveyQuestion SQ
			ON T.questionId = SQ.questionId
		INNER JOIN
			QuestionType QT
			ON QT.QuestionTypeId = SQ.QuestionTypeId
		WHERE 
			QT.LookupName = 'checkbox'
		
		SELECT  T.Id,T.UserSurveyId,T.QuestionId, T.AnsOptionId, T.AnsText INTO #NoCheckboxSurveyAns
		FROM
			#SuveyAns T
		INNER JOIN	
			SurveyQuestion SQ
			ON T.questionId = SQ.questionId
		INNER JOIN
			QuestionType QT
			ON QT.QuestionTypeId = SQ.QuestionTypeId
		WHERE 
			QT.LookupName <> 'checkbox'
		
		--SELECT * INTO ##TmpSurveyAns from 	#SuveyAns
		
		BEGIN TRANSACTION Survey
		BEGIN TRY
			MERGE INTO [dbo].[UserSurveyAns] UAS
			USING #NoCheckboxSurveyAns SA
				ON UAS.UserSurveyId = SA.UserSurveyId
				AND UAS.QuestionId = SA.QuestionId
			WHEN MATCHED THEN
				UPDATE
					SET UAS.AnsOptionId = (CASE WHEN SA.AnsOptionId = 0 THEN NULL ELSE SA.AnsOptionId END)
						, UAS.AnsText = SA.AnsText
						, UAS.UpdatedDate = @CurrentDate
			WHEN NOT MATCHED BY TARGET THEN
				INSERT (UserSurveyId, QuestionId, AnsOptionId, AnsText, CreatedDate)
				VALUES (SA.UserSurveyId, SA.QuestionId, (CASE WHEN SA.AnsOptionId = 0 THEN NULL ELSE SA.AnsOptionId END), SA.AnsText, GETUTCDATE());
			
		END TRY
		BEGIN CATCH
			ROLLBACK TRANSACTION Survey
			INSERT INTO Errorlog
			( ErrorMessage)
			Values
			(cast(@SurveyAnsXML as varchar(max)));
			SET @MsgType = 'ERROR'
			SET @MsgText = 'ERROR'
			RETURN;
		END CATCH
		
		--- for check box ans update
		BEGIN TRY
			INSERT INTO UserSurveyAns
			(UserSurveyId, QuestionId, AnsOptionId, AnsText, CreatedDate)
			SELECT SA.UserSurveyId, SA.QuestionId, SA.AnsOptionId, SA.AnsText, @CurrentDate
			FROM
				#CheckboxSurveyAns SA
			LEFT JOIN
				UserSurveyAns UAS
				ON UAS.UserSurveyId = SA.UserSurveyId
				AND UAS.QuestionId = SA.QuestionId
				AND UAS.AnsOptionId = SA.AnsOptionId
			WHERE 
				UAS.UserSurveyAnsId IS NULL;
				
			DELETE UAS
			FROM
				UserSurveyAns UAS
			INNER JOIN
				#CheckboxSurveyAns SA
				ON UAS.UserSurveyId = SA.UserSurveyId
				AND UAS.QuestionId = SA.QuestionId
			WHERE 
				UAS.AnsOptionId NOT IN (SELECT SA1.AnsOptionId FROM
											UserSurveyAns UAS1
										INNER JOIN
											#CheckboxSurveyAns SA1
											ON UAS1.UserSurveyId = SA1.UserSurveyId
											AND UAS1.QuestionId = SA1.QuestionId)
		END TRY
		BEGIN CATCH
			ROLLBACK TRANSACTION Survey
			INSERT INTO Errorlog
			( ErrorMessage)
			Values
			(cast(@SurveyAnsXML as varchar(max)));
			SET @MsgType = 'ERROR'
			SET @MsgText = 'ERROR on Checkbox ans update'
			RETURN;
		END CATCH;
		
		/*
		BEGIN TRY
			MERGE INTO [dbo].[UserSurveyAns] UAS
			USING #CheckboxSurveyAns SA
				ON UAS.UserSurveyId = SA.UserSurveyId
				AND UAS.QuestionId = SA.QuestionId
				AND UAS.AnsOptionId = SA.AnsOptionId
			WHEN NOT MATCHED BY TARGET THEN
				INSERT (UserSurveyId, QuestionId, AnsOptionId, AnsText, CreatedDate)
				VALUES (SA.UserSurveyId, SA.QuestionId, (CASE WHEN SA.AnsOptionId = 0 THEN NULL ELSE SA.AnsOptionId END), SA.AnsText, GETUTCDATE())
			--WHEN NOT MATCHED BY SOURCE THEN
				--DELETE;
		END TRY
		BEGIN CATCH
			ROLLBACK TRANSACTION Survey
			INSERT INTO Errorlog
			( ErrorMessage)
			Values
			(cast(@SurveyAnsXML as varchar(max)));
			SET @MsgType = 'ERROR'
			SET @MsgText = 'ERROR on Checkbox ans update'
			RETURN;
		END CATCH*/
			
		--==== Suvey Ans for with multi select body parts 
		SELECT
			ROW_NUMBER() OVER(ORDER BY doc.col.value('QuestionId[1]','int')) AS ID
			, UAS.UserSurveyAnsId AS UserSurveyAnsId
			--, doc.col.value('../../QuestionId[1]','INT') As QuestionId
			, (CASE WHEN doc.col.value('BodypartId[1]','INT') = 0 THEN NULL ELSE  doc.col.value('BodypartId[1]','INT') END) As BodypartId
			, (CASE WHEN doc.col.value('BodyPainTypeId[1]','INT') = 0 THEN NULL ELSE doc.col.value('BodyPainTypeId[1]','INT') END) AS BodyPainTypeId
			, doc.col.value('Severity[1]','INT') AS Severity
			--,QT.LookupName AS QuestionTypeLookUpName
		INTO #SuveyAnsBodyparts
		FROM @SurveyAnsXML.nodes('/ArrayOfSurveyAns/SurveyAns/Bodyparts/Bodypart') doc(col)
		INNER JOIN
			[dbo].[UserSurveyAns] UAS
			ON UAS.QuestionId = doc.col.value('../../QuestionId[1]','INT')
		INNER JOIN	
			SurveyQuestion SQ
			ON UAS.questionId = SQ.questionId
		INNER JOIN
			QuestionType QT
			ON QT.QuestionTypeId = SQ.QuestionTypeId
		WHERE
			UAS.UserSurveyId = @UserSurveyId
			AND QT.LookupName <> 'checkbox';
			
		--=== UPDATING DATA IN UserSurveyAnsBodyparts TABLE
		BEGIN TRY
			MERGE INTO [dbo].[UserSurveyAnsBodyparts] USABP
			USING #SuveyAnsBodyparts SABP
				ON USABP.UserSurveyAnsId = SABP.UserSurveyAnsId
				AND USABP.BodypartId = SABP.BodypartId
				--AND SABP.QuestionTypeLookUpName <> 'checkbox'
			WHEN MATCHED THEN
				UPDATE SET
				USABP.BodyPainTypeId = SABP.BodyPainTypeId
				, USABP.Severity = SABP.Severity
				,USABP.UpdatedDate = GETUTCDATE()
			WHEN NOT MATCHED BY TARGET THEN
				INSERT (UserSurveyAnsId, BodypartId, BodyPainTypeId, Severity, CreatedDate)
				VALUES(SABP.UserSurveyAnsId,SABP.BodypartId,SABP.BodyPainTypeId, SABP.Severity, GETUTCDATE());
			--WHEN NOT MATCHED BY SOURCE AND USABP.UserSurveyAnsId = SABP.UserSurveyAnsId THEN
			--	DELETE ;
		END TRY
		BEGIN CATCH
			ROLLBACK TRANSACTION Survey
			INSERT INTO Errorlog
			( ErrorMessage)
			Values
			(cast(@SurveyAnsXML as varchar(max)));
			
			SET @MsgType = 'ERROR'
			SET @MsgText = 'ERROR on SurveyAnsBodyparts update'
			RETURN;
		END CATCH
		
		DELETE USABP
		FROM 
			[dbo].[UserSurveyAnsBodyparts] USABP
		LEFT JOIN
			#SuveyAnsBodyparts SABP
			ON USABP.UserSurveyAnsId = SABP.UserSurveyAnsId
			AND USABP.BodypartId = SABP.BodypartId
		WHERE
			USABP.UserSurveyAnsId IN (SELECT UserSurveyAnsId FROM #SuveyAnsBodyparts)
			AND SABP.UserSurveyAnsId IS NULL;
			
		
			
			
		UPDATE
			[dbo].[UserSurvey]
		SET
			IsSubmitted = @IsSubmitted
			,UpdatedDate = @CurrentDate
			,UpdatedBy = @RequestingUserId
		WHERE
			UserSurveyId = @UserSurveyId
			
		COMMIT TRANSACTION Survey
		
		SET @MsgType = 'OK'
		SET @MsgText = 'Data Updated Successfully'
		
		DROP TABLE #SuveyAns;
	END;
END;

