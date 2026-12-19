

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	
/* 
Two cases in organization license change.
1-> Update Records only (UpdateOnly) 
2-> Update Records as well as Generate Bill (UpdateAndGenerate).
2.1 -> If a license is cancelled during valid period, and admin 
    generates bill, the cancellation is automatically removed.
*/

-- =============================================
ALTER PROCEDURE [dbo].[Lc.OrgLicense.Change]
(@ActionType               VARCHAR(25)=NULL,
 @OrgLicenseId                     INT=0,
 @LicenseTypeId                    INT=0,
 @OrganizationId                   INT=0,
 @NumberOfPlayers                  INT=1,
 @NumberOfPlayerLicense            INT=0,
 @IsPaymentusingPPN                BIT=1,
 @IsDirectDeposit                  BIT=1,
 @PaymentFrequency         VARCHAR(20)='monthly',
 @PPNPackageIds           VARCHAR(200)='',
 @IsTrial                          BIT=0,
 @LicenseAmount         NUMERIC(12, 2)=0,
 @RequestingUserId                 INT=0,
 @IsSystemUser                     BIT=0,
 @ChargePerPlayer				BIT = 0,
 @WithUnlimitedStorage			BIT = 0,
 @ReturnPrimaryID          VARCHAR(25)=NULL OUTPUT,
 @MsgType                  VARCHAR(10)=NULL OUTPUT,
 @MsgText                 VARCHAR(100)=NULL OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @tblOutput TABLE([BillId] INT)
	DECLARE @CurDate      DATETIME=GETUTCDATE(),
			@BillFromDate DATETIME,
			@BillToDate   DATETIME,@ActivePlayerCnt INT;
	SET @BillFromDate=@CurDate


	DECLARE @CurDateTime                  DATETIME=GETUTCDATE(),
			@PlayerPrice            NUMERIC(12, 2),
			@TotalLicensePrice      NUMERIC(12, 2),
			@MonthlyFeePerPlayer    NUMERIC(12, 2),
			@YearlyFeePerPlayer     NUMERIC(12, 2),
			@IntroductoryMonthlyFee NUMERIC(12, 2),
			@IntroductoryYearlyFee  NUMERIC(12, 2),
			@IsIntroductory                    BIT,
			@IntroductoryPrice      NUMERIC(12, 2),
			@PrevNumberOfPlayers               INT,
			@NextNumberOfPlayers               INT,
			@NewLicenseRefNo                   INT,
			@IntroductoryPlanCancelDate		 DATETIME,
			@LicenseTypeName           VARCHAR(25)
	
	-- generate bill for new license
	IF(@ActionType = '[UpdateAndGenerate]')
	BEGIN	
		IF(@LicenseAmount <= 0)
		BEGIN
			SET @ReturnPrimaryID='0'
			SET @MsgType='ERROR'
			SET @MsgText='Bill can not be genereated for zero amount.'
			RETURN
		END
	END

	SELECT @LicenseTypeName=[LookupName]
	FROM [LicenseType]
	WHERE [LicenseTypeId] = @LicenseTypeId

	SELECT [P].[Items] AS [PackageId],
		[PPP].[LookUpName],
		[PPP].[MonthlyFee],
		[PPP].[YearlyFee]
	INTO [#Tmp_PPNPackage]
	FROM [dbo].[SplitBy](@PPNPackageIds, ',') AS [P]
	INNER JOIN [PPNPackage] AS [PPP] ON [P].[items] = [PPP].[PPNPackageId]
	WHERE [PPP].[IsActive] = 1;

	IF @IsTrial = 1
	BEGIN
		SET @BillToDate=DATEADD([dd], 29, @BillFromDate);
		SET @LicenseAmount=0
	END
	ELSE
	BEGIN
		-- Calculate LicenseAmount
		IF NOT EXISTS
		(
			SELECT 1
			FROM [dbo].[LicenseType] WITH (NOLOCK)
			WHERE [LicenseTypeId] = @LicenseTypeId
				 AND [LookupName] = 'coachbasic'
		)
		BEGIN
		--==== HAS INTRODUCTORY OPTION 
		SELECT @IsIntroductory = HasIntroductoryPlan, @IntroductoryPlanCancelDate = IntroductoryPlanCancelDate
		FROM
			OrgLicense WITH (NOLOCK)
		WHERE
			OrgLicenseId = @OrgLicenseId;

		END;

		IF @IsIntroductory = 1 AND CAST(@CurDate AS DATE) <=  CAST(ISNULL(@IntroductoryPlanCancelDate,@Curdate) AS DATE)
		BEGIN
			SELECT @IntroductoryMonthlyFee = IntroductoryMonthlyFee , @IntroductoryYearlyFee = IntroductoryYearlyFee
			FROM
				VWIntroductoryLicenseFee 
			WHERE
				OrgLicenseId = @OrgLicenseId;
				
			IF ISNULL(@NumberOfPlayers, 0) = 0
			BEGIN
				SET @IntroductoryMonthlyFee=0
				SET @IntroductoryYearlyFee=0
			END;
				IF @PaymentFrequency = 'Monthly'
				BEGIN
					SET @IntroductoryPrice=@IntroductoryMonthlyFee
					SET @TotalLicensePrice=@IntroductoryPrice + ISNULL(
														  (
															 SELECT SUM([MonthlyFee])
															 FROM [#Tmp_PPNPackage]
														  ), 0);
				END;
				ELSE
				BEGIN
					SET @IntroductoryPrice=@IntroductoryYearlyFee;
					SET @TotalLicensePrice=@IntroductoryPrice + ISNULL(
														  (
															 SELECT SUM([YearlyFee])
															 FROM [#Tmp_PPNPackage]
														  ), 0);
				END;
		END;
		ELSE
		BEGIN
			IF NOT EXISTS (SELECT 1
						FROM [dbo].[LicenseType] WITH (NOLOCK)
						WHERE [LicenseTypeId] = @LicenseTypeId
							 AND [LookupName] = 'coachbasic')
			BEGIN
				SELECT @MonthlyFeePerPlayer = MonthlyFeePerPlayer, @YearlyFeePerPlayer = YearlyFeePerPlayer
				FROM
					VWLicenseType 
				WHERE
					LicenseTypeId = @LicenseTypeId;
			END;
							
			IF @PaymentFrequency = 'Monthly'
			BEGIN
				SET @PlayerPrice=@MonthlyFeePerPlayer * @NumberOfPlayers
				SET @TotalLicensePrice=@PlayerPrice + ISNULL(
												 (
													SELECT SUM([MonthlyFee])
													FROM [#Tmp_PPNPackage]
												 ), 0);
			END;
			ELSE
			BEGIN
				SET @PlayerPrice=@YearlyFeePerPlayer * @NumberOfPlayers;
				SET @TotalLicensePrice=@PlayerPrice + ISNULL(
												 (
													SELECT SUM([YearlyFee])
													FROM [#Tmp_PPNPackage]
												 ), 0);
			END;
		END;

		IF @PaymentFrequency = 'Monthly'
		BEGIN
			SET @BillToDate=DATEADD([DD], -1, DATEADD([MM], 1, @BillFromDate));
		END
		IF @PaymentFrequency = 'Yearly'
		BEGIN
			SET @BillToDate=DATEADD([DD], -1, DATEADD([YY], 1, @BillFromDate));
		END;

	END
	
	print @ActivePlayerCnt
	print 'ma'
	print @OrganizationId
	print  @CurDate
	--- ActivePlayer Count
	IF @ChargePerPlayer = 1 
	BEGIN
		SELECT @ActivePlayerCnt = COUNT(*)
		FROM
			[dbo].[VWOrgUserlatestStatus] OUS WITH (NOLOCK)
		INNER JOIN
			[dbo].[ContractStatus] CS WITH (NOLOCK)
			ON OUS.UserStatusId = CS.StatusId
		INNER JOIN
			UserInfo UI
			ON UI.UserId = OUS.UserId
		INNER JOIN
			dbo.EditionCategory EC
			ON UI.EditionCategoryId = EC.EditionCategoryId
		WHERE
			OUS.OrganizationId = @OrganizationId
			AND EC.ShortName ='PL'
			AND @CurDate BETWEEN OUS.EffectiveDate AND ISNULL(OUS.EffectiveToDate,@CurDateTime)
			AND CS.LookupName = 'activeuserstatus';
	END;

	

	BEGIN TRANSACTION [OrgLicenseUpdate]
	BEGIN TRY
		BEGIN

			DELETE FROM [OrgLicensePackage]
			WHERE [OrgLicenseId] = @OrgLicenseId
			INSERT INTO [OrgLicensePackage]
			([OrgLicenseId],
			[PPNPackageId],
			[CreatedDate],
			[IsActive])
				SELECT @OrgLicenseId,
					[PackageId],
					@CurDate,
					1
				FROM [#Tmp_PPNPackage];
			
			-- create log
			INSERT INTO [OrgLicenseLog]
				([OrganizationId],
				[LicenseTypeId],
				[IsEnterPrise],
				[CreatedDate],
				[UpdatedDate],
				[NumberOfPlayers],
				[IsPaymentUsingPPN],
				[IsDirectDeposit],
				[PaymentFrequency],
				[IsActive],
				[InactivatedDate],
				[HasIntroductoryPlan],
				[HasLifeTimeIntroductoryPlan],
				[IntroductoryPlanCancelDate],
				[EnterpriseLicensePrice],
				[LicenseRefNo],
				[OrgLicenseId],
				[CancelledDate]
				,CreatedBy
				,UpdatedBy
				,CancelledBy
				,ChargePerPlayer
				,WithUnlimitedStorage)
			SELECT [OrganizationId],
				[LicenseTypeId],
				[IsEnterPrise],
				[CreatedDate],
				[UpdatedDate],
				[NumberOfPlayers],
				[IsPaymentUsingPPN],
				[IsDirectDeposit],
				[PaymentFrequency],
				[IsActive],
				[InactivatedDate],
				[HasIntroductoryPlan],
				[HasLifeTimeIntroductoryPlan],
				[IntroductoryPlanCancelDate],
				[EnterpriseLicensePrice],
				[LicenseRefNo],
				[OrgLicenseId],
				[CancelledDate]
				,CreatedBy
				,UpdatedBy
				,CancelledBy
				,ChargePerPlayer
				,WithUnlimitedStorage
			FROM [OrgLicense]
			WHERE [OrganizationId] = @OrganizationId
			
			-- update License
			UPDATE [OrgLicense]
			SET
				[LicenseTypeId]=@LicenseTypeId,
				[UpdatedDate]=@CurDate,
				[NumberOfPlayers]=@NumberOfPlayers,
				[NumberOfPlayerLicense]=@NumberOfPlayerLicense,
				[IsPaymentusingPPN]=@IsPaymentusingPPN,
				[PaymentFrequency]= (CASE WHEN ISNULL(@PaymentFrequency,'') = '' THEN PaymentFrequency ELSE @PaymentFrequency END) ,
				[EnterpriseLicensePrice]=@LicenseAmount,
				IsEnterPrise = (CASE WHEN @LicenseTypeName = 'enterprise' THEN 1  ELSE 0 END),
				[LicenseRefNo]=ISNULL([LicenseRefNo], 0) + 1,
				[InactivatedDate]=CASE
								WHEN @ActionType = 'UpdateAndGenerate'
								THEN NULL
								ELSE [InactivatedDate]
								END,
				[CancelledDate]=CASE
								WHEN @ActionType = 'UpdateAndGenerate'
								THEN NULL
								ELSE [CancelledDate]
								END
				,UpdatedBy = @RequestingUserId
				,CancelledBy = CASE
								WHEN @ActionType = 'UpdateAndGenerate'
								THEN NULL
								ELSE CancelledBy
								END
				,ChargePerPlayer = @ChargePerPlayer
				,WithUnlimitedStorage = @WithUnlimitedStorage
			WHERE [OrganizationId] = @OrganizationId
				AND [OrgLicenseId] = @OrgLicenseId

			SET @ReturnPrimaryId=@OrgLicenseId
print @ActivePlayerCnt
			BEGIN
				

				IF @ActionType = 'UpdateAndGenerate'
				BEGIN
					INSERT INTO [OrgLicenseBill]
					([OrgLicenseId],
					[BillFromDate],
					[BillToDate],
					[TotalAmount],
					[CreatedDate],
					[LicenseRefNo],
					[IsRegularBill])
					OUTPUT [inserted].[OrgLicenseBillId]
						INTO @tblOutput([BillId])
					SELECT @OrgLicenseId,
						@BillFromDate,
						@BillToDate,
						CASE
						   WHEN @LicenseTypeName = 'enterprise' THEN
						   (CASE WHEN @ChargePerPlayer = 1 THEN @ActivePlayerCnt * @LicenseAmount ELSE @LicenseAmount END)
						   ELSE @TotalLicensePrice
						   END, -- License Amount incase of Enterprise, otherwise calculatedAmount
						@CurDate,
						[LicenseRefNo],
						1
					FROM [OrgLicense]
					WHERE [OrganizationId] = @OrganizationId;

					SET @ReturnPrimaryId=
					(
						SELECT [BillId]
						FROM @tblOutput
					)
				
				   INSERT INTO [OrgLicenseBillDtl]
				   ([OrgLicenseBillId],
					[BillFor],
					[TotalAmount])
					SELECT @ReturnPrimaryID,
						  [TP].[LookupName],
						  CASE
							 WHEN @PaymentFrequency = 'Monthly'
							 THEN [TP].[MonthlyFee]
							 ELSE [TP].[YearlyFee]
							 END
					FROM [#Tmp_PPNPackage] AS [TP]
					
					IF @LicenseTypeName = 'enterprise'
					BEGIN		
						INSERT INTO [dbo].[OrgLicenseBillDtl]
						(OrgLicenseBillId, BillFor, Quantity)
						VALUES
						(@ReturnPrimaryID, 'Number Of Players', @ActivePlayerCnt)
						,(@ReturnPrimaryID, 'Number Of Player License', @NumberOfPlayerLicense);
						
					END;
					ELSE
					BEGIN
						IF @IsIntroductory = 1 AND CAST(@CurDate AS DATE) <=  CAST(ISNULL(@IntroductoryPlanCancelDate,@Curdate) AS DATE)
						BEGIN
							INSERT INTO [dbo].[OrgLicenseBillDtl]
							(OrgLicenseBillId, BillFor, Quantity, TotalAmount)
							VALUES
							(@ReturnPrimaryID, 'Introductory Price', NULL, @IntroductoryPrice);
						END;
						ELSE
						BEGIN		
							INSERT INTO [dbo].[OrgLicenseBillDtl]
							(OrgLicenseBillId, BillFor, Quantity, TotalAmount)
							VALUES
							(@ReturnPrimaryID, 'NumberOfPlayers', @ActivePlayerCnt, @PlayerPrice);
						END;
						
					END;

				END
			END
			COMMIT TRANSACTION [OrgLicenseUpdate]
			-- insert PPNPackages
			SET @MsgType='OK'
			SET @MsgText='License changed successfully.'
		END
	END TRY
	BEGIN CATCH
		ROLLBACK TRANSACTION [OrgLicenseUpdate]
		SET @ReturnPrimaryID='0'
		SET @MsgType='ERROR'
		SET @MsgText='License unable to update.'
	END CATCH
END

