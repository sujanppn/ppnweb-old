


/* This procedure is used for Player License
Created by:      Manoj Kumar Shrestha
Created Date:    18-Jul-2016
Desc:            get data from [dbo].[PlayerLicense] , PlayerLicenseDtl
Test: 
DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100), @ReturnPrimaryID VARCHAR(25)
EXEC [dbo].[sp.PlayerLicense.Renew]
	@ActionType 		= 'ADD'
	,@PlayerLicenseId		= 0
	,@PlayerLicenseDtlId			= 0
	,@LicenseTypeId			 = 3
	,@LicenseSubTypeId		 = 1
	,@UserId		 = 2
	,@PlayerLicenseName			 = ''
	,@LicensePrice			 = 560
	,@EffectiveFromDate		 = '07/07/2016'
	,@EffectiveToDate		 = NULL
	,@TotalPeriodInMonth = 1
	,@Remarks				(500) = ''
	,@PaidDate				 = NULL 
	,@IsUsedAsTrial			 = 0
	,@RequestingUserId		 = 0
	,@ReturnPrimaryID	 = @ReturnPrimaryID OUTPUT
	,@MsgType	=	@MsgType OUTPUT
	,@MsgText	=	@MsgText OUTPUT	

SELECT @MsgType, @MsgText, @ReturnPrimaryID


*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.PlayerLicense.Renew]
(
	@ActionType 			VARCHAR(10)  --- ADD, RENEW
	,@PlayerLicenseId			INT = 0
	,@PlayerLicenseDtlId		INT	= 0
	,@GenerateBill			BIT = 0 		-- new added
	,@LicenseTypeId			INT = 0
	,@LicenseSubTypeId		INT = 0
	,@UserId				INT = 0
	,@PlayerLicenseName		VARCHAR(200)	
	,@LicensePrice			MONEY = 0
	,@EffectiveFromDate		DATETIME = NULL
	,@EffectiveToDate		DATETIME = NULL
	,@TotalPeriodInMonth	INT = 1
	,@Remarks				VARCHAR(500) = ''
	,@PaidDate				DATETIME = NULL 
	,@IsUsedAsTrial			BIT = 0
	,@BillRemarks			VARCHAR(50) = 'New License Charge'	-- new added
	,@RequestingUserId		INT = 0
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@ReturnDtlID	VARCHAR(25) = NULL OUTPUT		-- new added
	,@ReturnBillId	VARCHAR(25) = NULL OUTPUT		-- new added
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT	
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @PlayerLicenseIdOUTPUT TABLE (Id INT);
	DECLARE @PlayerLicenseDtlIdOUTPUT TABLE (Id INT);
	DECLARE @PPNBillIdOUTPUT TABLE (Id INT);
	DECLARE @CurDate DATETIME = GETUTCDATE(),@TotalLicensePrice MONEY, @BasePrice MONEY, @CutOffDays INT;

	DECLARE @LicenseTypeName VARCHAR(100), @Cnt INT, @PPNBillId INT = 0, @Vat MONEY, @BillRemaining MONEY;
	
	IF ISNULL(@TotalPeriodInMonth,0) > 0
	BEGIN
		SET @EffectiveToDate = DATEADD(MONTH,@TotalPeriodInMonth,@EffectiveFromDate) - 1;
	END;
	
	-- check if user has already used the license
	IF EXISTS (SELECT 1 FROM [dbo].[PlayerLicense] WITH (NOLOCK)
				WHERE
					UserId = @UserId)
		AND @IsUsedAsTrial = 1
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'You are not allowed for trial version'
		RETURN;	
	END;

	-- SELECTING VAT/TAX PERCENT
	SELECT @VAT = SettingValue FROM [dbo].[PPNSettings] WITH (NOLOCK)
	WHERE SettingName = 'VAT';
	
		
	SET @ReturnPrimaryID =  ''
	SET @ReturnDtlID =  ''
	SET @ReturnBillId = ''
	
	--===== SELECTING LicenseCutOffDays ==========
	SELECT @CutOffDays = CutOffDays
	FROM
		[dbo].[VWLicense] 
	WHERE
		LicenseTypeId = @LicenseTypeId
		AND ISNULL(LicenseSubTypeId,0) = ISNULL(@LicenseSubTypeId,0) ;
	
	IF @ActionType = 'INSERT'
	BEGIN

		IF ISNULL(@PlayerLicenseName,'') = ''
		BEGIN
			SELECT @PlayerLicenseName = LicenseTypeName
			FROM 
				[dbo].[LicenseType] WITH (NOLOCK)
			WHERE
				LicensetypeId = @LicenseTypeId;

			SELECT @Cnt = COUNT(*) FROM [dbo].[PlayerLicense] WITH (NOLOCK)
			WHERE
				UserId = @UserId;

			
			SET @PlayerLicenseName =  @PlayerLicenseName + CAST(@Cnt + 1 AS VARCHAR(4));
		END;
		
		
		
		INSERT INTO [dbo].[PlayerLicense]
		(
			LicenseTypeId
			,LicenseSubTypeId
			,UserId
			,PlayerLicenseName
			,CreatedDate
		)
		OUTPUT inserted.PlayerLicenseId INTO @PlayerLicenseIdOUTPUT
		VALUES
		(
			@LicenseTypeId
			,@LicenseSubTypeId
			,@UserId
			,@PlayerLicenseName
			,@CurDate
		);
		
		-- get the Id of PlayerLicense table
		SELECT @PlayerLicenseId = Id FROM @PlayerLicenseIdOUTPUT;
		
		INSERT INTO [dbo].[PlayerLicenseDtl]
		(
			PlayerLicenseId
			,LicensePrice
			,EffectiveFromDate
			,EffectiveToDate
			,TotalPeriodInMonth
			,Remarks
			,IsUsedAsTrial
			,PaidDate
			,CreatedDate
			,CutOffDays
		)
		OUTPUT inserted.PlayerLicenseDtlId INTO @PlayerLicenseDtlIdOUTPUT
		VALUES
		(
			@PlayerLicenseId
			,@LicensePrice
			,@EffectiveFromDate
			,@EffectiveToDate
			,@TotalPeriodInMonth
			,@Remarks
			,@IsUsedAsTrial
			,@PaidDate
			,@CurDate
			,@CutOffDays
		);
		
		-- get the Id of OrgLicense detail table
		SELECT @PlayerLicenseDtlId = Id FROM @PlayerLicenseDtlIdOUTPUT;
		
		-- IF NOT TRIAL VERSION 
		IF ISNULL(@IsUsedAsTrial,0) = 0 
		BEGIN
			--======= get the rate/charge of players on current date basis		
			SELECT
				@BasePrice = BasePrice 
			FROM 
				VWLicense
			WHERE
				LicenseTypeId = @LicenseTypeId;
			
			SET @TotalLicensePrice = @BasePrice * @TotalPeriodInMonth
			SET @BillRemaining = (@TotalLicensePrice + (@TotalLicensePrice * @VAT/100))	
			
			-- GENERATE THE BILL OF THE LICENSE
			INSERT INTO [dbo].[PPNBill]
			(BillFor, BillType, UserId, EffectiveFromDate, EffectiveToDate, TotalMonth
			,TotalAmount, VatAmount,BillDate, BillBy, Remarks, BillState, RemainingAmount, LicenseDtlId)
			OUTPUT inserted.PPNBillId INTO @PPNBillIdOUTPUT
			VALUES
			('PLAYER','PPNLICENSE',@UserId, @EffectiveFromDate, @EffectiveToDate, @TotalPeriodInMonth
			,@TotalLicensePrice, (@TotalLicensePrice * @VAT/100), @CurDate, @RequestingUserId, 'Bill for License', 'NEW'
			, @BillRemaining, @PlayerLicenseDtlId );
			
			-- get the Id of billPayment
			SELECT @PPNBillId = Id FROM @PPNBillIdOUTPUT;
			
			-- inserting into bill detail
			INSERT INTO [dbo].[PPNBillDtl]
			(PPNBillId, ItemName, Quantity, Rate, TotalMonth, TotalAmt)
			VALUES
			(@PPNBillId, 'PPNLicense',1, @BasePrice, @TotalPeriodInMonth, @TotalLicensePrice);
		END;
		
		
		/*INSERT INTO [dbo].[PlayerLicenseBill]
		(PlayerLicenseId, LicenseRate 
			,TotalMonth, EffectiveFromDate, EffectiveToDate, TotalLicensePrice
			, Remarks,BillState,PlayerLicenseDtlId)
		OUTPUT inserted.PlayerLicenseBillId INTO @PlayerLicenseBillIdOUTPUT
		VALUES
			(@PlayerLicenseId, @BasePrice
				,@TotalPeriodInMonth , @EffectiveFromDate, @EffectiveToDate, @TotalLicensePrice
				, 'Renew charges','NEW', @PlayerLicenseDtlId);		
		
		-- get the Id of OrgLicenseBill table
		SELECT @PlayerLicenseBillId = Id FROM @PlayerLicenseBillIdOUTPUT;
		*/
		SET @ReturnPrimaryID = @PlayerLicenseId;
		SET @ReturnDtlID = @PlayerLicenseDtlId;
		SET @ReturnBillID = @PPNBillId;
		SET @MsgType = 'OK'
		SET @MsgText = 'Transaction Successful'
	END;
		/*ELSE IF (@ActionType = 'UPDATE')
		BEGIN
			UPDATE
				[dbo].[OrgLicense]
			SET
				LicenseTypeId = @LicenseTypeId
				,LicenseSubTypeId = @LicenseSubTypeId
				,IsEnterPrise = @IsEnterPrise
				,OrganizationId	= @Organization
				,UpdatedDate =  @CurDate
			WHERE
				OrgLicenseId = @OrgLicenseId;
				
			UPDATE
				[dbo].[OrgLicenseDtl]
			SET
				NumberOfTeams = @NumberOfTeams
				,NumberOfPlayerLicense = @NumberOfPlayerLicense
				,TotalPeriodInMonth = @TotalPeriodInMonth
				,LicensePrice = @LicensePrice
				,EffectiveFromDate = @EffectiveFromDate
				,EffectiveToDate = @EffectiveToDate
				,Remarks = @Remarks
				,PaidDate = @PaidDate
				,IsUsedAsTrial = @IsUsedAsTrial
				,UpdatedDate = @UpdatedDate
			WHERE
				OrgLicenseDtlId = @OrgLicenseDtlId;				
				
			SET @ReturnPrimaryID = @OrgLicenseId;
			SET @MsgType = 'OK'
			SET @MsgText = 'Transaction Successful'
		
		END;*/
	ELSE IF @ActionType = 'RENEW'
	BEGIN
		INSERT INTO [dbo].[PlayerLicenseDtl]
		(
			PlayerLicenseId
			,LicensePrice
			,EffectiveFromDate
			,EffectiveToDate
			,TotalPeriodInMonth
			,Remarks
			,IsUsedAsTrial
			,PaidDate
			,CreatedDate
			,CutOffDays
		)
		OUTPUT inserted.PlayerLicenseDtlId INTO @PlayerLicenseDtlIdOUTPUT
		VALUES
		(
			@PlayerLicenseId
			,@LicensePrice
			,@EffectiveFromDate
			,@EffectiveToDate
			,@TotalPeriodInMonth
			,@Remarks
			,@IsUsedAsTrial
			,@PaidDate
			,@CurDate
			,@CutOffDays
		);
		
		-- get the Id of OrgLicense detail table
		SELECT @PlayerLicenseDtlId = Id FROM @PlayerLicenseDtlIdOUTPUT;
		
		-- bill generate is true
		IF @GenerateBill = 1
		BEGIN
			
			--=============
			SELECT @LicenseTypeId = PL.LicenseTypeId
			FROM
				[dbo].[PlayerLicense] PL WITH (NOLOCK)
			WHERE
				PL.PlayerLicenseId = @PlayerLicenseId;
			--======= get the rate/charge of players on current date basis		
			SELECT
				@BasePrice = BasePrice 
			FROM 
				VWLicense
			WHERE
				LicenseTypeId = @LicenseTypeId;
			
			SET @TotalLicensePrice = @BasePrice * @TotalPeriodInMonth
			
			SET @BillRemaining = (@TotalLicensePrice + (@TotalLicensePrice * @VAT/100))	
		
			-- GENERATE THE BILL OF THE LICENSE
			INSERT INTO [dbo].[PPNBill]
			(BillFor, BillType, UserId, EffectiveFromDate, EffectiveToDate, TotalMonth
			,TotalAmount, VatAmount,BillDate, BillBy, Remarks, BillState, RemainingAmount, LicenseDtlId)
			OUTPUT inserted.PPNBillId INTO @PPNBillIdOUTPUT
			VALUES
			('PLAYER','PPNLICENSE',@UserId, @EffectiveFromDate, @EffectiveToDate, @TotalPeriodInMonth
			,@TotalLicensePrice, (@TotalLicensePrice * @VAT/100), @CurDate, @RequestingUserId, 'Bill for License', 'NEW'
			, @BillRemaining, @PlayerLicenseDtlId );
			
			-- get the Id of billPayment
			SELECT @PPNBillId = Id FROM @PPNBillIdOUTPUT;
			
			-- inserting into bill detail
			INSERT INTO [dbo].[PPNBillDtl]
			(PPNBillId, ItemName, Quantity, Rate, TotalMonth, TotalAmt)
			VALUES
			(@PPNBillId, 'PPNLicense',1, @BasePrice, @TotalPeriodInMonth, @TotalLicensePrice);
			
				
		END;
		/*ELSE
		BEGIN
			UPDATE 
				[dbo].[PlayerLicenseBill]
			SET 
				PlayerLicenseDtlId =  @PlayerLicenseDtlId
			WHERE
				PlayerLicenseBillId = @PlayerLicenseBillId
		END;*/
		
		SET @ReturnPrimaryID = @PlayerLicenseId;
		SET @ReturnDtlID = @PlayerLicenseDtlId;
		SET @ReturnBillID = @PPNBillId;
		SET @MsgType = 'OK'
		SET @MsgText = 'Transaction Successful'
	END;
	
	
END;
	