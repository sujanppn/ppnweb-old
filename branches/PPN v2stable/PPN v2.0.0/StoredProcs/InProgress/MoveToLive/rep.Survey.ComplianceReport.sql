

/* THIS PROCEDURE IS USED TO GET Compliance of survey with eventdate
Created by:      Manoj Kumar Shrestha
Created Date:    01-Dec-2017
Desc:            To Get Data From [dbo].[UserSurvey] 
Test: 

EXEC [dbo].[rep.Survey.ComplianceReport]
	@OrganizationId = 10
	,@SurveyId = 1
	,@FromDate	= '2018-02-15 00:00:00.000'
	,@ToDate	= '2018-02-16 00:00:00.000'
	,@RequestingUserId  = 1517
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/
ALTER PROCEDURE [dbo].[rep.Survey.ComplianceReport]
(
	@OrganizationId 		INT
	,@SurveyId				INT
	,@FromDate				DATETIME
	,@ToDate				DATETIME
	,@RequestingUserId 		INT = 0
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @TotalRecords INT;
	
	-- get the Event which has the given Survey attached
	SELECT EM.EventMetaId, EM.EventTitle, CAST(EM.StartDate AS DATE) EventStartDate, IsSignUpRequired
	INTO #Tmp_Events
	FROM 
		dbo.EventMeta EM
	WHERE
		EM.OwnerOrganizationId = @OrganizationId
		AND EM.SurveyId = @SurveyId
		AND EM.StartDate >= @FromDate
		AND EM.StartDate <= @ToDate
		AND EM.DeletedDate IS NULL;
	
	-- COUNTING TOTAL ATTENDEES BY EVENT DATE
	SELECT T.EventStartDate, COUNT(*) AS TotalAttendees
	INTO 
		#Tmp_Attendees
	FROM 
		#Tmp_Events T
	INNER JOIN
		InviteesAttendance IA 
		ON T.EventMetaId = IA.EventMetaId
	INNER JOIN
		UserInfo UI
		ON UI.UserId = IA.UserId
	INNER JOIN
		EditionCategory EC
		ON EC.EditionCategoryid = UI.EditionCategoryId
	WHERE
		 EC.ShortName = 'PL'
		AND IA.DeletedDate IS NULL
	GROUP BY 
		T.EventStartDate
		
	-- COUNTING Total User take part in Survey by Event Date
	SELECT
		T.EventStartDate, COUNT(DISTINCT UserId) AS TotalSurveyParticipants
	INTO 
		#Tmp_SurveyParticipants
	FROM 
		#Tmp_Events T
	INNER JOIN
		UserSurvey US
		ON T.EventMetaId = US.EventMetaId
	INNER JOIN
		UserSurveyAns UA
		ON UA.UserSurveyId = US.UserSurveyId		
	WHERE 
		US.DeletedDate IS NULL
		AND UA.DeletedDate IS NULL
	GROUP BY
		T.EventStartDate;
		
	--SELECT * FROM #Tmp_Attendees
	--SELECT * FROM #Tmp_SurveyParticipants
	
	-- GET THE DISTICNT EventDate to show in calendar
	SELECT DISTINCT EventStartDate INTO #tmp_dates FROM #Tmp_Events;
	
	--SELECT * FROM #tmp_dates;
		
	SELECT D.EventStartDate
	, CAST((ISNULL(S.TotalSurveyParticipants,0) * 100.0/ (CASE WHEN ISNULL(A.TotalAttendees,0) = 0 THEN 1 ELSE A.TotalAttendees END)) AS NUMERIC(5,2)) AS Compliance
	,(CASE WHEN CAST((ISNULL(S.TotalSurveyParticipants,0) * 100.0/ (CASE WHEN ISNULL(A.TotalAttendees,0) = 0 THEN 1 ELSE A.TotalAttendees END)) AS NUMERIC(5,2)) >= 70 THEN '#008000' 
		WHEN CAST((ISNULL(S.TotalSurveyParticipants,0) * 100.0/ (CASE WHEN ISNULL(A.TotalAttendees,0) = 0 THEN 1 ELSE A.TotalAttendees END)) AS NUMERIC(5,2)) >=30 THEN '#FFFF00' ELSE '#FF0000' END) AS ColorCode
	, '[' +STUFF((SELECT ','
			+ '{"EventMetaId":' + CAST(E.EventMetaId AS VARCHAR(10)) + ','
			+ '"EventTitle":"' + E.EventTitle + '",'
			+ '"Compliance":"' + CAST((CAST((
								(SELECT COUNT(DISTINCT UserId) AS TotalSurveyParticipants
								FROM 
									UserSurvey US
								INNER JOIN
									UserSurveyAns UA
									ON UA.UserSurveyId = US.UserSurveyId		
								WHERE 
									US.EventMetaId = E.EventMetaId
									AND US.DeletedDate IS NULL
									AND UA.DeletedDate IS NULL ) * 100.0 /

								(CASE WHEN E.IsSignUpRequired = 1 THEN

								ISNULL((SELECT  (CASE WHEN COUNT(*) = 0 THEN 1 ELSE COUNT(*) END) AS TotalAttendees
								FROM 
									InviteesAttendance IA 
								INNER JOIN
									UserInfo UI
									ON UI.UserId = IA.UserId
								INNER JOIN
									EditionCategory EC
									ON EC.EditionCategoryid = UI.EditionCategoryId
								WHERE
									IA.EventMetaId = E.EventMetaId
									AND EC.ShortName = 'PL'
									AND IA.DeletedDate IS NULL),1)
								ELSE
									ISNULL((SELECT  (CASE WHEN COUNT(*) = 0 THEN 1 ELSE COUNT(*) END) AS TotalAttendees
									FROM 
										[VW_EventInviteesUsers] EI
									INNER JOIN
										EventMeta EM ON EM.EventMetaId = EI.EventMetaId
									FULL JOIN
										(SELECT IA.UserId AS Id, IA.EventMetaId
										FROM
											[dbo].[InviteesAttendance] IA WITH (NOLOCK)
										INNER JOIN
											[dbo].[UserInfo] UI WITH (NOLOCK)
											ON UI.UserId = IA.UserId
										INNER JOIN
											[dbo].[EditionCategory] EC WITH (NOLOCK)
											ON EC.EditionCategoryid = UI.EditionCategoryId
										WHERE
											 IA.EventMetaId = E.EventMetaId 
											AND EC.ShortName = 'PL'
											AND IA.DeletedDate IS NULL) AS A
										ON EI.EventMetaId = A.EventMetaId
									WHERE
										EI.EventMetaId = E.EventMetaId
										AND	EM.IsSignUpRequired = 0
										),1)
									END
								 )) AS NUMERIC(5,2))) AS VARCHAR(7))
				+ '"}'

		FROM
			#Tmp_Events E
		WHERE
			E.EventStartDate = D.EventStartDate
		FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),1,1,'') + ']' AS EventList
	FROM
		#tmp_dates D
	LEFT JOIN
		#Tmp_Attendees A
		ON D.EventStartDate= A.EventStartDate
	LEFT JOIN
		#Tmp_SurveyParticipants S
		ON D.EventStartDate = S.EventStartDate;
		
	DROP TABLE #Tmp_Attendees;
	DROP TABLE #Tmp_SurveyParticipants;
	DROP TABLE #Tmp_Events;
	DROP TABLE #tmp_dates;
		
END;