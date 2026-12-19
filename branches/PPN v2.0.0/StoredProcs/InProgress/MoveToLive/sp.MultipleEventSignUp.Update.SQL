/*THIS PROCEDURE IS USED TO SAVE EVENTINVITEES IN EVENTATTENDANCE ( TO MARK USER IS SIGNUPED OR ACCEPTED THE EVENT)
Multiple individual Event at one time
@Created By: Manoj Kumar Shrestha
Created Date: 29-Dec-2016
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100);
EXEC [dbo].[sp.MultipleEventSignUp.Update]
	@EventMetaIds = '40982,40988'
	, @UserId  = 335
	,@RequestingUserId = 335
	, @AcceptType = 'S'
	,@MsgType =	@MsgType OUTPUT
	,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText

*/

/*
Updated By: 
Change Log Date: 
Desc:
*/

ALTER PROCEDURE [dbo].[sp.MultipleEventSignUp.Update]
(
	@EventMetaIds			VARCHAR(MAX) = ''
	,@UserId				INT
	,@AcceptType			CHAR(1) -- 'A' for Accept, 'S' for Signup, 'W' for Waiting, 'I' for interest
	,@RequestingUserId		INT =  NULL
	,@MsgType				VARCHAR(10) =	NULL OUTPUT
	,@MsgText				VARCHAR(200) =	NULL OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @EventMetaId BIGINT, @ParentEventId BIGINT, @EventCnt INT;
	CREATE TABLE #Tmp_EventsTosignup (EventMetaId BIGINT);
	
	-- Eventsids store in tabular form
	SELECT 
		CAST(items AS BIGINT) AS EventMetaId
	INTO #Tmp_Events
	FROM [dbo].[SplitBy](@EventMetaIds,',');
	
	--==== CHECK ALL EVENTS HAVE SAME PARENT ID WHOSE PARENT EVENT IS NOT NULL ===== TO CHECK SAME INDIVIDAUL EVENTS
	
	SELECT @EventCnt = COUNT(*) FROM
	(SELECT	 EM.ParentEventId
	FROM
		[dbo].[EventMeta] EM WITH(NOLOCK)
	INNER JOIN
		#Tmp_Events T
		ON EM.EventMetaId = T.EventMetaId
	WHERE
		EM.DeletedDate IS NULL
		AND EM.ParentEventId IS NOT NULL
	GROUP BY EM.ParentEventId) A;
	
	IF @EventCnt > 1
	BEGIN
		SET @MsgType = 'ERROR';
		SET @MsgText = 'All Events are not of same group'
		RETURN;
	END;
	

	
	-- GETTING PARENT ID
	SELECT @ParentEventId = EM.ParentEventId
	FROM
		[dbo].[EventMeta] EM WITH(NOLOCK)
	INNER JOIN
		#Tmp_Events T
		ON EM.EventMetaId = T.EventMetaId
	WHERE
		EM.DeletedDate IS NULL
		AND EM.ParentEventId IS NOT NULL
	GROUP BY EM.ParentEventId
	
	--====== EVENTS WITH PARENT EVENT ID NULL (ie. main event) -- not to have more than one main events
	SELECT	@EventCnt = COUNT(*)
	FROM
		[dbo].[EventMeta] EM WITH(NOLOCK)
	INNER JOIN
		#Tmp_Events T
		ON EM.EventMetaId = T.EventMetaId
	WHERE
		EM.DeletedDate IS NULL
		AND EM.ParentEventId IS NULL
		
	IF @EventCnt > 1
	BEGIN
		SET @MsgType = 'ERROR';
		SET @MsgText = 'All Events are not of same group'
		RETURN;
	END;
	
	-- PARENT EVENT SHOULD NOT BE FROM OTHER EVENT GROUP	
	IF @ParentEventId <> ISNULL((SELECT EM.EventMetaId
							FROM
								[dbo].[EventMeta] EM WITH(NOLOCK)
							INNER JOIN
								#Tmp_Events T
								ON EM.EventMetaId = T.EventMetaId
							WHERE
								EM.DeletedDate IS NULL
								AND EM.ParentEventId IS NULL), @ParentEventId)
	BEGIN
		SET @MsgType = 'ERROR';
		SET @MsgText = 'All Events are not of same group'
		RETURN;	
	END;
	
	--====== IF User going to sign up or Accept the Event
	IF @AcceptType IN ('S','A')
	BEGIN
		-- get remaining Events in which s/he has not signuped yet
		INSERT INTO #Tmp_EventsTosignup (EventMetaId)
		SELECT T.EventMetaId 
		FROM
			#Tmp_Events T
		LEFT JOIN
			[dbo].[InviteesAttendance] IA WITH (NOLOCK)
			ON T.EventMetaId = IA.EventMetaId
			AND IA.UserId = @UserId
			AND (IA.IsSignUped = 1 OR IA.AcceptEvent = 1)
			AND IA.DeletedDate IS NULL
		WHERE
			IA.InviteesAttendanceId IS NULL;
	END;
	--=== If user going to wait for the Event
	ELSE IF @AcceptType  = 'W'
	BEGIN
		-- get remaining events in which s/he has not signuped or waited
		INSERT INTO #Tmp_EventsTosignup (EventMetaId)
		SELECT T.EventMetaId 
		FROM
			#Tmp_Events T
		LEFT JOIN
			[dbo].[InviteesAttendance] IA WITH (NOLOCK)
			ON T.EventMetaId = IA.EventMetaId
			AND IA.UserId = @UserId
			AND (IA.IsSignUped = 1 OR IA.AcceptEvent = 1 OR IsInWaitingList = 1)
			AND IA.DeletedDate IS NULL
		WHERE
			IA.InviteesAttendanceId IS NULL;
	END;
	-- if user is interested on the event
	ELSE IF @AcceptType  = 'I'
	BEGIN
		INSERT INTO #Tmp_EventsTosignup (EventMetaId)
		SELECT T.EventMetaId 
		FROM
			#Tmp_Events T
		LEFT JOIN
			[dbo].[InviteesAttendance] IA WITH (NOLOCK)
			ON T.EventMetaId = IA.EventMetaId
			AND IA.UserId = @UserId
			AND (IA.IsSignUped = 1 OR IA.AcceptEvent = 1 OR IsInWaitingList = 1 OR IsInterested = 1)
			AND IA.DeletedDate IS NULL
		WHERE
			IA.InviteesAttendanceId IS NULL;
	END;
	
	BEGIN TRANSACTION SaveData
	
	-- starting cursor to singup the remaining events
	DECLARE Cur_EventId CURSOR FOR
	SELECT EventMetaId FROM #Tmp_EventsTosignup
	-- opening cursor
	OPEN Cur_EventId
	-- get the eventids
	FETCH NEXT FROM Cur_EventId INTO @EventMetaId
	
	WHILE @@FETCH_STATUS = 0 
	BEGIN
		-- signup the event
		EXEC [dbo].[sp.EventSignUp.Update]
		@EventMetaId = @EventMetaId
		,@UserId  = @UserId
		,@RequestingUserId = @RequestingUserId
		,@AcceptType = @AcceptType
		,@MsgType =	@MsgType OUTPUT
		,@MsgText =	@MsgText OUTPUT
		
		IF @MsgType = 'ERROR'
		BEGIN
			ROLLBACK TRANSACTION SaveData;
			-- close the cursor
			CLOSE Cur_EventId;
			DEALLOCATE Cur_EventId;
			IF @MsgText = 'Quota is already saturated'
			BEGIN
				SET @MsgText = (SELECT CAST(Cast(StartDate AS DATE) AS VARCHAR(30)) FROM EventMeta WHERE EventMetaId = @EventMetaId) 
						+' Dated quota is already saturated '
			END;
			DROP TABLE #Tmp_EventsTosignup;
			DROP TABLE #Tmp_Events;
			RETURN;
		END;
		--print @EventMetaId
		FETCH NEXT FROM Cur_EventId INTO @EventMetaId
	END;
	
	-- close the cursor
	CLOSE Cur_EventId;
	DEALLOCATE Cur_EventId;
		
	COMMIT TRANSACTION SaveData

	SET @MsgType = 'OK';
	SET @MsgText = 'OK'
	
	DROP TABLE #Tmp_EventsTosignup;
	DROP TABLE #Tmp_Events;

END;