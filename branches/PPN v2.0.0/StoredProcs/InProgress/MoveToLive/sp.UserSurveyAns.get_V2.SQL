
/* This Procedure is used to get User Ans of the Survey
Created by:      Manoj Kumar Shrestha
Created Date:    31-Mar-2016
Desc:            To Get Data From [dbo].[Survey], [SurveyQuestion], [UserSurvey],  [UserSurveyAns]
Test: 
	
	DECLARE @SurveyQuestionAnsJson		VARCHAR(MAX)
	
	EXEC [dbo].[sp.UserSurveyAns.get_V2]
	@UserSurveyId		 = 0
	,@SurveyId		 = 1
	,@UserId		 = 1185
	,@EventMetaId 	 = 766150
	,@RequestingUserId  = 1185
	,@SurveyQuestionAnsJson = @SurveyQuestionAnsJson OUTPUT
	
	SELECT @SurveyQuestionAnsJson	AS SurveyQuestionAnsJson

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.UserSurveyAns.get_V2]
(
	@UserSurveyId		INT = 0
	,@SurveyId		INT = 0
	,@UserId		INT = 0
	,@EventMetaId 	INT = 0
	,@RequestingUserId INT = NULL
	,@SurveyQuestionAnsJson		NVARCHAR(MAX)  OUTPUT
)
AS
BEGIN

	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	IF ISNULL(@UserSurveyId,0) <> 0
	BEGIN
		SELECT @SurveyId = SurveyId,@UserId = UserId ,@EventMetaId = EventMetaId
		FROM 
			[dbo].[UserSurvey] US WITH (NOLOCK)
		WHERE
			US.UserSurveyId = @UserSurveyId;
	END;
	
	SET @SurveyQuestionAnsJson =
	(SELECT  '{"SurveyId":' + CAST(S.SurveyId AS VARCHAR(6)) + ','
		+ '"SurveyCode":"' + ISNULL(S.SurveyCode,'') + '",'
		+ '"SurveyName":"' + ISNULL(S.SurveyName,'') + '",'
		+ '"SurveyDescription":"' + ISNULL([dbo].[Fn.JSONFormatter](S.SurveyDescription),'') + '",'
		+ '"SurveyInstruction":"' + ISNULL([dbo].[Fn.JSONFormatter](S.SurveyInstruction),'') + '",'
		+ '"OrganizationId":'+ CAST(ISNULL(S.OrganizationId,0) AS VARCHAR(6)) + ','
		
		+ '"SurveyPages": [' + 
		STUFF((SELECT ', ' + '{ "PageNumber":' + ISNULL(CAST(PageNumber AS VARCHAR(2)),'') + ','

			+ '"SurveyQuestion": [' +
			STUFF((SELECT ', ' + '{"QuestionId":' + CAST(QuestionId AS VARCHAR(10)) + ','
				+ '"Question":"' + [dbo].[Fn.JSONFormatter] (SQ.Question) + '",'
				+ '"QuestionTypeId":' + CAST(SQ.QuestionTypeId AS VARCHAR(2))+ ','
				+ '"QuestionTypeName":"' + QT.QuestionTypeName + '",'
				+ '"QuestionTypeLookUpName":"' + QT.LookupName + '",'
				+ '"QuestionNo":' + CAST(SQ.QuestionNumber AS VARCHAR(3)) + ','
				--+ '"PageNumber":' + CAST(SQ.PageNumber AS VARCHAR(2)) + ','
				-- LIST OF Question Option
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
					+'],'
				-- USER ANS	
				+'"UserSurveyAns": [' +
				ISNULL(STUFF(( SELECT  ', {' + '"AnsOptionId":' + ISNULL(CAST(USA.AnsOptionId AS VARCHAR(10)),'0') + ','
					+ '"AnsOptionName":"' + ISNULL(QO.Optiontext,'') + '",'
					+ '"AnsText":"' + ISNULL([dbo].[Fn.JSONFormatter](USA.AnsText),'') + '",'
					+ CASE WHEN QO.HasBodyParts = 1 THEN 
						( '"Bodyparts": [' +						
						ISNULL(STUFF((SELECT ', ' + '{"BodypartsId":' +  ISNULL(CAST(USABP.BodypartId AS VARCHAR(4)),'') + ','
							+ '"BodyPartsLookup":"' + BP.LookupName + '",'
							+ '"Severity":' + ISNULL(CAST(USABP.Severity AS VARCHAR(2)),'') + ','
							+ '"BodyPainTypeId":' + ISNULL(CAST(USABP.BodyPainTypeId AS VARCHAR(2)),'') + ','
							+ '"BodyPainTypeLookup":"' +  ISNULL(BPT.LookupName,'') + '"}'
						FROM 
							[dbo].[UserSurveyAnsBodyparts] USABP WITH (NOLOCK)
						INNER JOIN
							[dbo].[Bodyparts] BP WITH (NOLOCK)
							ON USABP.BodypartId = BP.BodypartId
						LEFT JOIN
							[dbo].[BodyPainType] BPT WITH (NOLOCK)
							ON USABP.BodyPainTypeId = BPT.BodyPainTypeId
							AND BPT.DeletedDate IS NULL
						WHERE
							USABP.UserSurveyAnsId = USA.UserSurveyAnsId
							AND USABP.DeletedDate IS NULL
							AND BP.DeletedDate IS NULL
							FOR XML PATH(''), root('Mystring'),type).value('/Mystring[1]','varchar(max)'), 1, 2,''),'')
						+ ']') ELSE '"Bodyparts": []' END
					+','+ CASE WHEN QO.HasBodyParts = 1 THEN 
						( '"BodypartName": "' +						
						ISNULL(STUFF((SELECT ', ' +  ISNULL(BP.BodypartName,'') 
						FROM 
							[dbo].[UserSurveyAnsBodyparts] USABP WITH (NOLOCK)
						INNER JOIN
							[dbo].[Bodyparts] BP WITH (NOLOCK)
							ON USABP.BodypartId = BP.BodypartId
						WHERE
							USABP.UserSurveyAnsId = USA.UserSurveyAnsId
							AND USABP.DeletedDate IS NULL
							AND BP.DeletedDate IS NULL
							FOR XML PATH(''), root('Mystring'),type).value('/Mystring[1]','varchar(max)'), 1, 2,''),'')
						+ '"') ELSE '"BodypartName": ""' END
					+'}'
					FROM 
						[dbo].[UserSurveyAns] USA WITH (NOLOCK)
					LEFT JOIN
						[dbo].[QuestionOption] QO WITH (NOLOCK)
						ON USA.AnsOptionId = QO.QuestionOptionId
						AND QO.DeletedDate IS NULL
					WHERE 
						USA.UserSurveyId = US.UserSurveyId
						AND USA.QuestionId = SQ.QuestionId
						AND USA.DeletedDate IS NULL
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
	LEFT JOIN
		[dbo].[UserSurvey] US WITH (NOLOCK)
		ON US.SurveyId = S.SurveyId
		AND US.UserId = @UserId
		AND US.EventMetaId = @EventMetaId
		AND US.DeletedDate IS NULL		
	WHERE 
		S.SurveyId = @SurveyId
		AND S.DeletedDate IS NULL)
	
END;
	