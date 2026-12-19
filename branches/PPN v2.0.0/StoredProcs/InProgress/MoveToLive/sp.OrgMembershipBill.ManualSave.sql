/*THIS PROCEDURE IS USED TO SAVE Manual Membership bill
@Created By: Manoj Kumar Shrestha
Created Date: 14-Feb-2019
Test: 
DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID	VARCHAR(25)
EXEC  [dbo].[sp.OrgMembershipBill.manualSave] 
	@OrgMembershipRegistrationId	= 10155
	,@FromDate		= '01-jan-2019'
	,@ToDate		= '15-jan-2019'
	,@BillAmount = 50
	,@Remarks	= ''
	,@RequestingUserId	= 1517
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

ALTER PROCEDURE [dbo].[sp.OrgMembershipBill.ManualSave]
(
	@OrgMembershipRegistrationId	INT
	,@FromDate		DATE
	,@ToDate		DATE
	,@BillAmount		NUMERIC(12,2)
	,@Remarks			VARCHAR(MAX)= ''
	,@RequestingUserId	INT = NULL
	,@ReturnPrimaryId	VARCHAR(25) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT	
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @MembershipFee NUMERIC(12,2), @DiscountAmt NUMERIC(12,2), @TaxAmt NUMERIC(12,2), @TotalAmt NUMERIC(12,2)
		,@LastBillFromDate DATE, @LastBillToDate DATE , @EffectiveToDate DATE, @EffectiveDate DATE
		,@FrequencyName VARCHAR(60), @MembershipTypeId INT, @VAT NUMERIC(5,2), @CurDate DATE = GETUTCDATE()
		, @AutoCancelMembership BIT, @CurDatetime DATETIME = GETUTCDATE(), @GenerateNextBillOn DATE;
	DECLARE @TransactionFee NUMERIC(12,2),@CreditCardFee NUMERIC(12,2), @CreditCardPercent NUMERIC(5,2) = 3.5,@TCandCCPaidByPlayer BIT ;
	DECLARE @MembershipBillOUTPUT TABLE (Id INT) ;
	DECLARE @CurYear SMALLINT, @CurMonth SMALLINT, @CurDay SMALLINT, @OrgMembershipFeeCategoryId INT;
	DECLARE @HasFixedBillingDay BIT, @MonthDayToBill SMALLINT, @NewBillFromDate DATE,@LastdayOfMonth SMALLINT
		
	IF @RequestingUserId = 0
		SET @RequestingUserId = NULL;
		
	SET @ReturnPrimaryID = ''
	
	IF @ToDate < @FromDate
	BEGIN
		SET @MsgType='ERROR'
		SET @MsgText='Bill end date should not be smaller than bill start date'
		RETURN;
	END;
		
	IF @FromDate > DATEADD(DAY, 30,@CurDate)
	BEGIN
		SET @MsgType='ERROR'
		SET @MsgText='Future manual bill generation should be with in 30 days range from current date.'
		RETURN;
	END;
	
	--===
	SELECT @MembershipFee = MembershipFee, @TCandCCPaidByPlayer = TCandCCPaidByPlayer
	,@EffectiveToDate = (CASE WHEN CancelFrom IS NOT NULL THEN CancelFrom
						WHEN AutoCancelMembership = 1 THEN  EffectiveToDate
						ELSE NULL END)
	,@MembershipTypeId = MembershipTypeId, @EffectiveDate= EffectiveDate
	,@GenerateNextBillOn = GenerateNextBillOn
	,@OrgMembershipFeeCategoryId= OrgMembershipFeeCategoryId
	FROM 
		OrgMembershipRegistration WITH (NOLOCK)
	WHERE
		OrgMembershipRegistrationId = @OrgMembershipRegistrationId;
		
	IF @EffectiveDate > @FromDate
	BEGIN
		SET @MsgType='ERROR'
		SET @MsgText='Bill date is earlier than membership registration date'
		RETURN;
	END;
	
	IF @EffectiveToDate < @ToDate AND @EffectiveToDate IS NOT NULL
	BEGIN
		SET @MsgType='ERROR'
		SET @MsgText='Membership registration ends earlier than the bill to date.'
		RETURN;
	END;
	
	IF EXISTS (SELECT 1 FROM OrgMembershipBill
				WHERE OrgMembershipRegistrationId = @OrgMembershipRegistrationId
				AND (@FromDate BETWEEN FromDate AND ToDate
					OR @ToDate BETWEEN FromDate AND ToDate
					OR FromDate BETWEEN @FromDate AND @ToDate
					OR ToDate BETWEEN @FromDate AND @ToDate))
	BEGIN
		SET @MsgType='ERROR'
		SET @MsgText='Bill date is overlapped. Please, check it carefully'
		RETURN;
	END;
	
		
	--==== get the latest bill generated for the Membership registration
	SELECT @LastBillFromDate = FromDate, @LastBillToDate = ToDate
	FROM
		VWLatestOrgMembershipBill
	WHERE
		OrgMembershipRegistrationId = @OrgMembershipRegistrationId;
	
	-- IF manual bill is generated after the last bill exists
	IF @FromDate > @LastBillToDate OR @LastBillToDate IS NULL
	BEGIN
		IF @GenerateNextBillOn IS NULL OR @GenerateNextBillOn < @ToDate
		BEGIN
			--========== MembershipFee Billing date is fixed
			SELECT @HasFixedBillingDay = HasFixedBillingDay, @MonthDayToBill = MonthDayToBill
			FROM
				OrgMembershipFeeCategory OMF
			WHERE 
				OMF.OrgMembershipFeeCategoryId = @OrgMembershipFeeCategoryId;
				
			-- FIND OUT THE BILL DATE
			IF @HasFixedBillingDay = 1
			BEGIN
				IF @MonthDayToBill < 1 OR @MonthDayToBill > 31
				BEGIN
					SET @ReturnPrimaryID = ''
					SET @MsgType='ERROR'
					SET @MsgText='Day of Month must be between 1 to 31.'
					RETURN;
				END;
			
				SET @CurYear = DATEPART(YEAR,@ToDate);
				SET @CurMonth = DATEPART(MONTH,@ToDate);
				SET @CurDay = DATEPART(DAY,@ToDate);
				
				IF @CurDay = @MonthDayToBill
				BEGIN
					SET @GenerateNextBillOn = @ToDate;			
				END;
				ELSE IF @CurDay < @MonthDayToBill
				BEGIN
					-- LAST DATE OF CURRENT MONTH (end of month date)
					SET @LastdayOfMonth = DATEPART(DD,EOMONTH ( @ToDate ) );
					IF @LastdayOfMonth < @MonthDayToBill
					BEGIN
						SET @GenerateNextBillOn = DATEFROMPARTS(@CurYear, @CurMonth, @LastdayOfMonth);
					END
					ELSE
					BEGIN
						SET @GenerateNextBillOn = DATEFROMPARTS(@CurYear, @CurMonth, @MonthDayToBill);
					END;
				END;
				ELSE
				BEGIN
					-- GENERATE BILL FROM NEXT MONTH
					SET @GenerateNextBillOn = DATEADD(MM,1,DATEFROMPARTS(@CurYear, @CurMonth, @MonthDayToBill));
				END;
							
			END;
			ELSE
			BEGIN
				SET @GenerateNextBillOn =  DATEADD(DD,1,@ToDate);
			END;
		END;		
	END;
	
	SET @TaxAmt = 0;--(@MembershipFee - ISNULL(@DiscountAmt,0)) * @VAT/100;
			
	IF @TCandCCPaidByPlayer = 1
	BEGIN
		IF @BillAmount = 0 
		BEGIN
			SET @TransactionFee = 0 ;
			SET @CreditCardFee = 0 ;
		END;
		ELSE
		BEGIN
			SET @TransactionFee = [dbo].[fn.EventfeeForPPN.Get] (@BillAmount);
			SET @CreditCardFee = ((@BillAmount + @TransactionFee) * @CreditCardPercent/100) + 0.30 ;
		END;
	END;
	ELSE
	BEGIN
		SET @TransactionFee = 0;
		SET @CreditCardFee = 0;
	END;
	
	BEGIN TRANSACTION DataSave
	BEGIN TRY
		
		INSERT INTO OrgMembershipBill
		(OrgMembershipRegistrationId, FromDate, ToDate, MembershipFee, DiscountAmt, TaxAmt
			, TotalAmt, PaymentStatusId, Remarks, CreatedDate,TransactionFee, CreditCardFee,IsManualBill)
		OUTPUT inserted.OrgMembershipBillId INTO @MembershipBillOUTPUT
		VALUES
		(@OrgMembershipRegistrationId, @FromDate, @ToDate, @MembershipFee, @DiscountAmt, @TaxAmt
			, @BillAmount, (SELECT PaymentStatusId FROM PaymentStatus WHERE LookupName = 'pending')
			, @Remarks, @CurDatetime,@TransactionFee, @CreditCardFee,1);

		UPDATE OrgMembershipRegistration
			SET GenerateNextBillOn = @GenerateNextBillOn
		WHERE
			OrgMembershipRegistrationId = @OrgMembershipRegistrationId
			AND GenerateNextBillOn <> @GenerateNextBillOn;
		
	END TRY
		
	BEGIN CATCH
		ROLLBACK TRANSACTION DataSave;
		SET @MsgTypE = 'ERROR'
		SET @MsgText = 'Issue in generating OrgMembership manual bill'
		INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
		Values(Error_number(),Error_Message(),'sp.OrgMembershipBill.manualSave',
		'Data Insert error in manual OrgMembershipBill', Error_Line(), @CurDatetime,@RequestingUserId);
		
		RETURN;
	END CATCH;
	
	COMMIT TRANSACTION DataSave;
				
	SELECT @ReturnPrimaryId = Id FROM @MembershipBillOUTPUT;
	
	SET @MsgType = 'OK'
	SET @MsgText = 'Bill Generated'
	
END;
			
