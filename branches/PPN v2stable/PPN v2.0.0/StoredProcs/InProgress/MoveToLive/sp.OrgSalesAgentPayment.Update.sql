
/*
Created by:      Manoj Kumar Shrestha
Created Date:    21-Jul-2017
Desc:            Update Data to [dbo].[OrgSalesAgentPayment] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[sp.OrgSalesAgentPayment.Update]
@ActionType  = 'UPDATE'
,@OrgSalesAgentPaymentId = 0
,@SalesAgentId = 1
,@OrganizationId = 2
,@Amount = 0.0
,@ReferenceFile = ''
,@ReferenceFileCode = ''
,@CreatedDate = ''
,@CreatedBy = 0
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

ALTER PROCEDURE [dbo].[sp.OrgSalesAgentPayment.Update]
(
	@ActionType VARCHAR(10)
	,@OrgSalesAgentPaymentId INT = 0
	,@OrgSalesAgentId	INT = 0
	,@OrganizationId INT = 0
	,@Amount MONEY = 0.0
	,@ReferenceFile VARCHAR(MAX) = ''
	,@ReferenceFileCode VARCHAR(200) = ''
	,@CreatedDate DATETIME = ''
	,@CreatedBy INT = 0
	,@PaidBy	INT= 0
	,@PaidDate	DATETIME = ''
	,@ApprovedBy	INT = 0
	,@ApprovedDate DATETIME = ''
	,@PaymentType		VARCHAR(30) = ''
	,@PaymentStatusId int
	,@TransactionNo		VARCHAR(50) = ''
	,@BankName VARCHAR(100)
	, @AccountName VARCHAR(50)
	, @BankBranchAddress VARCHAR(500)
	, @AccountNumber VARCHAR(50)	
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @OrgSalesAgentPaymentIdOUTPUT TABLE (Id INT);
	DECLARE @ActualAmount NUMERIC(17,2);

	IF (
		(@ActionType <> 'ADD')
		AND NOT EXISTS (SELECT 1 FROM [dbo].[OrgSalesAgentPayment] WHERE [OrgSalesAgentPaymentId] = @OrgSalesAgentPaymentId)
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
			
			INSERT INTO [dbo].[OrgSalesAgentPayment]
			(
				[OrganizationId]
				,[OrgSalesAgentId]
				,[Amount]
				,[ReferenceFile]
				,[ReferenceFileCode]
				,[CreatedDate]
				,[CreatedBy]
				,PaidBy
				,PaidDate
				,ApprovedBy
				,ApprovedDate
				,PaymentType
				,PaymentStatusId
				,TransactionNo
				, BankName
				, AccountName
				, BankBranchAddress
				, AccountNumber
			)
			OUTPUT inserted.OrgSalesAgentPaymentId INTO @OrgSalesAgentPaymentIdOUTPUT
			VALUES
			(
				@OrganizationId
				,@OrgSalesAgentId
				,@Amount
				,@ReferenceFile
				,@ReferenceFileCode
				,@CreatedDate
				,@CreatedBy
				,@PaidBy
				,@PaidDate
				,@ApprovedBy
				,@ApprovedDate
				,@PaymentType
				,@PaymentStatusId
				,@TransactionNo
				, @BankName
				, @AccountName
				, @BankBranchAddress
				, @AccountNumber
			);
			
			SET @ReturnPrimaryID = (SELECT Id FROM @OrgSalesAgentPaymentIdOUTPUT);
			SET @MsgType='OK'
			SET @MsgText='Data added successfully.'
		END
		ELSE IF (@ActionType = 'UPDATE')
			BEGIN
				UPDATE [dbo].[OrgSalesAgentPayment]
				SET
					 [Amount] = CASE WHEN ISNULL(@Amount,0.0) = 0.0 THEN [Amount] ELSE @Amount END
					,[ReferenceFile] = CASE WHEN ISNULL(@ReferenceFile,'') = '' THEN [ReferenceFile] ELSE @ReferenceFile END
					,[ReferenceFileCode] = CASE WHEN ISNULL(@ReferenceFileCode,'') = '' THEN [ReferenceFileCode] ELSE @ReferenceFileCode END
					,PaidBy	= @PaidBy
					,PaidDate = @PaidDate
					,ApprovedBy = @ApprovedBy
					,ApprovedDate = @ApprovedDate
					,PaymentType = @PaymentType
					,PaymentStatusId = @PaymentStatusId
					,TransactionNo = @PaymentType
					, BankName = @BankName
					, AccountName = @AccountName
					, BankBranchAddress = @BankBranchAddress
					, AccountNumber = @AccountNumber
				WHERE OrgSalesAgentPaymentId = @OrgSalesAgentPaymentId


				SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@OrgSalesAgentPaymentId)
				SET @MsgType='OK'
				SET @MsgText='Data edited successfully.'
			END
	END
	ELSE
	BEGIN
		
		-- delete data from OrgPayment
		DELETE  [dbo].[OrgSalesAgentPayment]
			WHERE OrgSalesAgentPaymentId = @OrgSalesAgentPaymentId;
				
		SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@OrgSalesAgentPaymentId)
		SET @MsgType='OK'
		SET @MsgText='Data deleted successfully.'
	END
END
