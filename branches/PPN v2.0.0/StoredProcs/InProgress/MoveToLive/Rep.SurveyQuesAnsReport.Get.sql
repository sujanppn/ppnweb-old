
/* THIS PROCEDURE IS USED TO LIST THE USER QUESTION ANSWER OF THE SURVEY
Created by:      Vivek Shrestha
Created Date:    24-Jun-2016
Desc:            To Get Data From [dbo].[EventMeta], [Survey], [UserSurvey], ....
Test: 

EXEC [dbo].[Rep.SurveyQuesAnsReport.Get]
	@EventMetaId 	= 817668
	--,@PlayerUserIds = '6120,6121,1489,6111,6110,6123,6114,6129,6124,6112,1483,6117,1473,6122,,1462'
	,@PlayerUserIds = '29739,352,28720,1185'

*/

/*
Updated By:
Change Log Date: 
Desc: 

*/

ALTER PROCEDURE [dbo].[Rep.SurveyQuesAnsReport.Get]
(
	@EventMetaId 	BIGINT
	,@PlayerUserIds	VARCHAR(MAX) = ''
	,@RequestingUserId INT = NULL
	--,@Field 	VARCHAR(40)=''
	--,@Dir		VARCHAR(5)=''
	--,@PageNumber INT = 1
	--,@ShowDeleted SMALLINT = 0
	--,@PageSize INT = 1
	--,@ShowAll INT = 1
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	SELECT items as UserId into #Tmp_SelectedPlayers FROM dbo.SplitBy(@PlayerUserIds,',')

	SELECT S.SurveyId,
		SQU.QuestionId,
		SQU.QuestionNumber,
		SQU.Question,
		SQU.QuestionTypeId,
		EM.EventMetaId,
		QT.LookupName AS QuestionTypeLookupName
	INTO #Tmp_SurveyQuestions
	FROM EventMeta EM 
	JOIN
	Survey S
	ON S.SurveyId = EM.SurveyId
	JOIN
	SurveyQuestion SQU
	ON SQU.SurveyId = S.SurveyId
	JOIN 
	QuestionType QT 
	ON SQU.QuestionTypeId = QT.QuestionTypeId
	WHERE
		EM.EventMetaId = @EventMetaId
		AND EM.DeletedDate IS NULL
		AND S.DeletedDate IS NULL
		AND SQU.DeletedDate IS NULL
	GROUP BY S.SurveyId, SQU.QuestionId, SQU.QuestionNumber, SQU.Question, S.SurveyId, SQU.QuestionTypeId, EM.EventMetaId, QT.LookupName

	Alter Table #Tmp_SurveyQuestions 
	Add PlayerAnswers VARCHAR(MAX)

	IF (SELECT COUNT(*) FROM #Tmp_SelectedPlayers) = 0
	BEGIN
		UPDATE T
			SET PlayerAnswers = 		
			('[' + ISNULL((STUFF(
				(SELECT DISTINCT ', ' 
						+'{"PlayerId":' + CAST(US.UserId AS VARCHAR(10)) + ','
						+ '"UserId":' + CAST(US.UserId AS VARCHAR(10)) + ','
						+'"PlayerName":' + '"' + UI.FullName  + '" ,'
						+'"Answer":' + '"' + CASE WHEN T.QuestionTypeLookupName NOT IN ('radio','checkbox') 
							THEN ISNULL([dbo].[Fn.JSONFormatter](USA.AnsText),'') ELSE 
							ISNULL((SELECT [dbo].[Fn.JSONFormatter](Q.OptionText) from QuestionOption Q 
							Where Q.QuestionId = T.QuestionId AND DeletedDate IS NULL AND QuestionOptionId = USA.AnsOptionId),'') END + '" ,'
						+'"Note":' + '"' + CASE WHEN T.QuestionTypeLookupName NOT IN ('radio','checkbox') 
							THEN '' ELSE ISNULL([dbo].[Fn.JSONFormatter](USA.AnsText),'') END  + '" ,'
						+'"BodyParts":' + '[' + ISNULL(STUFF((SELECT ', ' 
								+ '{"BodyPart":' + '"' + BP.BodyPartName +'",'
								+ '"BodyPainType":' + '"' + BPT.BodyPainTypeName +'",'
								+ '"Severity":' + ISNULL(CAST(SBP.Severity AS VARCHAR(10)), '')
								+ '}'
							FROM UserSurveyAnsBodyparts SBP 
							LEFT JOIN
							BodyParts BP ON SBP.BodyPartId = BP.BodyPartId
							LEFT JOIN
							BodyPainType BPT ON SBP.BodyPainTypeId = BPT.BodyPainTypeId
							WHERE SBP.UserSurveyAnsId = USA.UserSurveyAnsId ORDER BY  UI.FullName
							FOR XML PATH (''), root('MyString'), type).value('/MyString[1]','varchar(max)'),1,2,''),'') + ']'
						+ '}'
						FROM [dbo].[UserSurvey] US WITH (NOLOCK)
						JOIN VW_UserProfile UI ON US.UserId = UI.UserId
						LEFT JOIN 
							UserSurveyAns USA 
							ON US.UserSurveyId = USA.UserSurveyId AND USA.QuestionId = T.QuestionId	
						--JOIN SurveyQuestion SQ ON USA.QuestionId = SQ.QuestionId
						--LEFT JOIN UserSurveyAnsBodyparts BP ON BP.UserSurveyAnsId = USA.UserSurveyAnsId AND BP.DeletedDate IS NULL
						WHERE US.SurveyId = T.SurveyId
						--AND US.IsSubmitted = 1
						--AND USA.QuestionId = T.QuestionId
						AND US.EventMetaId = T.EventMetaId
						--AND ((SELECT COUNT(*) FROM #Tmp_SelectedPlayers) = 0 OR US.UserId IN (SELECT UserId from #Tmp_SelectedPlayers))
						AND US.DeletedDate IS NULL 
						FOR XML PATH (''), root('MyString'), type ).value('/MyString[1]','varchar(max)'),1,2,'')),'')+ ']')
		FROM #Tmp_SurveyQuestions T
	END;
	ELSE
	BEGIN
		UPDATE T
			SET PlayerAnswers = 		
			('[' + ISNULL((STUFF(
				(SELECT  ', ' 
						+'{"PlayerId":' + CAST(UI.UserId AS VARCHAR(10)) + ','
						+ '"UserId":' + CAST(UI.UserId AS VARCHAR(10)) + ','
						+'"PlayerName":' + '"' + UI.FullName  + '" ,'
						+'"Answer":' + '"' + CASE WHEN T.QuestionTypeLookupName  NOT IN ('radio','checkbox') 
							THEN ISNULL([dbo].[Fn.JSONFormatter](USA.AnsText),'') 
							ELSE ISNULL((SELECT [dbo].[Fn.JSONFormatter](Q.OptionText) from QuestionOption Q 
							Where Q.QuestionId = T.QuestionId AND DeletedDate IS NULL AND QuestionOptionId = USA.AnsOptionId),'') END + '" ,'
						+'"Note":' + '"' + CASE WHEN T.QuestionTypeLookupName  NOT IN ('radio','checkbox') 
							THEN '' ELSE ISNULL([dbo].[Fn.JSONFormatter](USA.AnsText),'') END  + '" ,'
						+'"BodyParts":' + '[' + ISNULL(STUFF((SELECT ', ' 
								+ '{"BodyPart":' + '"' + BP.BodyPartName +'",'
								+ '"BodyPainType":' + '"' + BPT.BodyPainTypeName +'",'
								+ '"Severity":' + ISNULL(CAST(SBP.Severity AS VARCHAR(10)), '')
								+ '}'
							FROM UserSurveyAnsBodyparts SBP 
							LEFT JOIN
							BodyParts BP ON SBP.BodyPartId = BP.BodyPartId
							LEFT JOIN
							BodyPainType BPT ON SBP.BodyPainTypeId = BPT.BodyPainTypeId
							WHERE SBP.UserSurveyAnsId = USA.UserSurveyAnsId ORDER BY  UI.FullName
							FOR XML PATH (''), root('MyString'), type).value('/MyString[1]','varchar(max)'),1,2,''),'') + ']'
						+ '}'
						FROM VW_UserProfile UI WITH (NOLOCK)
						INNER JOIN
							#Tmp_SelectedPlayers TS
							ON TS.Userid = UI.UserId							
						LEFT JOIN [dbo].[UserSurvey] US WITH (NOLOCK)
							ON US.UserId = UI.UserId
							AND US.SurveyId = T.SurveyId
							AND US.EventMetaId = T.EventMetaId
							AND US.DeletedDate IS NULL 
						LEFT JOIN 
							UserSurveyAns USA 
							ON US.UserSurveyId = USA.UserSurveyId AND USA.QuestionId = T.QuestionId	
						--JOIN SurveyQuestion SQ ON USA.QuestionId = SQ.QuestionId
						--LEFT JOIN UserSurveyAnsBodyparts BP ON BP.UserSurveyAnsId = USA.UserSurveyAnsId AND BP.DeletedDate IS NULL
						FOR XML PATH (''), root('MyString'), type ).value('/MyString[1]','varchar(max)'),1,2,'')),'')+ ']')
		FROM #Tmp_SurveyQuestions T
	
	END;

	DECLARE @totalInjuries INT = 0, @muscleInjuries INT = 0;
	Select @totalInjuries = ISNULL(COUNT(DISTINCT US.UserId),0) from UserSurveyAnsBodyparts BP 
	JOIN
		UserSurveyAns A ON a.UserSurveyAnsId = BP.UserSurveyAnsId
	JOIN
		UserSurvey US ON US.UserSurveyId = A.UserSurveyId
	JOIN 
		EventMeta EM ON EM.SurveyId = US.SurveyId AND EM.EventMetaId = US.EventMetaId
	where EM.EventMetaId = @EventMetaId
	AND EM.DeletedDate IS NULL
	AND BP.DeletedDate IS NULL
	AND A.DeletedDate IS NULL
	AND US.DeletedDate IS NULL
	Group By US.SurveyId

	Select @muscleInjuries = ISNULL(COUNT(DISTINCT US.UserId),0) from UserSurveyAnsBodyparts SBP
	JOIN
		BodyParts BP ON SBP.BodyPartId = BP.BodyPartId
	JOIN
		UserSurveyAns A ON a.UserSurveyAnsId = SBP.UserSurveyAnsId
	JOIN
		UserSurvey US ON US.UserSurveyId = A.UserSurveyId
	JOIN 
		EventMeta EM ON EM.SurveyId = US.SurveyId AND EM.EventMetaId = US.EventMetaId
	where EM.EventMetaId = @EventMetaId
	AND BP.BodyPartType = 'muscle'
	AND EM.DeletedDate IS NULL
	AND SBP.DeletedDate IS NULL
	AND BP.DeletedDate IS NULL
	AND A.DeletedDate IS NULL
	AND US.DeletedDate IS NULL
	Group By US.SurveyId

	CREATE TABLE #Tmp_Invitees
	(
		Id int,
		UserId int,
		FirstName varchar(200),
		LastName varchar(100),
		FullName VARCHAR(300),
		UserEmail varchar(300),
		InviteeType char(1),
		AssignedCoach bit,
		IsTeam bit,
		IsOrganization bit,
		GameRosterStatus char(1)
	)

	Insert into #Tmp_Invitees
	EXEC [dbo].[sp.EventInviteesList.Get] 
		@EventMetaId = @EventMetaId
		,@RequestingUserId = @RequestingUserId
		
	--*************************
	DECLARE @IsSignUpRequired BIT;
	
	--========== SELECTING USERS TO BE INVOLVED IN SURVEY
	SELECT @IsSignUpRequired = IsSignUpRequired
	FROM
		[dbo].[EventMeta] WITH (NOLOCK)
	WHERE 
		EventMetaId = @EventMetaId;
		
	CREATE TABLE #Tmp_Users (Id INT)		
	
	IF @IsSignUpRequired = 1 
	BEGIN
		INSERT INTO #Tmp_Users (Id)
		SELECT IA.UserId AS Id
		FROM
			[dbo].[InviteesAttendance] IA WITH (NOLOCK)
		INNER JOIN
			[dbo].[UserInfo] UI WITH (NOLOCK)
			ON UI.UserId = IA.UserId
		INNER JOIN
			[dbo].[EditionCategory] EC WITH (NOLOCK)
			ON EC.EditionCategoryid = UI.EditionCategoryId
		WHERE
			IA.EventMetaId = @EventMetaId
			AND EC.ShortName = 'PL'
			AND IA.DeletedDate IS NULL;
		
	END;
	ELSE
	BEGIN
		INSERT INTO #Tmp_Users (Id)
		SELECT VE.UserId AS Id
		FROM
			[dbo].[VW_EventInviteesUsers] VE
		WHERE
			VE.EventMetaId = @EventMetaId
		UNION
		SELECT IA.UserId AS Id
		FROM
			[dbo].[InviteesAttendance] IA WITH (NOLOCK)
		INNER JOIN
			[dbo].[UserInfo] UI WITH (NOLOCK)
			ON UI.UserId = IA.UserId
		INNER JOIN
			[dbo].[EditionCategory] EC WITH (NOLOCK)
			ON EC.EditionCategoryid = UI.EditionCategoryId
		WHERE
			IA.EventMetaId = @EventMetaId
			AND EC.ShortName = 'PL'
			AND IA.DeletedDate IS NULL;		
	END;		

	-- If coach takes survey of players (no invitees case), then get UserId of those users whose survey was done by coach but are not in Invitees and EventAttendance
	INSERT INTO #Tmp_Users (Id)
		SELECT US.UserId
		FROM
			[dbo].[UserSurvey] US WITH (NOLOCK)
		WHERE
			US.EventMetaId = @EventMetaId
			AND US.UserId NOT IN (SELECT Id FROM #Tmp_Users)
	--*************************	

	Declare @compliance NUMERIC(5,2) = 0.0, @SurveyCompletedCnt INT, @SurveyNotCompletedCnt INT, @TotalPlayer INT
	
	/*SELECT @compliance = ROUND((Count(US.UserId) * 100.0/(Select ISNULL(Count(*),1) FROM #Tmp_Invitees WHERE InviteeType = 'P')), 2) FROM EventMeta EM
		JOIN
		UserSurvey US
		ON EM.SurveyId = US.SurveyId AND EM.EventMetaId = US.EventMetaId
		WHERE EM.EventMetaId = @EventMetaId
		AND EM.DeletedDate IS NULL
		AND US.DeletedDate IS NULL
		GROUP BY EM.EventMetaId*/
		
	SET @compliance = CAST((SELECT ROUND((Count(DISTINCT US.UserId) * 100.0/
			(CASE WHEN (SELECT COUNT(*) FROM #Tmp_Users) = 0 THEN 1 ELSE
				(SELECT COUNT(*) FROM #Tmp_Users) END)), 2) 
			FROM 
				EventMeta EM
			INNER JOIN
				UserSurvey US
				ON EM.SurveyId = US.SurveyId
				AND EM.EventMetaId = US.EventMetaId
			INNER JOIN
				UserSurveyAns UA
				ON UA.UserSurveyId = US.UserSurveyId
				AND UA.DeletedDate IS NULL
			WHERE EM.EventMetaId = @EventMetaId
			--AND US.UserSurveyId IN (SELECT DISTINCT UA.UserSurveyId FROM UserSurveyAns UA where UA.UserSurveyId = US.UserSurveyId)
			AND EM.DeletedDate IS NULL
			AND US.DeletedDate IS NULL) AS NUMERIC(5,2))

	--==== total player completed the survey
	SET @SurveyCompletedCnt =  (SELECT COUNT(DISTINCT US.userId)
							FROM 
								EventMeta EM
							INNER JOIN
								UserSurvey US
								ON EM.SurveyId = US.SurveyId
								AND EM.EventMetaId = US.EventMetaId
							INNER JOIN
								UserSurveyAns UA
								ON UA.UserSurveyId = US.UserSurveyId
								AND UA.DeletedDate IS NULL
							WHERE EM.EventMetaId = @EventMetaId
							--AND US.UserSurveyId IN (SELECT DISTINCT UA.UserSurveyId FROM UserSurveyAns UA where UA.UserSurveyId = US.UserSurveyId)
							AND EM.DeletedDate IS NULL
							AND US.DeletedDate IS NULL);
	
	SET @SurveyNotCompletedCnt = (SELECT COUNT(*) FROM #Tmp_Users) - @SurveyCompletedCnt;

	Alter Table #Tmp_SurveyQuestions
	Add Total Varchar(100)
	
	DECLARE @totalSubmitters INT = (select  COUNT(*) from UserSurvey WHERE EventMetaId = @EventMetaId AND IsSubmitted = 1)
	IF @totalSubmitters = 0
		SET @totalSubmitters = 1



	SELECT USA.QuestionId, USA.AnsOptionId, QO.OptionText, CAST(ISNULL(CAST(ROUND( COUNT(*) * 100.0/@totalSubmitters,2) AS float),'') AS VARCHAR(100)) AS Percentage 
	INTO #Tmp_QuestionPercentage
	FROM
		UserSurvey US
	INNER JOIN
		UserSurveyAns USA
		ON US.UserSurveyId = USA.UserSurveyId
	INNER JOIN
		#Tmp_SurveyQuestions T ON USA.QuestionId = T.QuestionId
	INNER JOIN
		QuestionOption QO ON USA.AnsOptionId = QO.QuestionOptionId
	WHERE
		US.EventMetaId = @EventMetaId
		AND US.UserId in (Select UserId from #Tmp_SelectedPlayers)
		AND USA.AnsOptionId IS NOT NULL
		AND T.QuestionTypeLookupName IN ('radio','checkbox')
	GROUP BY USA.QuestionId, USA.AnsOptionId, QO.OptionText

	UPDATE TSQ
	SET TSQ.Total = TQP.Percentage + '%'
	FROM #Tmp_SurveyQuestions TSQ
		JOIN
		#Tmp_QuestionPercentage TQP
		ON TSQ.QuestionId = TQP.QuestionId
	WHERE TQP.OptionText = 'Yes'
	--AND US.UserId in (Select UserId from #Tmp_SelectedPlayers)

	UPDATE TSQ
	SET TSQ.Total = '0%'
	FROM #Tmp_SurveyQuestions TSQ
		JOIN
		#Tmp_QuestionPercentage TQP
		ON TSQ.QuestionId = TQP.QuestionId
	WHERE TQP.OptionText = 'No'
	AND TSQ.Total IS NULL
--print 'man11'
	SELECT T.QuestionId,(CASE WHEN USA.AnsText = '' THEN 0 ELSE TRY_CAST(USA.AnsText AS NUMERIC(12,2)) END)  AS Average1
	INTO #Tmp_QuestionAverage1
	FROM #Tmp_SurveyQuestions T
	JOIN
	[dbo].[UserSurvey] US WITH (NOLOCK) ON US.SurveyId = T.SurveyId
	JOIN 
	UserSurveyAns USA ON US.UserSurveyId = USA.UserSurveyId AND USA.QuestionId = T.QuestionId
	WHERE
	US.EventMetaId = @EventMetaId
	AND US.UserId in (Select UserId from #Tmp_SelectedPlayers)
	AND T.QuestionTypeLookupName = 'number'
	--GROUP BY T.QuestionId;

	SELECT QuestionId, CAST(CAST(AVG(Average1) AS NUMERIC(12,2)) AS VARCHAR(10)) AS Average
	INTO #Tmp_QuestionAverage
	FROM  #Tmp_QuestionAverage1
	GROUP BY QuestionId;

	--print 'man10'
	/*SELECT T.QuestionId, CAST(CAST(ROUND(AVG(ISNULL(CAST(CASE WHEN ISNULL(USA.AnsText,'') = '' THEN '0' ELSE USA.AnsText END AS NUMERIC(6,2)),0)),2) AS float) AS VARCHAR(100)) AS Average  
	INTO #Tmp_QuestionAverage
	FROM #Tmp_SurveyQuestions T
	JOIN
	[dbo].[UserSurvey] US WITH (NOLOCK) ON US.SurveyId = T.SurveyId
	JOIN 
	UserSurveyAns USA ON US.UserSurveyId = USA.UserSurveyId AND USA.QuestionId = T.QuestionId
	WHERE
	US.EventMetaId = @EventMetaId
	AND US.UserId in (Select UserId from #Tmp_SelectedPlayers)
	AND T.QuestionTypeLookupName = 'number'
	GROUP BY T.QuestionId*/
--print 'man'
	UPDATE TSQ
	SET TSQ.Total = TQA.Average
	FROM #Tmp_SurveyQuestions TSQ
		JOIN
		#Tmp_QuestionAverage TQA
		ON TSQ.QuestionId = TQA.QuestionId
--print 'man1'
	SELECT QuestionId, QuestionNumber, Question, PlayerAnswers, Total FROM #Tmp_SurveyQuestions
--print 'man2'
	Select @totalInjuries as TotalInjured, @muscleInjuries as MuscleInjuries, @compliance AS Compliance
		, @SurveyCompletedCnt AS SurveyCompletedCnt, @SurveyNotCompletedCnt AS SurveyNotCompletedCnt
END


