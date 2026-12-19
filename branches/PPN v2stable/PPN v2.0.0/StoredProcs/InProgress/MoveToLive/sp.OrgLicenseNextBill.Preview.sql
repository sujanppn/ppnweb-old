
/* This procedure is to get preview of next period bill
Created by:      Manoj Kumar Shrestha
Created Date:    21-Aug-2017
Desc:            get data from [dbo].[OrgLicense] , OrgLicenseDtl
Test: 



DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)
EXEC [dbo].[sp.OrgLicenseNextBill.Preview]
	@OrgLicenseId		= 407
	,@PPNPackageIds			= '1,2,3'
	,@RequestingUserId		 = 3,
	@NumberOfPlayers=10
	,@IsSystemUser  = 1
	,@MsgType	=	@MsgType OUTPUT
	,@MsgText	=	@MsgText OUTPUT	

SELECT @MsgType, @MsgText

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.OrgLicenseNextBill.Preview]
(
	@OrgLicenseId			INT = 0
	,@PPNPackageIds			VARCHAR(200) = ''
	,@NumberOfPlayers		INT = 1
	,@RequestingUserId		INT = 0
	,@IsSystemUser  BIT = 0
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
		,@PrevNumberOfPlayers INT;

    DECLARE @HasIntroductoryPlan BIT,@IntroductoryPlanCancelDate DATETIME, @LicenseTypeId INT, @AdditionalPlayer INT, @MonthlyFeePerPlayer NUMERIC(12,2)
	   ,@YearlyFeePerPlayer NUMERIC(12,2), @IntroductoryMonthlyFee NUMERIC(12,2), @NextBillFromDate DATETIME, @NextBillToDate DATETIME
	   ,@IntroductoryYearlyFee NUMERIC(12,2),@IntroductoryPrice NUMERIC(12,2),@IsIntroductory BIT, @TotalLicensePrice NUMERIC(12,2)
	   , @PlayerAmount NUMERIC(12,2)
	   
	DECLARE @CurTotalPrice NUMERIC(12,2), @CurIntroductoryPrice NUMERIC(12,2), @CurPlayerAmount NUMERIC(12,2)

	DECLARE @OrgLicenseBillId INT
	
	

	
	SELECT @OrganizationId = OrganizationId, @PaymentFrequency = PaymentFrequency, @LicenseRefNo = LicenseRefNo
		,@PrevNumberOfPlayers = ISNULL(NumberOfPlayers,0)
		,@HasIntroductoryPlan = HasIntroductoryPlan, @IntroductoryPlanCancelDate = IntroductoryPlanCancelDate
		,@LicenseTypeId = LicenseTypeId
	FROM
		OrgLicense
	WHERE 
		OrgLicenseId = @OrgLicenseId;
		
	SET @AdditionalPlayer = @NumberOfPlayers - @PrevNumberOfPlayers;
	
	IF SIGN(@AdditionalPlayer) = -1
		SET @AdditionalPlayer = 0
		
	--======  FOR Organization Admin and Regional Coach ========
	-- Checked Organization admin in parent organization also
	IF (([dbo].[Fn.IsOrgExecutive] (@RequestingUserId,@OrganizationId)) = 1 OR 
		([dbo].[Fn.AdminUserRole.check] (@RequestingUserId,@OrganizationId,'NAME')) = 'Org_Admin')
	   OR @IsSystemUser = 1
	BEGIN	
		
		SELECT 
			P.Items as PPNPackageId, PPP.LookUpName, PPP.PackageName, PPP.MonthlyFee, PPP.YearlyFee  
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
			
		/*SELECT @MonthlyFeePerPlayer = MonthlyFeePerPlayer, @YearlyFeePerPlayer = YearlyFeePerPlayer
			,@IntroductoryMonthlyFee = IntroductoryMonthlyFee , @IntroductoryYearlyFee = IntroductoryYearlyFee
			, @IsIntroductory = IsIntroductory
		FROM
			VWLicenseType 
		WHERE
			LicenseTypeId = @LicenseTypeId;*/
			
		--************ CURRENT BILL TOTAL AMOUNT CALCULATION **********	
		
		-- GET THE ADDITIONAL FEATURE ONLY IN NEW TEMP TABLE =============
		SELECT  T.PPNPackageId, T.LookUpName, T.MonthlyFee, T.YearlyFee
		INTO #Tmp_NewPackage
		FROM
			#Tmp_PPNPackage T
		LEFT JOIN
			OrgLicensePackage OLP
			ON OLP.PPNPackageId = T.PPNPackageId
			AND OLP.OrgLicenseId = @OrgLicenseId
			AND OLP.IsActive=1
		WHERE
			OLP.OrgLicensePackageId IS NULL;
