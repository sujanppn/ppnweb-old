
/*
Created by:      Raj Silwal
Created Date:    9/23/2016
Desc:            Update Data to [dbo].[PPNTransactionFee] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[sp.PPNTransactionFee.Update]
@ActionType  = 'ADD'
,@PPNTransactionFeeId = 0
,@UpToCost =2.00
,@TransactionFee = 3.25
,@OrgCommissionPercent = 0.00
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

ALTER PROCEDURE [dbo].[sp.PPNTransactionFee.Update]
(
	@ActionType VARCHAR(10)
	,@PPNTransactionFeeId INT = 0
	,@UpToCost MONEY = NULL
	,@TransactionFee MONEY = NULL
	,@OrgCommissionPercent NUMERIC(5,2) = 0.00
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	IF (
		(@ActionType <> 'ADD')
		AND NOT EXISTS (SELECT 1 FROM [dbo].[PPNTransactionFee] WHERE PPNTransactionFeeId = @PPNTransactionFeeId)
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
			DECLARE @PPNTransactionFeeIdOUTPUT TABLE (Id INT);
			INSERT INTO [dbo].[PPNTransactionFee]
			(
				[UpToCost]
				,[TransactionFee]
				, OrgCommissionPercent
			)
			OUTPUT inserted.PPNTransactionFeeId INTO @PPNTransactionFeeIdOUTPUT
			VALUES
			(
				@UpToCost
				,@TransactionFee
				,@OrgCommissionPercent
			)
			SELECT @PPNTransactionFeeId = Id FROM @PPNTransactionFeeIdOUTPUT;
			
			SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@PPNTransactionFeeId)
			SET @MsgType='OK'
			SET @MsgText='Data added successfully.'
		END
		ELSE IF (@ActionType = 'UPDATE')
		BEGIN
			IF ISNULL(@PPNTransactionFeeId,0) = 0 
			BEGIN
				UPDATE 
					[dbo].[PPNTransactionFee]
				SET
					OrgCommissionPercent = @OrgCommissionPercent
			END;
			ELSE
			BEGIN		
				UPDATE [dbo].[PPNTransactionFee]
				SET
					[UpToCost] = CASE WHEN ISNULL(@UpToCost,0) = 0 THEN [UpToCost] ELSE @UpToCost END
					,[TransactionFee] = CASE WHEN ISNULL(@TransactionFee,0) = 0 THEN [TransactionFee] ELSE @TransactionFee END
					,OrgCommissionPercent = @OrgCommissionPercent
				WHERE PPNTransactionFeeId = @PPNTransactionFeeId
			END;


			SET @ReturnPrimaryID = CONVERT(VARCHAR(25),ISNULL(@PPNTransactionFeeId,''))
			SET @MsgType='OK'
			SET @MsgText='Data edited successfully.'
		END
	END
	ELSE
	BEGIN
		DELETE [dbo].[PPNTransactionFee]
		WHERE PPNTransactionFeeId = @PPNTransactionFeeId
		SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@PPNTransactionFeeId)
		SET @MsgType='OK'
		SET @MsgText='Data deleted successfully.'
	END
END
