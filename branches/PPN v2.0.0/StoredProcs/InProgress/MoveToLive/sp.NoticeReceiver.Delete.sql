/*
Created by:      Vivek
Created Date:    2/10/2016
Desc:            Delete all notification of receiver.
Test: 

EXEC [dbo].[sp.NoticeReceiver.Delete]
@UserId = 3
,@RequestingUserId = 3
*/

/*
Updated By: Vivek Shrestha
Change Log Date: 4/16/2015
Desc: Added insert columns PhoneNumber and Email
Change Log Date: 4/22/2015
Desc: Added insert columns ContactPerson varchar(100) and FundAmount DECIMAL(19,4)

*/

ALTER PROCEDURE [dbo].[sp.NoticeReceiver.Delete]
(
	@UserId INT = NULL
	,@RequestingUserId INT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(5000) =	NULL OUTPUT
) AS 
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DELETE FROM NoticeReceiver
	WHERE
		UserId = @UserId
		AND DeletedDate IS NULL
END