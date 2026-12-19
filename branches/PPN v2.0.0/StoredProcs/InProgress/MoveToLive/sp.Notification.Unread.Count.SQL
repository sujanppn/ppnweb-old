
/*
Created by:      Manoj Kumar Shrestha
Created Date:    15-Jun-2017
Desc:            To Get Data From [dbo].[Notification], [NoticeReceiver]
Test: 
EXEC [dbo].[sp.Notification.Unread.Count]
	@UserIds	 = ''
	,@UserNames	 = 'fcdallas'
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.Notification.Unread.Count]
(
	@UserIds	VARCHAR(MAX) = ''
	,@UserNames	VARCHAR(MAX) = ''
	
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurDate DATE = GETUTCDATE();
	
	-- UserIds store in tabular form
	SELECT 
		items AS UserId
	INTO #Tmp_Users
	FROM [dbo].[SplitBy](@UserIds,',');
	
	-- UserNames store in tabular form
	SELECT 
		items AS UserName
	INTO #Tmp_UserNames
	FROM [dbo].[SplitBy](@UserNames,',');
	
	IF (SELECT COUNT(*) FROM #Tmp_Users) = 0 AND (SELECT COUNT(*) FROM #Tmp_UserNames) = 0
	BEGIN
		RETURN;
	END;
	
	-- if username is given get the user ids
	IF (SELECT COUNT(*) FROM #Tmp_Users) = 0 
	BEGIN
		INSERT INTO #Tmp_Users
		SELECT UI.UserId
		FROM
			#Tmp_UserNames T
		INNER JOIN
			UserInfo UI 
			ON UI.UserName = T.UserName
	END;
	

	SELECT UI.UserId, UI.UserName, (CASE WHEN A.UserId IS NULL THEN 0 ELSE  UnreadCount END) AS UnreadCount
	FROM
		UserInfo UI WITH (NOLOCK)
	INNER JOIN
		#Tmp_Users T
		ON T.UserId = UI.UserId
	LEFT JOIN
		(SELECT T.UserId, COUNT(*) UnreadCount
		FROM
			[dbo].[NoticeReceiver] NR WITH (NOLOCK)
		INNER JOIN
			[dbo].[Notification] N WITH (NOLOCK)
			ON N.NotificationId = NR.NotificationId
		INNER JOIN
			#Tmp_Users T
			ON T.UserId = NR.UserId
		WHERE
			NR.ReadOn IS NULL
			AND @CurDate <= ISNULL(N.ValidTo, @CurDate)
			AND NR.DeletedDate IS NULL
			AND N.CreatedDate > DATEADD(month, -3, @CurDate)
		GROUP BY
			T.UserId) A
		ON A.UserId = UI.UserId
		
	
	
END;

