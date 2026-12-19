
/*
Created by:      Abin
Created Date:    08/22/2017
Desc:            Update Data to [dbo].[PlayerActivityGroupNote] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)

EXEC [dbo].[sp.PlayerActivityGroupNote.Update]
@TryoutId = 0,
@Note = '',
@RequestingUserId = NULL,
@MsgType =	NULL OUTPUT,
@MsgText =	NULL OUTPUT

SELECT @MsgType, @MsgText 

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.PlayerActivityGroupNote.Update]
(
	@TryoutId	INT = 0,
	@Note	VARCHAR(MAX) = '',
	@RequestingUserId	INT = NULL,
	@MsgType	VARCHAR(10) =	NULL OUTPUT,
	@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @CurrentDate DATETIME = GETUTCDATE();
	DECLARE @PBTemplateId INT = NULL;

	SELECT @PBTemplateId = EM.ProgramTemplateId 
	FROM Tryouts T
		INNER JOIN EventMeta EM
			ON T.EventMetaId = EM.EventMetaId
	WHERE 
		T.TryoutId = @TryoutId AND 
		T.DeletedDate IS NULL AND
		EM.DeletedDate IS NULL

	IF @PBTemplateId IS NULL
	BEGIN
		SET @MsgType='ERROR'
		SET @MsgText='Program Template does not exist.'
		RETURN;
	END;

	
	IF EXISTS(SELECT 1 FROM PlayerActivityGroupNote WHERE TryoutId = @TryoutId AND PBTemplateId = @PBTemplateId)
	BEGIN
		UPDATE [dbo].[PlayerActivityGroupNote]
		SET 
			Note = @Note,
			UpdatedBy = @RequestingUserId,
			UpdatedDate = @CurrentDate
		WHERE TryoutId = @TryoutId;

		SET @MsgType='OK'
		SET @MsgText='Data updated successfully.'
	END;
	ELSE
	BEGIN
		INSERT INTO [dbo].[PlayerActivityGroupNote]
		(
			TryoutId,
			Note,
			PBTemplateId,
			CreatedBy,
			CreatedDate
		)
		VALUES
		(
			@TryoutId,
			@Note,
			@PBTemplateId,
			@RequestingUserId,
			@CurrentDate
		)

		SET @MsgType='OK'
		SET @MsgText='Data added successfully.'
	END;
END;
