
/* Notification list received by user
Created by:      Manoj Kumar Shrestha
Created Date:    16-Jun-2017
Desc:            To Get Data From [dbo].[Notification], [NoticeReceiver]
Test: 


EXEC [dbo].[sp.Notification.Get]
	@UserId	 = 483
	,@FromDate = '2020-09-17'
	,@ToDate = '2020-09-17'
	,@PageNumber  = 1
	,@PageSize  = 40
	,@ShowAll  = 0


*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.Notification.Get]
(
	@UserId	INT = 0
	,@OrganizationId	INT = 0
	,@FromDate		DATE = NULL
	,@ToDate		DATE = NULL
	,@PageNumber INT = 1
	,@PageSize INT = 20
	,@ShowAll INT = 0
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurDate DATE = GETUTCDATE();
	DECLARE @TotalRecords INT = 0;
	
	IF(@PageNumber =1 AND @PageSize=3)
	BEGIN
		SELECT TOP 3 ROW_NUMBER() OVER( ORDER BY N.CreatedDate DESC) AS RowNumber
			,N.NotificationId, N.MessageFrom, N.FromType, N.ShortMessage, N.MessageDetail, N.MessageCategory,N.MessageDetailMobile
			,N.URL, N.MessageTo, N.ToType, N.EmailOn, N.CreatedDate, N.Module, N.[Action] AS Action, NR.ReadOn	
			,CAST((CASE WHEN NR.ReadOn IS NULL THEN 0 ELSE 1 END) AS BIT) AS SEEN
		INTO #Tmp_Notice1
		FROM
			[dbo].[NoticeReceiver] NR WITH (NOLOCK)
		INNER JOIN
			[dbo].[Notification] N WITH (NOLOCK)
			ON N.NotificationId = NR.NotificationId
		WHERE
			NR.UserId = @UserId
			AND NR.DeletedDate IS NULL;

			SELECT * FROM #Tmp_Notice1
			WHERE 
				(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
				AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
			ORDER BY RowNumber
	
			-- Finally Bind Pagination Info
			SELECT @TotalRecords = COUNT(1) FROM #Tmp_Notice1

			IF (ISNULL(@ShowAll,0) <> 1)
			BEGIN
				 SELECT
					 @PageNumber AS PageNumber
					 ,@PageSize AS PageSize
					 ,@TotalRecords AS TotalRecords
					 ,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
				END
	
				DROP TABLE #Tmp_Notice1;	
	END
	ELSE
	BEGIN
		-- If FromDate and ToDate value is passed, then get notifications based on those dates
		-- This block is used for getting Today notifications and history notifications in Mobile App
		IF (ISNULL(@FromDate,'') <> '' AND ISNULL(@ToDate,'') <>'')
		BEGIN 
				SELECT TOP 1000 ROW_NUMBER() OVER( ORDER BY N.CreatedDate DESC) AS RowNumber
				,N.NotificationId, N.MessageFrom, N.FromType, N.ShortMessage, N.MessageDetail, N.MessageCategory,N.MessageDetailMobile
				,N.URL, N.MessageTo, N.ToType, N.EmailOn, N.CreatedDate, N.Module, N.[Action] AS Action, NR.ReadOn	
				,CAST((CASE WHEN NR.ReadOn IS NULL THEN 0 ELSE 1 END) AS BIT) AS SEEN
			INTO #Tmp_Notice
			FROM
				[dbo].[NoticeReceiver] NR WITH (NOLOCK)
			INNER JOIN
				[dbo].[Notification] N WITH (NOLOCK)
				ON N.NotificationId = NR.NotificationId
			WHERE
				NR.UserId = @UserId
				AND CAST(N.CreatedDate AS DATE) >= ISNULL(@FromDate, CAST(N.CreatedDate AS DATE))
				AND CAST(N.CreatedDate AS DATE) <= ISNULL(@ToDate,CAST(N.CreatedDate AS DATE))
				AND NR.DeletedDate IS NULL
				AND N.CreatedDate > DATEADD(month, -3, @CurDate)

				
				IF EXISTS (SELECT 1 FROM  
				--[DEV_June42015].[dbo].[MobileDevice]
				[PPN_Live].[dbo].[MobileDevice]
				WHERE UserId = @UserId AND SmartphonePlatform = 'ios' AND Active = 1)
				BEGIN
					INSERT INTO #Tmp_Notice (RowNumber, NotificationId, MessageFrom, FromType, ShortMessage, MessageDetail, MessageCategory, MessageDetailMobile, ToType, CreatedDate, ReadOn, SEEN)
					VALUES (1, 1, 1, 'O', 
					'V 5.2.1 is available in App Store', 
					'New version of PPN App (version 5.2.1) is available in App Store. We strongly recommend all users to delete old iOS app (Version 5.2.1 or below) and redownload our latest iOS app (Version 5.2.1) by searching ''Peak Performance Network'' from App Store.', 
					'New iOS App Available', 
					'V 5.2.1 is available in App Store', 'C', GETUTCDATE(), NULL, 0)
				END

				IF EXISTS (SELECT 1 FROM  
				--[DEV_June42015].[dbo].[MobileDevice]
				[PPN_Live].[dbo].[MobileDevice]
				WHERE UserId = @UserId AND SmartphonePlatform = 'android' AND Active = 1)
				BEGIN
					INSERT INTO #Tmp_Notice (RowNumber, NotificationId, MessageFrom, FromType, ShortMessage, MessageDetail, MessageCategory, MessageDetailMobile, ToType, CreatedDate, ReadOn, SEEN)
					VALUES (1, 1, 1, 'O', 
					'V 5.2.1 is available in Play Store', 
					'New version of PPN App (version 5.2.1) is available in Play Store.', 
					'New Android App Available', 
					'New Android App available in Play Store', 'C', GETUTCDATE(), NULL, 0)
				END
				

				-- Paging
				SELECT * FROM #Tmp_Notice
				WHERE 
					(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
					AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
				ORDER BY RowNumber, NotificationId
	
				-- Finally Bind Pagination Info
				SELECT @TotalRecords = COUNT(1) FROM #Tmp_Notice

				IF (ISNULL(@ShowAll,0) <> 1)
				BEGIN
					 SELECT
						 @PageNumber AS PageNumber
						 ,@PageSize AS PageSize
						 ,@TotalRecords AS TotalRecords
						 ,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
				END
	
				DROP TABLE #Tmp_Notice;	

		END	
		ELSE
		-- If FromDate and ToDate value are not passed (this is general case), then get all notifications
		BEGIN	
					SELECT TOP 1000 ROW_NUMBER() OVER( ORDER BY N.CreatedDate DESC) AS RowNumber
					,N.NotificationId, N.MessageFrom, N.FromType, N.ShortMessage, N.MessageDetail, N.MessageCategory,N.MessageDetailMobile
					,N.URL, N.MessageTo, N.ToType, N.EmailOn, N.CreatedDate, N.Module, N.[Action] AS Action, NR.ReadOn	
					,CAST((CASE WHEN NR.ReadOn IS NULL THEN 0 ELSE 1 END) AS BIT) AS SEEN
				INTO #Tmp_Notice2
				FROM
					[dbo].[NoticeReceiver] NR WITH (NOLOCK)
				INNER JOIN
					[dbo].[Notification] N WITH (NOLOCK)
					ON N.NotificationId = NR.NotificationId
				WHERE
					NR.UserId = @UserId
					AND NR.DeletedDate IS NULL
					AND N.CreatedDate > DATEADD(month, -3, @CurDate)

				-- Paging
				SELECT * FROM #Tmp_Notice2
				WHERE 
					(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
					AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
				ORDER BY RowNumber
	
				-- Finally Bind Pagination Info
				SELECT @TotalRecords = COUNT(1) FROM #Tmp_Notice2

				IF (ISNULL(@ShowAll,0) <> 1)
				BEGIN
					 SELECT
						 @PageNumber AS PageNumber
						 ,@PageSize AS PageSize
						 ,@TotalRecords AS TotalRecords
						 ,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
				END
	
				DROP TABLE #Tmp_Notice2;	
		END -- 2nd end

			
		END
	
END;

