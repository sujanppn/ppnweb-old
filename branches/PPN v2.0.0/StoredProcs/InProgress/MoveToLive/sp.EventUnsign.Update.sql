
/*THIS PROCEDURE IS USED TO Cancel the Event Signup (table affect will be eventinvitees, inviteesAttendance and tryouts
@Created By: Manoj Kumar Shrestha
Created Date: 23-Jul-2015
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100);
EXEC [dbo].[sp.EventUnsign.Update]
	@EventMetaId		 = 1009
	, @UserId  = 439
	,@MsgType =	@MsgType OUTPUT
	,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText

*/

/*
Updated By: Manoj Kumar Shrestha
Change Log Date: 05-Apr-2017
Desc: If Payment of Event is already settled then not allow to cancel the signup
Updated By: Manoj Kumar Shrestha
Change Log Date: 08-May-2017
Desc: If survey is submitted then not allow to cancel the signup

Updated By: Manoj Kumar Shrestha
Change Log Date: 28-Dec-2017
Desc: Single Payment For Group Event==> Cash Payment Case : after singup of all the group event. Handle the case of wrong paid amount calculation when user cancel any one Event of the Group.

*/

ALTER PROCEDURE [dbo].[sp.EventUnsign.Update]
(
	@EventMetaId			INT
	,@UserId				INT
	,@IsSignUpCase			BIT = NULL OUTPUT
	,@MsgType				VARCHAR(10) =	NULL OUTPUT
	,@MsgText				VARCHAR(200) =	NULL OUTPUT
)
AS
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @EventInviteesId INT = NULL;
	DECLARE @CurrentDate DATETIME = GETUTCDATE();
	DECLARE @v_EventMetaId BIGINT
	--DECLARE @MaxAllowed INT, @InviteesCnt INT, @InviteesInWaitCnt INT;
	--DECLARE @UserEmail VARCHAR(300), @JoinFrom VARCHAR(20);

	
	
	IF NOT EXISTS(SELECT 1 FROM [dbo].[EventMeta] WITH(NOLOCK) 
					WHERE EventMetaId = @EventMetaId AND DeletedDate Is NULL)
	BEGIN
		SET @MsgType='ERROR'
		SET @MsgText='Event does not exist.'
		RETURN;
	END;
	
	/*--==== specially for recurring event ======
	IF @SignupForSeries = 1 
	BEGIN
		-- FOR exception event
		SELECT @v_EventMetaId = RecurrenceId 
		FROM 
			[dbo].[EventMeta] WITH (NOLOCK)
		WHERE
			EventMetaId = @EventMetaId
			AND DeletedDate IS NULL
			AND ISNULL(RecurrenceRule,'') = ''
	END;
	
	IF ISNULL(@v_EventMetaId ,0) <> 0
		SET @EventMetaId = @v_EventMetaId 
	*/
	
	--SELECTING EventInviteesId
	SELECT @EventInviteesId = [dbo].[Fn.EventInviteesId.Get] (@EventMetaId, @UserId);
	
	-- CHECK IF USER HAS SIGNUPED FOR THE EVENT
    /*IF NOT EXISTS (SELECT 1 FROM [dbo].[EventInvitees] EI WITH (NOLOCK)
                    INNER JOIN [dbo].[InviteesAttendance] IA WITH (NOLOCK)
                        ON EI.EventInviteesId = IA.EventInviteesId
                    WHERE EI.EventInviteesId = @EventInviteesId
                    AND IA.UserId = @UserId
                    AND EI.DeletedDate IS NULL
                    AND IA.DeletedDate IS NULL
                    AND (ISNULL(IA.IsSignUped,0) = 1 OR ISNULL(IA.AcceptEvent,0) = 1))*/
	IF NOT EXISTS (SELECT 1 FROM [dbo].[InviteesAttendance] IA WITH (NOLOCK)
                   WHERE (IA.EventInviteesId = @EventInviteesId OR IA.EventMetaId = @EventMetaId)
                    AND IA.UserId = @UserId
                    AND IA.DeletedDate IS NULL
                    AND (ISNULL(IA.IsSignUped,0) = 1 OR ISNULL(IA.AcceptEvent,0) = 1))
    BEGIN
        SET @MsgType='ERROR'
        SET @MsgText='User has not signuped or accepted event yet.'
        RETURN;
    END;
	
	--========= IF SURVEY IS SUBMITTED NOT ALLOWED TO CANCEL THE SIGNUP
	IF EXISTS (SELECT 1 FROM [dbo].[UserSurvey] US WITH (NOLOCK)
				INNER JOIN
					UserSurveyAns UA
					ON UA.UserSurveyId = US.UserSurveyId
					AND UA.DeletedDate IS NULL
				WHERE US.EventMetaId = @EventMetaId
				AND US.UserId = @UserId)
	BEGIN
		SET @MsgType='ERROR'
        SET @MsgText='Survey is submitted, not allowed to cancel signup.'
        RETURN;		
	END;

	--CHECK IF THE ATTENDANCE IS SIGNUP CASE OR ATTENDING CASE
	SET @IsSignupCase = (Select IsSignUped FROM [InviteesAttendance] IA WHERE 
		(IA.EventInviteesId = @EventInviteesId OR IA.EventMetaId = @EventMetaId)
		AND UserId = @UserId			
		AND DeletedDate IS NULL)

	BEGIN TRANSACTION SaveData;
	-- unsign for the event
	BEGIN TRY
		UPDATE  [dbo].[InviteesAttendance]
		SET
			IsSignUped = 0
			, AcceptEvent = 0 
			, SignUpDate = NULL
			, IsInWaitingList = NULL
			, AttendanceFlag = 0
			, UpdatedDate = @CurrentDate
			, UpdatedBy	= @UserId
		WHERE 
			(EventInviteesId = @EventInviteesId OR EventMetaId = @EventMetaId)
			AND UserId = @UserId			
			AND DeletedDate IS NULL
			AND (ISNULL(IsSignUped,0) <> 0 OR ISNULL(AcceptEvent,0) <> 0);
	END TRY		
	BEGIN CATCH
		ROLLBACK TRANSACTION SaveData;
		SET @MsgType='ERROR'
		SET @MsgText='Error in updating invitees attendance'
		INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
		Values(Error_number(),Error_Message(),'sp.EventUnsign.Update',
		'Error in updating InviteesAttendance', Error_Line(), GetUtcDate(),@UserId);
		RETURN;
	END CATCH
	
	
		
		
	-- change the Tryout Status into 'Pending'
	IF EXISTS (SELECT 1 FROM [dbo].[Tryouts] WITH (NOLOCK) 
					WHERE EventMetaId = @EventMetaId
					AND UserId = @UserId
					AND InviteStatus = 'J'
					AND DeletedDate IS NULL)
	BEGIN
		BEGIN TRY
			UPDATE Tryouts
			SET
				InviteStatus = 'P'
				, UpdatedDate = @CurrentDate
				, UpdatedBy	= @UserId
			WHERE
				EventMetaId = @EventMetaId
				AND UserId = @UserId
				AND DeletedDate IS NULL;
		END TRY		
		BEGIN CATCH
			ROLLBACK TRANSACTION SaveData;
			SET @MsgType='ERROR'
			SET @MsgText='Error in updating Tryouts'
			INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
			Values(Error_number(),Error_Message(),'sp.EventUnsign.Update',
			'Error in updating Tryouts', Error_Line(), GetUtcDate(),@UserId);
			RETURN;
		END CATCH
	END;
	
	-- if event is settled
	IF EXISTS (SELECT 1 FROM [dbo].[EventPayment] EP WITH (NOLOCK)
				WHERE EP.EventMetaId = @EventMetaId
				AND EP.PaidBy = @UserId
				AND EP.IsSettled = 1 )
	BEGIN
		ROLLBACK TRANSACTION SaveData;
		SET @MsgType='ERROR'
		SET @MsgText='Payment of Event is already settled'
		INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
		Values(Error_number(),Error_Message(),'sp.EventUnsign.Update',
		'EventPayment settled', Error_Line(), GetUtcDate(),@UserId);
		RETURN;
	END;

	IF EXISTS (SELECT 1 FROM [dbo].[EventPayment] EP WITH (NOLOCK)
				INNER JOIN	[dbo].[EventPaymentDtl] EPD WITH (NOLOCK)
					ON EPD.EventPaymentId = EP.EventPaymentId
				WHERE EPD.EventMetaId = @EventMetaId
					AND EP.PaidBy = @UserId
					AND EP.IsSettled = 1)
	BEGIN
		ROLLBACK TRANSACTION SaveData;
		SET @MsgType='ERROR'
		SET @MsgText='Payment of Event is already settled'
		INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
		Values(Error_number(),Error_Message(),'sp.EventUnsign.Update',
		'EventPayment settled', Error_Line(), GetUtcDate(),@UserId);
		RETURN;
	END;
	