--select * from #Tmp_PPNPackage	
		-- For Introductory License (license price is fixed)
		IF @HasIntroductoryPlan = 1 AND @CurDate <=  CAST(ISNULL(@IntroductoryPlanCancelDate,@CurDate) AS DATE)
		BEGIN
		print 'man1'
			SELECT @IntroductoryMonthlyFee = IntroductoryMonthlyFee , @IntroductoryYearlyFee = IntroductoryYearlyFee
			FROM
				VWIntroductoryLicenseFee 
			WHERE
				OrgLicenseId = @OrgLicenseId;
				
			IF @PaymentFrequency = 'Monthly'
			BEGIN
				IF ISNULL(@PrevNumberOfPlayers,0) = 0 AND ISNULL(@AdditionalPlayer,0) > 0 
				BEGIN
					SET @CurIntroductoryPrice = @IntroductoryMonthlyFee
				END;
				ELSE
				BEGIN
					SET @CurIntroductoryPrice = 0
				END;
				SET @CurTotalPrice = @CurIntroductoryPrice + 
							ISNULL((SELECT SUM(MonthlyFee)
							FROM
								#Tmp_NewPackage),0);
			END;
			ELSE
			BEGIN
				IF ISNULL(@PrevNumberOfPlayers,0) = 0 AND ISNULL(@AdditionalPlayer,0) > 0
				BEGIN
					SET @CurIntroductoryPrice = @IntroductoryYearlyFee
				END;
				ELSE
				BEGIN
					SET @CurIntroductoryPrice = 0
				END;
				
				SET @CurTotalPrice = @CurIntroductoryPrice + 
							ISNULL((SELECT SUM(YearlyFee)
							FROM
								#Tmp_NewPackage),0);
			END;
		END;
		ELSE
		BEGIN
			SELECT @MonthlyFeePerPlayer = MonthlyFeePerPlayer, @YearlyFeePerPlayer = YearlyFeePerPlayer
			FROM
				VWLicenseType 
			WHERE
				LicenseTypeId = @LicenseTypeId;
					
			IF @PaymentFrequency = 'Monthly'
			BEGIN
				IF ISNULL(@AdditionalPlayer,0) > 0
				BEGIN
					SET @CurPlayerAmount = @AdditionalPlayer * @MonthlyFeePerPlayer;	
				END;
				ELSE
					SET @CurPlayerAmount = 0
					
				SET @CurTotalPrice = @CurPlayerAmount + 
							ISNULL((SELECT SUM(MonthlyFee)
							FROM
								#Tmp_PPNPackage),0);
			END;
			ELSE
			BEGIN
				IF ISNULL(@AdditionalPlayer,0) > 0
				BEGIN
					SET @CurPlayerAmount = @AdditionalPlayer * @YearlyFeePerPlayer;	
				END;
				ELSE
					SET @CurPlayerAmount = 0
				
				SET @CurTotalPrice = @CurPlayerAmount + 
							ISNULL((SELECT SUM(YearlyFee)
							FROM
								#Tmp_PPNPackage),0);
			END;
			
			
		END;
		
		--SELECT ISNULL(@CurTotalPrice,0) AS TotalPrice
		
		--************ CURRENT BILL TOTAL AMOUNT CALCULATION ****END******	
		----************* Next bill Calculation ***********
		SET @NextBillFromDate = DATEADD(DD,1,@BillToDate);
		SET @NextBillToDate = DATEADD(MM,1,@BillToDate);
		-- For Introductory License (license price is fixed)
		
		--select @NextBillFromDate, @IntroductoryPlanCancelDate
		IF @HasIntroductoryPlan = 1 AND CAST(@NextBillFromDate AS DATE) <=  CAST(ISNULL(@IntroductoryPlanCancelDate,@NextBillFromDate) AS DATE)
		BEGIN
			print 'man2'
			SELECT @IntroductoryMonthlyFee = IntroductoryMonthlyFee , @IntroductoryYearlyFee = IntroductoryYearlyFee
			FROM
				VWIntroductoryLicenseFee 
			WHERE
				OrgLicenseId = @OrgLicenseId;
				
				
			IF @PaymentFrequency = 'Monthly'
			BEGIN
				IF ISNULL(@NumberOfPlayers,0) > 0 
				BEGIN
					SET @IntroductoryPrice = @IntroductoryMonthlyFee
				END
				ELSE
				BEGIN
					SET @IntroductoryPrice = 0
				END;
				SET @TotalLicensePrice = @IntroductoryPrice + 
							ISNULL((SELECT SUM(MonthlyFee)
							FROM
								#Tmp_PPNPackage),0);
			
			

			END;
			ELSE
			BEGIN
				IF ISNULL(@NumberOfPlayers,0) > 0 
				BEGIN
					SET @IntroductoryPrice = @IntroductoryYearlyFee
				END;
				ELSE
				BEGIN
					SET @IntroductoryPrice = 0
				END;
				
				SET @TotalLicensePrice = @IntroductoryPrice + 
							ISNULL((SELECT SUM(YearlyFee)
							FROM
								#Tmp_PPNPackage),0);
			END;
		END;
		ELSE
		BEGIN
			print 'man3'
			SELECT @MonthlyFeePerPlayer = MonthlyFeePerPlayer, @YearlyFeePerPlayer = YearlyFeePerPlayer
			FROM
				VWLicenseType 
			WHERE
				LicenseTypeId = @LicenseTypeId;
				
			IF @PaymentFrequency = 'Monthly'
			BEGIN
				SET @PlayerAmount = @NumberOfPlayers * @MonthlyFeePerPlayer;	
				SET @TotalLicensePrice = @PlayerAmount + 
							ISNULL((SELECT SUM(MonthlyFee)
							FROM
								#Tmp_PPNPackage),0);
			END;
			ELSE
			BEGIN
				SET @PlayerAmount = @NumberOfPlayers * @YearlyFeePerPlayer;
				SET @TotalLicensePrice = @PlayerAmount + 
							ISNULL((SELECT SUM(YearlyFee)
							FROM
								#Tmp_PPNPackage),0);
			END;
		END;
		
		--======== preview bill selecting
		SELECT @NextBillFromDate AS NextBillFromDate, @NextBillToDate AS NextBillToDate
			,@NumberOfPlayers AS NextBillNumberOfPlayers, @TotalLicensePrice AS NextBillTotalLicensePrice
			, '[' + ISNULL(STUFF((SELECT ', '
			+ '{"Id":' + CAST(PPNPackageId  AS VARCHAR(10)) + ','
			+'"Value":"' + PackageName + '"} '
			FROM 
				#Tmp_PPNPackage
			FOR XML PATH(''), root('MyString'), type 
    			).value('/MyString[1]','varchar(max)'), 1, 2, ''),'') + ']' AS NextBillPackage, ISNULL(@CurTotalPrice,0) AS TotalPrice
				
		--*********** NEXT BILL SECTION END ********************
				
		SET @MsgType='OK'
		SET @MsgText='OK'
		
	END;
	--- END OF Admin Role 
	ELSE
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Unauthorized action.'
	END;
	
END;
