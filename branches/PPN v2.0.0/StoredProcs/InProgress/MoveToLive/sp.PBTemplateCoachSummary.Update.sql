
/*
Created by:      Abin
Created Date:    3/15/2018
Desc:            Update Data to [dbo].[PlayerActivityGroupNote] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)

EXEC [dbo].[sp.PBTemplateCoachSummary.Update]
@TryoutId = 0,
@ActionPlan = '',
@Summary = '',
@RequestingUserId = 3,
@MsgType =	'' OUTPUT,
@MsgText =	'' OUTPUT

SELECT @MsgType, @MsgText 

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.PBTemplateCoachSummary.Update]
(
	@TryoutId	INT = 0,
	@ActionPlan	VARCHAR(MAX) = '',
	@Summary	VARCHAR(MAX) = '',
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
			ActionPlan = @ActionPlan,
			Summary = @Summary,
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
			ActionPlan,
			Summary,
			PBTemplateId,
			CreatedBy,
			CreatedDate
		)
		VALUES
		(
			@TryoutId,
			@ActionPlan,
			@Summary,
			@PBTemplateId,
			@RequestingUserId,
			@CurrentDate
		)

		SET @MsgType='OK'
		SET @MsgText='Data added successfully.'
	END;
END;