/*	IF EXISTS (SELECT 1 FROM [dbo].[EventPayment] EP WITH (NOLOCK)
				INNER JOIN [dbo].[PaymentStatus] PS WITH (NOLOCK)
					ON EP.PaymentStatusId = PS.PaymentStatusId
				WHERE EP.EventMetaId = @EventMetaId
				AND EP.PaidBy = @UserId
				AND PS.LookUpName = 'refunded')
	OR EXISTS (SELECT 1 FROM [dbo].[EventPayment] EP WITH (NOLOCK)
				INNER JOIN [dbo].[EventPaymentDtl] EPD WITH (NOLOCK)
					ON EP.EventPaymentId = EPD.EventPaymentId
				INNER JOIN [dbo].[PaymentStatus] PS WITH (NOLOCK)
					ON EP.PaymentStatusId = PS.PaymentStatusId
				WHERE EPD.EventMetaId = @EventMetaId
				AND EP.PaidBy = @UserId
				AND PS.LookUpName = 'refunded')
	BEGIN
		SET @MsgType='OK'
		SET @MsgText='Successful'
		COMMIT TRANSACTION SaveData;
		RETURN;
	END;
*/

	-- IF PAYMENT IS IN PENDING STATE, DELETE FROM EVENT PAYMENT
	-- CHECK IF THERE IS ANY RECORD IN EVENT PAYMENT
	IF EXISTS (SELECT 1 FROM [dbo].[EventPayment] EP WITH (NOLOCK)
				INNER JOIN [dbo].[PaymentStatus] PS WITH (NOLOCK)
					ON EP.PaymentStatusId = PS.PaymentStatusId
				WHERE EP.EventMetaId = @EventMetaId
				AND EP.PaidBy = @UserId
				AND PS.LookUpName IN('pending','cancel'))
	AND NOT EXISTS (SELECT 1 FROM [dbo].[EventPayment] EP WITH (NOLOCK)
				INNER JOIN [dbo].[EventPaymentDtl] EPD WITH (NOLOCK)
					ON EP.EventPaymentId = EPD.EventPaymentId
				INNER JOIN [dbo].[PaymentStatus] PS WITH (NOLOCK)
					ON EP.PaymentStatusId = PS.PaymentStatusId
				WHERE EP.EventMetaId = @EventMetaId
				AND EP.PaidBy = @UserId
				AND PS.LookUpName IN ('pending','cancel'))
	BEGIN
		BEGIN TRY
			DELETE DH FROM [dbo].[DiscountHistory] DH 
			INNER JOIN
				[dbo].[EventPayment] EP WITH (NOLOCK)
				ON DH.EventPaymentId = EP.EventPaymentId
			INNER JOIN 
				[dbo].[PaymentStatus] PS WITH (NOLOCK)
				ON EP.PaymentStatusId = PS.PaymentStatusId
			WHERE EP.EventMetaId = @EventMetaId
			AND EP.PaidBy = @UserId
			AND PS.LookUpName IN('pending','cancel')
		END TRY		
		BEGIN CATCH
			ROLLBACK TRANSACTION SaveData;
			SET @MsgType='ERROR'
			SET @MsgText='Error in Deleting Discount History'
			INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
			Values(Error_number(),Error_Message(),'sp.EventUnsign.Update',
			'Error in Deleting DiscountHistory', Error_Line(), GetUtcDate(),@UserId);
			RETURN;
		END CATCH
	
		BEGIN TRY
			DELETE EPD 
				FROM 
					[dbo].[EventPaymentDtl] EPD WITH (NOLOCK)
				INNER JOIN
					[dbo].[EventPayment] EP WITH (NOLOCK)
					ON EPD.EventPaymentId = EP.EventPaymentId
				INNER JOIN [dbo].[PaymentStatus] PS WITH (NOLOCK)
					ON EP.PaymentStatusId = PS.PaymentStatusId
				WHERE EPD.EventMetaId = @EventMetaId
				AND EP.PaidBy = @UserId
				AND PS.LookUpName IN('pending','cancel');
		
			DELETE EP 
			FROM 
				[dbo].[EventPayment] EP WITH (NOLOCK)
			INNER JOIN [dbo].[PaymentStatus] PS WITH (NOLOCK)
				ON EP.PaymentStatusId = PS.PaymentStatusId
			WHERE EP.EventMetaId = @EventMetaId
			AND EP.PaidBy = @UserId
			AND PS.LookUpName IN('pending','cancel');
		END TRY		
		BEGIN CATCH
			ROLLBACK TRANSACTION SaveData;
			SET @MsgType='ERROR'
			SET @MsgText='Error in Deleting Event Payment'
			INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
			Values(Error_number(),Error_Message(),'sp.EventUnsign.Update',
			'Error in Deleting Event Payment', Error_Line(), GetUtcDate(),@UserId);
			RETURN;
		END CATCH
		
		
	END;
	-- CHECK IF THERE IS ANY RECORD IN EVENT PAYMENT (cash payment case)
	IF EXISTS (SELECT 1 FROM [dbo].[EventPayment] EP WITH (NOLOCK)
				INNER JOIN	[dbo].[EventPaymentDtl] EPD WITH (NOLOCK)
					ON EPD.EventPaymentId = EP.EventPaymentId
				INNER JOIN [dbo].[PaymentStatus] PS WITH (NOLOCK)
					ON EP.PaymentStatusId = PS.PaymentStatusId
				WHERE EPD.EventMetaId = @EventMetaId
				AND EP.PaidBy = @UserId
				AND PS.LookUpName IN('pending','cancel'))
	BEGIN
		
		
		DECLARE @EventPaymentId INT, @CouponCode VARCHAR(50), @TransactionFeesByInvitee BIT, @CreditCardFeesByInvitee BIT
			,@PaymentMethodSystemName VARCHAR(20),@TotalAmount NUMERIC(15,2),@ParentEventId BIGINT, @DiscountAmount NUMERIC(12,2)
			,@CreditCardFee NUMERIC(12,2), @CheckOutPrice NUMERIC(15,2), @NetPayAmt NUMERIC(15,2), @OrgCommission NUMERIC(12,2)
			,@CheckOutPriceWithoutDiscount NUMERIC(12,2), @OrganizationId INT, @PaymentStatusId INT
			,@TransactionFee NUMERIC(12,2),@SingleFeeForGroupEvent BIT = 0;
		
		-- SELECTING EventPaymentId
		SELECT @EventPaymentId = EP.EventPaymentId, @ParentEventId = EP.EventMetaId
			, @TransactionFeesByInvitee = EP.TransactionFeesByInvitee, @CreditCardFeesByInvitee = EP.CreditCardFeesByInvitee
			,@PaymentMethodSystemName = EP.PaymentMethodSystemName
		FROM 
			[EventPaymentDtl] EPD WITH (NOLOCK)
		INNER JOIN
			[dbo].[EventPayment] EP WITH (NOLOCK)
			ON EPD.EventPaymentId = EP.EventPaymentId
		INNER JOIN [dbo].[PaymentStatus] PS WITH (NOLOCK)
			ON EP.PaymentStatusId = PS.PaymentStatusId
		WHERE EPD.EventMetaId = @EventMetaId
		AND EP.PaidBy = @UserId
		AND PS.LookUpName IN('pending','cancel')
		
		-- get the total fee amount from group other than given event
		SELECT @TotalAmount = SUM(EventFee)
		FROM
			[EventPaymentDtl] EPD WITH (NOLOCK)
		WHERE
			EventPaymentId = @EventPaymentId
			AND EventMetaId <> @EventMetaId;
			
		SELECT @OrganizationId = OwnerOrganizationId, @SingleFeeForGroupEvent = SingleFeeForGroupEvent FROM [dbo].[EventMeta] WITH (NOLOCK)
		WHERE EventMetaId = @ParentEventId;
		
		-- OTHER EVENT EXISTS FROM GROUP THEN HAVE TO UPDATE EVENT PAYMENT
		IF @TotalAmount > 0
		BEGIN
			-- IF Payment of Event is not single payment for Group Event
			IF @SingleFeeForGroupEvent <> 1
			BEGIN
				--GET THE DISCOUNT COUPON CODE IF ANY
				SELECT @CouponCode = D.CouponCode
				FROM
					[dbo].[DiscountHistory] DH WITH (NOLOCK)
				INNER JOIN
					[dbo].[Discount] D WITH (NOLOCK)
					ON D.DiscountId = DH.DiscountId
				WHERE
					DH.EventPaymentId = @EventPaymentId
					
					
				--getting discount Amount
				SET  @DiscountAmount =  [dbo].[Fn.GroupPaymentDiscountAmt.Get] (@ParentEventId, @TotalAmount, @CouponCode); 
				
				SET @TransactionFee = [dbo].[fn.EventfeeForPPN.Get] (@TotalAmount)
				
				SET @CreditCardFee = [dbo].[Fn.CreditCardFeeForGroup.Get] (@TotalAmount,@TransactionFeesByInvitee, @DiscountAmount);
					
				SET @CheckOutPrice = [dbo].[Fn.GroupEventPayPrice.Get] 
								(@TotalAmount,@TransactionFeesByInvitee,@CreditCardFeesByInvitee,'CP',@PaymentMethodSystemName, @DiscountAmount);
								
				SET @CheckOutPriceWithoutDiscount = [dbo].[Fn.GroupEventPayPrice.Get] 
								(@TotalAmount,@TransactionFeesByInvitee,@CreditCardFeesByInvitee,'CP',@PaymentMethodSystemName, 0);
				
				SET @NetPayAmt = [dbo].[Fn.GroupEventPayPrice.Get] 
								(@TotalAmount,@TransactionFeesByInvitee,@CreditCardFeesByInvitee,'NP',@PaymentMethodSystemName, @DiscountAmount);
				
				SET @OrgCommission = [dbo].[Fn.GroupEventOrgCommission.Get] (@OrganizationId, @TransactionFeesByInvitee, @TotalAmount);
				
				--======== check if discount is full or not
				IF @DiscountAmount >= (@CheckOutPriceWithoutDiscount)
				BEGIN
					SET @PaymentStatusId = (SELECT PaymentStatusId FROM [dbo].[PaymentStatus] WITH (NOLOCK)
											WHERE
												LookUpName = 'paid')
				END;
				
				BEGIN TRY
					-- update the eventpayment info
					UPDATE [dbo].[EventPayment]
					SET
						PaymentStatusId = ISNULL(@PaymentStatusId, PaymentStatusId)
						,TransactionFee = @TransactionFee
						,CreditCardFee = @CreditCardFee
						,CheckOutPrice = @CheckOutPrice
						,NetPayAmt = @NetPayAmt
						,OrgCommission = @OrgCommission
						,DiscountAmount =@DiscountAmount
					WHERE 
						EventPaymentId = @EventPaymentId
				END TRY		
				BEGIN CATCH
					ROLLBACK TRANSACTION SaveData;
					SET @MsgType='ERROR'
					SET @MsgText='Error in updating event payment'
					INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
					Values(Error_number(),Error_Message(),'sp.EventUnsign.Update',
					'Error in updating event payment', Error_Line(), GetUtcDate(),@UserId);
					RETURN;
				END CATCH
			END;
			
			BEGIN TRY
				-- DELETE THE SIGNUP CANCEL EVENT PAYMENT	
				DELETE EPD 
				FROM 
					[dbo].[EventPaymentDtl] EPD WITH (NOLOCK)
				INNER JOIN
					[dbo].[EventPayment] EP WITH (NOLOCK)
					ON EPD.EventPaymentId = EP.EventPaymentId
				INNER JOIN [dbo].[PaymentStatus] PS WITH (NOLOCK)
					ON EP.PaymentStatusId = PS.PaymentStatusId
				WHERE EPD.EventMetaId = @EventMetaId
				AND EP.PaidBy = @UserId
				AND PS.LookUpName IN('pending','cancel');
			END TRY		
			BEGIN CATCH
				ROLLBACK TRANSACTION SaveData;
				SET @MsgType='ERROR'
				SET @MsgText='Error in deleting event from event payment detail'
				INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
				Values(Error_number(),Error_Message(),'sp.EventUnsign.Update',
				'Error in deleting event from event payment detail', Error_Line(), GetUtcDate(),@UserId);
				RETURN;
			END CATCH
			
		END;
		
		ELSE
		BEGIN
			BEGIN TRY
				-- DELETE THE SIGNUP CANCEL EVENT PAYMENT	
				DELETE EPD 
				FROM 
					[dbo].[EventPaymentDtl] EPD WITH (NOLOCK)
				INNER JOIN
					[dbo].[EventPayment] EP WITH (NOLOCK)
					ON EPD.EventPaymentId = EP.EventPaymentId
				INNER JOIN [dbo].[PaymentStatus] PS WITH (NOLOCK)
					ON EP.PaymentStatusId = PS.PaymentStatusId
				WHERE EPD.EventMetaId = @EventMetaId
				AND EP.PaidBy = @UserId
				AND PS.LookUpName IN('pending','cancel');
			END TRY		
			BEGIN CATCH
				ROLLBACK TRANSACTION SaveData;
				SET @MsgType='ERROR'
				SET @MsgText='Error in deleting event from event payment detail'
				INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
				Values(Error_number(),Error_Message(),'sp.EventUnsign.Update',
				'Error in deleting event from event payment detail', Error_Line(), GetUtcDate(),@UserId);
				RETURN;
			END CATCH
			
			BEGIN TRY
				DELETE FROM [dbo].[DiscountHistory] WHERE EventPaymentId = @EventPaymentId ;
			END TRY		
			BEGIN CATCH
				ROLLBACK TRANSACTION SaveData;
				SET @MsgType='ERROR'
				SET @MsgText='Error in deleting from discount history'
				INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
				Values(Error_number(),Error_Message(),'sp.EventUnsign.Update',
				'Error in deleting from discount history', Error_Line(), GetUtcDate(),@UserId);
				RETURN;
			END CATCH
			
			BEGIN TRY
				DELETE FROM [dbo].[EventPayment] WHERE EventPaymentId = @EventPaymentId ;
			END TRY		
			BEGIN CATCH
				ROLLBACK TRANSACTION SaveData;
				SET @MsgType='ERROR'
				SET @MsgText='Error in deleting from Eventpayment'
				INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
				Values(Error_number(),Error_Message(),'sp.EventUnsign.Update',
				'Error in deleting from Eventpayment', Error_Line(), GetUtcDate(),@UserId);
				RETURN;
			END CATCH
		END;
		
		
	END;
	
	
	SET @MsgType='OK'
	SET @MsgText='Successful'
	COMMIT TRANSACTION SaveData;
	
	

END;