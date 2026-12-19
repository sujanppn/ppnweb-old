
/*THIS PROCEDURE IS USED TO SAVE THE Organization License RENEW BILL 
@Created By: Manoj Kumar Shrestha
Created Date: 29-Jul-2016
Test: 
DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)
EXEC  [dbo].[Lc.OrgLicenseRenewBill.Save] 
	@OrgLicenseId	= 1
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

ALTER PROCEDURE [dbo].[Lc.OrgLicenseRenewBill.Save]
(
	@OrgLicenseId	INT
	,@RequestingUserId	INT = NULL
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT	
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @EffectiveFromDate DATE, @EffectiveToDate DATE, @OrganizationId INT, @LicenseTypeId INT, @LicenseSubTypeId INT
	DECLARE @BasePrice MONEY, @TeamRate MONEY, @PlayerRate MONEY, @PlayerLicenseRate MONEY,@TotalLicensePrice MONEY
	DECLARE @MaxPlayerAllowed INT, @VAT NUMERIC(5,2), @Cnt INT = 0;
	DECLARE @NumberOfTeams INT, @NumberOfPlayers INT, @NumberOfPlayerLicense INT, @NewLicenseDtlId INT;
	DECLARE @NewEffectiveDate DATE, @ActivePlayerCnt INT,@PPNBillId INT, @OrgLicenseDtlId INT;
	DECLARE @MonthDiff INT, @CurDate DATE = CAST(GETUTCDATE() AS DATE), @CurDateTime DATETIME = GETUTCDATE();
	DECLARE @PPNBillIdOUTPUT TABLE (Id INT);
	DECLARE @AdvancePaymentId INT, @AdvanceAmount MONEY, @AdvanceRemainingAmt MONEY,@BillRemaining MONEY, @AdvAmt MONEY
	DECLARE @OrgLicenseDtlIdOUTPUT TABLE (ID INT);
	
	IF @RequestingUserId = 0
		SET @RequestingUserId = NULL;
		
	-- SELECTING VAT/TAX PERCENT
	SELECT @VAT = SettingValue FROM [dbo].[PPNSettings] WITH (NOLOCK)
	WHERE SettingName = 'VAT';
	
	--====== get effective date for billing, LicenseType
	SELECT @EffectiveFromDate =EffectiveFromDate, @EffectiveToDate =  CAST(EffectiveToDate AS DATE) 
		, @OrganizationId = OrganizationId, @LicenseTypeId = LicenseTypeId, @LicenseSubTypeId = LicenseSubTypeId
		,@OrgLicenseDtlId = OrgLicenseDtlId
	FROM 
		VWOrgLicense
	WHERE
		OrgLicenseId = @OrgLicenseId
		AND @CurDateTime BETWEEN EffectiveFromDate AND EffectiveToDate;
		
	SET @NewEffectiveDate = DATEADD(DD,1, @EffectiveToDate);
	
	-- check if bill is already generated or not
	IF EXISTS (SELECT 1 FROM [dbo].[PPNBill] WITH (NOLOCK)
				WHERE OrganizationId = @OrganizationId
				AND @NewEffectiveDate BETWEEN EffectiveFromDate AND EffectiveToDate
				AND BillFor = 'ORGANIZATION'
				AND BillType = 'PPNLICENSE'
				AND BillState <> 'CANCELLED')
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
		L.LicenseTypeId, LS.LicenseSubTypeId,LD.BasePrice, LD.PricePerAdditionTeam,LD.PricePerAdditionPlayer, LD.MaxPlayerAllowed
		,LD.PlayerLicenseRate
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
		AND LS.LicenseSubTypeId = @LicenseSubTypeId
		AND @NewEffectiveDate >= CAST(LD.EffectiveDate AS DATE)
		
	)
	SELECT @BasePrice = BasePrice, @TeamRate = PricePerAdditionTeam, @PlayerRate= PricePerAdditionPlayer
		, @MaxPlayerAllowed = MaxPlayerAllowed, @PlayerLicenseRate = PlayerLicenseRate 
	FROM License
	WHERE 
		RowNumber = 1
	
	--== CALCULATE Total Month
	SET @MonthDiff =  DATEDIFF(MM, @EffectiveFromDate, @EffectiveToDate);
		
	/*--==== find out Number of players
	SELECT @NumberOfTeams = NumberOfTeams
		, @NumberOfPlayerLicense = NumberOfPlayerLicense, @NumberOfPlayers = NumberOfPlayers
	FROM 
		VWOrgLicense
	WHERE
		OrgLicenseId = @OrgLicenseId;*/
		
	-- Active Player Count at the starting
	SELECT @ActivePlayerCnt = COUNT(*)
	FROM
		[dbo].[OrgUserStatus] OUS WITH (NOLOCK)
	INNER JOIN
		[dbo].[OrgPlayer] OP WITH (NOLOCK)
		ON OUS.OrganizationId = OP.OrganizationId
		AND OUS.UserId = OP.UserId
	INNER JOIN
		[dbo].[ContractStatus] CS WITH (NOLOCK)
		ON OUS.UserStatusId = CS.StatusId
	WHERE
		OUS.OrganizationId = @OrganizationId
		AND @CurDate BETWEEN OUS.EffectiveDate AND ISNULL(OUS.EffectiveToDate,@CurDateTime)
		AND OP.DeletedDate IS NULL
		AND CS.LookupName = 'activeuserstatus'
		
	/*SET @TotalLicensePrice = (@BasePrice 
		+ (CASE WHEN (@NumberOfPlayers - @MaxPlayerAllowed) > 0 
			THEN (@NumberOfPlayers - @MaxPlayerAllowed)* @PlayerRate  ELSE 0 END )
			+ ISNULL(@NumberOfPlayerLicense * @PlayerLicenseRate,0)) * @MonthDiff*/
			
	SET @TotalLicensePrice =  @ActivePlayerCnt * @PlayerRate * @MonthDiff;
	SET @BillRemaining = (@TotalLicensePrice + (@TotalLicensePrice * @VAT/100))
	
	BEGIN TRANSACTION DataSave
	BEGIN TRY
		INSERT INTO [dbo].[OrgLicenseDtl]
		(OrgLicenseId, NumberOfTeams, NumberofPlayerLicense,NumberOfPlayers, LicensePrice, EffectiveFromDate, EffectiveTodate
		,Remarks,CreatedDate,TotalPeriodInMonth, IsNextBillGenerated, CutoffDays)
		OUTPUT inserted.OrgLicenseDtlId INTO @OrgLicenseDtlIdOUTPUT		
		SELECT @OrgLicenseId, NULL, NULL, @ActivePlayerCnt, 0 , @NewEffectiveDate, DATEADD(MM,@MonthDiff, @NewEffectiveDate)
		,NULL, @CurDateTime, @MonthDiff, 0, CutoffDays
		FROM
			VWOrgLicense
		WHERE 
			OrgLicenseId = @OrgLicenseId;
		
		--== GET NEW licensedtlId
		SELECT @NewLicenseDtlId = Id FROM @OrgLicenseDtlIdOUTPUT;
		
		-- INSERTING MONTHLY PERIOD OF LICENSE 
		WHILE @Cnt < @MonthDiff
		BEGIN
			INSERT INTO [dbo].[OrgLicenseMonthlyPeriod]
			(OrgLicenseId, OrgLicenseDtlId, EffectiveFromDate, EffectiveToDate, IsBillGenerated)
			VALUES
			(@OrgLicenseId, @NewLicenseDtlId, DATEADD(MM,@Cnt,@NewEffectiveDate), DATEADD(DD, -1, DATEADD(MM,@Cnt+1,@NewEffectiveDate)), 0);
				
			SET @Cnt = @Cnt + 1;
		END;
	
		INSERT INTO [dbo].[PPNBill]
		(BillFor, BillType, OrganizationId, EffectiveFromDate, EffectiveToDate, TotalMonth
		,TotalAmount, VatAmount,BillDate, BillBy, Remarks, BillState, RemainingAmount, LicenseDtlId)
		OUTPUT inserted.PPNBillId INTO @PPNBillIdOUTPUT
		VALUES
		('ORGANIZATION','PPNLICENSE',@OrganizationId, @NewEffectiveDate, DATEADD(MM,@MonthDiff, @NewEffectiveDate), @MonthDiff
		,@TotalLicensePrice, (@TotalLicensePrice * @VAT/100), @CurDateTime, @RequestingUserId, 'Bill for License', 'NEW'
		, @BillRemaining,@NewLicenseDtlId );
		
		-- get the Id of billPayment
		SELECT @PPNBillId = Id FROM @PPNBillIdOUTPUT;
		
		-- inserting into bill detail
		INSERT INTO [dbo].[PPNBillDtl]
		(PPNBillId, ItemName, Quantity, Rate, TotalMonth, TotalAmt)
		VALUES
		(@PPNBillId, 'Number Of Players', @ActivePlayerCnt, @PlayerRate, @MonthDiff, @TotalLicensePrice);
		
		-- mark as bill generated for next period
		UPDATE [dbo].[OrgLicenseDtl]
		SET
			IsNextBillGenerated = 1
		WHERE
			OrgLicenseDtlId = @OrgLicenseDtlId
	
		/*INSERT INTO [dbo].[OrgLicenseBill]
		(OrgLicenseId, NumberOfTeams, TeamRate, NumberOfPlayers, PlayerRate, NumberOfPlayerLicense, PlayerLicenseRate 
			,TotalMonth, EffectiveFromDate, EffectiveToDate, TotalLicensePrice, Remarks)
		VALUES
			(@OrgLicenseId, @NumberOfTeams, @TeamRate, @NumberOfPlayers, @PlayerRate, @NumberOfPlayerLicense, @PlayerLicenseRate
				,@MonthDiff , @NewEffectiveDate, DATEADD(MM,@MonthDiff, @NewEffectiveDate), @TotalLicensePrice, 'Renew charges');*/
	END TRY
	BEGIN CATCH
		ROLLBACK TRANSACTION DataSave;
		SET @MsgTypE = 'ERROR'
		SET @MsgText = 'Issue in generating licese bill'
		INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
		Values(Error_number(),Error_Message(),'Lc.OrgLicenseRenewBill.Save',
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

					UPDATE [dbo].[OrgLicenseDtl]
						SET
							IsActive = 1
						WHERE 
							OrgLicenseDtlId = @NewLicenseDtlId;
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
	
	SELECT @PPNBillId As InvoiceId, EmailAddress AS OrganizationEmail ,OrganizationName, 'OrgLicenseRenew' AS BillPurpose
	, @BillRemaining AS TotalAmount
	,	@NewEffectiveDate AS EffectiveFrom, DATEADD(MM,@MonthDiff, @NewEffectiveDate) AS EffectiveTo, @MonthDiff AS TotalMonth
	FROM
		[dbo].[OrganizationInfo] WITH (NOLOCK)
	WHERE 
		OrganizationId = @OrganizationId
	
END;
	
	