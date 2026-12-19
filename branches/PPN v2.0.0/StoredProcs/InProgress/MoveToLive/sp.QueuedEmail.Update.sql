
/*
Created by:      Prashant
Created Date:    3/20/2015
Desc:            Update Data to [dbo].[QueuedEmail] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[sp.QueuedEmail.Update]
@ActionType  = 'UPDATE'
,@Id = 0
,@Priority = 0
,@From = ''
,@FromName = ''
,@To = ''
,@ToName = ''
,@ReplyTo = ''
,@ReplyToName = ''
,@CC = ''
,@Bcc = ''
,@Subject = ''
,@Body = ''
,@AttachmentFilePath = ''
,@AttachmentFileName = ''
,@CreatedOnUtc = ''
,@SentTries = 0
,@SentOnUtc = ''
,@EmailAccountId = 0
,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
,@MsgType =	@MsgType OUTPUT
,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText, @ReturnPrimaryID 

*/

/*
Updated By: Amrit Nepal
Change Log Date: January 2, 2020
Desc: Added TotalRecipients
*/

ALTER PROCEDURE [dbo].[sp.QueuedEmail.Update]
(
	@ActionType VARCHAR(10)
	,@Id INT = 0
	,@Priority INT = NULL
	,@From NVARCHAR(500) = NULL
	,@FromName NVARCHAR(500) = NULL
	,@To NVARCHAR(500) = NULL
	,@ToName NVARCHAR(500) = NULL
	,@ReplyTo NVARCHAR(500) = NULL
	,@ReplyToName NVARCHAR(500) = NULL
	,@CC NVARCHAR(500) = NULL
	,@Bcc NVARCHAR(500) = NULL
	,@Subject NVARCHAR(1000) = NULL
	,@Body NVARCHAR(MAX) = NULL
	--,@AttachmentFilePath NVARCHAR(MAX) = NULL
	--,@AttachmentFileName NVARCHAR(MAX) = NULL
	,@CreatedOnUtc DATETIME = NULL
	,@SentTries INT = NULL
	,@SentOnUtc DATETIME = NULL
	,@EmailAccountId INT = NULL
	,@OrganizationId int = NULL
	,@TotalRecipients INT = 0
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

IF (
	(@ActionType <> 'ADD')
	AND NOT EXISTS (SELECT 1 FROM [dbo].[QueuedEmail] WHERE [Id] = @Id)
)
BEGIN
	SET @ReturnPrimaryID = ''
	SET @MsgType='ERROR'
	SET @MsgText='Record does not exist.'
	RETURN;
END
IF (@ActionType <> 'DELETE')
	BEGIN
		IF (@ActionType = 'ADD')
			BEGIN
				INSERT INTO [dbo].[QueuedEmail]
				(
					[Priority]
					,[From]
					,[FromName]
					,[To]
					,[ToName]
					,[ReplyTo]
					,[ReplyToName]
					,[CC]
					,[Bcc]
					,[Subject]
					,[Body]
					--,[AttachmentFilePath]
					--,[AttachmentFileName]
					,[CreatedOnUtc]
					,[SentTries]
					,[EmailAccountId]
					,OrganizationId
					,TotalRecipients
				)
				VALUES
				(
					@Priority
					,@From
					,@FromName
					,@To
					,@ToName
					,@ReplyTo
					,@ReplyToName
					,@CC
					,@Bcc
					,@Subject
					,@Body
					--,@AttachmentFilePath
					--,@AttachmentFileName
					,@CreatedOnUtc
					,@SentTries
					,@EmailAccountId
					,@OrganizationId
					,@TotalRecipients
				)

				SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@@IDENTITY)
				SET @MsgType='OK'
				SET @MsgText='Data added successfully.'
			END
		ELSE IF (@ActionType = 'UPDATE')
			BEGIN
				UPDATE [dbo].[QueuedEmail]
				SET
					[SentTries] = CASE WHEN ISNULL(@SentTries,0) = 1 THEN (ISNULL([SentTries],0) + 1)  ELSE [SentTries] END
					,[SentOnUtc] = CASE WHEN ISNULL(@SentOnUtc,'') = '' THEN [SentOnUtc] ELSE @SentOnUtc END
				WHERE Id = @Id

				SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@Id)
				SET @MsgType='OK'
				SET @MsgText='Data edited successfully.'
			END
	END
ELSE
	BEGIN
		DELETE FROM [dbo].[QueuedEmail]
		WHERE Id = @Id
		
		SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@Id)
		SET @MsgType='OK'
		SET @MsgText='Data deleted successfully.'
	END
END





