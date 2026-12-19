
/*THIS PROCEDURE IS USED TO ADD/UPDATE SALES AGENT
@Created By: Manoj Kumar Shrestha
Created Date: 21-Nov-2017
Test:

Declare @MsgType VARCHAR(20), @MsgText VARCHAR(300)
	Exec [dbo].[Sp.SalesAgent.BulkInsert]
	@UserIds	= '3,512'
	,@RequestingUserId = 3
	,@MsgType = @MsgType OUTPUT
	,@MsgText = @MsgText OUTPUT

Select @MsgType, @MsgText

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

--Select * from PlayerActivityMeasurement
ALTER PROCEDURE [dbo].[Sp.SalesAgent.BulkInsert]
(
	@UserIds 	VARCHAR(MAX) = ''
	,@RequestingUserId          [INT]
	,@MsgType             VARCHAR(20) OUTPUT
	,@MsgText            VARCHAR(300) OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @CurDate DATETIME2 = GETUTCDATE();
	SET @MsgType='ERROR'
	SET @MsgText='An error occurred.'
			   
	SELECT Items AS UserId INTO #Tmp_Users FROM [dbo].[SplitBy](@UserIds,',');  

	INSERT INTO dbo.SalesAgent
	(UserId, IsActive, CreatedDate)
	SELECT T.UserId, 1, @CurDate
	FROM
		#Tmp_Users T
	LEFT JOIN
		dbo.SalesAgent S
		ON T.Userid = S.UserId
	WHERE
		S.SalesAgentId IS NULL;
	
	-- User already exists in sales Agent Table
	SELECT UI.UserId, UI.FullName
	FROM
		#Tmp_Users T
	INNER JOIN
		dbo.SalesAgent S
		ON T.Userid = S.UserId
	INNER JOIN
		VW_UserProfile UI
		ON UI.UserId = S.UserId
		
		
	SET @MsgType='OK'
	SET @MsgText='OK.'

END;