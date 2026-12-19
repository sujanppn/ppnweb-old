/*
Created by:      Manoj Kumar Shrestha
Created Date:    02-Mar-2018
Desc:            Update Data to [dbo].[PPNPressRelease] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

	EXEC [dbo].[sp.PPNPressRelease.Update]
	@ActionType  = 'UPDATE'
	,@PPNPressReleaseId = 0
	,@PressReleaseDate = ''
	,@PressReleaseTitle = ''
	,@PressReleaseBody = ''
	,@RequestingUserId = 0
	,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
	,@MsgType =	@MsgType OUTPUT
	,@MsgText =	@MsgText OUTPUT

	SELECT @MsgType, @MsgText, @ReturnPrimaryID 

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

CREATE PROCEDURE [dbo].[sp.PPNPressRelease.Update]
(
	@ActionType VARCHAR(10)
	,@PPNPressReleaseId INT = 0
	,@PressReleaseDate DATETIME = ''
	,@PressReleaseTitle VARCHAR(500) = ''
	,@PressReleaseBody VARCHAR(MAX) = ''
	,@RequestingUserId		INT = 0
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurDate DATETIME = GETUTCDATE();
	DECLARE @TblPPNPressReleaseId TABLE (Id INT);
	
	IF @RequestingUserId = 0
		SET @RequestingUserId = NULL; 
		
	IF (
		(@ActionType <> 'ADD')
		AND NOT EXISTS (SELECT 1 FROM [dbo].[PPNPressRelease] WHERE [PPNPressReleaseId] = @PPNPressReleaseId)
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
			INSERT INTO [dbo].[PPNPressRelease]
			(
				[PressReleaseDate]
				,[PressReleaseTitle]
				,[PressReleaseBody]
				,[CreatedBy]
				,[CreatedDate]
			)
			OUTPUT inserted.PPNPressReleaseId INTO @TblPPNPressReleaseId
			VALUES
			(
				@PressReleaseDate
				,@PressReleaseTitle
				,@PressReleaseBody
				,@RequestingUserId
				,@CurDate
			)

			SET @ReturnPrimaryID = (SELECT Id FROM @TblPPNPressReleaseId)
			SET @MsgType='OK'
			SET @MsgText='Data added successfully.'
		END
		ELSE IF (@ActionType = 'UPDATE')
		BEGIN
			UPDATE [dbo].[PPNPressRelease]
			SET
				[PressReleaseDate] = CASE WHEN ISNULL(@PressReleaseDate,'') = '' THEN [PressReleaseDate] ELSE @PressReleaseDate END
				,[PressReleaseTitle] = CASE WHEN ISNULL(@PressReleaseTitle,'') = '' THEN [PressReleaseTitle] ELSE @PressReleaseTitle END
				,[PressReleaseBody] = CASE WHEN ISNULL(@PressReleaseBody,'') = '' THEN [PressReleaseBody] ELSE @PressReleaseBody END
				,[UpdatedBy] = @RequestingUserId
				,[UpdatedDate] = @CurDate
			WHERE PPNPressReleaseId = @PPNPressReleaseId;

			SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@PPNPressReleaseId)
			SET @MsgType='OK'
			SET @MsgText='Data edited successfully.'
		END
	END
	ELSE
	BEGIN
		DELETE FROM  [dbo].[PPNPressRelease] WHERE PPNPressReleaseId = @PPNPressReleaseId;
		
		SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@PPNPressReleaseId)
		SET @MsgType='OK'
		SET @MsgText='Data deleted successfully.'
	END
END
