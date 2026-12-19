/*
Created by:      Manoj Kumar Shrestha
Created Date:    29-Mar-2017
Desc:            Update Data to [dbo].[InjuryStatus] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[sp.InjuryStatus.Update]
@ActionType  = 'UPDATE'
,@InjuryStatusId = 0
,@InjuryStatusName = ''
,@SportsId = 0
,@Color = ''
,@LookUpName = ''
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

CREATE PROCEDURE [dbo].[sp.InjuryStatus.Update]
(
	@ActionType VARCHAR(10)
	,@InjuryStatusId INT = 0
	,@InjuryStatusName VARCHAR(40) = ''
	,@SportsId INT = 0
	,@Color VARCHAR(10) = ''
	,@LookUpName VARCHAR(40) = ''
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @InjuryStatusOutput TABLE (Id INT);
	
	IF (
		(@ActionType <> 'ADD')
		AND NOT EXISTS (SELECT 1 FROM [dbo].[InjuryStatus] WHERE [InjuryStatusId] = @InjuryStatusId)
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
			INSERT INTO [dbo].[InjuryStatus]
			(
				[InjuryStatusName]
				,[SportsId]
				,[Color]
				,[LookUpName]
			)
			OUTPUT inserted.InjuryStatusId  INTO @InjuryStatusOutput
			VALUES
			(
				@InjuryStatusName
				,@SportsId
				,@Color
				,@LookUpName
			)

			SET @ReturnPrimaryID = (SELECT Id FROM @InjuryStatusOutput)
			SET @MsgType='OK'
			SET @MsgText='Data added successfully.'
		END
		ELSE IF (@ActionType = 'UPDATE')
		BEGIN
			UPDATE [dbo].[InjuryStatus]
			SET
				[InjuryStatusName] = CASE WHEN ISNULL(@InjuryStatusName,'') = '' THEN [InjuryStatusName] ELSE @InjuryStatusName END
				,[SportsId] = CASE WHEN ISNULL(@SportsId,0) = 0 THEN [SportsId] ELSE @SportsId END
				,[Color] = CASE WHEN ISNULL(@Color,'') = '' THEN [Color] ELSE @Color END
				,[LookUpName] = CASE WHEN ISNULL(@LookUpName,'') = '' THEN [LookUpName] ELSE @LookUpName END
			WHERE InjuryStatusId = @InjuryStatusId


			SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@InjuryStatusId)
			SET @MsgType='OK'
			SET @MsgText='Data edited successfully.'
		END
	END
	ELSE
	BEGIN
		BEGIN TRY
			DELETE FROM [dbo].[InjuryStatus]
			WHERE InjuryStatusId = @InjuryStatusId;
		END TRY
		BEGIN CATCH
			SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@InjuryStatusId)
			SET @MsgType='ERROR'
			SET @MsgText='Unable to delete.'
			RETURN;
		END CATCH
		
		SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@InjuryStatusId)
		SET @MsgType='OK'
		SET @MsgText='Data deleted successfully.'
	END
END
