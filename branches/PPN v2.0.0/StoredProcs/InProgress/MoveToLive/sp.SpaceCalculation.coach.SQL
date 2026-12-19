
/* used Space calculation of User 
Created by:      Manoj Kumar Shrestha
Created Date:   12-Jun-2018
Desc:            Update Data to [dbo].[UserLibrary], PrivateMessageAttachment, EventMeta Document 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)

EXEC [dbo].[sp.SpaceCalculation.coach]
	@RequestingUserId  = 1336
	,@MsgType =	@MsgType OUTPUT
	,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.SpaceCalculation.coach]
(	
	@RequestingUserId INT = 0
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @ULFileCnt INT, @ULFileSize NUMERIC(20,4), @PMFileCnt INT, @PMFileSize NUMERIC(20,4),
		@PMFileCnt1 INT, @PMFileSize1 NUMERIC(20,4),@EMFileCnt INT, @EMFileSize NUMERIC(20,4)
	
	SELECT @ULFileCnt = COUNT(*), @ULFileSize = SUM(UL.FileSizeInBytes)
	FROM
		dbo.UserLibrary UL
	WHERE 
		UL.UserId = @RequestingUserId
		AND UL.DeletedDate IS NULL;
		
	-- self created private message	
	SELECT @PMFileCnt = COUNT(*), @PMFileSize = SUM(PMA.FileSizeInBytes)
	FROM
		dbo.PrivateMessage PM
	INNER JOIN
		dbo.PrivateMessageAttachment PMA
		ON PM.Id = PMA.PrivateMessageId
	WHERE
		PM.AuthorId = @RequestingUserId
		AND PM.IsDeletedByAuthor = 0
		AND PM.DeletedDate IS NULL;
		
	-- received private message	
	SELECT @PMFileCnt1 = COUNT(*), @PMFileSize1 = SUM(PMA.FileSizeInBytes)
	FROM
		dbo.PrivateMessage PM
	INNER JOIN
		dbo.PrivateMessageAttachment PMA
		ON PM.Id = PMA.PrivateMessageId
	INNER JOIN
		dbo.PrivateMessageIndividual PMI
		ON PM.Id = PMI.PrivateMessageId
	WHERE
		PMI.UserId = @RequestingUserId
		AND PM.MessageState <> 'D'
		AND PM.IsDeletedByAuthor = 0
		AND PM.DeletedDate IS NULL
		AND PMI.DeletedDate IS NULL;
		
	SELECT @EMFileCnt = COUNT(*), @EMFileSize = SUM(ED.DocumentSizeInBytes)
	FROM
		EventMeta EM
	INNER JOIN
		dbo.EventDocument ED
		ON EM.EventMetaId = ED.EventMetaId
	WHERE
		EM.OwnerUserId = @RequestingUserId
		AND EM.DeletedDate IS NULL;
		
		
	SELECT (@ULFileCnt + @PMFileCnt + @PMFileCnt1 + @EMFileCnt) AS FileCnt
	, (ISNULL(@ULFileSize,0) + ISNULL(@PMFileSize,0) + ISNULL(@PMFileSize1,0) + ISNULL(@EMFileSize,0)) AS FileSize
		
END;

