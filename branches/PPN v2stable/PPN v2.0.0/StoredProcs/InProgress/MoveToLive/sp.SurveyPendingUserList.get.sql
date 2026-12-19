
/*
Created by:      Manoj Kumar Shrestha
Created Date:    18-Apr-2017
Desc:            GET Data FROM [dbo].[InviteesAttendance] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100), @SurveyId INT,@EventTitle VARCHAR(300), @EventDate VARCHAR(200)
EXEC [dbo].[sp.SurveyPendingUserList.get]
	@EventMetaId	= 4795 
	,@RequestingUserId  = 3	
	,@MsgType =	@MsgType OUTPUT
	,@MsgText =	@MsgText OUTPUT
	,@SurveyId = @SurveyId OUTPUT
	,@EventTitle = @EventTitle OUTPUT
	,@EventDate  = @EventDate  OUTPUT

SELECT @MsgType, @MsgText, @SurveyId,@EventTitle,@EventDate 

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.SurveyPendingUserList.get]
(
	@EventMetaId	BIGINT 
	,@RequestingUserId INT = 0	
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(500) =	NULL OUTPUT
	,@SurveyId INT = NULL OUTPUT
	,@EventTitle VARCHAR(300) = NULL OUTPUT
	,@EventDate VARCHAR(200) = NULL OUTPUT
	,@EventStartDateUtc DATETIME = NULL OUTPUT
	,@EventEndDateUtc DATETIME = NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @IsSignUpRequired BIT;
	
	--==========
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
		LEFT JOIN
			[dbo].[UserSurvey] U WITH (NOLOCK)
			ON U.EventMetaId = IA.EventMetaId
			AND U.UserId = IA.UserId
			AND IsSubmitted = 1
		WHERE
			IA.EventMetaId = @EventMetaId
			AND ISNULL(IA.IsSurveySkipped,0) = 0
			AND U.UserSurveyId IS NULL
			AND IA.DeletedDate IS NULL;
		
	END;
	ELSE
	BEGIN
		INSERT INTO #Tmp_Users (Id)
		SELECT OP.UserId AS Id
		FROM
			EventInvitees EI WITH (NOLOCK)
		INNER JOIN
			OrgPlayer OP WITH (NOLOCK)
			ON OP.PlayerId = EI.InviteeCode
		LEFT JOIN
			[dbo].[UserSurvey] U WITH (NOLOCK)
			ON U.EventMetaId = EI.EventMetaId
			AND U.UserId = OP.UserId
			AND IsSubmitted = 1
		LEFT JOIN
			[dbo].[InviteesAttendance] IA WITH (NOLOCK)
			ON IA.EventInviteesId = EI.EventInviteesId 
		WHERE
			EI.EventMetaId = @EventMetaId
			AND EI.InviteeType = 'P'			
			AND ISNULL(IA.IsSurveySkipped,0) = 0
			AND U.UserSurveyId IS NULL
			AND EI.DeletedDate IS NULL
		UNION
		SELECT OP.UserId AS Id
		FROM
			EventInvitees EI WITH (NOLOCK)
		INNER JOIN
			OrgSeasonTeamRoster OST WITH (NOLOCK)
			ON OST.SeasonTeamId = EI.InviteeCode
		INNER JOIN
			OrgPlayer OP WITH (NOLOCK)
			ON OP.PlayerId = OST.PlayerId
		LEFT JOIN
			[dbo].[UserSurvey] U WITH (NOLOCK)
			ON U.EventMetaId = EI.EventMetaId
			AND U.UserId = OP.UserId
			AND IsSubmitted = 1
		LEFT JOIN
			[dbo].[InviteesAttendance] IA WITH (NOLOCK)
			ON IA.EventInviteesId = EI.EventInviteesId 
		WHERE
			EI.EventMetaId = @EventMetaId
			AND EI.InviteeType = 'T'			
			AND ISNULL(IA.IsSurveySkipped,0) = 0
			AND OST.DeletedDate IS NULL
			AND U.UserSurveyId IS NULL
			AND EI.DeletedDate IS NULL
			
	
	END;
	
		
	SELECT @SurveyId = SurveyId, @EventTitle = EventTitle, @EventDate = CONVERT(VARCHAR(10),StartDate,110) + ' '+ 
		(SELECT ShortName FROM [TSqlToolbox].[DateTimeUtil].[Timezone] WHERE Identifier = EventTimeZone) 
		,@EventStartDateUtc = StartDate
		,@EventEndDateUtc = Enddate
	FROM 
		[dbo].[EventMeta] 
	WHERE
		EventMetaId = @EventMetaId;	
		
	SELECT * FROM #Tmp_Users;
	
	SET @MsgType= 'OK';
	SET @MsgText = CAST((SELECT COUNT(*) FROM #Tmp_Users) AS VARCHAR(10)) + ' Player(s) successfully reminded.'
	
END;
	
