
/* This procedure is used to SAVE THE Exceed Bill
Created by:      Manoj Kumar Shrestha
Created Date:    29-Jul-2016
Desc:            get data from [dbo].[OrgLicense] , OrgLicenseDtl
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)
EXEC [dbo].[LC.ActivePlayerBill.Save]
	@OrgLicenseId = 2
	,@RequestingUserId = NULL
	,@BillGeneratedDate = '2016-08-21 11:51:09.903'
	,@MsgType	=	@MsgType OUTPUT
	,@MsgText	=	@MsgText OUTPUT	

SELECT @MsgType, @MsgText

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/
--DROP PROCEDURE [dbo].[LC.ActivePlayerBill.Save]
CREATE PROCEDURE [dbo].[LC.ActivePlayerBill.Save_old]
(
	@OrgLicenseId	INT
	,@RequestingUserId	INT = NULL
	,@BillGeneratedDate DATETIME = NULL
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT	
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @OrganizationId INT , @ActivePlayers INT, @LicenseTypeId INT, @LicenseSubTypeId INT
	DECLARE @NumberOfPlayers INT, @CurDateTime DATETIME = GETUTCDATE();
	DECLARE @EffectiveFROMDate DATETIME, @EffectiveToDate DATETIME, @ChkDate DATETIME
		,@BillFromDate DATETIME,@BillToDate	DATETIME,@OrgLicenseMonthlyperiodId INT
	DECLARE @ExceedPlayers INT,@MonthDiff INT,@VAT NUMERIC(5,2);
	DECLARE @PlayerRate MONEY, @TotalLicensePrice MONEY, @PPNBillId INT;;
	DECLARE @PPNBillIdOUTPUT TABLE (Id INT);
	DECLARE @AdvancePaymentId INT, @AdvanceAmount MONEY, @AdvanceRemainingAmt MONEY,@BillRemaining MONEY, @AdvAmt MONEY;
	
	SET @BillGeneratedDate = GETUTCDATE();
	
	IF @RequestingUserId = 0
		SET @RequestingUserId = NULL;
	
	--== GET THE MONTH LAST DATE
	--SET @MonthLastdate = EOMONTH(@MonthDate);
	
	-- SELECTING VAT/TAX PERCENT
	SELECT @VAT = SettingValue FROM [dbo].[PPNSettings] WITH (NOLOCK)
	WHERE SettingName = 'VAT';
	
	--=== selecting total no. of player for orglicense
	SELECT @NumberOfPlayers = SUM(NumberOfPlayers)
		, @EffectiveFromDate = MIN(EffectiveFromDate)
		, @EffectiveToDate = MAX(EffectiveToDate )
	FROM 
		[dbo].[OrgLicenseDtl] WITH (NOLOCK)
	WHERE
		OrgLicenseId = @OrgLicenseId
		AND DATEADD(DD,-8,@BillGeneratedDate) BETWEEN EffectiveFromDate AND EffectiveToDate;	
		
	SET @NumberOfPlayers = ISNULL(@NumberOfPlayers,0)
	
	
	-- MONTH Difference betwwen effectivedate and check date
	SET @MonthDiff =  DATEDIFF(MM, @EffectiveFromDate, @BillGeneratedDate);
	
	--
	SET @BillFromDate = DATEADD(MM,(@MonthDiff - 1), @EffectiveFromDate)
	
	SET @BillToDate =  DATEADD(MM, 1, DATEADD(mi,-1,@BillFromDate))
	
	/*-- to find out bill from date and to date
	IF @ChkDate > @BillGeneratedDate
	BEGIN
		SET @BillFromDate = DATEADD(MM, -1, @ChkDate)
		SET @BillToDate = @ChkDate
	END;
	ELSE
	BEGIN
		SET @BillFromDate = @ChkDate
		SET @BillToDate =  DATEADD(MM, 1, @ChkDate)
	END;*/
	
				
	-- SELECTING Organization, LicenseType, LicenseSubType -- checking the license they have
	SELECT @OrganizationId = OrganizationId, @LicenseTypeId = LicenseTypeId
	FROM
		[dbo].[OrgLicense] WITH (NOLOCK)
	WHERE
		OrgLicenseId = @OrgLicenseId;
		
	-- check if bill is already generated or not
	IF EXISTS (SELECT 1 FROM [dbo].[PPNBill] WITH (NOLOCK)
				WHERE OrganizationId = @OrganizationId
				AND @BillFromDate BETWEEN EffectiveFromDate AND EffectiveToDate
				AND BillFor = 'ORGANIZATION'
				AND BillType = 'ACTIVEPLAYER')
	BEGIN
		SET @MsgTypE = 'ERROR';
		SET @MsgText = 'Bill is already generated for active player';
		RETURN;		
	END;
		
	
		
	--=== Active player in the give date =====
	SET @ActivePlayers = [dbo].[Fn.LcOrgActivePlayer.count] (@OrganizationId, @BillToDate, NULL)
			
	-- IF Organization Active Player is greater than the Number of Players in License then create the bill
	IF @ActivePlayers > @NumberOfPlayers
	BEGIN
		SET @ExceedPlayers = @ActivePlayers - @NumberOfPlayers;
		
		
		SELECT @PlayerRate = PricePerAdditionPlayer
		FROM
			[dbo].[LicenseTypeDtl]
		WHERE
			LicenseTypeId = @LicenseTypeId
			AND EffectiveDate = (SELECT  Max(EffectiveDate) FROM [dbo].[LicenseTypeDtl]
									WHERE 
										LicenseTypeId = @LicenseTypeId
										AND EffectiveDate <= @BillGeneratedDate);
										
		SET @TotalLicensePrice = (@ExceedPlayers * @PlayerRate);
		
		SET @BillRemaining = (@TotalLicensePrice + (@TotalLicensePrice * @VAT/100))
		
		BEGIN TRANSACTION DataSave
		BEGIN TRY
			SELECT @OrgLicenseMonthlyperiodId = OrgLicenseMonthlyperiodId
			FROM 
				[dbo].[OrgLicenseMonthlyperiod] WITH (NOLOCK)
			WHERE
				OrgLicenseId = @OrgLicenseId
				AND EffectiveFromDate = @BillFromDate
				AND EffectiveToDate = DATEADD(mi,1,@BillToDate);
		
			INSERT INTO [dbo].[PPNBill]
			(BillFor, BillType, OrganizationId, EffectiveFromDate, EffectiveToDate, TotalMonth
			,TotalAmount, VatAmount,BillDate, BillBy, Remarks, BillState, RemainingAmount, LicenseDtlId)
			OUTPUT inserted.PPNBillId INTO @PPNBillIdOUTPUT
			VALUES
			('ORGANIZATION','ACTIVEPLAYER',@OrganizationId, @BillFromDate, @BillToDate, 1
			,@TotalLicensePrice, (@TotalLicensePrice * @VAT/100), @CurDateTime, @RequestingUserId, 'Bill for Active Player', 'NEW'
			, @BillRemaining,@OrgLicenseMonthlyperiodId);
			
			-- get the Id of billPayment
			SELECT @PPNBillId = Id FROM @PPNBillIdOUTPUT;
			
			-- inserting into bill detail
			INSERT INTO [dbo].[PPNBillDtl]
			(PPNBillId, ItemName, Quantity, Rate, TotalMonth, TotalAmt)
			VALUES
			(@PPNBillId, 'Active Players', @ExceedPlayers, @PlayerRate, 1, @TotalLicensePrice);
			
			--=========
			UPDATE
				[dbo].[OrgLicenseMonthlyperiod]
			SET
				IsBillGenerated = 1
			WHERE
				OrgLicenseMonthlyperiodId = @OrgLicenseMonthlyperiodId;
			
		END TRY
		BEGIN CATCH
			ROLLBACK TRANSACTION DataSave;
			SET @MsgTypE = 'ERROR'
			SET @MsgText = 'Issue in generating active player bill'
			INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
			Values(Error_number(),Error_Message(),'Lc.ActivePlayerBill.Save',
			'Data Insert error in PPNBill', Error_Line(), GetUtcDate(),@RequestingUserId);		
			RETURN;
		END CATCH
		
		/*INSERT INTO [dbo].[OrgLicenseExceedBill]
		(OrgLicenseId, ExceedPlayers, PlayerRate, TotalMonth,EffectiveFromDate, EffectiveToDate, TotalLicensePrice
		,Remarks,BillState,BillDate)
		VALUES( @OrgLicenseId,@ExceedPlayers, @PlayerRate,1,@BillFromDate, @BillToDate,  (@ExceedPlayers * @PlayerRate)
		,'Charge for exceed players','NEW', @BillGeneratedDate);	*/	
		
		-- ======== IF Advance amount paid ===========
		IF EXISTS (SELECT 1
					FROM
						[dbo].[AdvancePayment] AP WITH (NOLOCK)
					INNER JOIN
						[dbo].[BillPayment] BP WITH (NOLOCK)
						ON AP.BillPaymentId = BP.BillPaymentId
					WHERE
						BP.PaidFor = 'ORGANIZATION'
						AND BP.OrganizationId = @OrganizationId
						AND ISNULL(AP.AdvanceRemainingAmt, AP.AdvanceAmount) > 0)
		BEGIN
			DECLARE Cur_AdvPay CURSOR FOR
			SELECT AdvancePaymentId,AdvanceAmount, AdvanceRemainingAmt 
			FROM
				[dbo].[AdvancePayment] AP WITH (NOLOCK)
			INNER JOIN
				[dbo].[BillPayment] BP WITH (NOLOCK)
				ON AP.BillPaymentId = BP.BillPaymentId
			WHERE
				BP.PaidFor = 'ORGANIZATION'
				AND BP.OrganizationId = @OrganizationId
				AND ISNULL(AP.AdvanceRemainingAmt, AP.AdvanceAmount) > 0
			ORDER BY BP.PaidDate
			
			OPEN Cur_AdvPay
		
			FETCH NEXT FROM Cur_AdvPay INTO
			@AdvancePaymentId, @AdvanceAmount, @AdvanceRemainingAmt
			
			WHILE @@FETCH_STATUS = 0  
			BEGIN
				SET @AdvAmt = ISNULL(@AdvanceRemainingAmt,@AdvanceAmount);
				
				IF @BillRemaining > @AdvAmt
				BEGIN
					BEGIN TRY
						INSERT INTO [dbo].[BillPaidFromAdv] 
						(AdvancePaymentId, PPNBillId, PaidAmount)
						Values
						(@AdvancePaymentId, @PPNBillId, @AdvAmt);
						
						UPDATE [dbo].[PPNBill]
						SET RemainingAmount = @BillRemaining - @AdvAmt
						,BillState = 'PARTIAL'
						WHERE
							PPNBillId = @PPNBillId;
							
						UPDATE [dbo].[AdvancePayment]
						SET
							AdvanceRemainingAmt = 0
						WHERE
							AdvancePaymentId = @AdvancePaymentId;
					END TRY
					BEGIN CATCH
						ROLLBACK TRANSACTION DataSave;
						SET @MsgType = 'ERROR'
						SET @MsgText = 'Issue in advancepayment'
						INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
						Values(Error_number(),Error_Message(),'Lc.ActivePlayerBill.Save',
						'Advance payment error', Error_Line(), GetUtcDate(),@RequestingUserId);
						
						RETURN;
					END CATCH
						
					
				END;
				ELSE
				BEGIN
					BEGIN TRY
						INSERT INTO [dbo].[BillPaidFromAdv] 
						(AdvancePaymentId, PPNBillId, PaidAmount)
						Values
						(@AdvancePaymentId, @PPNBillId, @BillRemaining);
						
						UPDATE [dbo].[PPNBill]
						SET RemainingAmount = 0
						,BillState = 'PAID'
						WHERE
							PPNBillId = @PPNBillId;
							
						UPDATE [dbo].[AdvancePayment]
						SET
							AdvanceRemainingAmt = @AdvAmt - @BillRemaining
						WHERE
							AdvancePaymentId = @AdvancePaymentId;
					END TRY
					BEGIN CATCH
						ROLLBACK TRANSACTION DataSave;
						SET @MsgType = 'ERROR'
						SET @MsgText = 'Issue in advancepayment'
						INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
						Values(Error_number(),Error_Message(),'Lc.ActivePlayerBill.Save',
						'Advance payment error', Error_Line(), GetUtcDate(),@RequestingUserId);
						
						RETURN;
					END CATCH
				END;
				
				SET @BillRemaining = @BillRemaining - @AdvAmt;
				
				IF @BillRemaining <= 0
					BREAK;
				
				FETCH NEXT FROM Cur_AdvPay INTO
				@AdvancePaymentId, @AdvanceAmount, @AdvanceRemainingAmt
			END;
			
			CLOSE Cur_AdvPay;  
			DEALLOCATE Cur_AdvPay;  
		
		END;
		
		COMMIT TRANSACTION DataSave;
	END;
	
	SET @MsgTypE = 'OK'
	SET @MsgText = 'Transaction successful'
	
	SELECT @PPNBillId As InvoiceId, EmailAddress AS OrganizationEmail ,OrganizationName, 'PlayerActivation' AS BillPurpose
	, @BillRemaining AS TotalAmount
	,	@BillFromDate AS EffectiveFrom, @BillToDate AS EffectiveTo,  1 AS TotalMonth
	FROM
		[dbo].[OrganizationInfo] WITH (NOLOCK)
	WHERE 
		OrganizationId = @OrganizationId

END;
--SELECT * FROM [OrgLicenseExceedBill]

--SELECT * FROM OrgLicense
--SELECT * FROM OrgLicenseDtl