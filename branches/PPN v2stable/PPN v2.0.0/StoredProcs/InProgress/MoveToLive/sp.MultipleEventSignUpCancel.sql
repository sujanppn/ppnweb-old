

/*THIS PROCEDURE IS USED TO Cancel the Event Signup (table affect will be eventinvitees, inviteesAttendance and tryouts)
Multiple individual events Signup cancel 
@Created By: Manoj Kumar Shrestha
Created Date: 16-Jan-2017
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100);
EXEC [dbo].[sp.MultipleEventSignUpCancel]
	@EventMetaIdS		 = '1009'
	, @UserId  = 439
	,@MsgType =	@MsgType OUTPUT
	,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.MultipleEventSignUpCancel]
(
	@EventMetaIds			VARCHAR(MAX) = ''
	,@UserId				INT
	,@IsSignUpCase			BIT = NULL OUTPUT
	,@MsgType				VARCHAR(10) =	NULL OUTPUT
	,@MsgText				VARCHAR(200) =	NULL OUTPUT
)
AS
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @EventInviteesId INT = NULL;
	DECLARE @CurrentDate DATETIME = GETUTCDATE();
	DECLARE @v_EventMetaId BIGINT
	--DECLARE @MaxAllowed INT, @InviteesCnt INT, @InviteesInWaitCnt INT;
	--DECLARE @UserEmail VARCHAR(300), @JoinFrom VARCHAR(20);
	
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
	
	-- starting cursor to singup the remaining events
	DECLARE Cur_EventId CURSOR FOR
	SELECT EventMetaId FROM #Tmp_Events
	-- opening cursor
	OPEN Cur_EventId
	-- get the eventids
	FETCH NEXT FROM Cur_EventId INTO @EventMetaId
	
	WHILE @@FETCH_STATUS = 0 
	BEGIN
		-- signup the event
		EXEC [dbo].[sp.EventUnsign.Update]
		@EventMetaId = @EventMetaId
		,@UserId  = @UserId
		,@IsSignUpCase = @IsSignUpCase
		,@MsgType =	@MsgType OUTPUT
		,@MsgText =	@MsgText OUTPUT
		
		FETCH NEXT FROM Cur_EventId INTO @EventMetaId
	END;
	
	-- close the cursor
	CLOSE Cur_EventId;
	DEALLOCATE Cur_EventId;
	
	DROP TABLE #Tmp_EventsTosignup;
	DROP TABLE #Tmp_Events;
	
END;