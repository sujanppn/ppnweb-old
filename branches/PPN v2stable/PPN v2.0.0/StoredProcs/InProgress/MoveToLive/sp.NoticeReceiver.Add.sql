
/*
Created by:      Vivek
Created Date:    2/10/2016
Desc:            Add notification and receivers. Also send receivers with their respective unread counts if @ReceiveUserCounts is true. 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)

EXEC [dbo].[sp.NoticeReceiver.Add] 
@UserIdArray = '168,169,171,172,174,176,178,179,180,181,182,183,184,185,186,187,190,191,192,193,194,197,215,222,224,257,259,274,275,276,277,288,289,290,291,294,295,296,297,298,299,300,303,304,305,306,307,318,335,337,338,339,340,341,342,343,344,345,346,347,348,349,350,351,352,353,354,355,356,357,358,415,423,424,425,427,428,429,432,437,440,449,450,451,453,456,460,469,470,472,474,475,477,478,494,496,497,498,500,501,502,504,505,508,509,510,511,512,514,516,518,519,555,556,567,571,572,573,574,575,576,577,579,580,4,5,6,7,8,9,10,11,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,29,30,31,32,33,36,37,38,39,40,41,42,44,45,46,49,50,51,52,53,54,55,56,57,59,60,61,62,63,65,66,68,69,70,71,72,75,76,77,78,79,80,81,82,83,84,85,86,88,90,91,92,93,95,96,97,98,99,100,102,105,107,108,109,110,111,112,113,114,115,118,119,120,121,123,125,127,128,130,132,133,134,135,136,137,138,140,142,143,147,149,151,152,153,154,155,156,157,159,160,162,163,166,167,583,584,586,589,592,593,594,596,600,601,614,615,618,621,628,632,633,637,638,640,645,646,648,650,652,655,656,657,663,664,666,667,669,677,681,682,683,686,687,688,689,690,692,693,694,696,698,699,700,701,703,704,705,706,707,708,712,721,729,738,750,753,759,764,766,773,781,783,795,796,806,812,813,817,819,820,824,830,834,836,842,843,853,854,856,857,859,860,862,863,865,868,870,871,876,877,878,879,880,882,883,884,885,886,888,889,894,895,896,901,903,906,907,911,912,913,917,926,928,965,974'
,@RequestingUserId = 3
,@MessageFrom = 3
,@MessageTo = 318
,@MessageCategory= 'TEST'
,@ShortMessage = 'TEST MESSAGE1'
,@MessageDetail = 'This is a test message 1'
,@EmailOn = null
,@FromType = 'C'
,@ToType = 'P'
,@Url = NULL
,@MessageDetailMobile = 'This is test message 1 for mobile'
,@Module = NULL
,@Action = NULL
,@ReceiveUserCounts = 1
,@MsgType =	@MsgType OUTPUT
,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText

*/
/*
Updated By: Vivek Shrestha
Change Log Date: 4/16/2015
Desc: Added insert columns PhoneNumber and Email
Change Log Date: 4/22/2015
Desc: Added insert columns ContactPerson varchar(100) and FundAmount DECIMAL(19,4)

*/

ALTER PROCEDURE [dbo].[sp.NoticeReceiver.Add]
(
	@MessageFrom INT = NULL
	,@MessageTo INT = NULL
	,@UserIdArray VARCHAR(MAX) = ''
	,@MessageCategory VARCHAR(100) = ''
	,@ShortMessage VARCHAR(300) = ''
	,@MessageDetail VARCHAR(MAX) = ''
	,@EmailOn DATETIME = NULL
	,@FromType VARCHAR(1) = NULL
	,@ToType VARCHAR(1) = NULL
	,@Url VARCHAR(100) = NULL
	,@MessageDetailMobile VARCHAR(MAX) = ''
	,@Module VARCHAR(50) = NULL
	,@OrganizationId INT = NULL
	,@PushNotificationCnt INT = 0
	,@Action VARCHAR(255) = NULL
	,@RequestingUserId INT
	,@ReceiveUserCounts BIT = 0
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(5000) =	NULL OUTPUT
) AS 
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	IF @OrganizationId = 0
		SET @OrganizationId = NULL;
		
	BEGIN TRANSACTION SAVE_NOTIFICATION
	
	BEGIN TRY
		INSERT INTO Notification(MessageFrom, MessageTo, MessageCategory , ShortMessage, MessageDetail, EmailOn, FromType, ToType, Url, MessageDetailMobile, Module, [Action], CreatedDate, OrganizationId, PushNotificationCnt)
		VALUES 
			(@MessageFrom, @MessageTo, @MessageCategory , @ShortMessage, @MessageDetail, @EmailOn, @FromType, @ToType, @Url, @MessageDetailMobile, @Module, @Action, GETUTCDATE(), @OrganizationId, @PushNotificationCnt)

		DECLARE @NotificationId INT = SCOPE_IDENTITY()

		Select * into #Tmp_UserIds from SplitBy(@UserIdArray,',') UA
			INNER JOIN UserInfo UI ON UI.UserId = UA.items 
			WHERE UI.DeletedDate IS NULL

		INSERT INTO NoticeReceiver (NotificationId, UserId)
		Select @NotificationId,items from #Tmp_UserIds

		COMMIT TRANSACTION SAVE_NOTIFICATION
		SET @MsgType='OK'
		SET @MsgText='Data updated successfully.'

		IF @ReceiveUserCounts = 1
		BEGIN
			Select U.UserName AS Name, COUNT(U.UserId) AS [Count] from NoticeReceiver N 
			JOIN UserInfo U on N.UserId = U.UserId 
			JOIN #Tmp_UserIds T ON U.UserId = T.items
			Where 
				N.ReadOn IS NULL
				AND N.DeletedDate is null
				AND U.DeletedDate is null
			GROUP BY U.UserName
		END
		ELSE
		BEGIN
			SELECT '0' AS Name, 0 AS [Count]
		END
	END TRY
	BEGIN CATCH
		ROLLBACK TRANSACTION SAVE_NOTIFICATION
		SET @MsgType='ERROR'
		SET @MsgText=ERROR_MESSAGE()
	END CATCH
	
END