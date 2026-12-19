
-- =============================================
-- Author:		Raj Silwal
-- Create date: 8/29/2016
-- Description:	Update the bill of the license
/*
Test: 
	EXEC [dbo].[Lc.OrgBillUpdate_Admin]
	@PPNBillId = 0
	,@NumberOfPlayers = 0
	,@TotalMonths = 0
	,@orgLicenseDtlId = 0
	,@TotalAmount = 0
	,@EffectiveToDate = NULL
	,@EffectiveFromDate = NULL
	,@RequestingUserId = 0
	,@ReturnPrimaryID = NULL
	,@MsgType = ''
	,@MsgText = ''
	
*/
-- =============================================
ALTER PROCEDURE [dbo].[Lc.OrgBillUpdate_Admin]
	-- Add the parameters for the stored procedure here
	@PPNBillId INT
	,@NumberOfPlayers INT
	,@TotalMonths INT = NULL
	,@orgLicenseDtlId INT = NULL
	,@TotalAmount Money = NULL
	,@EffectiveToDate DATETIME = NULL
	,@EffectiveFromDate DATETIME = NULL
	,@RequestingUserId INT = NULL
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	-- Insert statements for procedure here
	DECLARE @PPNBillIdOUTPUT TABLE (Id INT);
	DECLARE @CurDate DATETIME = GETUTCDATE();
	DECLARE @LicenseTypeid INT,@LicenseSubTypeid INT,@BasePrice MONEY, @TeamRate MONEY, @PlayerRate MONEY, @PlayerLicenseRate MONEY,@TotalLicensePrice MONEY
	DECLARE @MaxPlayerAllowed INT, @Cnt INT = 0,@BillRemaining MONEY, @VAT NUMERIC(5,2), @CutOffDays INT;
	DECLARE @OrganizationId INT,@count INT,@tempAmount Money,@OrgLicenseId INT,@TempDate DATETIME;

    --===To get the license type and sub type===
	
	SELECT @LicenseTypeid= LicenseTypeID, @LicenseSubTypeid=LicenseSubTypeId, @OrganizationId=OrganizationId
	From OrgLicense 
	WHERE
	OrgLicenseId=(SELECT OrglicenseId from orgLicenseDtl where OrgLicenseDtlId=@OrgLicenseDtlId)

	--===To get the effectivedatefrom to effectiveDateTo===
		--SELECT @EffectiveFromDate=EffectiveFromDate, @EffectiveToDate=EffectiveToDate 
		--FROM OrgLicenseDtl
		--WHERE
		--OrgLicenseDtlId=@OrgLicenseDtlId
	--======= get the rate/charge of players on current date basis
	SELECT
		@BasePrice = BasePrice, @TeamRate = PricePerAdditionTeam, @PlayerRate= PricePerAdditionPlayer
	, @MaxPlayerAllowed = MaxPlayerAllowed, @PlayerLicenseRate = PlayerLicenseRate , @CutOffDays = CutOffDays
	FROM 
		VWLicense
	WHERE
		LicenseTypeId = @LicenseTypeId
		AND ISNULL(LicenseSubTypeId,0) = ISNULL(@LicenseSubTypeId,0)

	SELECT @Count = COUNT(*) FROM PPNBill WHERE PPNBillId=@PPNBillId AND (BillState='CANCELLED' OR BillState='PAID')
	IF (@count > 0)
	BEGIN
		SET @ReturnPrimaryID = NULL
		SET @MsgType = 'ERROR'
		SET @MsgText = 'The bill cannot be updated'
		RETURN;
	END
	--==to cancel the previous bill and generate the new bill==

	BEGIN TRANSACTION UpdateBill;

	BEGIN TRY
		UPDATE PPNBill
		SET
		BillState =  'CANCELLED'
		WHERE 
		PPNBillId = @PPNBillId
	END TRY
	BEGIN CATCH
		SET @ReturnPrimaryID = NULL
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Error while cancelling the bill'
		RETURN;
	END CATCH
	--since bill directly depends on OrglicenseDetail table it is updated for this--
	BEGIN TRY
		UPDATE OrgLicenseDtl
		Set
		NumberofPlayers=@NumberofPlayers
		,TotalPeriodInMonth = @TotalMonths
		,EffectiveToDate=@EffectiveToDate
		,EffectiveFromDate=@EffectiveFromDate
		WHERE
		OrgLicenseDtlId=@orgLicenseDtlId
	END TRY

	BEGIN CATCH
		SET @ReturnPrimaryID = NULL
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Error while updating License Detail'
		RETURN;
	END CATCH

	 SELECT @OrgLicenseId = OrgLicenseId FROM OrgLicenseDtl WHERE OrglicenseDtlId=@OrglicenseDtlId
	-- INSERTING MONTHLY PERIOD OF LICENSE 
		WHILE @Cnt < @TotalMonths
		BEGIN
			
			IF(@EffectiveToDate > DATEADD(DD, -1, DATEADD(MM,@Cnt+1,@EffectiveFromDate)))
			SET @TempDate=DATEADD(DD, -1, DATEADD(MM,@Cnt+1,@EffectiveFromDate));
			ELSE
			SET @TempDate=@EffectiveToDate;

			INSERT INTO [dbo].[OrgLicenseMonthlyPeriod]
			(OrgLicenseId, OrgLicenseDtlId, EffectiveFromDate, EffectiveToDate, IsBillGenerated)
			VALUES
			(@OrgLicenseId, @OrgLicenseDtlId, DATEADD(MM,@Cnt,@EffectiveFromDate), @TempDate, 0);
				
			SET @Cnt = @Cnt + 1;
		END;

	--======= get the rate/charge of players on current date basis
		SELECT
			@BasePrice = BasePrice, @TeamRate = PricePerAdditionTeam, @PlayerRate= PricePerAdditionPlayer
		, @MaxPlayerAllowed = MaxPlayerAllowed, @PlayerLicenseRate = PlayerLicenseRate , @CutOffDays = CutOffDays
		FROM 
			VWLicense
		WHERE
			LicenseTypeId = @LicenseTypeId
			AND ISNULL(LicenseSubTypeId,0) = ISNULL(@LicenseSubTypeId,0)

	
	--======= Calculating total License Price and bill remaining ======
		SET @TotalLicensePrice =  @NumberOfPlayers * @PlayerRate * @TotalMonths;
		--SET @BillRemaining = (@TotalLicensePrice + (@TotalLicensePrice * @VAT/100))
		SELECT @VAT = SettingValue FROM [dbo].[PPNSettings] WITH (NOLOCK)
		WHERE SettingName = 'VAT';


		--For Enterprize the Amount to be paid is given whereas in for Premium it need to be calculated
		IF @LicenseTypeId = 6
			SET @tempAmount = @TotalAmount
		ELSE
		    SET @tempAmount =@TotalLicensePrice

		SET @BillRemaining = (@tempAmount + (@tempAmount * @VAT/100))

		BEGIN TRY

			INSERT INTO [dbo].[PPNBill]
			(BillFor, BillType, OrganizationId, EffectiveFromDate, EffectiveToDate, TotalMonth
			,TotalAmount, VatAmount,BillDate, BillBy, Remarks, BillState, RemainingAmount, LicenseDtlId)
			OUTPUT inserted.PPNBillId INTO @PPNBillIdOUTPUT
			VALUES
			('ORGANIZATION','PPNLICENSE',@OrganizationId, @EffectiveFromDate, @EffectiveToDate, @TotalMonths
			,@tempAmount, (@tempAmount * @VAT/100), @CurDate, @RequestingUserId, 'Bill for License', 'NEW'
			, @BillRemaining, @OrgLicenseDtlId );

			-- get the Id of billPayment
			SELECT @PPNBillId = Id FROM @PPNBillIdOUTPUT;

		END TRY

		BEGIN CATCH

			SET @ReturnPrimaryID = NULL
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Error in inserting the new PPNBill'
			RETURN;

		END CATCH
		-- inserting into bill detail
		BEGIN TRY
			INSERT INTO [dbo].[PPNBillDtl]
			(PPNBillId, ItemName, Quantity, Rate, TotalMonth, TotalAmt)
			VALUES
			(@PPNBillId, 'Number Of Players',@NumberOfPlayers, @PlayerRate, @TotalMonths, @TotalLicensePrice);
		END TRY

		BEGIN CATCH
			SET @ReturnPrimaryID = NULL
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Error in inserting the PPNBill Detail'
			RETURN;
		END CATCH
		COMMIT TRANSACTION UpdateBill;

	SET @ReturnPrimaryID = CAST(@PPNBillId AS VARCHAR(20));
	SET @MsgType='OK'
	SET @MsgText='Bill updated successfully.'
END
