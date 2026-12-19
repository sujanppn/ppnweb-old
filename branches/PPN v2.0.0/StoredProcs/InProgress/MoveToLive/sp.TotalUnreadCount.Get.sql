
/* This Procedure is used to get unread  count of Chat, Message and Notification
Created by: Manoj Kumar Shrestha
Created Date: 31-May-2018


Test: 
DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)

EXEC [dbo].[sp.TotalUnreadCount.Get]
	@RequestingUserId = 1517
	,@MsgType	 =	@MsgType OUTPUT
	,@MsgText	 =	@MsgText OUTPUT
	
	SELECT @MsgType, @MsgText

	
*/


/*
Updated By: 	
Change Log Date: 
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.TotalUnreadCount.Get]
(
	@RequestingUserId INT
	,@MsgType	VARCHAR(30) = NULL	 OUTPUT
	,@MsgText	VARCHAR(200) = NULL OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurDate DATETIME = GETUTCDATE();
	
	CREATE TABLE #Tmp_tbl(UnReadCntOf VARCHAR(30), UserId INT, UnReadCnt INT);

	-- Message UnreadCount 
	INSERT INTO #Tmp_tbl(UnReadCntOf , UserId, UnReadCnt)
	SELECT 'MESSAGE' AS UnReadCntOf, UI.UserId, COUNT(PMI.UserId) AS UnReadCnt
	FROM
		dbo.UserInfo UI
	LEFT JOIN
		[dbo].[PrivateMessageIndividual] PMI WITH (NOLOCK)
		ON UI.UserId = PMI.UserId
		AND PMI.ReadOnUtc IS NULL
		AND PMI.DeletedDate IS NULL
	WHERE
		UI.UserId = @RequestingUserId		
	GROUP BY UI.UserId;
	
	--=== Notification Unread Count
	INSERT INTO #Tmp_tbl(UnReadCntOf , UserId, UnReadCnt)
	SELECT 'NOTIFICATION' AS UnReadCntOf,UI.UserId, COUNT(N.UserId) UnreadCnt
	FROM
		dbo.UserInfo UI
	LEFT JOIN
		(SELECT NR.UserId
		FROM [dbo].[NoticeReceiver] NR WITH (NOLOCK)
		INNER JOIN
			[dbo].[Notification] N WITH (NOLOCK)
			ON N.NotificationId = NR.NotificationId
		WHERE
			NR.UserId = @RequestingUserId
			AND NR.ReadOn IS NULL
			AND @CurDate <= ISNULL(N.ValidTo, @CurDate)
			AND N.CreatedDate > DATEADD(month, -3, @CurDate)
			AND NR.DeletedDate IS NULL) N
		ON UI.UserId = N.UserId
	WHERE 
		UI.UserId = @RequestingUserId
	GROUP BY
		UI.UserId
	
	-- CHAT Unread Count
	INSERT INTO #Tmp_tbl(UnReadCntOf , UserId, UnReadCnt)
	SELECT 'CHAT' AS UnReadCntOf, UI.UserId, COUNT(C.UserId) AS UnreadCnt
	FROM
		dbo.UserInfo UI
	LEFT JOIN 
		(SELECT CM.UserId
		FROM 
			PPNCHAT.dbo.ChatReply CR
		INNER JOIN
			PPNCHAT.dbo.ChatMember CM
			ON CR.ChatId = CM.ChatId
			and CR.ChatReplyId > ISNULL(CM.LastSeenId,0)
		WHERE
			CM.UserId = @RequestingUserId
			AND CR.UserId <> @RequestingUserId
			AND (CM.AccessAfter IS NULL OR CM.AccessAfter < CR.ReplyDate)
			AND (CM.AccessAfter IS NULL OR CM.AccessAfter < GETUTCDATE() )		
			AND CM.DeletedDate IS NULL
			AND CR.ReplyDate >= DATEADD(month, -6, GETUTCDATE())
			AND CR.DeletedDate IS NULL) C
		ON UI.UserId = C.UserId
	WHERE 
		UI.UserId = @RequestingUserId
	GROUP BY UI.UserId;
		
	SELECT 	UnReadCntOf , UserId, UnReadCnt
	FROM
		#Tmp_tbl;
		
	DROP TABLE #Tmp_tbl;
	
	SET @MsgType = 'OK'
	SET @MsgText = 'OK'
END;


