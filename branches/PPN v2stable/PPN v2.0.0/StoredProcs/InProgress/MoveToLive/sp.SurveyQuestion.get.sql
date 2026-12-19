/* This Procedure is used to get question list of Survey in JSON format
Created by:      Manoj Kumar Shrestha
Created Date:    29-Mar-2016
Desc:            To Get Data From [dbo].[Survey], [SurveyQuestion], [QuestionOption] 
Test: 
	DECLARE @SurveyQuestionJson		VARCHAR(MAX)

	EXEC [dbo].[sp.SurveyQuestion.get]
	@SurveyId = 1
	,@RequestingUserId = 0
	,@SurveyQuestionJson = @SurveyQuestionJson OUTPUT

	SELECT @SurveyQuestionJson	AS SurveyQuestionJson

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

alter PROCEDURE [dbo].[sp.SurveyQuestion.get]
(
	@SurveyId		INT 
	,@RequestingUserId INT = NULL
	,@SurveyQuestionJson		NVARCHAR(MAX)  OUTPUT
)
AS
BEGIN

	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	--SET @SurveyQuestionJson = ''
	
	SET @SurveyQuestionJson = (SELECT  '{"SurveyId":' + CAST(S.SurveyId AS VARCHAR(6)) + ','
		+ '"SurveyCode":"' + ISNULL(S.SurveyCode,'') + '",'
		+ '"SurveyName":"' + ISNULL(S.SurveyName,'') + '",'
		+ '"SurveyDescription":"' + ISNULL(S.SurveyDescription,'') + '",'
		+ '"OrganizationId":'+ ISNULL(CAST(S.OrganizationId AS VARCHAR(6)),'') + ','
		
		+ '"SurveyPages": [' + 
		STUFF((SELECT ', ' + '{ "PageNumber":' + ISNULL(CAST(PageNumber AS VARCHAR(2)),'') + ','

			+ '"SurveyQuestion": [' +
			STUFF((SELECT ', ' + '{"QuestionId":' + CAST(QuestionId AS VARCHAR(10)) + ','
				+ '"Question":"' +  SQ. Question + '",'
				+ '"QuestionTypeId":' + CAST(SQ.QuestionTypeId AS VARCHAR(2))+ ','
				+ '"QuestionTypeName":"' + QT.QuestionTypeName + '",'
				+ '"QuestionTypeLookUpName":"' + QT.LookupName + '",'
				+ '"QuestionNo":' + CAST(SQ.QuestionNumber AS VARCHAR(3)) + ','
				--+ '"PageNumber":' + CAST(SQ.PageNumber AS VARCHAR(2)) + ','
			
				+'"QuestionOption": [' +
				ISNULL(STUFF(( SELECT  ', ' + '{"QuestionOptionId":' + CAST(QO.QuestionOptionId AS VARCHAR(10)) + ','
					+ '"OptionText":"' + QO.OptionText + '",'
					+ '"DisplayOrder":' + CAST(QO.DisplayOrder AS VARCHAR(2)) + ','
					+ '"HasBodyParts":' + CAST(ISNULL(QO.HasBodyParts,0) AS VARCHAR(1)) + ','
					+ '"CanWrite":' + CAST(ISNULL(QO.CanWrite,0) AS VARCHAR(1)) + '}'
			
					FROM 
						[dbo].[QuestionOption] QO WITH (NOLOCK)
					WHERE 
						QO.QuestionId = SQ.QuestionId
						AND Qo.DeletedDate IS NULL
					FOR XML PATH(''), root('Mystring'),type).value('/Mystring[1]','varchar(max)'), 1, 2,''),'')
					+']'
				+'}'
				FROM 
					[dbo].[SurveyQuestion] SQ WITH (NOLOCK)
				INNER JOIN
					[dbo].[QuestionType] QT WITH (NOLOCK)
					ON SQ.QuestionTypeId = QT.QuestionTypeId
				WHERE 
					SQ.SurveyId = S.SurveyId
					AND SQ.PageNumber = SQ1.PageNumber
					AND SQ.DeletedDate IS NULL
					AND QT.DeletedDate IS NULL
				FOR XML PATH('') , root('MyString'), type).value('/MyString[1]','varchar(max)'), 1, 2, '')
		
				+']'
			+ '}'
		FROM 
			[dbo].[SurveyQuestion] SQ1 WITH (NOLOCK)
		WHERE
			SQ1.SurveyId = S.SurveyId
			AND SQ1.DeletedDate IS NULL
		GROUP BY SQ1.PageNumber
		FOR XML PATH('') , root('MyString'), type).value('/MyString[1]','varchar(max)'), 1, 2, '')
		+']'
		+ '}'
	FROM 
		[dbo].[Survey] S WITH (NOLOCK)
	WHERE 
		S.SurveyId = @SurveyId
		AND S.DeletedDate IS NULL)
	
END;
	