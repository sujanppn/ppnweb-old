/*THIS PROCEDURE IS USED TO GET SEASON TEAM AND PLAYER IN ONE LIST
-- PlayerId for player, CoachId for coach and SeasonTeamId for Season Team
@Created By: Manoj Kumar Shrestha
Created Date: 03-Mar-2015
Test: 

DECLARE @MsgType 	VARCHAR(20),@MsgText VARCHAR(200)
EXEC [dbo].[sp.PlayersForEvent.Get]
	@OrganizationId  = 10
	,@EventMetaId  = 505573
	,@SearchText = ''
	,@RootURL = ''
	,@Field = ''
	,@Dir = 'asc'
	,@PageNumber=1
	,@PageSize  = 20
	,@ShowAll = 1
	,@MsgType = @MsgType OUTPUT
	,@MsgText = @MsgText OUTPUT
	
SELECT @MsgType, @MsgText
	
	
*/

/*
Updated By: Manoj Kumar Shrestha
Change Log Date: 19-May-2016
Desc: Selecting non member (Users) of organization who are invited in previous tryout but not joined the organization yet

Updated By: Manoj Kumar Shrestha
Change Log Date: 11-Aug-2017 
Desc: Coach is not filtered by he SeasonId

Updated By: Manoj Kumar Shrestha
Change Log Date: 03-Jan-2019
Desc: Status of EventPayment selected
*/

