/* TO SAVE LICENSE PAYEMENT INFO
Created by:      Manoj Kumar Shrestha
Created Date:    04-Aug-2016
Desc:            Update Data to [dbo].[LicensePayement] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[sp.LicensePayement.Update]
@ActionType  = 'UPDATE'
,@LicensePaymentId = 0
,@OrgLicenseBillId = 0
,@OrgLicenseExceedBillId = 0
,@PlayerLicenseBillId = 0
,@PaidAmt = 0.0
,@PaidDate = ''
,@PaidBy = 0
,@Remarks = ''
,@PaymentStatus = ''
,@PaymentMethodSystemName = ''
,@BillingAddressId = 0
,@VatNumber = ''
,@VatBillNumber = ''
,@VatAmount = 0.0
,@DiscountAmt = 0.0
,@CardType = ''
,@CardName = ''
,@CardNumber = ''
,@MaskedCreditCardNumber = ''
,@CardCvv2 = ''
,@CardExpirationMonth = ''
,@CardExpirationYear = ''
,@AuthorizationTransactionId = ''
,@AuthorizationTransactionCode = ''
,@AuthorizationTransactionResult = ''
,@CaptureTransactionId = ''
,@CaptureTransactionResult = ''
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

ALTER PROCEDURE [dbo].[sp.LicensePayement.Update]
(
	@ActionType VARCHAR(10)
	,@LicensePaymentId INT = 0
	,@OrgLicenseBillId INT = 0
	,@OrgLicenseExceedBillId INT = 0
	,@PlayerLicenseBillId INT = 0
	,@PaidAmt MONEY = 0.0
	,@PaidDate DATETIME = ''
	,@PaidBy	INT = 0
	,@Remarks VARCHAR(500) = ''
	,@PaymentStatus VARCHAR(20) = ''
	,@PaymentMethodSystemName VARCHAR(MAX) = ''
	,@BillingAddressId INT = 0
	,@VatNumber VARCHAR(30) = ''
	,@VatBillNumber VARCHAR(30) = ''
	,@VatAmount MONEY = 0.0
	,@DiscountAmt MONEY = 0.0
	,@CardType NVARCHAR(MAX) = ''
	,@CardName NVARCHAR(MAX) = ''
	,@CardNumber NVARCHAR(MAX) = ''
	,@MaskedCreditCardNumber NVARCHAR(MAX) = ''
	,@CardCvv2 NVARCHAR(MAX) = ''
	,@CardExpirationMonth NVARCHAR(MAX) = ''
	,@CardExpirationYear NVARCHAR(MAX) = ''
	,@AuthorizationTransactionId NVARCHAR(MAX) = ''
	,@AuthorizationTransactionCode NVARCHAR(MAX) = ''
	,@AuthorizationTransactionResult NVARCHAR(MAX) = ''
	,@CaptureTransactionId NVARCHAR(MAX) = ''
	,@CaptureTransactionResult NVARCHAR(MAX) = ''
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @LicensePaymentIdOUTPUT TABLE (Id INT);
	DECLARE @TotalLicensePrice MONEY, @PrevPaidAmt MONEY;
	
	SET @ReturnPrimaryID = ''
	
	IF @OrgLicenseBillId = 0 
		SET @OrgLicenseBillId = NULL
	IF @OrgLicenseExceedBillId = 0 
		SET @OrgLicenseExceedBillId = NULL
	IF @PlayerLicenseBillId = 0 
		SET @PlayerLicenseBillId = NULL
	IF @PaidBy = 0 
		SET @PaidBy = NULL
	
	IF (
		(@ActionType <> 'ADD')
		AND NOT EXISTS (SELECT 1 FROM [dbo].[LicensePayement] WHERE [LicensePaymentId] = @LicensePaymentId)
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
		
			-- IF OrgLicense payment is done
			IF ISNULL(@OrgLicenseBillId,0) <> 0
			BEGIN
				SELECT @TotalLicensePrice = TotalLicensePrice
				FROM
					[dbo].[OrgLicenseBill]
				WHERE 
					OrgLicenseBillId = @OrgLicenseBillId;
					
				SELECT @PrevPaidAmt = SUM(PaidAmt)
				FROM 
					[dbo].[LicensePayement]
				WHERE
					OrgLicenseBillId = @OrgLicenseBillId;
					
				IF (ISNULL(@TotalLicensePrice,0) - ISNULL(@PrevPaidAmt,0) - ISNULL(@PaidAmt,0)) = 0
					UPDATE 
						[dbo].[OrgLicenseBill]
					SET
						BillState = 'Paid'
					WHERE 
						OrgLicenseBillId = @OrgLicenseBillId;
				ELSE IF (ISNULL(@PrevPaidAmt,0) + ISNULL(@PaidAmt,0)) > 0
					UPDATE 
						[dbo].[OrgLicenseBill]
					SET
						BillState = 'Partial Paid'
					WHERE 
						OrgLicenseBillId = @OrgLicenseBillId;
			END;
			
			-- IF PlayerLicense payment is done
			IF ISNULL(@PlayerLicenseBillId,0) <> 0
			BEGIN
				SELECT @TotalLicensePrice = TotalLicensePrice
				FROM
					[dbo].[PlayerLicenseBill]
				WHERE 
					PlayerLicenseBillId = @PlayerLicenseBillId;
					
				SELECT @PrevPaidAmt = SUM(PaidAmt)
				FROM 
					[dbo].[LicensePayement]
				WHERE
					PlayerLicenseBillId = @PlayerLicenseBillId;
					
				IF (ISNULL(@TotalLicensePrice,0) - ISNULL(@PrevPaidAmt,0) - ISNULL(@PaidAmt,0)) = 0
					UPDATE 
						[dbo].[PlayerLicenseBill]
					SET
						BillState = 'Paid'
					WHERE 
						PlayerLicenseBillId = @PlayerLicenseBillId;
				ELSE IF (ISNULL(@PrevPaidAmt,0) + ISNULL(@PaidAmt,0)) > 0
					UPDATE 
						[dbo].[PlayerLicenseBill]
					SET
						BillState = 'Partial Paid'
					WHERE 
						PlayerLicenseBillId = @PlayerLicenseBillId;
			END;
			
			-- IF OrgLicense Exceed Bill payment is done
			IF ISNULL(@OrgLicenseExceedBillId,0) <> 0
			BEGIN
				SELECT @TotalLicensePrice = TotalLicensePrice
				FROM
					[dbo].[OrgLicenseExceedBill]
				WHERE 
					OrgLicenseExceedBillId = @OrgLicenseExceedBillId;
					
				SELECT @PrevPaidAmt = SUM(PaidAmt)
				FROM 
					[dbo].[LicensePayement]
				WHERE
					OrgLicenseExceedBillId = @OrgLicenseExceedBillId;
					
				IF (ISNULL(@TotalLicensePrice,0) - ISNULL(@PrevPaidAmt,0) - ISNULL(@PaidAmt,0)) = 0
					UPDATE 
						[dbo].[OrgLicenseExceedBill]
					SET
						BillState = 'Paid'
					WHERE 
						OrgLicenseExceedBillId = @OrgLicenseExceedBillId;
				ELSE IF (ISNULL(@PrevPaidAmt,0) + ISNULL(@PaidAmt,0)) > 0
					UPDATE 
						[dbo].[OrgLicenseExceedBill]
					SET
						BillState = 'Partial Paid'
					WHERE 
						OrgLicenseExceedBillId = @OrgLicenseExceedBillId;
			END;
		
			INSERT INTO [dbo].[LicensePayement]
			(
				[OrgLicenseBillId]
				,[OrgLicenseExceedBillId]
				,[PlayerLicenseBillId]
				,[PaidAmt]
				,[PaidDate]
				,[PaidBy]
				,[Remarks]
				,[PaymentStatus]
				,[PaymentMethodSystemName]
				,[BillingAddressId]
				,[VatNumber]
				,[VatBillNumber]
				,[VatAmount]
				,[DiscountAmt]
				,[CardType]
				,[CardName]
				,[CardNumber]
				,[MaskedCreditCardNumber]
				,[CardCvv2]
				,[CardExpirationMonth]
				,[CardExpirationYear]
				,[AuthorizationTransactionId]
				,[AuthorizationTransactionCode]
				,[AuthorizationTransactionResult]
				,[CaptureTransactionId]
				,[CaptureTransactionResult]
			)
			OUTPUT inserted.LicensePaymentId INTO @LicensePaymentIdOUTPUT
			VALUES
			(
				@OrgLicenseBillId
				,@OrgLicenseExceedBillId
				,@PlayerLicenseBillId
				,@PaidAmt
				,@PaidDate
				,@PaidBy
				,@Remarks
				,@PaymentStatus
				,@PaymentMethodSystemName
				,@BillingAddressId
				,@VatNumber
				,@VatBillNumber
				,@VatAmount
				,@DiscountAmt
				,@CardType
				,@CardName
				,@CardNumber
				,@MaskedCreditCardNumber
				,@CardCvv2
				,@CardExpirationMonth
				,@CardExpirationYear
				,@AuthorizationTransactionId
				,@AuthorizationTransactionCode
				,@AuthorizationTransactionResult
				,@CaptureTransactionId
				,@CaptureTransactionResult
			)
			
			-- get the Id of OrgLicense table
			SELECT @ReturnPrimaryID = Id FROM @LicensePaymentIdOUTPUT;
			--SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@@IDENTITY)
			
			
			
			SET @MsgType='OK'
			SET @MsgText='Data added successfully.'
		END
		ELSE IF (@ActionType = 'UPDATE')
		BEGIN
			UPDATE [dbo].[LicensePayement]
			SET
				[OrgLicenseBillId] = @OrgLicenseBillId 
				,[OrgLicenseExceedBillId] = @OrgLicenseExceedBillId 
				,[PlayerLicenseBillId] = @PlayerLicenseBillId
				,[PaidAmt] = @PaidAmt 
				,[PaidDate] = @PaidDate 
				,[PaidBy] = @PaidBy
				,[Remarks] = @Remarks 
				,[PaymentStatus] = @PaymentStatus 
				,[PaymentMethodSystemName] = @PaymentMethodSystemName 
				,[BillingAddressId] = @BillingAddressId 
				,[VatNumber] = @VatNumber 
				,[VatBillNumber] = @VatBillNumber
				,[VatAmount] = @VatAmount 
				,[DiscountAmt] = @DiscountAmt 
				,[CardType] = @CardType
				,[CardName] = @CardName 
				,[CardNumber] = @CardNumber 
				,[MaskedCreditCardNumber] = @MaskedCreditCardNumber 
				,[CardCvv2] = @CardCvv2 
				,[CardExpirationMonth] = @CardExpirationMonth 
				,[CardExpirationYear] = @CardExpirationYear 
				,[AuthorizationTransactionId] = @AuthorizationTransactionId 
				,[AuthorizationTransactionCode] = @AuthorizationTransactionCode 
				,[AuthorizationTransactionResult] = @AuthorizationTransactionResult 
				,[CaptureTransactionId] = @CaptureTransactionId 
				,[CaptureTransactionResult] = @CaptureTransactionResult 
			WHERE LicensePaymentId = @LicensePaymentId


			SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@LicensePaymentId)
			SET @MsgType='OK'
			SET @MsgText='Data edited successfully.'
		END
	END
	ELSE
	BEGIN
		DELETE FROM [dbo].[LicensePayement]
		WHERE LicensePaymentId = @LicensePaymentId;
		
		SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@LicensePaymentId)
		SET @MsgType='OK'
		SET @MsgText='Data deleted successfully.'
	END
END
