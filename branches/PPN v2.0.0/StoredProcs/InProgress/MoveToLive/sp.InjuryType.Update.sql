/*
Created by:      Manoj Kumar Shrestha
Created Date:    29-Mar-2017
Desc:            Update Data to [dbo].[InjuryType] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[sp.InjuryType.Update]
	@ActionType  = 'UPDATE'
	,@InjuryTypeId = 0
	,@InjuryTypeName = ''
	,@SportsId = 0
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

CREATE PROCEDURE [dbo].[sp.InjuryType.Update]
(
	@ActionType VARCHAR(10)
	,@InjuryTypeId INT = 0
	,@InjuryTypeName VARCHAR(100) = ''
	,@SportsId INT = 0
	,@LookUpName VARCHAR(100) = ''
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @InjuryTypeOutput TABLE (Id INT);

	IF (
		(@ActionType <> 'ADD')
		AND NOT EXISTS (SELECT 1 FROM [dbo].[InjuryType] WHERE [InjuryTypeId] = @InjuryTypeId)
	)
	BEGIN
		SET @ReturnPrimaryID = ''
		SET @MsgType='ERROR'
		SET @MsgText='Record does not exist.'
		RETURN;
	END;
	
	IF (@ActionType <> 'DELETE')
	BEGIN
		IF (@ActionType = 'ADD')
		BEGIN
			INSERT INTO [dbo].[InjuryType]
			(
				[InjuryTypeName]
				,[SportsId]
				,[LookUpName]
			)
			OUTPUT inserted.InjuryTypeId INTO @InjuryTypeOutput
			VALUES
			(
				@InjuryTypeName
				,@SportsId
				,@LookUpName
			)

			SET @ReturnPrimaryID = (SELECT Id FROM @InjuryTypeOutput);
			SET @MsgType='OK'
			SET @MsgText='Data added successfully.'
		END
		ELSE IF (@ActionType = 'UPDATE')
		BEGIN
			UPDATE [dbo].[InjuryType]
			SET
				[InjuryTypeName] = CASE WHEN ISNULL(@InjuryTypeName,'') = '' THEN [InjuryTypeName] ELSE @InjuryTypeName END
				,[SportsId] = CASE WHEN ISNULL(@SportsId,0) = 0 THEN [SportsId] ELSE @SportsId END
				,[LookUpName] = CASE WHEN ISNULL(@LookUpName,'') = '' THEN [LookUpName] ELSE @LookUpName END
			WHERE InjuryTypeId = @InjuryTypeId


			SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@InjuryTypeId)
			SET @MsgType='OK'
			SET @MsgText='Data edited successfully.'
		END
	END
ELSE
	BEGIN
		BEGIN TRY
			DELETE FROM [dbo].[InjuryType]
			WHERE InjuryTypeId = @InjuryTypeId;
		END TRY
		BEGIN CATCH
			SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@InjuryTypeId)
			SET @MsgType='ERROR'
			SET @MsgText='Unable to delete.'
			RETURN;
		END CATCH
		
		SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@InjuryTypeId)
		SET @MsgType='OK'
		SET @MsgText='Data deleted successfully.'
	END
END
