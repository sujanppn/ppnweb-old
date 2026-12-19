/*
Created by:      RAJ SILWAL
Created Date:    9/30/2016
Desc:            Update Data to [dbo].[OrgPayment] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[sp.OrgPayment.Update]
@ActionType  = 'ADD'
,@OrgPaymentId = 0
,@OrganizationId = 10
,@Amount = 1164.2
,@ReferenceFile = ''
,@ReferenceFileCode = ''
,@CreatedDate = '2018-10-20'
,@CreatedBy = 1
,@EventPaymentIds = '5474,5475,5476'
,@BankName='Test Bank'
,@AccountName=''
,@BankBranchAddress=''
,@AccountNumber=''
,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
,@MsgType =	@MsgType OUTPUT
,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText, @ReturnPrimaryID 

*/

/*
Updated By: Manoj Kumar Shresth
Change Log Date: 26-Jan-2017	
Desc: Detail of payment done by PPN to organization on the basis of Player transaction is done and marked as settled
*/

ALTER PROCEDURE [dbo].[sp.OrgPayment.Update]
(
	@ActionType VARCHAR(10)
	,@OrgPaymentId INT = 0
	,@EventPaymentIds	VARCHAR(MAX) = ''
	,@OrgMembershipPaymentIds	VARCHAR(MAX) = ''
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
	DECLARE @OrgPaymentIdOUTPUT TABLE (Id INT);
	DECLARE @ActualAmount NUMERIC(17,2) = 0;

	IF (
		(@ActionType <> 'ADD')
		AND NOT EXISTS (SELECT 1 FROM [dbo].[OrgPayment] WHERE [OrgPaymentId] = @OrgPaymentId)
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
			-- EventPaymentids store in tabular form
			SELECT 
				items AS EventPaymentId
			INTO #Tmp_EventsPayment
			FROM [dbo].[SplitBy](@EventPaymentIds,',');
			
			-- rgMembershipPaymentids store in tabular form
			SELECT 
				items AS OrgMembershipPaymentId
			INTO #Tmp_OrgMembershipPayment
			FROM [dbo].[SplitBy](@OrgMembershipPaymentIds,',');
			
			-- calculating amount from EventPayments
			-- Credit Card Payment
			--paid case
			SET @ActualAmount = ISNULL(@ActualAmount,0) + 
							ISNULL((SELECT SUM(ISNULL(EP.CheckoutPrice,0) - ISNULL(EP.TransactionFee,0)  -
							ISNULL(EP.CreditCardFee,0) + ISNULL(EP.OrgCommission,0))
							FROM #Tmp_EventsPayment T
							INNER JOIN
								[dbo].[EventPayment] EP WITH (NOLOCK)
								ON EP.EventPaymentId = T.EventPaymentId
							INNER JOIN
								PaymentStatus PS
								ON PS.PaymentStatusId = EP.PaymentStatusId
							WHERE
								PS.LookupName = 'paid'
								AND EP.PaymentMethodSystemName = 'creditcard' 
								AND ISNULL(EP.IsSettled,0) <> 1),0);
								
			-- CASH PAYMENT 
			SET @ActualAmount = ISNULL(@ActualAmount,0) + 
							ISNULL((SELECT SUM((ISNULL(EP.OrgCommission,0) - ISNULL(EP.TransactionFee,0)))
							FROM #Tmp_EventsPayment T
							INNER JOIN
								[dbo].[EventPayment] EP WITH (NOLOCK)
								ON EP.EventPaymentId = T.EventPaymentId
							INNER JOIN
								PaymentStatus PS
								ON PS.PaymentStatusId = EP.PaymentStatusId
							WHERE
								PS.LookupName IN ('paid','pending')
								AND EP.PaymentMethodSystemName = 'cashcheck' 
								AND ISNULL(EP.IsSettled,0) <> 1),0);
			--Refund case
			SET @ActualAmount = ISNULL(@ActualAmount,0) + 
							ISNULL((SELECT SUM(ISNULL(EP.CheckoutPrice,0) - ISNULL(EP.TransactionFee,0)  -
							ISNULL(EP.CreditCardFee,0) + ISNULL(EP.OrgCommission,0)
							)
							FROM #Tmp_EventsPayment T
							INNER JOIN
								[dbo].[EventPayment] EP WITH (NOLOCK)
								ON EP.EventPaymentId = T.EventPaymentId
							INNER JOIN
								PaymentStatus PS
								ON PS.PaymentStatusId = EP.PaymentStatusId

							WHERE
								PS.LookupName IN ('refunded', 'partiallyrefunded') 
								AND EP.PaymentMethodSystemName = 'creditcard' 
								AND ISNULL(EP.IsSettled,0) <> 1),0);

		SET @ActualAmount = ISNULL(@ActualAmount,0) - 
							ISNULL((SELECT SUM(ER.RefundedAmount)
							FROM #Tmp_EventsPayment T
							INNER JOIN
								[dbo].[EventPayment] EP WITH (NOLOCK)
								ON EP.EventPaymentId = T.EventPaymentId
							INNER JOIN
								PaymentStatus PS
								ON PS.PaymentStatusId = EP.PaymentStatusId
							INNER JOIN
								EventPaymentRefund ER
								ON ER.EventPaymentId = EP.EventPaymentId
							WHERE
								PS.LookupName IN ('refunded', 'partiallyrefunded') 
								AND EP.PaymentMethodSystemName = 'creditcard' 
								AND ISNULL(EP.IsSettled,0) <> 1),0);
			
			-- calculating amount from OrgMembershipPayments
			-- Credit Card Payment case
			SET @ActualAmount = ISNULL(@ActualAmount,0) 
							+ ISNULL((SELECT SUM(ISNULL(OMP.PaidAmount,0) - ISNULL(OMP.TransactionFee,0)  -
							ISNULL(OMP.CreditCardFee,0) + ISNULL(OMP.OrgCommission,0))
							FROM #Tmp_OrgMembershipPayment T
							INNER JOIN
								[dbo].[OrgMembershipPayment] OMP WITH (NOLOCK)
								ON OMP.OrgMembershipPaymentId = T.OrgMembershipPaymentId
							INNER JOIN
								PaymentStatus PS
								ON PS.PaymentStatusId = OMP.PaymentStatusId
							WHERE
								PS.LookupName = 'paid'
								AND OMP.PaymentMethodSystemName = 'creditcard' 
								AND ISNULL(OMP.IsSettled,0) <> 1),0);
								
			-- Cash Check Payment case
			SET @ActualAmount = ISNULL(@ActualAmount,0) 
							+ ISNULL((SELECT SUM(ISNULL(OMP.OrgCommission,0) - ISNULL(OMP.TransactionFee,0))
							FROM #Tmp_OrgMembershipPayment T
							INNER JOIN
								[dbo].[OrgMembershipPayment] OMP WITH (NOLOCK)
								ON OMP.OrgMembershipPaymentId = T.OrgMembershipPaymentId
							INNER JOIN
								PaymentStatus PS
								ON PS.PaymentStatusId = OMP.PaymentStatusId
							WHERE
								PS.LookupName IN ('paid','pending')
								AND OMP.PaymentMethodSystemName = 'cashcheck' 
								AND ISNULL(OMP.IsSettled,0) <> 1),0);
								
			-- Refund case
			SET @ActualAmount = ISNULL(@ActualAmount,0) 
							+ ISNULL((SELECT SUM(ISNULL(OMP.PaidAmount,0) - ISNULL(OMP.TransactionFee,0)  -
							ISNULL(OMP.CreditCardFee,0) + ISNULL(OMP.OrgCommission,0)
							)
							FROM #Tmp_OrgMembershipPayment T
							INNER JOIN
								[dbo].[OrgMembershipPayment] OMP WITH (NOLOCK)
								ON OMP.OrgMembershipPaymentId = T.OrgMembershipPaymentId
							INNER JOIN
								PaymentStatus PS
								ON PS.PaymentStatusId = OMP.PaymentStatusId
							WHERE
								PS.LookupName IN ('refunded', 'partiallyrefunded') 
								AND OMP.PaymentMethodSystemName = 'creditcard' 
								AND ISNULL(OMP.IsSettled,0) <> 1),0);

			SET @ActualAmount = ISNULL(@ActualAmount,0) 
							- ISNULL((SELECT SUM(OMR.RefundedAmount)
							FROM #Tmp_OrgMembershipPayment T
							INNER JOIN
								[dbo].[OrgMembershipPayment] OMP WITH (NOLOCK)
								ON OMP.OrgMembershipPaymentId = T.OrgMembershipPaymentId
							INNER JOIN
								PaymentStatus PS
								ON PS.PaymentStatusId = OMP.PaymentStatusId
							INNER JOIN
								OrgMembershipPaymentRefund OMR
								ON OMR.OrgMembershipPaymentId = OMP.OrgMembershipPaymentId

							WHERE
								PS.LookupName IN ('refunded', 'partiallyrefunded') 
								AND OMP.PaymentMethodSystemName = 'creditcard' 
								AND ISNULL(OMP.IsSettled,0) <> 1),0);
			
			
			/*SET @ActualAmount = (SELECT  SUM((CASE WHEN EP.PaymentMethodSystemName = 'creditcard' 
							THEN (ISNULL(EP.CheckoutPrice,0) - ISNULL(EP.TransactionFee,0)  -
							ISNULL(EP.CreditCardFee,0) + ISNULL(EP.OrgCommission,0)) 
							ELSE  (ISNULL(EP.OrgCommission,0) - ISNULL(EP.TransactionFee,0)) END))
							FROM #Tmp_EventsPayment T
							INNER JOIN
								[dbo].[EventPayment] EP WITH (NOLOCK)
								ON EP.EventPaymentId = T.EventPaymentId
							WHERE
								ISNULL(EP.IsSettled,0) <> 1);*/
			
			-- calculating amount from OrgMembershipPayments
			/*SET @ActualAmount = ISNULL(@ActualAmount,0) + ISNULL((SELECT SUM((CASE WHEN OMP.PaymentMethodSystemName = 'creditcard' 
							THEN (ISNULL(OMP.PaidAmount,0) - ISNULL(OMP.TransactionFee,0)  -
							ISNULL(OMP.CreditCardFee,0) + ISNULL(OMP.OrgCommission,0)) 
							ELSE  (ISNULL(OMP.OrgCommission,0) - ISNULL(OMP.TransactionFee,0)) END))
							FROM #Tmp_OrgMembershipPayment T
							INNER JOIN
								[dbo].[OrgMembershipPayment] OMP WITH (NOLOCK)
								ON OMP.OrgMembershipPaymentId = T.OrgMembershipPaymentId
							WHERE
								ISNULL(OMP.IsSettled,0) <> 1),0);*/
					
			/*IF @ActualAmount <> @Amount
			BEGIN
				SET @ReturnPrimaryID = ''
				SET @MsgType = 'ERROR'
				SET @MsgText = 'Amount not matched'
				RETURN;
			END;*/
			
			SET @Amount = @ActualAmount
			
			BEGIN TRANSACTION SaveData
			
			BEGIN TRY		
				INSERT INTO [dbo].[OrgPayment]
				(
					[OrganizationId]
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
					,TransactionNo
					, BankName
					, AccountName
					, BankBranchAddress
					, AccountNumber
				)
				OUTPUT inserted.OrgPaymentId INTO @OrgPaymentIdOUTPUT
				VALUES
				(
					@OrganizationId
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
					,@TransactionNo
					, @BankName
					, @AccountName
					, @BankBranchAddress
					, @AccountNumber
				);
				
				SELECT @OrgPaymentId = Id FROM @OrgPaymentIdOUTPUT;
			END TRY
			BEGIN CATCH
				ROLLBACK TRANSACTION SaveData;
				SET @ReturnPrimaryID = ''
				SET @MsgType = 'ERROR'
				SET @MsgText = 'Issue in saving organization payment'
				INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
				Values(Error_number(),Error_Message(),'sp.OrgPayment.Update',
				'Data Insert error in OrgPayment', Error_Line(), GetUtcDate(),@PaidBy);
				RETURN;
			END CATCH
			
			---==== SETTLED EVENTPAYMENTS INSERTED INTO OrgPaymentDtl
			BEGIN TRY
				--credit payment
				INSERT INTO OrgPaymentDtl
				(OrgPaymentId, EventPaymentId, PaidAmount)
				SELECT @OrgPaymentId, T.EventPaymentId
					, (ISNULL(EP.CheckoutPrice,0) - ISNULL(EP.TransactionFee,0)  -
						ISNULL(EP.CreditCardFee,0) + ISNULL(EP.OrgCommission,0)) 
				FROM #Tmp_EventsPayment T
				INNER JOIN
					[dbo].[EventPayment] EP WITH (NOLOCK)
					ON EP.EventPaymentId = T.EventPaymentId
				INNER JOIN
					PaymentStatus PS
					ON PS.PaymentStatusId = EP.PaymentStatusId
				WHERE
					PS.LookupName = 'paid'
					AND EP.PaymentMethodSystemName = 'creditcard' 
					AND ISNULL(EP.IsSettled,0) <> 1;
				
				-- cash payment
				INSERT INTO OrgPaymentDtl
				(OrgPaymentId, EventPaymentId, PaidAmount)
				SELECT @OrgPaymentId, T.EventPaymentId
					, (ISNULL(EP.OrgCommission,0) - ISNULL(EP.TransactionFee,0))
				FROM #Tmp_EventsPayment T
				INNER JOIN
					[dbo].[EventPayment] EP WITH (NOLOCK)
					ON EP.EventPaymentId = T.EventPaymentId
				INNER JOIN
					PaymentStatus PS
					ON PS.PaymentStatusId = EP.PaymentStatusId
				WHERE
					PS.LookupName IN ('paid','pending')
					AND EP.PaymentMethodSystemName = 'cashcheck' 
					AND ISNULL(EP.IsSettled,0) <> 1;
					
				-- Refund
				INSERT INTO OrgPaymentDtl
				(OrgPaymentId, EventPaymentId, PaidAmount)
				SELECT @OrgPaymentId, T.EventPaymentId
					, (ISNULL(EP.CheckoutPrice,0) - ISNULL(EP.TransactionFee,0)  -
						ISNULL(EP.CreditCardFee,0) + ISNULL(EP.OrgCommission,0) -
					ISNULL((SELECT SUM(RefundedAmount) FROM EventPaymentRefund ER WHERE ER.EventPaymentId = EP.EventPaymentId),0)
					)
				FROM #Tmp_EventsPayment T
				INNER JOIN
					[dbo].[EventPayment] EP WITH (NOLOCK)
					ON EP.EventPaymentId = T.EventPaymentId
				INNER JOIN
					PaymentStatus PS
					ON PS.PaymentStatusId = EP.PaymentStatusId
				WHERE
					PS.LookupName IN ('refunded', 'partiallyrefunded') 
					AND EP.PaymentMethodSystemName = 'creditcard' 
					AND ISNULL(EP.IsSettled,0) <> 1;
					
			END TRY
			BEGIN CATCH
				ROLLBACK TRANSACTION SaveData;
				SET @ReturnPrimaryID = ''
				SET @MsgType = 'ERROR'
				SET @MsgText = 'Issue in saving organization payment for EventPayment'
				INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
				Values(Error_number(),Error_Message(),'sp.OrgPayment.Update',
				'Data Insert error in OrgPaymentDtl', Error_Line(), GetUtcDate(),@PaidBy);
				RETURN;
			END CATCH
			
			BEGIN TRY
				UPDATE
					EP
				SET
					EP.IsSettled = 1
				FROM
					[dbo].[EventPayment] EP WITH (NOLOCK)
				INNER JOIN
					#Tmp_EventsPayment T
					ON EP.EventPaymentId = T.EventPaymentId
				WHERE
					ISNULL(EP.IsSettled,0) <> 1;
			END TRY
			BEGIN CATCH
				ROLLBACK TRANSACTION SaveData;
				SET @ReturnPrimaryID = ''
				SET @MsgType = 'ERROR'
				SET @MsgText = 'Issue in updating event payment settlement'
				INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
				Values(Error_number(),Error_Message(),'sp.OrgPayment.Update',
				'Data update error in eventpayment', Error_Line(), GetUtcDate(),@PaidBy);
				RETURN;
			END CATCH
			
			--======= SETTLED OrgMembershipPayment INTO OrgPaymentDtlForMembership
			BEGIN TRY
				--CREDIT CARD PAYMENT
				INSERT INTO OrgPaymentDtlForMembership
				(OrgPaymentId, OrgMembershipPaymentId, PaidAmount)
				SELECT @OrgPaymentId, T.OrgMembershipPaymentId
					, (ISNULL(OMP.PaidAmount,0) - ISNULL(OMP.TransactionFee,0)  -
						ISNULL(OMP.CreditCardFee,0) + ISNULL(OMP.OrgCommission,0)) 
						
				FROM #Tmp_OrgMembershipPayment T
				INNER JOIN
					[dbo].[OrgMembershipPayment] OMP WITH (NOLOCK)
					ON OMP.OrgMembershipPaymentId = T.OrgMembershipPaymentId
				INNER JOIN
					PaymentStatus PS
					ON PS.PaymentStatusId = OMP.PaymentStatusId
				WHERE
					PS.LookupName = 'paid'
					AND OMP.PaymentMethodSystemName = 'creditcard' 
					AND ISNULL(OMP.IsSettled,0) <> 1;
				
				--CASH PAYMENT
				INSERT INTO OrgPaymentDtlForMembership
				(OrgPaymentId, OrgMembershipPaymentId, PaidAmount)
				SELECT @OrgPaymentId, T.OrgMembershipPaymentId
					, (ISNULL(OMP.OrgCommission,0) - ISNULL(OMP.TransactionFee,0))
				FROM #Tmp_OrgMembershipPayment T
				INNER JOIN
					[dbo].[OrgMembershipPayment] OMP WITH (NOLOCK)
					ON OMP.OrgMembershipPaymentId = T.OrgMembershipPaymentId
				INNER JOIN
					PaymentStatus PS
					ON PS.PaymentStatusId = OMP.PaymentStatusId
				WHERE
					PS.LookupName IN ('paid','pending')
					AND OMP.PaymentMethodSystemName = 'cashcheck' 
					AND ISNULL(OMP.IsSettled,0) <> 1;
						
				--CREDIT CARD PAYMENT
				INSERT INTO OrgPaymentDtlForMembership
				(OrgPaymentId, OrgMembershipPaymentId, PaidAmount)
				SELECT @OrgPaymentId, T.OrgMembershipPaymentId
					, (ISNULL(OMP.PaidAmount,0) - ISNULL(OMP.TransactionFee,0)  -
						ISNULL(OMP.CreditCardFee,0) + ISNULL(OMP.OrgCommission,0) -
					ISNULL((SELECT SUM(RefundedAmount) FROM OrgMembershipPaymentRefund OMR WHERE OMR.OrgMembershipPaymentId = OMP.OrgMembershipPaymentId),0)		
						) 
				FROM #Tmp_OrgMembershipPayment T
				INNER JOIN
					[dbo].[OrgMembershipPayment] OMP WITH (NOLOCK)
					ON OMP.OrgMembershipPaymentId = T.OrgMembershipPaymentId
				INNER JOIN
					PaymentStatus PS
					ON PS.PaymentStatusId = OMP.PaymentStatusId
				WHERE
					PS.LookupName IN ('refunded', 'partiallyrefunded') 
					AND OMP.PaymentMethodSystemName = 'creditcard' 
					AND ISNULL(OMP.IsSettled,0) <> 1;
					
			END TRY
			BEGIN CATCH
				ROLLBACK TRANSACTION SaveData;
				SET @ReturnPrimaryID = ''
				SET @MsgType = 'ERROR'
				SET @MsgText = 'Issue in saving organization payment for OrgMembershipPayment'
				INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
				Values(Error_number(),Error_Message(),'sp.OrgPayment.Update',
				'Data Insert error in OrgPaymentDtlForMembership', Error_Line(), GetUtcDate(),@PaidBy);
				RETURN;
			END CATCH
			
			BEGIN TRY
				UPDATE
					OMP
				SET
					OMP.IsSettled = 1
				FROM
					[dbo].[OrgMembershipPayment] OMP WITH (NOLOCK)
				INNER JOIN
					#Tmp_OrgMembershipPayment T
					ON OMP.OrgMembershipPaymentId = T.OrgMembershipPaymentId
				WHERE
					ISNULL(OMP.IsSettled,0) <> 1;
			END TRY
			BEGIN CATCH
				ROLLBACK TRANSACTION SaveData;
				SET @ReturnPrimaryID = ''
				SET @MsgType = 'ERROR'
				SET @MsgText = 'Issue in updating Orgmembership payment settlement'
				INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
				Values(Error_number(),Error_Message(),'sp.OrgPayment.Update',
				'Data update error in OrgMembershipPayment', Error_Line(), GetUtcDate(),@PaidBy);
				RETURN;
			END CATCH
			
			COMMIT TRANSACTION SaveData;
			
			SET @ReturnPrimaryID = @OrgPaymentId
			SET @MsgType='OK'
			SET @MsgText='Data added successfully.'
		END
		ELSE IF (@ActionType = 'UPDATE')
			BEGIN
				UPDATE [dbo].[OrgPayment]
				SET
					 [Amount] = CASE WHEN ISNULL(@Amount,0.0) = 0.0 THEN [Amount] ELSE @Amount END
					,[ReferenceFile] = CASE WHEN ISNULL(@ReferenceFile,'') = '' THEN [ReferenceFile] ELSE @ReferenceFile END
					,[ReferenceFileCode] = CASE WHEN ISNULL(@ReferenceFileCode,'') = '' THEN [ReferenceFileCode] ELSE @ReferenceFileCode END
					,PaidBy	= @PaidBy
					,PaidDate = @PaidDate
					,ApprovedBy = @ApprovedBy
					,ApprovedDate = @ApprovedDate
					,PaymentType = @PaymentType
					,TransactionNo = @PaymentType
					, BankName = @BankName
					, AccountName = @AccountName
					, BankBranchAddress = @BankBranchAddress
					, AccountNumber = @AccountNumber
				WHERE OrgPaymentId = @OrgPaymentId


				SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@OrgPaymentId)
				SET @MsgType='OK'
				SET @MsgText='Data edited successfully.'
			END
	END
	ELSE
	BEGIN
		BEGIN TRANSACTION DeleteDate
		
		BEGIN TRY
			UPDATE
				EP
			SET
				EP.IsSettled = 0
			FROM
				[dbo].[EventPayment] EP 
			INNER JOIN
				[dbo].[OrgPaymentDtl] OPD
				ON OPD.EventPaymentId = EP.EventPaymentId
			WHERE
				OPD.OrgPaymentId = @OrgPaymentId
				AND ISNULL(EP.IsSettled,0) = 1;
		END TRY
		BEGIN CATCH
			ROLLBACK TRANSACTION DeleteDate;
			SET @ReturnPrimaryID = ''
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Issue in updating event payment settlement'
			INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
			Values(Error_number(),Error_Message(),'sp.OrgPayment.Update',
			'Data update error in payment settlement', Error_Line(), GetUtcDate(),null);
			RETURN;
		END CATCH
	
		BEGIN TRY
			DELETE [dbo].[OrgPaymentDtl]
			WHERE OrgPaymentId = @OrgPaymentId;
		END TRY
		BEGIN CATCH
			ROLLBACK TRANSACTION DeleteDate;
			SET @ReturnPrimaryID = ''
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Issue in deleting event payment detail'
			INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
			Values(Error_number(),Error_Message(),'sp.OrgPayment.Update',
			'Error in deleting OrgPaymentdtl', Error_Line(), GetUtcDate(),null);
			RETURN;
		END CATCH
		
		--======== remove settlement flag from OrgMembership payment before deleting data from orgPayment
		BEGIN TRY
			UPDATE
				OMP
			SET
				OMP.IsSettled = 0
			FROM
				[dbo].[OrgMembershipPayment] OMP 
			INNER JOIN
				[dbo].[OrgPaymentDtlForMembership] OPD
				ON OMP.OrgMembershipPaymentId = OMP.OrgMembershipPaymentId
			WHERE
				OPD.OrgPaymentId = @OrgPaymentId
				AND ISNULL(OMP.IsSettled,0) = 1;
		END TRY
		BEGIN CATCH
			ROLLBACK TRANSACTION DeleteDate;
			SET @ReturnPrimaryID = ''
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Issue in updating OrgMembership payment settlement'
			INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
			Values(Error_number(),Error_Message(),'sp.OrgPayment.Update',
			'Data update error in Membership payment settlement', Error_Line(), GetUtcDate(),null);
			RETURN;
		END CATCH
	
		BEGIN TRY
			DELETE [dbo].[OrgPaymentDtlForMembership]
			WHERE OrgPaymentId = @OrgPaymentId;
		END TRY
		BEGIN CATCH
			ROLLBACK TRANSACTION DeleteDate;
			SET @ReturnPrimaryID = ''
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Issue in deleting orgMebership payment detail'
			INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
			Values(Error_number(),Error_Message(),'sp.OrgPayment.Update',
			'Error in deleting OrgPaymentDtlForMembership', Error_Line(), GetUtcDate(),null);
			RETURN;
		END CATCH
		
		-- delete data from OrgPayment
		BEGIN TRY
			DELETE  [dbo].[OrgPayment]
			WHERE OrgPaymentId = @OrgPaymentId;
		END TRY
		BEGIN CATCH
			ROLLBACK TRANSACTION DeleteDate;
			SET @ReturnPrimaryID = ''
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Issue in deleting Organization Payment'
			INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
			Values(Error_number(),Error_Message(),'sp.OrgPayment.Update',
			'Error in deleting OrgPayment', Error_Line(), GetUtcDate(),null);
			RETURN;
		END CATCH
		
		COMMIT TRANSACTION DeleteDate;
		
		SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@OrgPaymentId)
		SET @MsgType='OK'
		SET @MsgText='Data deleted successfully.'
	END
END
