

/*THIS PROCEDURE IS USED TO SAVE Membership registration bill
@Created By: Manoj Kumar Shrestha
Created Date: 07-Mar-2017
Test: 
DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID	VARCHAR(25)
EXEC  [dbo].[sp.OrgMembershipBill.Save] 
	@OrgMembershipRegistrationId	= 26176
	,@RequestingUserId	= 1517
	,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
	,@MsgType =	@MsgType OUTPUT
	,@MsgText =	@MsgText OUTPUT	

SELECT @MsgType, @MsgText, @ReturnPrimaryID
*/

/*
Updated By: Manoj Kumar Shrestha
Change Log Date: 20-Sep-2018
Desc: 'GenerateNextBillOn' WILL BE UPDATED when bill is created

HasFixedBillingDay BIT, @MonthDayToBill smallint field is added on OrgMembershipfeeCategory Table, to generate bill according to monthdaytobill
BUT HAVEN'T CHECKED USING THESE PARAMETER FOR NOW
*/

ALTER PROCEDURE [dbo].[sp.OrgMembershipBill.Save]
(
	@OrgMembershipRegistrationId	INT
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
		,@FromDate DATE, @NewFromDate DATE ,@ToDate DATE ,@NewToDate DATE, @EffectiveToDate DATE, @EffectiveDate DATE
		,@FrequencyName VARCHAR(60), @MembershipTypeId INT, @VAT NUMERIC(5,2), @CurDate DATE = GETUTCDATE()
		, @AutoCancelMembership BIT, @CurDatetime DATETIME = GETUTCDATE(), @GenerateNextBillOn DATE;
	DECLARE @TransactionFee NUMERIC(12,2),@CreditCardFee NUMERIC(12,2), @CreditCardPercent NUMERIC(5,2) = 3.5,@TCandCCPaidByPlayer BIT ;
	DECLARE @MembershipBillOUTPUT TABLE (Id INT) ;
	DECLARE @CurYear SMALLINT, @CurMonth SMALLINT, @CurDay SMALLINT, @OrgMembershipFeeCategoryId INT;
	DECLARE @HasFixedBillingDay BIT, @MonthDayToBill SMALLINT, @NewBillFromDate DATE,@LastdayOfMonth SMALLINT
	
	IF @RequestingUserId = 0
		SET @RequestingUserId = NULL;
		
	-- SELECTING VAT/TAX PERCENT
	SELECT @VAT = SettingValue FROM [dbo].[PPNSettings] WITH (NOLOCK)
	WHERE SettingName = 'VAT';
	
	--===
	SELECT @MembershipFee = MembershipFee, @DiscountAmt = DiscountAmt,@TCandCCPaidByPlayer = TCandCCPaidByPlayer
	, @EffectiveToDate = EffectiveToDate, @MembershipTypeId = MembershipTypeId, @EffectiveDate= EffectiveDate
	, @AutoCancelMembership = AutoCancelMembership, @GenerateNextBillOn = GenerateNextBillOn,@OrgMembershipFeeCategoryId= OrgMembershipFeeCategoryId
	FROM 
		OrgMembershipRegistration WITH (NOLOCK)
	WHERE
		OrgMembershipRegistrationId = @OrgMembershipRegistrationId;
	
		
	--==== get the latest bill generated for the Membership registration
	SELECT @FromDate = FromDate, @ToDate = ToDate
	FROM
		VWLatestOrgMembershipBill
	WHERE
		OrgMembershipRegistrationId = @OrgMembershipRegistrationId;
		
	-- ENTIRE BILL OF THE Membership delete case
	--IF @EffectiveToDate IS NULL
	IF @ToDate IS NULL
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
			IF DATEPART(DAY,@GenerateNextBillOn) <> @MonthDayToBill
			BEGIN
				SET @GenerateNextBillOn = @GenerateNextBillOn
			END
			ELSE
			BEGIN
				IF @MonthDayToBill < 1 OR @MonthDayToBill > 31
				BEGIN
					SET @ReturnPrimaryID = ''
					SET @MsgType='ERROR'
					SET @MsgText='Day of Month must be between 1 to 31.'
					RETURN;
				END;
			
				SET @CurYear = DATEPART(YEAR,@CurDate);
				SET @CurMonth = DATEPART(MONTH,@CurDate);
				SET @CurDay = DATEPART(DAY,@CurDate);
			
				IF @CurDay = @MonthDayToBill
				BEGIN
					SET @GenerateNextBillOn = @CurDate;
				END;
				ELSE IF @CurDay < @MonthDayToBill
				BEGIN
					-- LAST DATE OF CURRENT MONTH (end of month date)
					SET @LastdayOfMonth = DATEPART(DD,EOMONTH ( @CurDate ) );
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
	 END
		
		
	END;
	--========================
	/* ADD ON 14-SEP-2018 ==========	
	IF @AutoCancelMembership = 0
	BEGIN
		SET @EffectiveToDate = NULL;
	END;	
	IF @FromDate IS NULL
	BEGIN
		SET @FromDate = @EffectiveDate;
		SET @EffectiveToDate = NULL;
	END;*/
	--select @EffectiveToDate, @ToDate,@GenerateNextBillOn
	-- Membership is not expired
	IF @EffectiveToDate IS NULL OR @EffectiveToDate <> @ToDate OR @GenerateNextBillOn IS NOT NULL
	BEGIN
		-- ONLY ALLOWED PRIOR 7 DAYS OF END DATE OF LAST BILL
		IF (@CurDate >= DATEADD(DD,-7,@ToDate) AND @CurDate <= @ToDate) OR @GenerateNextBillOn IS NOT NULL
		BEGIN
			--
			SELECT @FrequencyName = MembershipTypeName FROM MembershipType WITH (NOLOCK)
			WHERE MembershipTypeId = @MembershipTypeId;
			
			--====== 
			IF @GenerateNextBillOn IS NULL 
			BEGIN
				IF @FrequencyName = 'monthly'
				BEGIN
					SET @NewFromDate = DATEADD(DD,1,@ToDate);
					SET @NewToDate = DATEADD(DD,-1,DATEADD(MM,1,@NewFromDate ));
				END;
				ELSE IF @FrequencyName = 'annual'
				BEGIN
					SET @NewFromDate = DATEADD(DD,1,@ToDate);
					SET @NewToDate = DATEADD(DD,-1,DATEADD(YY,1,@NewFromDate));
				END;
			END;
			ELSE
			BEGIN
				SET @NewFromDate = @GenerateNextBillOn;
				IF @FrequencyName = 'monthly'
				BEGIN
					SET @NewToDate = DATEADD(DD,-1,DATEADD(MM,1,@NewFromDate ));
				END;
				ELSE IF @FrequencyName = 'annual'
				BEGIN
					SET @NewToDate = DATEADD(DD,-1,DATEADD(YY,1,@NewFromDate));
				END;
			END;
			--=============
			
			/*
			--=============
			IF @FrequencyName = 'monthly'
			BEGIN
				SET @NewFromDate = DATEADD(MM,1,@FromDate);
				SET @NewToDate = DATEADD(DD,-1,DATEADD(MM,2,@FromDate));
				
				--SET @NewToDate = DATEADD(MM,1,@ToDate);
			END;
			ELSE IF @FrequencyName = 'annual'
			BEGIN
				SET @NewFromDate = DATEADD(YY,1,@FromDate);
				SET @NewToDate = DATEADD(DD,-1,DATEADD(YY,2,@FromDate));
				---SET @NewToDate = DATEADD(YY,1,@ToDate);
			END;				
			--===============
			*/
			
			SET @TaxAmt = 0;--(@MembershipFee - ISNULL(@DiscountAmt,0)) * @VAT/100;
			SET @TotalAmt = (@MembershipFee - ISNULL(@DiscountAmt,0)) +  @TaxAmt;
			
			IF @TCandCCPaidByPlayer = 1
			BEGIN
				IF @TotalAmt = 0 
				BEGIN
					SET @TransactionFee = 0 ;
					SET @CreditCardFee = 0 ;
				END;
				ELSE
				BEGIN
					SET @TransactionFee = [dbo].[fn.EventfeeForPPN.Get] (@TotalAmt);
					SET @CreditCardFee = ((@TotalAmt + @TransactionFee) * @CreditCardPercent/100) + 0.30 ;
				END;
			END;
			ELSE
			BEGIN
				SET @TransactionFee = 0;
				SET @CreditCardFee = 0;
			END;
			
			BEGIN TRANSACTION DataSave
			BEGIN TRY
				IF EXISTS (SELECT 1 FROM OrgMembershipBill 
							WHERE 
								OrgMembershipRegistrationId = @OrgMembershipRegistrationId
								AND FromDate BETWEEN @NewFromDate AND @NewToDate)
				BEGIN
					SET @MsgType = 'ERROR'
					SET @MsgText = 'Bill is generated for given date range'
					RETURN;
				END;
				ELSE 
				BEGIN
					INSERT INTO OrgMembershipBill
					(OrgMembershipRegistrationId, FromDate, ToDate, MembershipFee, DiscountAmt, TaxAmt
						, TotalAmt, PaymentStatusId, Remarks, CreatedDate,TransactionFee, CreditCardFee)
					OUTPUT inserted.OrgMembershipBillId INTO @MembershipBillOUTPUT
					VALUES
					(@OrgMembershipRegistrationId, @NewFromDate, @NewToDate, @MembershipFee, @DiscountAmt, @TaxAmt
						, @TotalAmt, (SELECT PaymentStatusId FROM PaymentStatus WHERE LookupName = 'pending')
						, 'Member Registration Bill, system generated', @CurDatetime,@TransactionFee, @CreditCardFee);

					UPDATE OrgMembershipRegistration
						SET GenerateNextBillOn = DATEADD(DD,1,@NewToDate)
					WHERE
						OrgMembershipRegistrationId = @OrgMembershipRegistrationId
				END;
			END TRY
				
			BEGIN CATCH
				ROLLBACK TRANSACTION DataSave;
				SET @MsgTypE = 'ERROR'
				SET @MsgText = 'Issue in generating OrgMembership bill'
				INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
				Values(Error_number(),Error_Message(),'sp.OrgMembershipBill.Save',
				'Data Insert error in OrgMembershipBill', Error_Line(), GetUtcDate(),@RequestingUserId);
				
				RETURN;
			END CATCH;
			
			COMMIT TRANSACTION DataSave;
						
			SELECT @ReturnPrimaryId = Id FROM @MembershipBillOUTPUT;
			
			SET @MsgType = 'OK'
			SET @MsgText = 'Bill Generated'
			RETURN;
		
		END;
		
	END;
	
	SET @ReturnPrimaryId = '';
	SET @MsgType = 'ERROR' ;
	SET @MsgText = 'Bill can''t generate';
	
END;