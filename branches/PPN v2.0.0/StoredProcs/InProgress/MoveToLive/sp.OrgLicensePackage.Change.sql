/* This procedure is change package of License in middle of License bill period
Created by:      Manoj Kumar Shrestha
Created Date:    17-Aug-2017
Desc:            get data from [dbo].[OrgLicense] , OrgLicenseDtl
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)
EXEC [dbo].[sp.OrgLicensePackage.Change]
	@OrgLicenseId		= 0
	,@PPNPackageIds			= '1,2,3'
	,@PackageAmount		= 0
	,@RequestingUserId		 = 3
	,@IsSystemUser  = 0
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

ALTER PROCEDURE [dbo].[sp.OrgLicensePackage.Change]
(
	@OrgLicenseId			INT = 0
	,@PPNPackageIds			VARCHAR(200) = ''
	,@PackageAmount			NUMERIC(12,2)= 0
	,@NumberOfPlayers		INT = 1
	,@RequestingUserId		INT = 0
	,@IsSystemUser  BIT = 0
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT	
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @OrgLicenseBillOUTPUT TABLE (Id INT);
	DECLARE @CurDateTime DATETIME = GETUTCDATE(), @BillFromDate DATETIME, @BillToDate DATETIME, @TotalPackageAmt NUMERIC(12,2)
		,@CurDate DATE = GETUTCDATE(), @LicenseRefNo INT, @OrganizationId INT, @PaymentFrequency VARCHAR(100),@IsTrial BIT
		,@PrevNumberOfPlayers INT, @AdditionalPlayer INT, @HasIntroductoryPlan BIT,@IntroductoryPlanCancelDate DATETIME, @LicenseTypeId INT
		,@MonthlyFeePerPlayer NUMERIC(12,2), @YearlyFeePerPlayer NUMERIC(12,2), @IntroductoryMonthlyFee NUMERIC(12,2)
		,@IntroductoryYearlyFee NUMERIC(12,2), @AdditionalPlayerAmt NUMERIC(12,2);

	DECLARE @OrgLicenseBillId INT
	
	
	SET @ReturnPrimaryID =  ''
	
	
	
	IF ISNULL(@OrgLicenseId,0) <> 0
	BEGIN
		SELECT @OrganizationId = OrganizationId, @PaymentFrequency = PaymentFrequency, @LicenseRefNo = LicenseRefNo
			,@PrevNumberOfPlayers = ISNULL(NumberOfPlayers,0)
			,@HasIntroductoryPlan = HasIntroductoryPlan, @IntroductoryPlanCancelDate = IntroductoryPlanCancelDate
			,@LicenseTypeId = LicenseTypeId
		FROM
			OrgLicense
		WHERE 
			OrgLicenseId = @OrgLicenseId;
	END;
	
	-- CALCULATE ONLY FOR PREMIUM LICENSE
	IF EXISTS (SELECT 1 FROM [dbo].[LicenseType] WHERE LicenseTypeid = @LicenseTypeId AND LookupName = 'premium')
	BEGIN
		SET @AdditionalPlayer = @NumberOfPlayers - @PrevNumberOfPlayers;
		
		IF SIGN(@AdditionalPlayer) = -1
			SET @AdditionalPlayer = 0
	END;
	
	--======  FOR Organization Admin and Regional Coach ========
	-- Checked Organization admin in parent organization also
	IF (([dbo].[Fn.IsOrgExecutive] (@RequestingUserId,@OrganizationId)) = 1 OR 
		([dbo].[Fn.AdminUserRole.check] (@RequestingUserId,@OrganizationId,'NAME')) = 'Org_Admin')
	   OR @IsSystemUser = 1
	BEGIN	
	
		-- SELECT Licese fees
		SELECT @MonthlyFeePerPlayer = MonthlyFeePerPlayer, @YearlyFeePerPlayer = YearlyFeePerPlayer
		FROM
			VWLicenseType 
		WHERE
			LicenseTypeId = @LicenseTypeId;
			
		SELECT @IntroductoryMonthlyFee = IntroductoryMonthlyFee , @IntroductoryYearlyFee = IntroductoryYearlyFee
		FROM
			VWIntroductoryLicenseFee 
		WHERE
			OrgLicenseId = @OrgLicenseId;	
		
		
		SELECT 
			P.Items as PPNPackageId, PPP.LookUpName, PPP.MonthlyFee, PPP.YearlyFee  
        INTO #Tmp_PPNPackage 
		FROM 
			[dbo].[SplitBy](@PPNPackageIds, ',') AS P
        INNER JOIN 
			PPNPackage AS PPP 
			ON P.items = PPP.PPNPackageId
        WHERE PPP.IsActive = 1;
								
		
			
		-- find the current date bill and its starting and end date
		SELECT @OrgLicenseBillId = OrgLicenseBillId, @BillFromDate = BillFromDate,@BillToDate = BillToDate, @IsTrial = IsTrial
		FROM
			OrgLicenseBill
		WHERE
			OrgLicenseId = @OrgLicenseId
			AND IsRegularBill = 1
			AND @CurDate BETWEEN BillFromDate AND BillToDate;
				
		-- GET THE ADDITIONAL FEATURE ONLY IN NEW TEMP TABLE =============
		SELECT  T.PPNPackageId, T.LookUpName, T.MonthlyFee, T.YearlyFee
		INTO #Tmp_NewPackage
		FROM
			#Tmp_PPNPackage T
		LEFT JOIN
			OrgLicensePackage OLP
			ON OLP.PPNPackageId = T.PPNPackageId
			AND OLP.OrgLicenseId = @OrgLicenseId
			AND OLP.IsActive = 1
		WHERE
			OLP.OrgLicensePackageId IS NULL
		
		-- get the Package Total Amount
		IF @PaymentFrequency = 'Monthly'
		BEGIN
			-- Introductory plan has flat charge for any number of players but for zero number of player we would not charge
			IF @HasIntroductoryPlan = 1 AND @CurDate <=  CAST(ISNULL(@IntroductoryPlanCancelDate,@CurDate) AS DATE)
			BEGIN
				IF ISNULL(@PrevNumberOfPlayers,0) = 0 AND ISNULL(@AdditionalPlayer,0) > 0
				BEGIN
					SET @AdditionalPlayerAmt = @IntroductoryMonthlyFee
				END;
				ELSE
				BEGIN
					SET @AdditionalPlayerAmt = 0
				END;
			END;
			ELSE -- calculate charge basis on the additional number of Players
			BEGIN
				IF ISNULL(@AdditionalPlayer,0) > 0
				BEGIN
					SET @AdditionalPlayerAmt = @MonthlyFeePerPlayer * @AdditionalPlayer;
				END;
				ELSE
					SET @AdditionalPlayerAmt = 0
			END;
			SET @TotalPackageAmt = @AdditionalPlayerAmt +ISNULL((SELECT SUM(MonthlyFee)
													FROM #Tmp_NewPackage),0);
		END
		ELSE
		BEGIN
			-- Introductory plan has flat charge for any number of players but for zero number of player we would not charge
			IF @HasIntroductoryPlan = 1 AND @CurDate <=  CAST(ISNULL(@IntroductoryPlanCancelDate,@CurDate) AS DATE)
			BEGIN
				IF ISNULL(@PrevNumberOfPlayers,0) = 0 AND ISNULL(@AdditionalPlayer,0) > 0
				BEGIN
					SET @AdditionalPlayerAmt = @IntroductoryYearlyFee
				END;
				ELSE
				BEGIN
					SET @AdditionalPlayerAmt = 0
				END;
			END;
			ELSE -- calculate charge basis on the additional number of Players
			BEGIN
				IF ISNULL(@AdditionalPlayer,0) > 0
				BEGIN
					SET @AdditionalPlayerAmt = @YearlyFeePerPlayer * @AdditionalPlayer;
				END;
				ELSE
					SET @AdditionalPlayerAmt = 0
			END;
			SET @TotalPackageAmt = @AdditionalPlayerAmt +ISNULL((SELECT SUM(YearlyFee)
													FROM #Tmp_NewPackage),0);
		END;
			
		BEGIN TRANSACTION LicenseUpdate
				
		BEGIN TRY										
			
			UPDATE OrgLicense SET NumberOfPlayers=@NumberOfPlayers, CancelledDate  = NULL WHERE OrgLicenseId=@OrgLicenseId ;	
			
			-- AMOUNT IS GREATER THAN ZERO GENERATE BILL
			IF ISNULL(@TotalPackageAmt,0) > 0
			BEGIN
							
				-- inserting the bill Detail, IF Licese is not in trial state
				IF ISNULL(@IsTrial,0) = 0
				BEGIN
				
					-- insert into OrgLicensePackage -- new selected PACKAGE
					INSERT INTO PackageChangePreserve
					(OrgLicenseId, OrgLicenseBillId, PPNPackageId, ChangeType)
					SELECT @OrgLicenseId, @OrgLicenseBillId, T.PPNPackageId, 'Packages'				
					FROM
						#Tmp_PPNPackage T;
					
					--insert into OrgLicensePackage -- NUMBER OF PLAYERS
					INSERT INTO PackageChangePreserve
					(OrgLicenseId, OrgLicenseBillId, NumberOfPlayers,ChangeType)
					VALUES
					(@OrgLicenseId, @OrgLicenseBillId,@NumberOfPlayers, 'NumberOfPlayers');
				
					--INSERTING INTO BILL TABLE
					INSERT INTO OrgLicenseBill
					(OrgLicenseId, BillFromDate, BillToDate, TotalAmount, IsTrial, CreatedDate,LicenseRefNo,IsRegularBill)
					OUTPUT inserted.OrgLicenseBillId INTO @OrgLicenseBillOUTPUT
					VALUES
					(@OrgLicenseId, @CurDate, @BillToDate, (CASE WHEN @IsTrial = 1 THEN 0 ELSE @TotalPackageAmt END), @IsTrial, @CurDateTime,@LicenseRefNo, 0);
					
					SELECT @OrgLicenseBillId = Id FROM  @OrgLicenseBillOUTPUT;
					
					-- inserging package price
					INSERT INTO OrgLicenseBillDtl
					(OrgLicenseBillId, BillFor, Quantity,TotalAmount)
					SELECT @OrgLicenseBillId, LookUpName, NULL, (CASE WHEN @PaymentFrequency = 'Monthly' THEN MonthlyFee ELSE YearlyFee END) 
					FROM #Tmp_NewPackage
					
					-- IF PLAYER IS ADDED
					IF ISNULL(@AdditionalPlayerAmt,0) > 0
					BEGIN
						INSERT INTO OrgLicenseBillDtl
						(OrgLicenseBillId, BillFor, Quantity,TotalAmount)
						VALUES
						(@OrgLicenseBillId, 'NumberOfPlayers', @AdditionalPlayer, @AdditionalPlayerAmt)
					END;
				END;
				ELSE -- if license is trial
				BEGIN
					-- UPDATE LICENSE INFO (BILL WILL NOT GENERATE SO WE DO NOT CHECK PAYMENT SUCCESS OR FAILURE )
					-- Inactivate THE UNCHECKED PACKAGE
					UPDATE
						OLP
					SET
						OLP.UpdatedDate = @CurDate
						,OLP.IsActive = 0
						,OLP.EffectiveDate = @BillToDate
					FROM
						OrgLicensePackage OLP
					LEFT JOIN
						#Tmp_PPNPackage T
						ON OLP.PPNPackageId = T.PPNPackageId
					WHERE 
						OLP.OrgLicenseId = @OrgLicenseId
						AND OLP.IsActive = 1
						AND T.PPNPackageId IS NULL;
						
					---Temp Fix--- Need to check--
					--UPDATE OrgLicense SET NumberOfPlayers=@NumberOfPlayers WHERE OrgLicenseId=@OrgLicenseId ;		
						
					-- insert into OrgLicensePackage
					INSERT INTO OrgLicensePackage
					(OrgLicenseId, PPNPackageId, CreatedDate, IsActive)
					SELECT @OrgLicenseId, T.PPNPackageId, @CurDate, 1				
					FROM
						#Tmp_PPNPackage T
					LEFT JOIN
						OrgLicensePackage OLP
						ON OLP.PPNPackageId = T.PPNPackageId
						AND OLP.OrgLicenseId = @OrgLicenseId
						AND OLP.IsActive = 1
					WHERE
						OLP.OrgLicensePackageId IS NULL	
				END;
			END;
					
			ELSE -- PACKAGE AMOUNT IS ZERO
			BEGIN
				-- UPDATE LICENSE INFO (BILL WILL NOT GENERATE SO WE DO NOT CHECK PAYMENT SUCCESS OR FAILURE )
				-- Inactivate THE UNCHECKED PACKAGE
				UPDATE
					OLP
				SET
					OLP.UpdatedDate = @CurDate
					,OLP.IsActive = 0
					,OLP.EffectiveDate = @BillToDate
				FROM
					OrgLicensePackage OLP
				LEFT JOIN
					#Tmp_PPNPackage T
					ON OLP.PPNPackageId = T.PPNPackageId
				WHERE 
					OLP.OrgLicenseId = @OrgLicenseId
					AND OLP.IsActive = 1
					AND T.PPNPackageId IS NULL;
					
				---Temp Fix--- Need to check--
				--UPDATE OrgLicense SET NumberOfPlayers=@NumberOfPlayers WHERE OrgLicenseId=@OrgLicenseId ;		
					
				-- insert into OrgLicensePackage
				INSERT INTO OrgLicensePackage
				(OrgLicenseId, PPNPackageId, CreatedDate, IsActive)
				SELECT @OrgLicenseId, T.PPNPackageId, @CurDate, 1				
				FROM
					#Tmp_PPNPackage T
				LEFT JOIN
					OrgLicensePackage OLP
					ON OLP.PPNPackageId = T.PPNPackageId
					AND OLP.OrgLicenseId = @OrgLicenseId
					AND OLP.IsActive = 1
				WHERE
					OLP.OrgLicensePackageId IS NULL	;
					
				SET @OrgLicenseBillId = ''
			END	
		END TRY
		BEGIN CATCH
			ROLLBACK TRANSACTION LicenseUpdate
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Error in License Update.'
			RETURN;
		END CATCH
				
		COMMIT TRANSACTION LicenseUpdate
		SET @ReturnPrimaryID = CAST( @OrgLicenseBillId AS VARCHAR(25))
		SET @MsgType='OK'
		SET @MsgText='Data edited successfully.'
		
	END;
	--- END OF Admin Role 
	ELSE
	BEGIN
		SET @ReturnPrimaryID = ''
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Unauthorized action.'
	END;
	
END;