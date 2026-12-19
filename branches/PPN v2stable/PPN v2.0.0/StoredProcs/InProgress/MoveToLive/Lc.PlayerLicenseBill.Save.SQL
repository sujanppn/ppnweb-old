
/*THIS PROCEDURE IS USED TO SAVE THE Player License RENEW BILL 
@Created By: Manoj Kumar Shrestha
Created Date: 29-Jul-2016
Test: 
DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)
EXEC  [dbo].[Lc.PlayerLicenseBill.Save] 
	@PlayerLicenseId	= 1
	,@RequestingUserId	= 3
	,@MsgType =	@MsgType OUTPUT
	,@MsgText =	@MsgText OUTPUT	

SELECT @MsgType, @MsgText
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/
-- DROP PROCEDURE [dbo].[Lc.PlayerLicenseRenewBill.Save]
ALTER PROCEDURE [dbo].[Lc.PlayerLicenseBill.Save]
(
	@PlayerLicenseId	INT
	,@RequestingUserId	INT = NULL
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT	
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @EffectiveFromDate DATE, @EffectiveToDate DATE, @UserId INT, @LicenseTypeId INT
	DECLARE @BasePrice MONEY,@TotalLicensePrice MONEY, @PlayerLicenseName VARCHAR(60),@PlayerLicenseDtlId AS INT;
	DECLARE @NewEffectiveDate DATE,@CurDateTime DATETIME;
	DECLARE @MonthDiff INT,@PPNBillId INT, @VAT NUMERIC(5,2);
	DECLARE @PPNBillIdOUTPUT TABLE (Id INT);
	DECLARE @PlayerLicenseDtlIdOUTPUT TABLE (Id INT);
	DECLARE @NewLicenseDtlId INT;
	DECLARE @AdvancePaymentId INT, @AdvanceAmount MONEY, @AdvanceRemainingAmt MONEY,@BillRemaining MONEY, @AdvAmt MONEY
	
	
	-- SELECTING VAT/TAX PERCENT
	SELECT @VAT = SettingValue FROM [dbo].[PPNSettings] WITH (NOLOCK)
	WHERE SettingName = 'VAT';
	
	--====== get effective date for billing, LicenseType
	SELECT @EffectiveFromDate =EffectiveFromDate, @EffectiveToDate =  CAST(EffectiveToDate AS DATE) 
		, @UserId = UserId, @LicenseTypeId = LicenseTypeId, @PlayerLicenseName =  PlayerLicenseName
		, @PlayerLicenseDtlId = PlayerLicenseDtlId
	FROM 
		VWPlayerLicenseCurrent
	WHERE
		PlayerLicenseId = @PlayerLicenseId;
		
	SET @NewEffectiveDate = DATEADD(DD,1, @EffectiveToDate);
	
	-- check if bill is already generated or not
	IF EXISTS (SELECT 1 FROM [dbo].[PPNBill] WITH (NOLOCK)
				WHERE UserId = @UserId
				AND @NewEffectiveDate BETWEEN EffectiveFromDate AND EffectiveToDate
				AND BillFor = 'PLAYER'
				AND BillType = 'PPNLICENSE')
	BEGIN
		SET @MsgTypE = 'ERROR'
		SET @MsgText = 'Bill is already generated for the License'
		RETURN;		
	END;
		
	--====== find out rate of license =====
	/*SELECT @BasePrice = BasePrice, @TeamRate = PricePerAdditionTeam, @PlayerRate= PricePerAdditionPlayer
	, @MaxPlayerAllowed = MaxPlayerAllowed, @PlayerLicenseRate = PlayerLicenseRate 
	FROM
		VWLicense
	WHERE 
		LicenseTypeId = @LicenseTypeId
		AND LiceseSubTypeId = @LicenseSubTypeId*/
		
	;WITH License AS
	(SELECT ROW_NUMBER() OVER (PARTITION BY LD.LicenseTypeId,LD.LicenseSubTypeId ORDER BY LD.EffectiveDate DESC) AS RowNumber,
		L.LicenseTypeId, LD.BasePrice
	FROM 
		[dbo].[LicenseType] L WITH (NOLOCK)
	INNER JOIN
		[dbo].[LicenseTypeDtl] LD WITH (NOLOCK)
		ON L.LicenseTypeId = LD.LicenseTypeId
	LEFT JOIN
		[dbo].[LicenseSubType] LS WITH (NOLOCK)
		ON LS.LicenseSubTypeId = LD.LicenseSubTypeId
		AND LS.IsActive = 1
	WHERE 
		L.LicenseTypeId = @LicenseTypeId
		AND @NewEffectiveDate >= CAST(LD.EffectiveDate AS DATE)
		
	)
	SELECT @BasePrice = BasePrice
	FROM License
	WHERE 
		RowNumber = 1
	
	--== CALCULATE Total Month
	SET @MonthDiff =  DATEDIFF(MM, @EffectiveFromDate, @EffectiveToDate);
		
	SET @TotalLicensePrice = @BasePrice * @MonthDiff;
	SET @BillRemaining = (@TotalLicensePrice + (@TotalLicensePrice * @VAT/100))
	
	BEGIN TRANSACTION DataSave;
	BEGIN TRY
		INSERT INTO [dbo].[PlayerLicenseDtl]
		(PlayerLicenseId,LicensePrice, EffectiveFromDate, EffectiveTodate
		,Remarks,CreatedDate,TotalPeriodInMonth, IsNextBillGenerated, CutoffDays)
		OUTPUT inserted.PlayerLicenseDtlId INTO @PlayerLicenseDtlIdOUTPUT
		SELECT @PlayerLicenseId, 0 , @NewEffectiveDate, DATEADD(MM,@MonthDiff, @NewEffectiveDate)
		,NULL, @CurDateTime, @MonthDiff, 0, CutOffDays
		FROM VWPlayerLicense
		WHERE
			PlayerLicenseId = @PlayerLicenseId 
		
		-- get the Id of billPayment
		SELECT @NewLicenseDtlId = Id FROM @PlayerLicenseDtlIdOUTPUT;
		
		INSERT INTO [dbo].[PPNBill]
		(BillFor, BillType, UserId, EffectiveFromDate, EffectiveToDate, TotalMonth
		,TotalAmount, VatAmount,BillDate, BillBy, Remarks, BillState, RemainingAmount, LicenseDtlId)
		OUTPUT inserted.PPNBillId INTO @PPNBillIdOUTPUT
		VALUES
		('PLAYER','PPNLICENSE',@UserId, @NewEffectiveDate, DATEADD(MM,@MonthDiff, @NewEffectiveDate), @MonthDiff
		,@TotalLicensePrice, (@TotalLicensePrice * @VAT/100), @CurDateTime, @RequestingUserId, 'Bill for License', 'NEW'
		, @BillRemaining,@NewLicenseDtlId );
		
		-- get the Id of billPayment
		SELECT @PPNBillId = Id FROM @PPNBillIdOUTPUT;
		
		-- inserting into bill detail
		INSERT INTO [dbo].[PPNBillDtl]
		(PPNBillId, ItemName, Quantity, Rate, TotalMonth, TotalAmt)
		VALUES
		(@PPNBillId, 'PPNLicense', 1, @BasePrice, @MonthDiff, @TotalLicensePrice);
		
		-- mark as bill generated for next period
		UPDATE [dbo].[PlayerLicenseDtl]
		SET
			IsNextBillGenerated = 1
		WHERE
			PlayerLicenseDtlId = @PlayerLicenseDtlId
		
	/*INSERT INTO [dbo].[PlayerLicenseBill]
	(PlayerLicenseId, LicenseRate 
		,TotalMonth, EffectiveFromDate, EffectiveToDate, TotalLicensePrice, Remarks,BillState)
	VALUES
		(@PlayerLicenseId, @BasePrice
			,@MonthDiff , @NewEffectiveDate, DATEADD(MM,@MonthDiff, @NewEffectiveDate), @TotalLicensePrice, 'Renew charges','NEW');*/
	END TRY		
	BEGIN CATCH
		ROLLBACK TRANSACTION DataSave;
		SET @MsgTypE = 'ERROR'
		SET @MsgText = 'Issue in generating licese bill'
		INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
		Values(Error_number(),Error_Message(),'Lc.PlayerLicenseBill.Save',
		'Data Insert error in PPNBill', Error_Line(), GetUtcDate(),@RequestingUserId);
		RETURN;
	END CATCH
		
	-- ======== IF Advance amount paid ===========
	IF EXISTS (SELECT 1
				FROM
					[dbo].[AdvancePayment] AP WITH (NOLOCK)
				INNER JOIN
					[dbo].[BillPayment] BP WITH (NOLOCK)
					ON AP.BillPaymentId = BP.BillPaymentId
				WHERE
					BP.PaidFor = 'PLAYER'
					AND BP.UserId = @UserId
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
			BP.PaidFor = 'PLAYER'
			AND BP.UserId = @UserId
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
					Values(Error_number(),Error_Message(),'Lc.OrgLicenseRenewBill.Save',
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

					UPDATE [dbo].[PlayerLicenseDtl]
						SET
							IsActive = 1
						WHERE 
							PlayerLicenseDtlId = @NewLicenseDtlId;
				END TRY
				BEGIN CATCH
					ROLLBACK TRANSACTION DataSave;
					SET @MsgType = 'ERROR'
					SET @MsgText = 'Issue in advancepayment'
					INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
					Values(Error_number(),Error_Message(),'Lc.OrgLicenseRenewBill.Save',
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
		
	SET @MsgTypE = 'OK'
	SET @MsgText = 'Transaction successful'
	
	SELECT @PPNBillId As InvoiceId, UserEmail AS UserEmail ,(FirstName + ' ' + LastName) As FullName, 'PlayerLicenseRenew' AS BillPurpose
		,@PlayerLicenseName AS PlayerLicenseName, @BillRemaining AS TotalAmount
	,	@NewEffectiveDate AS EffectiveFrom, DATEADD(MM,@MonthDiff, @NewEffectiveDate) AS EffectiveTo, @MonthDiff AS TotalMonth
	FROM
		[dbo].[UserInfo] WITH (NOLOCK)
	WHERE 
		UserId = @UserId
	
END;
	
	