ALTER PROCEDURE [dbo].[sp.PlayersForEvent.Get]
(
	@EventMetaId 		INT = 0
	,@OrganizationId	INT = 0
	,@SearchText VARCHAR(100) = ''
	,@RootURL 	VARCHAR(300) = ''
	,@Field			VARCHAR(100)= NULL
	,@Dir			VARCHAR(20) = NULL
	,@PageNumber INT = 1
	,@PageSize INT = 1
	,@ShowAll INT = 1
	,@MsgType 	VARCHAR(20)= NULL OUTPUT
	,@MsgText VARCHAR(200) = NULL OUTPUT
) 
AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @TotalRecords INT = 0,@SingleFeeForGroupEvent BIT,@ParentEventId  BIGINT, @IsIndividualSeries BIT = 0;
	DECLARE @CurDate DATE = GETUTCDATE(),@OwnerOrganizationId INT;
	
	CREATE TABLE #Tmp_PlayerPosition (PlayerId INT, PositionId INT , ShortName varchar(60), PositionName VARCHAR(200));
	
	SELECT  @SingleFeeForGroupEvent = ISNULL(SingleFeeForGroupEvent,0)
		,@ParentEventId = ParentEventId, @OwnerOrganizationId = OwnerOrganizationId
	FROM
		[dbo].[EventMeta] WITH (NOLOCK)
	WHERE
		EventMetaId = @EventMetaId;
		
	IF @OwnerOrganizationId <> @OrganizationId
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Event is not under the given organization'
		RETURN;
	END;
	
	INSERT INTO #Tmp_PlayerPosition 
	EXEC [dbo].[sp.OrgPlayerwithPosition] @OrganizationId = @OrganizationId;
	
	
	--==========================		
	
	
	IF @ParentEventId IS NULL	
		SET @ParentEventId = @EventMetaId;
		
	IF EXISTS (SELECT 1 FROM EventMeta WHERE ParentEventId= @ParentEventId)
		SET @IsIndividualSeries = 1
		
	
	SELECT distinct
		OP.PlayerId  , UI.FullName AS Name, UI.FullName 
		+ ISNULL((' ('+STUFF((Select ', ' + SeasonTeamName FROM [dbo].[OrgSeasonTeam] WITH (NOLOCK) WHERE SeasonTeamId 
					IN (SELECT  OSTR.SeasonTeamId
						FROM 
							OrgSeasonTeamRoster OSTR WITH (NOLOCK)
						INNER JOIN
							OrgSeasonTeam OST WITH (NOLOCK)
							ON OSTR.SeasonTeamId = OST.SeasonTeamId
						INNER JOIN
							OrgSeason OS WITH (NOLOCK)
							ON OST.SeasonId = OS. SeasonId
						where OSTR.PlayerId = OP.PlayerId
						AND OSTR.DeletedDate IS NULL
						AND OS.Deleteddate IS NULL
						AND OS.SeasonState = 'CURRENT')
					FOR XML PATH('')),1,2,'')+ ')'),'') NameWithTeam
			--		= ([dbo].[Fn.PlayerLatestTeam.Organizationwise] (OP.UserId, OP.OrganizationId))) + ')'),'') Name
		, UI.BirthDate
		, UI.HighSchoolGraduation AS GraduationYear, 'Player' AS InviteeType, UI.UserId AS UserId
		, (STUFF ((SELECT ', ' + ShortName FROM #Tmp_PlayerPosition WHERE PlayerId = OP.PlayerId FOR XML PATH(''), root('MyString')
			, type).value('/MyString[1]','varchar(max)'),1,2,'')) AS PlayerPosition
		, (CASE WHEN UI.[UserProfileImage] IS NOT NULL AND UI.[UserProfileImage] <> '' THEN @RootURL+UI.[UserProfileImage] ELSE '' END) AS UserProfileImage
		,ISNULL(IA.IsSignuped,0) AS SignupStatus
		
		,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.LookupName
			WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.LookupName
			WHEN @IsIndividualSeries = 0 THEN EP3.LookupName END) AS EventPaymentStatusLookUp
		
		,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.PaymentStatusName
			WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.PaymentStatusName
			WHEN @IsIndividualSeries = 0 THEN EP3.PaymentStatusName END) AS EventPaymentStatusName
		
		/*,(CASE WHEN ISNULL(IA.IsSignuped,0) = 0
				AND ((@SingleFeeForGroupEvent = 1 AND EP1.EventPaymentId IS NULL)
					OR (@IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 AND EP3.EventPaymentId IS NULL)
					OR (@IsIndividualSeries = 0 AND EP.EventPaymentId IS NULL)) THEN 'Not Signed up'
			WHEN IA.IsSignuped = 1
				AND ((@SingleFeeForGroupEvent = 1 AND EP1.EventPaymentId IS NULL)
					OR (@IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 AND EP3.EventPaymentId IS NULL)
					OR (@IsIndividualSeries = 0 AND EP.EventPaymentId IS NULL)) THEN 'Signup But Not Paid'
			WHEN IA.IsSignuped = 1
				AND ((@SingleFeeForGroupEvent = 1 AND EP1.EventPaymentId IS NOT NULL)
					OR (@IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 AND EP3.EventPaymentId IS NOT NULL)
					OR (@IsIndividualSeries = 0 AND EP.EventPaymentId IS NOT NULL)) THEN 'Signup & Paid'
			WHEN ISNULL(IA.IsSignuped,0) = 0
				AND ((@SingleFeeForGroupEvent = 1 AND EP1.EventPaymentId IS NOT NULL)
					OR (@IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 AND EP3.EventPaymentId IS NOT NULL)
					OR (@IsIndividualSeries = 0 AND EP.EventPaymentId IS NOT NULL)) THEN 'Paid But Not Signup'
			END) AS EventSignupPaymentStatus
		,(CASE WHEN ISNULL(IA.IsSignuped,0) = 0
				AND ((@SingleFeeForGroupEvent = 1 AND EP1.EventPaymentId IS NULL)
					OR (@IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 AND EP3.EventPaymentId IS NULL)
					OR (@IsIndividualSeries = 0 AND EP.EventPaymentId IS NULL)) THEN 'NS'
			WHEN IA.IsSignuped = 1
				AND ((@SingleFeeForGroupEvent = 1 AND EP1.EventPaymentId IS NULL)
					OR (@IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 AND EP3.EventPaymentId IS NULL)
					OR (@IsIndividualSeries = 0 AND EP.EventPaymentId IS NULL)) THEN 'SNP'
			WHEN IA.IsSignuped = 1
				AND ((@SingleFeeForGroupEvent = 1 AND EP1.EventPaymentId IS NOT NULL)
					OR (@IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 AND EP3.EventPaymentId IS NOT NULL)
					OR (@IsIndividualSeries = 0 AND EP.EventPaymentId IS NOT NULL)) THEN 'SP'
			WHEN ISNULL(IA.IsSignuped,0) = 0
				AND ((@SingleFeeForGroupEvent = 1 AND EP1.EventPaymentId IS NOT NULL)
					OR (@IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 AND EP3.EventPaymentId IS NOT NULL)
					OR (@IsIndividualSeries = 0 AND EP.EventPaymentId IS NOT NULL)) THEN 'PNS'
			END) AS EventSignupPaymentStatusShortName*/
		
	INTO #TBL_TeamAndPlayer
	FROM 
		[dbo].OrgPlayer OP WITH(NOLOCK) 
	INNER JOIN	
		[dbo].[OrganizationInfo] OI WITH (NOLOCK)
		ON OP.OrganizationId = OI.OrganizationId
	INNER JOIN 
		[dbo].VW_UserProfile UI WITH(NOLOCK) 
		ON OP.UserId = UI.UserId
	INNER  JOIN
		VWOrgUserLatestStatus VUL
		ON OP.OrganizationId = VUL.OrganizationId
		AND OP.UserId = VUL.UserId
	INNER JOIN 
		ContractStatus CS WITH (NOLOCK) 
		ON VUL.UserStatusId = CS.StatusId 
		AND CS.DeletedDate IS NULL	
	LEFT JOIN	
		InviteesAttendance IA
		ON IA.UserId = UI.UserId
		AND IA.EventMetaId = @EventMetaId
		AND IA.DeletedDate IS NULL
	LEFT JOIN  -- case for single event
		(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName
		FROM
			EventPayment EP
		INNER JOIN	
			PaymentStatus PS 
			ON EP.PaymentStatusId = PS.PaymentStatusId
		WHERE 
			EP.EventMetaId = @EventMetaId
			) EP3
		ON EP3.PaidBy = UI.UserId
	
		/*EventPayment EP
		ON EP.PaidBy = UI.UserId
		AND EP.EventMetaId = @EventMetaId
		AND EP.PaymentStatusId IN (SELECT PaymentStatusId FROM PaymentStatus PS 
								WHERE PS.LookupName IN ('paid','refunded','partiallyrefunded'))*/
	LEFT JOIN  -- case for single payment for group event
		(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName
		FROM
			EventPayment EP
		INNER JOIN	
			PaymentStatus PS 
			ON EP.PaymentStatusId = PS.PaymentStatusId
		WHERE 
			EP.EventMetaId = @ParentEventId
			) EP1
		ON EP1.PaidBy = UI.UserId
		/*EventPayment EP1
		ON EP1.PaidBy = UI.UserId
		AND EP1.EventMetaId = @ParentEventId
		AND EP1.PaymentStatusId IN (SELECT PaymentStatusId FROM PaymentStatus PS 
								WHERE PS.LookupName IN ('paid','refunded','partiallyrefunded'))*/
	LEFT JOIN -- case for individual series with no singlePayment for groupEvent
		(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName
		FROM
			EventPayment EP
		INNER JOIN	EventPaymentDtl EPD
			ON EPD.EventPaymentId = EP.EventPaymentId
		INNER JOIN	
			PaymentStatus PS 
			ON EP.PaymentStatusId = PS.PaymentStatusId
		WHERE 
			EPD.EventMetaId = @EventMetaId
			) EP2
		ON EP2.PaidBy = UI.UserId
		/*(SELECT EP2.*
		FROM EventPayment EP2
		INNER JOIN	EventPaymentDtl EPD1
		ON EPD1.EventPaymentId = EP2.EventPaymentId
		WHERE  EPD1.EventMetaId = @EventMetaId
		AND EP2.PaymentStatusId IN (SELECT PaymentStatusId FROM PaymentStatus PS 
								WHERE PS.LookupName IN ('paid','refunded','partiallyrefunded'))) AS EP3
		ON EP3.PaidBy =  UI.UserId*/
	WHERE 
		OP.OrganizationId= @OrganizationId
		AND CS.LookupName = 'activeUserstatus'
		--AND (EP.EventMetaId = @EventMetaId OR EPD1.EventMetaId = @EventMetaId)
		AND (UI.FullName LIKE (CASE WHEN ISNULL(@SearchText,'') = '' THEN '%%' ELSE '%'+ @SearchText +'%' END)
				OR UI.UserEmail LIKE '%'+ @SearchText +'%')
		AND OP.DeletedDate IS NULL
		AND OI.Deleteddate IS NULL
		
	SELECT * INTO #TBL_TeamAndPlayer1 FROM #TBL_TeamAndPlayer WHERE 1 = 0;
	
	ALTER TABLE #TBL_TeamAndPlayer1 ADD RowNumber1 INT IDENTITY;	
	
	DECLARE @SQL NVARCHAR(MAX) = N'INSERT INTO #TBL_TeamAndPlayer1
									SELECT * FROM #TBL_TeamAndPlayer ORDER BY  '
									+ (CASE WHEN ISNULL(@Field,'') = '' THEN ' LTRIM(RTRIM(Name))' ELSE @Field END) + ' '+
									(CASE WHEN ISNULL(@Dir,'') = '' THEN 'ASC' ELSE @Dir END) 
									
	EXECUTE sp_executeSQL      -- Dynamic T-SQL
            @SQL	
	-- ADDED FOR SORTING PURPOSE ONLY ====== END
	
	SELECT 
		PlayerId,
		Name,
		NameWithTeam,
		CONVERT(VARCHAR(12), BirthDate, 101) AS BirthDate,
		GraduationYear,
		InviteeType,
		UserId,
		PlayerPosition,
		UserProfileImage as ProfileImage,
		SignupStatus,
		EventPaymentStatusLookUp
		,EventPaymentStatusName
		/*EventSignupPaymentStatus,  
		EventSignupPaymentStatusShortName*/
	FROM 
		#TBL_TeamAndPlayer1
	WHERE 
	 (@ShowAll =1 OR (RowNumber1 > ((@PageNumber-1) * @PageSize)))
	 AND  ((@ShowAll = 1 OR RowNumber1 <=((@PageNumber-1) * @PageSize) +@PageSize))
	ORDER BY RowNumber1	
		
	SELECT @TotalRecords = COUNT(1) FROM #TBL_TeamAndPlayer

	-- ONLY WHEN SHOW ALL IS 0
	IF @ShowAll <> 1 
	BEGIN
		SELECT
		@PageNumber AS PageNumber
		,@PageSize AS PageSize
		,@TotalRecords AS TotalRecords
		,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END;
	 
	DROP TABLE #TBL_TeamAndPlayer;
	DROP TABLE #TBL_TeamAndPlayer1;
	
END;
	
	
	