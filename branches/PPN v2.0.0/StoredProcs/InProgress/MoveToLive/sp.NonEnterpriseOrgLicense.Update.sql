
 
/* This procedure is used to tie First Time license for organization AND RENEW
Created by:      Manoj Kumar Shrestha
Created Date:    07-Jul-2016
Desc:            get data from [dbo].[OrgLicense] , OrgLicenseDtl
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)
EXEC [dbo].[sp.NonEnterpriseOrgLicense.Update]
	@ActionType 		= 'ADD'
	,@OrgLicenseId		= 0
	,@LicenseTypeId			 = 7
	,@OrganizationId		 = 477
	,@NumberOfPlayers 		= 5
	,@IsPaymentusingPPN		 = null
	,@IsDirectDeposit		 = 1
	,@PaymentFrequency		= 'monthly'
	,@PPNPackageIds			= '2'
	,@IsTrial				 = 0
	,@LicenseAmount		= 0
	,@RequestingUserId		 = 3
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

ALTER PROCEDURE [dbo].[sp.NonEnterpriseOrgLicense.Update]
(@ActionType           VARCHAR(10)
 ,  --- ADD, RENEW
 @OrgLicenseId                 INT=0,
 @LicenseTypeId                INT=0,
 @OrganizationId               INT=0,
 @NumberOfPlayers              INT=1,
 @NumberOfTeamLicense		   INT=0,
 @IsTeamLicense				   BIT=0,
 @IsPaymentusingPPN            BIT=1,
 @IsDirectDeposit              BIT=1,
 @PaymentFrequency     VARCHAR(20)='monthly',
 @PPNPackageIds       VARCHAR(200)='',
 @IsTrial                      BIT=1,
 @LicenseAmount     NUMERIC(12, 2)=0,
 @RequestingUserId             INT=0,
 @IsSystemUser                 BIT=0,
 @ReturnPrimaryID      VARCHAR(25)=NULL OUTPUT,
 @MsgType              VARCHAR(10)=NULL OUTPUT,
 @MsgText             VARCHAR(100)=NULL OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @OrgLicenseIdOUTPUT TABLE([Id] INT);
	DECLARE @TeamLicenseDetailIdOUTPUT TABLE([Id] INT);
	DECLARE @OrgLicenseBillOUTPUT TABLE([Id] INT);
	DECLARE @CurDateTime                  DATETIME=GETUTCDATE(),
			@BillFromDate                 DATETIME,
			@BillToDate                   DATETIME,
			@BillTrialFromDate            DATETIME,
			@BillTrailToDate              DATETIME,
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
			@CurDate                          DATE=GETUTCDATE(),
			@NewLicenseRefNo                   INT,
			@IntroductoryPlanCancelDate	   DATETIME,
			@LicenseRefNo                      INT;

	DECLARE @OrgLicenseBillId INT, @TeamLicenseDetailId INT = NULL

	SET @ReturnPrimaryID=''

	IF @ActionType <> 'ADD'
		AND NOT EXISTS	(SELECT 1
						FROM [dbo].[OrgLicense]
						WHERE [OrgLicenseId] = @OrgLicenseId)
	BEGIN
		SET @MsgType='ERROR'
		SET @MsgText='Record does not exist.'
		RETURN;
	END;
	
	

	IF ISNULL(@OrganizationId, 0) = 0
		AND ISNULL(@OrgLicenseId, 0) <> 0
	BEGIN
		SELECT @OrganizationId=[OrganizationId]
		FROM [OrgLicense]
		WHERE [OrgLicenseId] = @OrgLicenseId;
	END;
	
	--======  FOR Organization Admin and Regional Coach ========
	-- Checked Organization admin in parent organization also
	IF(([dbo].[Fn.IsOrgExecutive](@RequestingUserId, @OrganizationId)) = 1
		OR ([dbo].[Fn.AdminUserRole.check](@RequestingUserId, @OrganizationId, 'NAME')) = 'Org_Admin')
		OR @IsSystemUser = 1
	BEGIN

		SELECT [PPNPackageId]=[items],
			[LookUpName]=[P].[LookUpName],
			[MonthlyFee]=[P].[MonthlyFee],
			[YearlyFee]=[P].[YearlyFee]
		INTO [#Tmp_PPNPackage]
		FROM 
			[dbo].[SplitBy](@PPNPackageIds, ',') AS [T]
		INNER JOIN 
			[PPNPackage] AS [P] 
			ON [P].[PPNPackageId] = [T].[items];
			
	--**************		
		--======  License Price
		-- IN Update case get the License Price from License Purchased date for Introductory
		IF @ActionType = 'UPDATE'
		BEGIN
			IF @LicenseTypeId <> (SELECT LicenseTypeId FROM  OrgLicense WITH (NOLOCK)
									WHERE
										OrgLicenseId = @OrgLicenseId)
			BEGIN
				SELECT @IsIntroductory = [IsIntroductory]
				FROM 
					[LicenseType] WITH (NOLOCK)
				WHERE 
					[LicenseTypeId] = @LicenseTypeId;
			END;
			ELSE
			BEGIN
				SELECT @IsIntroductory = HasIntroductoryPlan, @IntroductoryPlanCancelDate = IntroductoryPlanCancelDate
				FROM
					OrgLicense WITH (NOLOCK)
				WHERE
					OrgLicenseId = @OrgLicenseId
			END;
				
			IF @IsIntroductory = 1 AND @CurDate <=  CAST(ISNULL(@IntroductoryPlanCancelDate,@Curdate) AS DATE)
			BEGIN
				SELECT @IntroductoryMonthlyFee = IntroductoryMonthlyFee , @IntroductoryYearlyFee = IntroductoryYearlyFee,
					@MonthlyFeePerPlayer=[MonthlyFeePerPlayer],
						@YearlyFeePerPlayer=[YearlyFeePerPlayer]
				FROM
					VWIntroductoryLicenseFee 
				WHERE
					OrgLicenseId = @OrgLicenseId;
			END;
			ELSE
			BEGIN
				SELECT @MonthlyFeePerPlayer = MonthlyFeePerPlayer, @YearlyFeePerPlayer = YearlyFeePerPlayer
				FROM
					VWLicenseType 
				WHERE
					LicenseTypeId = @LicenseTypeId;
			END;
				
		END;
		ELSE IF @ActionType = 'ADD'
		BEGIN
			--- get latest License fee
			--==== HAS INTRODUCTORY OPTION
			SELECT @IsIntroductory = [IsIntroductory]
			FROM 
				[LicenseType] WITH (NOLOCK)
			WHERE 
				[LicenseTypeId] = @LicenseTypeId;

			-- SELECT Licese fees
			SELECT @MonthlyFeePerPlayer=[MonthlyFeePerPlayer],
					@YearlyFeePerPlayer=[YearlyFeePerPlayer],
					@IntroductoryMonthlyFee=[IntroductoryMonthlyFee],
					@IntroductoryYearlyFee=[IntroductoryYearlyFee]
			FROM 
				[VWLicenseType]
			WHERE 
				[LicenseTypeId] = @LicenseTypeId;	
		
		END;
		
		-- for basic we do not charge licese fee
		IF EXISTS(SELECT 1
							FROM [dbo].[LicenseType] WITH (NOLOCK)
							WHERE [LicenseTypeId] = @LicenseTypeId
									AND [LookupName] = 'coachbasic')
		BEGIN
			--==== HAS INTRODUCTORY OPTION
			SET @IsIntroductory = 0;

			-- SELECT Licese fees
			SET @MonthlyFeePerPlayer=0
			SET @YearlyFeePerPlayer= 0 
			SET @IntroductoryMonthlyFee= 0 
			SET	@IntroductoryYearlyFee=0
			
		END;
--************
		IF @ActionType <> 'DELETE'
		BEGIN
		
			IF EXISTS (SELECT 1 FROM OrgPaymentSettingByPPN
						WHERE
							OrganizationId = @OrganizationId)
			BEGIN
				UPDATE
					OrgPaymentSettingByPPN
				SET
					EnableEventFee = @IsPaymentUsingPPN
				WHERE 
					OrganizationId = @OrganizationId;
			END;
			ELSE
			BEGIN
				INSERT INTO OrgPaymentSettingByPPN
				(OrganizationId, EnableEventFee, CreatedDate)
				VALUES
				(@OrganizationId, @IsPaymentUsingPPN, @CurDateTime)
			END;

	/*
	-- If license is not Basic
******		IF NOT EXISTS(SELECT 1
						FROM [dbo].[LicenseType] WITH (NOLOCK)
						WHERE [LicenseTypeId] = @LicenseTypeId
								AND [LookupName] = 'coachbasic')
		BEGIN
			--==== HAS INTRODUCTORY OPTION
			SELECT @IsIntroductory = [IsIntroductory]
			FROM 
				[LicenseType] WITH (NOLOCK)
			WHERE 
				[LicenseTypeId] = @LicenseTypeId;

			-- SELECT Licese fees
			SELECT @MonthlyFeePerPlayer=[MonthlyFeePerPlayer],
					@YearlyFeePerPlayer=[YearlyFeePerPlayer],
					@IntroductoryMonthlyFee=[IntroductoryMonthlyFee],
					@IntroductoryYearlyFee=[IntroductoryYearlyFee]
			FROM 
				[VWLicenseType]
			WHERE 
				[LicenseTypeId] = @LicenseTypeId;
		END;
	*/	
	
	--SET @TotalPrice = ISNULL(@PlayerPrice,0) * ISNULL(@NumberOfPlayers,0);
	--=====
							--ALTER TABLE [#Tmp_PPNPackage]
							--ADD [LookUpName]    VARCHAR(60),
						   --[MonthlyFee] NUMERIC(12, 2),
						   --[YearlyFee]  NUMERIC(12, 2);

					--    BEGIN TRY
					--	   UPDATE [T]
					--	   SET
					--		  [T].[LookUpName]=[P].[LookUpName],
					--		  [T].[MonthlyFee]=[P].[MonthlyFee],
					--		  [T].[YearlyFee]=[P].[YearlyFee]
					--	   FROM [#Tmp_PPNPackage] [T]
					--	   INNER JOIN [PPNPackage] [P] ON [P].[PPNPackageId] = [T].[PPNPackageId];
					--END TRY
					--    BEGIN CATCH
					--	   SET @MsgType='ERROR'
					--	   SET @MsgText=ERROR_MESSAGE();
					--	   RETURN;
					--END CATCH

		IF @ActionType = 'ADD'
		BEGIN
			--PRINT 'INSIDE ADD'

			SET @NewLicenseRefNo=ISNULL(
								(
								   SELECT MAX([LicenseRefNo]) + 1
								   FROM [OrgLicense]
								   WHERE [OrganizationId] = @OrganizationId
								), 1);

			-- IF trial License already exists and want to upgrade  
			IF EXISTS
			(
				SELECT 1
				FROM [VWOrgLicenseWithLastBill] AS [OLB]
				WHERE [OLB].[organizationId] = @OrganizationId
					AND [OLB].[IsTrial] = 1
					AND @Curdate BETWEEN [OLB].[BillFromDate] AND [OLB].[BillToDate]
			)
			BEGIN
				UPDATE [OL]
				SET
					[OL].[InactivatedDate]=@CurDateTime,
					[OL].[IsActive]=0,
					[OL].[CancelledDate]=@CurDateTime
					,OL.CancelledBy = @RequestingUserId
				FROM 
					[OrgLicense] [OL]
				INNER JOIN 
					[VWOrgLicenseWithLastBill] [OLB] 
					ON [OL].[OrgLicenseId] = [OLB].[OrgLicenseId]
				WHERE 
					[OLB].[organizationId] = @OrganizationId
					AND [OLB].[IsTrial] = 1
					AND ISNULL([OL].[InactivatedDate], @CurDateTime) >= @CurDateTime
					AND @Curdate BETWEEN [OLB].[BillFromDate] AND [OLB].[BillToDate]
			END;
			ELSE -- NO TRIAL LICENSE
			BEGIN
			-- check if License is already exists
				IF EXISTS
				(
					SELECT 1
					FROM [dbo].[OrgLicense] AS [O]
					WHERE [O].[OrganizationId] = @OrganizationId
						AND [O].[LicenseTypeId] = @LicenseTypeId
						AND ISNULL([InactivatedDate], @CurDateTime) >= @CurDateTime
						--AND (CancelledDate IS NULL OR CancelledDate > @CurDateTime)
				)
				BEGIN
					SET @ReturnPrimaryId=
					(
						SELECT TOP 1 [OrgLicenseId]
						FROM [dbo].[OrgLicense] AS [O]
						WHERE [O].[OrganizationId] = @OrganizationId
							AND ISNULL([InactivatedDate], @CurDateTime) >= @CurDateTime
					);
					SET @MsgType='ERROR'
					SET @MsgText='Already have active License'
					RETURN;
				END;
				ELSE
				BEGIN
					IF EXISTS(SELECT 1
								FROM [dbo].[OrgLicense] AS [O]
								WHERE [O].[OrganizationId] = @OrganizationId
									AND [O].[LicenseTypeId] <> @LicenseTypeId
									AND ISNULL([InactivatedDate], @CurDateTime) >= @CurDateTime	)
					BEGIN
						UPDATE [OrgLicense]
						SET
							[InactivatedDate]=@CurDateTime,
							[IsActive]=0,
							[CancelledDate]=@CurDateTime
							,CancelledBy = @RequestingUserId
						WHERE [OrganizationId] = @OrganizationId

					END;
				END
			END;
	
	-- CALCULATE ACCORDING TO INTRODUCTORY PRICE 
			IF @IsIntroductory = 1 AND ISNULL(@IsTeamLicense,0) =0
			BEGIN
				-- IF LICENSE IS INTRODUCTORY AND Number of player is zero just charge the amount for the package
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
			ELSE IF @IsTeamLicense = 1
			BEGIN
				
				IF @PaymentFrequency = 'Monthly'
					BEGIN
					
					SET @PlayerPrice = 0
					SET @TotalLicensePrice= @NumberOfTeamLicense * (SELECT MonthlyBasePriceTeamLicense FROM LicenseTypeDtl WITH (NOLOCK) WHERE LicenseTypeId=@LicenseTypeId)
						
					END;
					ELSE
					BEGIN
					SET @PlayerPrice = 0;
					SET @TotalLicensePrice= @NumberOfTeamLicense * (SELECT YearlyBasePriceTeamLicense FROM LicenseTypeDtl WITH (NOLOCK) WHERE LicenseTypeId=@LicenseTypeId)

					END;
			END
			ELSE
			BEGIN
				IF @PaymentFrequency = 'Monthly'
					BEGIN
					
					SET @PlayerPrice = @MonthlyFeePerPlayer * @NumberOfPlayers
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
			END

--SET @TotalPrice = @TotalPrice + (SELECT SUM(CASE WHEN @PaymentFrequency = 'Monthly' THEN MonthlyFee ELSE YearlyFee END)
--								FROM #Tmp_PPNPackage);
/*IF @TotalPrice  <> @LicenseAmount
BEGIN
SET @MsgType = 'ERROR'
SET @MsgText = 'License Amount is incorrect.'
RETURN;
END;*/

		SET @LicenseAmount=@TotalLicensePrice
		
		

		SET @BillFromDate=@CurDate;
-- IF USER CHOOSE TO USE TRAIL VERSION FIRST
		IF @IsTrial = 1
			BEGIN
			SET @BillToDate=DATEADD([dd], 29, @BillFromDate);
			END;
			ELSE -- License is activated
			BEGIN
				IF @PaymentFrequency = 'Monthly'
					BEGIN
					SET @BillToDate=DATEADD([DD], -1, DATEADD([MM], 1, @BillFromDate));
					END;

				IF @PaymentFrequency = 'Yearly'
					BEGIN
					SET @BillToDate=DATEADD([DD], -1, DATEADD([YY], 1, @BillFromDate));
					END;
			END;

		BEGIN TRANSACTION [LicenseAdd]

		BEGIN TRY
-- check if License is already exists
			IF EXISTS
			(
				SELECT 1
				FROM [dbo].[OrgLicense] AS [O]
				WHERE [O].[organizationId] = @OrganizationId
			)
				BEGIN
-- if exists keep log of the old organization License
					INSERT INTO [dbo].[OrgLicenseLog]
					([OrgLicenseId],
					[OrganizationId],
					[LicenseTypeId],
					[CreatedDate],
					[UpdatedDate],
					[NumberOfPlayers],
					--[IsPaymentUsingPPN],
					[IsDirectDeposit],
					[PaymentFrequency],
					[IsActive],
					[InactivatedDate],
					[HasIntroductoryPlan],
					[HasLifeTimeIntroductoryPlan],
					[IsTrialUsed],
					[NumberOfPlayerLicense],
					[IsEnterprise],
					[EnterpriseLicensePrice],
					[LicenseRefNo],
					[cancelledDate]
					,CreatedBy
					,UpdatedBy
					,CancelledBy)
						SELECT [OrgLicenseId],
							[OrganizationId],
							[LicenseTypeId],
							[CreatedDate],
							[UpdatedDate],
							[NumberOfPlayers],
							--[IsPaymentUsingPPN],
							[IsDirectDeposit],
							[PaymentFrequency],
							[IsActive],
							@CurDate,
							[HasIntroductoryPlan],
							[HasLifeTimeIntroductoryPlan],
							[IsTrialUsed],
							[NumberOfPlayerLicense],
							[IsEnterprise],
							[EnterpriseLicensePrice],
							[LicenseRefNo],
							[CancelledDate]
							,CreatedBy
							,UpdatedBy
							,CancelledBy
						FROM [dbo].[OrgLicense] AS [O]
						WHERE [O].[OrganizationId] = @OrganizationId
	
	-- UPDATE THE LICENSE FROM INFORMATION PROVIDED
									    UPDATE [OrgLicense]
									    SET
										   [LicenseTypeId]=@LicenseTypeId,
										   [NumberOfPlayers]=@NumberOfPlayers,
										  -- [IsPaymentUsingPPN]=@IsPaymentUsingPPN,
										   [IsDirectDeposit]=@IsDirectDeposit,
										   [PaymentFrequency] = (CASE WHEN ISNULL(@PaymentFrequency,'') = '' THEN PaymentFrequency ELSE @PaymentFrequency END),
										   HasIntroductoryPlan = (CASE
																	WHEN @IsIntroductory = 1
																	THEN 1
																	ELSE 0
																	END),
										   [IsTrialUsed]=(CASE
														  WHEN @IsTrial = 1
														  THEN 1
														  ELSE 0
														  END),
										   [UpdatedDate]=@CurDate,
										   [LicenseRefNo]=@NewLicenseRefNo,
										   [IsActive]=1,
										   [InactivatedDate]=NULL,
										   [CancelledDate]=NULL
										   ,UpdatedBy = @RequestingUserId
										   ,CancelledBy = NULL
									    WHERE [OrganizationId] = @OrganizationId;

									    SELECT @OrgLicenseId=[OrgLicenseId]
									    FROM [OrgLicense]
									    WHERE [OrganizationId] = @OrganizationId;
									END;
									ELSE
									BEGIN
										
									    INSERT INTO [dbo].[OrgLicense]
									    ([LicenseTypeId],
										[OrganizationId],
										[NumberOfPlayers],
										[IsTeamLicense],
										--[IsPaymentUsingPPN],
										[IsDirectDeposit],
										[PaymentFrequency],
										[CreatedDate],
										[IsActive],
										[HasIntroductoryPlan],
										[IsTrialUsed],
										[LicenseRefNo]
										,CreatedBy)
									    OUTPUT [inserted].[OrgLicenseId]
											 INTO @OrgLicenseIdOUTPUT
									    VALUES
									    (@LicenseTypeId,
										@OrganizationId,
										@NumberOfPlayers,
										@IsTeamLicense,
										--@IsPaymentUsingPPN,
										@IsDirectDeposit,
										@PaymentFrequency,
										@CurDateTime,
										1,
										(CASE
											WHEN @IsIntroductory = 1
											THEN 1
											ELSE 0
											END),
										(CASE
											WHEN @IsTrial = 1
											THEN 1
											ELSE 0
											END),
										@NewLicenseRefNo
										,@RequestingUserId
									    );

										IF @IsTeamLicense  = 1
										BEGIN
											DECLARE @NewlyAddedOrgLicenseId INT;
											SELECT @NewlyAddedOrgLicenseId=[Id] FROM @OrgLicenseIdOUTPUT;

											INSERT INTO TeamLicenseDetails (AssignedToUserId, OrgLicenseId, NumberOfTeamLicense, CreatedBy, CreatedDate, IsActive)
												OUTPUT [inserted].[TeamLicenseDetailId]
												INTO @TeamLicenseDetailIdOUTPUT
											VALUES (@RequestingUserId, @NewlyAddedOrgLicenseId, @NumberOfTeamLicense, @RequestingUserId, @CurDateTime, 1)

											 SELECT @TeamLicenseDetailId=[Id] FROM @TeamLicenseDetailIdOUTPUT;

											 -- Update the table TeamLicenseDetailsLog for tracking changes
											INSERT INTO TeamLicenseDetailsLog (TeamLicenseDetailId ,AssignedToUserId, OrgLicenseId, PreviousNumberOfTeamLicense, NewNumberOfTeamLicense,
											UpdatedDate, UpdatedBy, IsActive, Action)
											VALUES (@TeamLicenseDetailId, @RequestingUserId, @NewlyAddedOrgLicenseId, 0, @NumberOfTeamLicense, @CurDateTime, @RequestingUserId, 1, 'Initial Org Setup')
										END

									END;

-- get the Id of OrgLicense table
								 SELECT @OrgLicenseId=[Id]
								 FROM @OrgLicenseIdOUTPUT;
						   END TRY
							  BEGIN CATCH
								 ROLLBACK TRANSACTION [LicenseAdd]
								 SET @MsgType='ERROR'
								 SET @MsgText='Error in inserting OrgLicense table.'
								 INSERT INTO [ErrorLog]
								 ([errorNumber],
								  [errorMessage],
								  [ErrorProc],
								  [ErrorLine],
								  [ErrorManual],
								  [ErrorDate],
								  [ErrorwhenusedBy])
								 VALUES
								 (ERROR_NUMBER(),
								  ERROR_MESSAGE(),
								  'sp.OrgLicense.update',
								  ERROR_LINE(),
								  'OrgLicense Insert error',
								  GETUTCDATE(),
								  @RequestingUserId
								 )
								 RETURN;
						   END CATCH

-- If license is not Basic
							  IF NOT EXISTS
							  (
								 SELECT 1
								 FROM [dbo].[LicenseType] WITH (NOLOCK)
								 WHERE [LicenseTypeId] = @LicenseTypeId
									  AND [LookupName] = 'coachbasic'
							  )
								 BEGIN
									BEGIN TRY
-- DELETE IF ANY PREVIOUS RECORD EXISTS
									    DELETE [OLP]
									    FROM [OrgLicensePackage] [OLP]
									    INNER JOIN [OrgLicense] [OL] ON [OL].[OrgLicenseId] = [OLP].[OrgLicenseId]
									    WHERE [OL].[OrganizationId] = @OrganizationId;

--=== IF ADDITIONAL PACKAGE SELECTED					
									    INSERT INTO [OrgLicensePackage]
									    ([OrgLicenseId],
										[PPNPackageId],
										[CreatedDate],
										[IsActive])
											 SELECT @OrgLicenseId,
												   [PPNPackageId],
												   @CurDate,
												   1
											 FROM [#Tmp_PPNPackage];

--====== GENERATE BILL OF LICENSE 			
--INSERTING INTO BILL TABLE
PRINT 'MAN1' print @LicenseAmount
									    INSERT INTO [OrgLicenseBill]
									    ([OrgLicenseId],
										[BillFromDate],
										[BillToDate],
										[TotalAmount],
										[IsTrial],
										[CreatedDate],
										[IsTeamLicenseBill],
										[TeamLicenseDetailId],
										[LicenseRefNo],
										[IsRegularBill])
									    OUTPUT [inserted].[OrgLicenseBillId]
											 INTO @OrgLicenseBillOUTPUT
									    VALUES
									    (@OrgLicenseId,
										@BillFromDate,
										@BillToDate,
										(CASE
											WHEN @IsTrial = 1
											THEN 0
											ELSE @LicenseAmount
											END),
										@IsTrial,
										@CurDateTime,
										(CASE
											WHEN @IsTeamLicense = 1
											THEN 1
											ELSE 0 END),
										@TeamLicenseDetailId,
										@NewLicenseRefNo,
										1
									    );

									    SELECT @OrgLicenseBillId=[Id]
									    FROM @OrgLicenseBillOUTPUT;
								 END TRY
									BEGIN CATCH
									    ROLLBACK TRANSACTION [LicenseAdd]
									    SET @MsgType='ERROR'
									    SET @MsgText='Error in License add.'
									    RETURN;
								 END CATCH

-- inserting the bill Detail
									IF ISNULL(@IsTrial, 0) = 0
									    BEGIN
										   IF @IsIntroductory = 1
											 AND ISNULL(@NumberOfPlayers, 0) > 0 AND ISNULL(@IsTeamLicense,0) = 0
											  BEGIN
												 BEGIN TRY
--SELECT @OrgLicenseBillId AS OrgLicenseBillId, @IntroductoryPrice AS IntroductoryPrice
													INSERT INTO [dbo].[OrgLicenseBillDtl]
													([OrgLicenseBillId],
													 [BillFor],
													 [Quantity],
													 [TotalAmount])
													VALUES
													(@OrgLicenseBillId,
													(
													    SELECT [LicenseTypeName]
													    FROM [LicenseType]
													    WHERE [LicenseTypeId] = @LicenseTypeId
													)+' (Introductory)',
													 NULL,
													 @IntroductoryPrice
													);
											  END TRY
												 BEGIN CATCH
													PRINT 'M3'
													ROLLBACK TRANSACTION [LicenseAdd]
													SET @MsgType='ERROR'
													SET @MsgText='Error in inserting OrgLicenseBillDtl table.'
													INSERT INTO [ErrorLog]
													([errorNumber],
													 [errorMessage],
													 [ErrorProc],
													 [ErrorLine],
													 [ErrorManual],
													 [ErrorDate],
													 [ErrorwhenusedBy])
													VALUES
													(ERROR_NUMBER(),
													 ERROR_MESSAGE(),
													 'sp.OrgLicense.update',
													 ERROR_LINE(),
													 'OrgLicenseBillDtl Insert error',
													 GETUTCDATE(),
													 @RequestingUserId
													)
													RETURN;
											  END CATCH
											  END;
											  ELSE IF @IsIntroductory = 0 AND ISNULL(@IsTeamLicense,0) = 0
											  BEGIN
												 IF @IsIntroductory <> 1
													BEGIN
-- Number of Players Price	-- For team license, we don't need to insert NumberOfPlayers price so no need to calculate
													    INSERT INTO [OrgLicenseBillDtl]
													    ([OrgLicenseBillId],
														[BillFor],
														[Quantity],
														[TotalAmount])
													    VALUES
													    (@OrgLicenseBillId,
														'NumberOfPlayers',
														@NumberOfPlayers,
														@PlayerPrice
													    );
													END;
											  END

										   PRINT 'INSERT INTO BILL DTL'
-- inserging package price				   
										   IF ISNULL(@IsTeamLicense,0) = 0
										   BEGIN
											   INSERT INTO [OrgLicenseBillDtl]
											   ([OrgLicenseBillId],
												[BillFor],
												[Quantity],
												[TotalAmount])
													SELECT @OrgLicenseBillId,
														  [LookUpName],
														  NULL,
														  (CASE
															  WHEN @PaymentFrequency = 'Monthly'
															  THEN [MonthlyFee]
															  ELSE [YearlyFee]
															  END)
													FROM [#Tmp_PPNPackage]playermembership
											END
									    END;
								 END;
				--================= LicenseRefno change for advance license bill
				UPDATE 
					OrgLicenseBill
				SET
					LicenseRefNo = @NewLicenseRefNo
				WHERE 
					OrgLicenseId = @OrgLicenseId
					AND IsAdvanceBill = 1
					AND CAST(BillFromDate AS DATE) > @CurDate
				--=================

/*ELSE
				BEGIN
					-- inserging package price
					INSERT INTO OrgLicenseBillDtl
					(OrgLicenseBillId, BillFor, Quantity,TotalAmount)
					SELECT @OrgLicenseBillId, LookUpName, NULL, 0 
					FROM #Tmp_PPNPackage
				END;*/

							  COMMIT TRANSACTION [LicenseAdd]
							  SET @ReturnPrimaryID=CAST(@OrgLicenseId AS VARCHAR(25))
							  SET @MsgType='OK'
							  SET @MsgText='Data added successfully.'
						   END;
						   ELSE
						   BEGIN
							  IF @ActionType = 'UPDATE'
								AND -- If license is not Basic
								NOT EXISTS
							  (
								 SELECT 1
								 FROM [dbo].[LicenseType] WITH (NOLOCK)
								 WHERE [LicenseTypeId] = @LicenseTypeId
									  AND [LookupName] = 'coachbasic'
							  )
								 BEGIN

-- find the current date bill and its starting and end date
-- SINCE WE GENERATE BILL IN PRIOR 7 DAYS, SO IF WE ADD FEATURE PRIOR TO 8 DAYS OF PERIOD END DATE, BILL IS GENERATED FOR NEXT PERIOD 
									SELECT @OrgLicenseBillId=[OrgLicenseBillId],
										  @BillFromDate=[BillFromDate],
										  @BillToDate=[BillToDate],
										  @IsTrial=[IsTrial]
									FROM [OrgLicenseBill]
									WHERE [OrgLicenseId] = @OrgLicenseId
										 AND @CurDate BETWEEN DATEADD([DD], -8, [BillFromDate]) AND DATEADD([DD], -8, [BillToDate])

-- FIND OUT PREVIOUS NumberOfPlayers
									SELECT @PrevNumberOfPlayers=[NumberOfPlayers],
										  @LicenseRefNo=[LicenseRefNo]
									FROM [OrgLicense]
									WHERE [OrgLicenseId] = @OrgLicenseId;

-- MIDDLE OF THE PERIOD IF NUMBER OF PLAYER IS INCREASED, THEN CHARGE TO BE TAKEN FOR THE ADDED NUMBERS
									IF @NumberOfPlayers > @PrevNumberOfPlayers
									    BEGIN
										   SET @NextNumberOfPlayers=ISNULL(@NumberOfPlayers, 0) - ISNULL(@PrevNumberOfPlayers, 0)
									    END;
									    ELSE
									    BEGIN
										   SET @NextNumberOfPlayers=0
									    END

-- GET THE ADDITIONAL FEATURE
									SELECT [T].[PPNPackageId],
										  [T].[LookUpName],
										  [T].[MonthlyFee],
										  [T].[YearlyFee]
									INTO [#Tmp_NewPackage]
									FROM [#Tmp_PPNPackage] AS [T]
									LEFT JOIN [OrgLicensePackage] AS [OLP] ON [OLP].[PPNPackageId] = [T].[PPNPackageId]
																	  AND [OLP].[OrgLicenseId] = @OrgLicenseId
									WHERE [OLP].[OrgLicensePackageId] IS NULL

-- CALCULATE ACCORDING TO INTRODUCTORY PRICE 
									IF @IsIntroductory = 1
									    BEGIN
-- PREVIOUS PALYER IS ZERO, NOW ADDED PLAYER THEN TAKE INTRODUCTORY PRICE
										   IF ISNULL(@PrevNumberOfPlayers, 0) = 0
											 AND @NextNumberOfPlayers > 0
											  BEGIN
												 IF @PaymentFrequency = 'Monthly'
													BEGIN
													    SET @IntroductoryPrice=@IntroductoryMonthlyFee
													    SET @TotalLicensePrice=@IntroductoryPrice + ISNULL(
																							    (
																								   SELECT SUM([MonthlyFee])
																								   FROM [#Tmp_NewPackage]
																							    ), 0);
													END;
													ELSE
													BEGIN
													    SET @IntroductoryPrice=@IntroductoryYearlyFee;
													    SET @TotalLicensePrice=@IntroductoryPrice + ISNULL(
																							    (
																								   SELECT SUM([YearlyFee])
																								   FROM [#Tmp_NewPackage]
																							    ), 0);
													END;
											  END;
											  ELSE -- IF PREV PLAYER IS GR3ATER THAN ZERO AND LICENSE IS INTRODUCTORY CHANGE ON PLAYER NUMBER WILL NOT CHARGE ON BILL
											  BEGIN
												 IF @PaymentFrequency = 'Monthly'
													BEGIN
													    SET @TotalLicensePrice=ISNULL(
																			   (
																				  SELECT SUM([MonthlyFee])
																				  FROM [#Tmp_NewPackage]
																			   ), 0);
													END;
													ELSE
													BEGIN
													    SET @TotalLicensePrice=ISNULL(
																			   (
																				  SELECT SUM([YearlyFee])
																				  FROM [#Tmp_NewPackage]
																			   ), 0);
													END;
											  END;
									    END
										ELSE IF @IsTeamLicense = 1
										BEGIN
				
											IF @PaymentFrequency = 'Monthly'
												BEGIN
					
												SET @PlayerPrice = 0
												SET @TotalLicensePrice= @NumberOfTeamLicense * (SELECT MonthlyBasePriceTeamLicense FROM LicenseTypeDtl WITH (NOLOCK) WHERE LicenseTypeId=@LicenseTypeId)
						
												END;
												ELSE
												BEGIN
												SET @PlayerPrice = 0;
												SET @TotalLicensePrice= @NumberOfTeamLicense * (SELECT YearlyBasePriceTeamLicense FROM LicenseTypeDtl WITH (NOLOCK) WHERE LicenseTypeId=@LicenseTypeId)

												END;
										END
									    ELSE
									    BEGIN
										   IF @PaymentFrequency = 'Monthly'
											  BEGIN
												 SET @PlayerPrice=@MonthlyFeePerPlayer * @NextNumberOfPlayers
												 SET @TotalLicensePrice=@PlayerPrice + ISNULL(
																					(
																					    SELECT SUM([MonthlyFee])
																					    FROM [#Tmp_NewPackage]
																					), 0);
											  END;
											  ELSE
											  BEGIN
												 SET @PlayerPrice=@YearlyFeePerPlayer * @NextNumberOfPlayers;
												 SET @TotalLicensePrice=@PlayerPrice + ISNULL(
																					(
																					    SELECT SUM([YearlyFee])
																					    FROM [#Tmp_NewPackage]
																					), 0);
											  END;
									    END;

									BEGIN TRANSACTION [LicenseUpdate]

									BEGIN TRY
-- update Orglicense
									    UPDATE [OrgLicense]
									    SET
										   [NumberOfPlayers]=@NumberOfPlayers,
										  -- [IsPaymentUsingPPN]=@IsPaymentUsingPPN,
										   [IsDirectDeposit]=@IsDirectDeposit,
										   [PaymentFrequency]=(CASE WHEN ISNULL(@PaymentFrequency,'') = '' THEN PaymentFrequency ELSE @PaymentFrequency END),
										   [UpdatedDate]=@CurDateTime
										   ,UpdatedBy = @RequestingUserId
									    WHERE [OrgLicenseId] = @OrgLicenseId;

-- Inactivate THE UNCHECKED PACKAGE
									    UPDATE [OLP]
									    SET
										   [OLP].[UpdatedDate]=@CurDate,
										   [OLP].[IsActive]=0,
										   [OLP].[EffectiveDate]=@BillToDate
									    FROM [OrgLicensePackage] [OLP]
									    LEFT JOIN [#Tmp_PPNPackage] [T] ON [OLP].[PPNPackageId] = [T].[PPNPackageId]
									    WHERE [OLP].[OrgLicenseId] = @OrgLicenseId
											AND [OLP].[IsActive] = 1
											AND [T].[PPNPackageId] IS NULL;

-- insert into OrgLicensePackage
									    INSERT INTO [OrgLicensePackage]
									    ([OrgLicenseId],
										[PPNPackageId],
										[CreatedDate],
										[IsActive])
											 SELECT @OrgLicenseId,
												   [T].[PPNPackageId],
												   @CurDate,
												   1
											 FROM [#Tmp_PPNPackage] AS [T]
											 LEFT JOIN [OrgLicensePackage] AS [OLP] ON [OLP].[PPNPackageId] = [T].[PPNPackageId]
																			   AND [OLP].[OrgLicenseId] = @OrgLicenseId
																			   AND [OLP].[IsActive] = 1
											 WHERE [OLP].[OrgLicensePackageId] IS NULL

									    IF ISNULL(@OrgLicenseBillId, 0) > 0
										   BEGIN
--INSERTING INTO BILL TABLE
											  INSERT INTO [OrgLicenseBill]
											  ([OrgLicenseId],
											   [BillFromDate],
											   [BillToDate],
											   [TotalAmount],
											   [IsTrial],
											   [CreatedDate],
											   [RefOrgLicenseBillId],
											   [LicenseRefNo],
											   [IsRegularBill])
											  OUTPUT [inserted].[OrgLicenseBillId]
												    INTO @OrgLicenseBillOUTPUT
											  VALUES
											  (@OrgLicenseId,
											   @BillFromDate,
											   @BillToDate,
											   (CASE
												   WHEN @IsTrial = 1
												   THEN 0
												   ELSE @TotalLicensePrice
												   END),
											   @IsTrial,
											   @CurDateTime,
											   @OrgLicenseBillId,
											   @LicenseRefNo,
											   1
											  );

											  SELECT @OrgLicenseBillId=[Id]
											  FROM @OrgLicenseBillOUTPUT;

-- inserting the bill Detail
											  IF ISNULL(@IsTrial, 0) = 0
												 BEGIN

													IF @IsIntroductory = 1
													   AND ISNULL(@IntroductoryPrice, 0) > 0
													    BEGIN
														   INSERT INTO [dob].[OrgLicenseBillDtl]
														   ([OrgLicenseBillId],
														    [BillFor],
														    [Quantity],
														    [TotalAmount])
														   VALUES
														   (@OrgLicenseBillId,
														   (
															  SELECT [LicenseTypeName]
															  FROM [LicenseType]
															  WHERE [LicenseTypeId] = @LicenseTypeId
														   )+' (Introductory)',
														    NULL,
														    @IntroductoryPrice
														   );
													    END;
													    ELSE
													    BEGIN
														   IF @IsIntroductory = 0
															 AND ISNULL(@PlayerPrice, 0) > 0
															  BEGIN
-- Number of Players Price
																 INSERT INTO [OrgLicenseBillDtl]
																 ([OrgLicenseBillId],
																  [BillFor],
																  [Quantity],
																  [TotalAmount])
																 VALUES
																 (@OrgLicenseBillId,
																  'NumberOfPlayers',
																  @NextNumberOfPlayers,
																  @PlayerPrice
																 );
															  END;
													    END

-- inserging package price							
												IF ISNULL(@IsTeamLicense,0) = 0
												  BEGIN
														INSERT INTO [OrgLicenseBillDtl]
														([OrgLicenseBillId],
														 [BillFor],
														 [Quantity],
														 [TotalAmount])
															  SELECT @OrgLicenseBillId,
																	[LookUpName],
																	NULL,
																	(CASE
																		WHEN @PaymentFrequency = 'Monthly'
																		THEN [MonthlyFee]
																		ELSE [YearlyFee]
																		END)
															  FROM [#Tmp_NewPackage]
													END
												 END;
										   END;

/*
					-- IF Payment Is Done
					IF EXISTS (SELECT 1 FROM OrgLicensePaymentDtl OLPD
								INNER JOIN	OrgLicenseBill OLB
								ON OLB.OrgLicenseBillId = OLPD.OrgLicenseBillId
								WHERE 
									OLB.OrgLicenseId = @OrgLicenseId)
					BEGIN
						-- CHANGE ONLY ON OrgLicense and OrgLicensePackage table
						
						--=== first delete the package and insert all the selected package
						DELETE FROM 
							OrgLicensePackage
						WHERE
							OrgLicenseId = @OrgLicenseId;
						
						-- insert into OrgLicensePackage
						INSERT INTO OrgLicensePackage
						(OrgLicenseId, PPNPackageId, CreatedDate)
						SELECT @OrgLicenseId, PPNPackageId, @CurDate				
						FROM
							#Tmp_PPNPackage
						
						-- update Orglicense
						UPDATE
							OrgLicense
						SET
							NumberOfPlayers = @NumberOfPlayers
							,IsPaymentUsingPPN = @IsPaymentUsingPPN
							,IsDirectDeposit = @IsDirectDeposit
							,PaymentFrequency = @PaymentFrequency
							,UpdatedDate = @CurDate
						WHERE
							OrgLicenseId = @OrgLicenseId;					
					
					END;
					ELSE -- NO Payment Case
					BEGIN
						-- delete all detail info
						-- delete bill detail
						DELETE OLB 
						FROM 
							OrgLicenseBillDtl OLB
						INNER JOIN 
							OrgLicenseBill OB
							ON OB.OrgLicenseBillId = OLB.OrgLicenseBillId
						WHERE
							OB.OrgLicenseId = @OrgLicenseId;
						
						-- delete License bill
						DELETE FROM OrgLicenseBill
						WHERE
							OrgLicenseId = @OrgLicenseId;
						
						--delete the package
						DELETE FROM OrgLicensePackage
						WHERE
							OrgLicenseId = @OrgLicenseId;
							
						-- udpate OrgLicense
						UPDATE
							OrgLicense
						SET
							NumberOfPlayers = @NumberOfPlayers
							,IsPaymentUsingPPN = @IsPaymentUsingPPN
							,IsDirectDeposit = @IsDirectDeposit
							,PaymentFrequency = @PaymentFrequency
							,UpdatedDate = @CurDate
							,HasIntroductoryPlan = (CASE WHEN @IsIntroductory = 1 THEN 1 ELSE 0 END)
							,IsTrialUsed = (CASE WHEN @IsTrial = 1 THEN 1 ELSE 0 END)
						WHERE
							OrgLicenseId = @OrgLicenseId;
							
						-- insert into OrgLicensePackage
						INSERT INTO OrgLicensePackage
						(OrgLicenseId, PPNPackageId, CreatedDate)
						SELECT @OrgLicenseId, PPNPackageId, @CurDate				
						FROM
							#Tmp_PPNPackage
								
						--====== GENERATE BILL OF LICENSE 			
						
						--INSERTING INTO BILL TABLE
						INSERT INTO OrgLicenseBill
						(OrgLicenseId, BillFromDate, BillToDate, TotalAmount, IsTrial, CreatedDate)
						OUTPUT inserted.OrgLicenseBillId INTO @OrgLicenseBillOUTPUT
						VALUES
						(@OrgLicenseId, @BillFromDate, @BillToDate, (CASE WHEN @IsTrial = 1 THEN 0 ELSE @LicenseAmount END), @IsTrial, @CurDate);
						
						SELECT @OrgLicenseBillId = Id FROM  @OrgLicenseBillOUTPUT;
						
						-- inserting the bill Detail
						IF ISNULL(@IsTrial,0) = 0
						BEGIN
						
							IF @IsIntroductory = 1
							BEGIN
								INSERT INTO [dob].[OrgLicenseBillDtl]
								(OrgLicenseBillId, BillFor, Quantity, TotalAmount)
								VALUES
								(@OrgLicenseBillId, 'Introductory Price', NULL, @IntroductoryPrice);
							END;
							ELSE
							BEGIN
								-- Number of Players Price
								INSERT INTO OrgLicenseBillDtl
								(OrgLicenseBillId, BillFor, Quantity,TotalAmount)
								VALUES
								(@OrgLicenseBillId,'NumberOfPlayers',@NumberOfPlayers, @PlayerPrice );
							END;
							
							-- inserging package price
							INSERT INTO OrgLicenseBillDtl
							(OrgLicenseBillId, BillFor, Quantity,TotalAmount)
							SELECT @OrgLicenseBillId, LookUpName, NULL, (CASE WHEN @PaymentFrequency = 'Monthly' THEN MonthlyFee ELSE YearlyFee END) 
							FROM #Tmp_PPNPackage
						END;
					END;*/

								 END TRY
									BEGIN CATCH
									    ROLLBACK TRANSACTION [LicenseUpdate]
									    SET @MsgType='ERROR'
									    SET @MsgText='Error in License Update.'
									    RETURN;
								 END CATCH

									COMMIT TRANSACTION [LicenseUpdate]
									SET @ReturnPrimaryID=CAST(@OrgLicenseId AS VARCHAR(25))
									SET @MsgType='OK'
									SET @MsgText='Data edited successfully.'
								 END;
						   END
					END;
					ELSE -- DELETE CASE
					BEGIN

					    IF EXISTS
					    (
						   SELECT 1
						   FROM [OrgLicensePaymentDtl] AS [OLPD]
						   INNER JOIN [OrgLicenseBill] AS [OLB] ON [OLB].[OrgLicenseBillId] = [OLPD].[OrgLicenseBillId]
						   WHERE [OLB].[OrgLicenseId] = @OrgLicenseId
					    )
						   BEGIN
							  SET @MsgType='ERROR'
							  SET @MsgText='Payment for the OrgLicense found, not allowed to delete.'
							  RETURN;
						   END;
						   ELSE
						   BEGIN
							  BEGIN TRANSACTION [LicenseDelete];
							  BEGIN TRY
-- delete all detail info
-- delete bill detail
								 DELETE [OLB]
								 FROM [OrgLicenseBillDtl] [OLB]
								 INNER JOIN [OrgLicenseBill] [OB] ON [OB].[OrgLicenseBillId] = [OLB].[OrgLicenseBillId]
								 WHERE [OB].[OrgLicenseId] = @OrgLicenseId;

-- delete License bill
								 DELETE FROM [OrgLicenseBill]
								 WHERE [OrgLicenseId] = @OrgLicenseId;

--delete the package
								 DELETE FROM [OrgLicensePackage]
								 WHERE [OrgLicenseId] = @OrgLicenseId;

-- DELETE THE Orglicense
								 DELETE FROM [OrgLicense]
								 WHERE [OrgLicenseId] = @OrgLicenseId;
						   END TRY
							  BEGIN CATCH
								 ROLLBACK TRANSACTION [LicenseDelete]
								 SET @MsgType='ERROR'
								 SET @MsgText='Error in License Delete.'
								 RETURN;
						   END CATCH

							  COMMIT TRANSACTION [LicenseDelete]
							  SET @ReturnPrimaryID=CAST(@OrgLicenseId AS VARCHAR(25))
							  SET @MsgType='OK'
							  SET @MsgText='Data Deleted successfully.'
						   END;

					END;

			  END;
--- END OF Admin Role 
			  ELSE
			  BEGIN
				 SET @ReturnPrimaryID=''
				 SET @MsgType='ERROR'
				 SET @MsgText='Unauthorized action.'
			  END;

	    END;