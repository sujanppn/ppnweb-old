
/* THIS PROCEDURE IS USED TO GET Survey completed with eventdate ( number of survey event attended and number of survey completed)
Created by:      Manoj Kumar Shrestha
Created Date:    21-Mar-2018
Desc:            To Get Data From [dbo].[UserSurvey] 
Test: 

EXEC [dbo].[rep.UserSurvey.completedReport]
	@OrganizationId = 10
	,@UserId	 = 489
	,@SportsId = 0
	,@FromDate	= '2018-01-15 00:00:00.000'
	,@ToDate	= '2018-03-21 00:00:00.000'
	,@RequestingUserId  = 1517
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/
ALTER PROCEDURE [dbo].[rep.UserSurvey.completedReport]
(
	@OrganizationId 		INT
	,@UserId				INT
	,@SportsId				INT
	,@FromDate				DATETIME
	,@ToDate				DATETIME
	,@RequestingUserId 		INT = 0
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @TotalRecords INT;
	
	CREATE TABLE #Tmp_Organization
	(	OrganizationId INT);
	
	IF @OrganizationId IS NOT NULL
	BEGIN
		INSERT INTO #Tmp_Organization (OrganizationId)
		Values (@Organizationid);
	END;
	ELSE
	BEGIN
		INSERT INTO #Tmp_Organization (OrganizationId)
		SELECT 
			OI.OrganizationId
		FROM 
			dbo.OrganizationInfo OI
		INNER JOIN
			dbo.OrgPlayer OP
			ON OI.OrganizationId = OP.OrganizationId
		WHERE
			OP.UserId = @UserId
			AND OI.DefaultSportsId = @SportsId
			AND OI.DeletedDate IS NULL
			AND OP.DeletedDate IS NULL;
	END;
	
	
	
	-- get the Event which has the given Survey attached
	SELECT EM.EventMetaId, EM.EventTitle, CAST(EM.StartDate AS DATE) EventStartDate, IsSignUpRequired
	INTO #Tmp_Events
	FROM 
		dbo.EventMeta EM
	INNER JOIN
		dbo.InviteesAttendance IA
		ON EM.EventMetaId = IA.EventMetaId
	WHERE
		EM.OwnerOrganizationId IN (SELECT OrganizationId FROM #Tmp_Organization)
		AND IA.UserId = @UserId
		AND EM.StartDate >= @FromDate
		AND EM.StartDate <= @ToDate
		AND EM.SurveyId IS NOT NULL
		AND EM.DeletedDate IS NULL
		AND IA.DeletedDate IS NULL;
	
	-- COUNTING TOTAL ATTENDEES BY EVENT DATE
	SELECT T.EventStartDate, COUNT(*) AS TotalAttended
	INTO 
		#Tmp_Attendees
	FROM 
		#Tmp_Events T
	GROUP BY 
		T.EventStartDate
		
	-- COUNTING Total User take part in Survey by Event Date
	SELECT
		T.EventStartDate, COUNT(DISTINCT US.UserSurveyId) AS TotalSurveyParticipated
	INTO 
		#Tmp_SurveyParticipated
	FROM 
		#Tmp_Events T
	INNER JOIN
		UserSurvey US
		ON T.EventMetaId = US.EventMetaId
	INNER JOIN
		UserSurveyAns UA
		ON UA.UserSurveyId = US.UserSurveyId		
	WHERE 
		US.UserId = @UserId
		AND US.DeletedDate IS NULL
		AND UA.DeletedDate IS NULL
	GROUP BY
		T.EventStartDate;
		
	--SELECT * FROM #Tmp_Attendees
	--SELECT * FROM #Tmp_SurveyParticipants
	
	-- GET THE DISTICNT EventDate to show in calendar
	SELECT DISTINCT EventStartDate INTO #tmp_dates FROM #Tmp_Events;
	
	--SELECT * FROM #tmp_dates;
		
	SELECT D.EventStartDate
	, CAST((ISNULL(S.TotalSurveyParticipated,0) * 100.0/ (CASE WHEN ISNULL(A.TotalAttended,0) = 0 THEN 1 ELSE A.TotalAttended END)) AS NUMERIC(5,2)) AS Compliance
	,(CASE WHEN CAST((ISNULL(S.TotalSurveyParticipated,0) * 100.0/ (CASE WHEN ISNULL(A.TotalAttended,0) = 0 THEN 1 ELSE A.TotalAttended END)) AS NUMERIC(5,2)) >= 70 THEN '#008000' 
		WHEN CAST((ISNULL(S.TotalSurveyParticipated,0) * 100.0/ (CASE WHEN ISNULL(A.TotalAttended,0) = 0 THEN 1 ELSE A.TotalAttended END)) AS NUMERIC(5,2)) >=30 THEN '#FFFF00' ELSE '#FF0000' END) AS ColorCode
	, '[' +STUFF((SELECT ','
			+ '{"EventMetaId":' + CAST(E.EventMetaId AS VARCHAR(10)) + ','
			+ '"EventTitle":"' + E.EventTitle + '",'
			+ '"Compliance":"' + CAST((CASE WHEN (SELECT COUNT(*) FROM UserSurvey US INNER JOIN UserSurveyAns UA
											ON UA.UserSurveyId = US.UserSurveyId
											WHERE US.Userid =@UserId
											AND US.EventMetaId = E.EventMetaId
											AND US.DeletedDate IS NULL
											AND UA.DeletedDate IS NULL) > 1 THEN 100 ELSE 0 END) AS VARCHAR(7))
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
		#Tmp_SurveyParticipated S
		ON D.EventStartDate = S.EventStartDate;
		
	DROP TABLE #Tmp_Attendees;
	DROP TABLE #Tmp_SurveyParticipated;
	DROP TABLE #Tmp_Events;
	DROP TABLE #tmp_dates;
		
END;