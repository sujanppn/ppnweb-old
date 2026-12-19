/* GET THE Current License of Organization
Created by:      Manoj Kumar Shrestha
Created Date:    19-Jul-2017
Desc:            To Get Data From [dbo].[OrgLicense], LicenseType, OrgLicenseBill
Test: 
EXEC [dbo].[Lc.OrganizationActiveLicense.Get]
	@OrganizationId = 496
	,@RoleCheck  = 0
	,@RequestingUserId = 625
	,@IsSystemRequest = 0
*/

/*
Updated By: 
Change Log Date: 12-Sep-2017
Desc: checked from last bill which is wrong
*/

ALTER PROCEDURE [dbo].[Lc.OrganizationActiveLicense.Get]
(
	@OrganizationId INT = 0
	,@RoleCheck BIT = 1
	,@RequestingUserId INT = 0
	,@IsSystemRequest BIT = 0
) AS 
BEGIN

	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurDate DATE = GETUTCDATE(),@CurDateTime DATETIME = GETUTCDATE(), @DueAmount NUMERIC(12,2), @DueDate DATETIME;
	DECLARE @OrgLicenseId INT, @OrgLicenseBillId INT, @MonthlyFeePerPlayer NUMERIC(12,2), @HasIntroductoryPlan BIT, @PaymentFrequency VARCHAR(20)
	   ,@NumberOfPlayers INT,@IntroductoryMonthlyFee NUMERIC(12,2), @CurIntroductoryPrice NUMERIC(12,2),@LicenseRefNo INT,  @BillFromDate DATETIME
	  , @YearlyFeePerPlayer NUMERIC(12,2), @IntroductoryPlanCancelDate DATETIME, @CurTotalPrice NUMERIC(12,2), @IntroductoryYearlyFee NUMERIC(12,2)
	  , @LicenseTypeId INT, @BillToDate DATETIME, @IsIntroductory BIT, @CurPlayerAmount NUMERIC(12,2),@IsTrial BIT, @LicenseTypeName varchar(25)
	  
	

	IF EXISTS(SELECT 1 FROM OrgLicense WHERE OrganizationId = @OrganizationId AND ISNULL([InactivatedDate], @CurDateTime) < @CurDateTime)
	BEGIN
		SELECT 'Basic' AS LicenseTypeName, 'coachbasic' AS LicenseTypeLookUpName, CAST(0 AS BIT) AS IsTrial
		,NULL TrialEndDate
		, NULL AS TrialRemainingDays
		, CAST (1 AS BIT) IsCurrentBillPaid
		,NULL OrgLicenseId,NULL LicenseTypeId
		, NULL LicenseDate
		,NULL LicenseDescription, CAST(0 AS BIT) IsEnterPrise, 0 NumberOfPlayers
		,NULL IsPaymentUsingPPN,NULL IsDirectDeposit,NULL PaymentFrequency
		,1 IsActive, NULL InactivatedDate, NULL NumberOfPlayerLicense, NULL EnterpriseLicensePrice, 0.0 AS RegularLicenseFee
		, 0.0 AS LicenseFee
		,'[]' AS LicensePackage
		,ISNULL(@DueAmount,0) AS DueAmount
		,@DueDate AS DueDate;

		RETURN;
	END;


	--SELECTING ACTIVE LICENSE INFO
	SELECT @OrgLicenseId = OL.OrgLicenseId,@PaymentFrequency = OL.PaymentFrequency, @LicenseRefNo = OL.LicenseRefNo
		,@NumberOfPlayers = OL.NumberOfPlayers
		,@HasIntroductoryPlan = OL.HasIntroductoryPlan, @IntroductoryPlanCancelDate = OL.IntroductoryPlanCancelDate
		,@LicenseTypeId = OL.LicenseTypeId
	FROM
		OrgLicense as OL
	WHERE 
		OL.OrganizationId = @OrganizationId
		AND ISNULL([InactivatedDate], @CurDateTime) >= @CurDateTime;

		
	-- find the current date bill and its starting and end date
	SELECT @OrgLicenseBillId = OrgLicenseBillId, @BillFromDate = BillFromDate,@BillToDate = BillToDate, @IsTrial = IsTrial
	FROM
		OrgLicenseBill
	WHERE
		OrgLicenseId = @OrgLicenseId
		AND IsRegularBill = 1
		AND @CurDate BETWEEN BillFromDate AND BillToDate;

	SELECT @MonthlyFeePerPlayer = MonthlyFeePerPlayer, @YearlyFeePerPlayer = YearlyFeePerPlayer
		, @IsIntroductory = IsIntroductory, @LicenseTypeName = LookupName
	FROM
		VWLicenseType 
	WHERE
		LicenseTypeId = @LicenseTypeId;
		

    IF  @LicenseTypeName = 'premium'
    BEGIN
	-- For Introductory License (license price is fixed)
	IF @HasIntroductoryPlan = 1 AND @CurDate <=  CAST(ISNULL(@IntroductoryPlanCancelDate,@CurDate) AS DATE) 
	BEGIN
		-- Introductory price ( Date considered as License first Purchased date)
		SELECT @IntroductoryMonthlyFee = IntroductoryMonthlyFee , @IntroductoryYearlyFee = IntroductoryYearlyFee
		FROM
			VWIntroductoryLicenseFee 
		WHERE
			OrgLicenseId = @OrgLicenseId;
			
			
		IF @PaymentFrequency = 'Monthly'
		BEGIN
			IF ISNULL(@NumberOfPlayers,0)  > 0 
			BEGIN
				SET @CurIntroductoryPrice = @IntroductoryMonthlyFee
			END;
			ELSE
			BEGIN
				SET @CurIntroductoryPrice = 0
			END;
			
			SET @CurTotalPrice = @CurIntroductoryPrice + 
						ISNULL((SELECT SUM(PP.MonthlyFee)
						FROM
							OrgLicensePackage OLP
						INNER JOIN
							PPNPackage PP
							ON PP.PPNPackageId = OLP.PPNPackageId
						WHERE OLP.OrgLicenseId = @OrgLicenseId
						AND OLP.IsActive = 1
						AND PP.IsActive = 1),0);
		END;
		ELSE
		BEGIN
			IF ISNULL(@NumberOfPlayers,0)  > 0 
			BEGIN
				SET @CurIntroductoryPrice = @IntroductoryYearlyFee
			END;
			ELSE
			BEGIN
				SET @CurIntroductoryPrice = 0
			END;
			
			SET @CurTotalPrice = @CurIntroductoryPrice + 
						ISNULL((SELECT SUM(PP.YearlyFee)
						FROM
							OrgLicensePackage OLP
						INNER JOIN
							PPNPackage PP
							ON PP.PPNPackageId = OLP.PPNPackageId
						WHERE OLP.OrgLicenseId = @OrgLicenseId
						AND OLP.IsActive = 1
						AND PP.IsActive = 1),0);
		END;
	END;
	ELSE
	BEGIN
				
		IF @PaymentFrequency = 'Monthly'
		BEGIN
			IF ISNULL(@NumberOfPlayers,0) > 0
			BEGIN
				SET @CurPlayerAmount = @NumberOfPlayers * @MonthlyFeePerPlayer;	
			END;
			ELSE
				SET @CurPlayerAmount = 0
				
			SET @CurTotalPrice = @CurPlayerAmount + 
						ISNULL((SELECT SUM(PP.MonthlyFee)
						FROM
							OrgLicensePackage OLP
						INNER JOIN
							PPNPackage PP
							ON PP.PPNPackageId = OLP.PPNPackageId
						WHERE OLP.OrgLicenseId = @OrgLicenseId
						AND OLP.IsActive = 1
						AND PP.IsActive = 1),0);
		END;
		ELSE
		BEGIN
			IF ISNULL(@NumberOfPlayers,0) > 0
			BEGIN
				SET @CurPlayerAmount = @NumberOfPlayers * @YearlyFeePerPlayer;	
			END;
			ELSE
				SET @CurPlayerAmount = 0
			
			SET @CurTotalPrice = @CurPlayerAmount + 
						ISNULL((SELECT SUM(YearlyFee)
						FROM
							OrgLicensePackage OLP
						INNER JOIN
							PPNPackage PP
							ON PP.PPNPackageId = OLP.PPNPackageId
						WHERE OLP.OrgLicenseId = @OrgLicenseId
						AND OLP.IsActive = 1
						AND PP.IsActive = 1),0);
		END;
		
		
	END;
    END;
	
	
	-- SELECTING THE CURRENT LICENSE
	SELECT ISNULL(OL.[OrgLicenseId],0) AS OrgLicenseId
		,ISNULL(OL.[LicenseTypeId],0) AS LicenseTypeId
		, LT.LicenseTypeName
		, LT.LicenseDescription
		,Ol.[IsEnterPrise] AS IsEnterPrise
		,OL.[CreatedDate] AS LicenseDate
		,OL.[UpdatedDate] AS UpdatedDate
		,ISNULL(OL.[NumberOfPlayers],0) AS NumberOfPlayers
		,ISNULL(OL.[IsPaymentUsingPPN],1) AS IsPaymentUsingPPN
		,ISNULL(OL.[IsDirectDeposit],1) AS IsDirectDeposit
		,ISNULL(OL.[PaymentFrequency],'') AS PaymentFrequency
		,ISNULL(OL.[IsActive],1) AS IsActive
		,OL.[InactivatedDate] AS InactivatedDate
		,ISNULL(OL.[HasIntroductoryPlan],1) AS HasIntroductoryPlan
		,ISNULL(OL.[HasLifeTimeIntroductoryPlan],1) AS HasLifeTimeIntroductoryPlan
		,OL.[IntroductoryPlanCancelDate] AS IntroductoryPlanCancelDate
		,ISNULL(OL.[NumberOfPlayerLicense],0) AS NumberOfPlayerLicense
		,OL.EnterpriseLicensePrice AS EnterpriseLicensePrice	
		, LT.LookUPName AS LicenseTypeLookUpName, OLB.IsTrial AS IsTrial 
		, (CASE WHEN OLB.IsTrial = 1 THEN DATEDIFF(DAY, @CurDate, DATEADD(DD,1, OLB.BillToDate)) END) AS TrialRemainingDays
		,  CAST((CASE WHEN OLB.IsTrial = 1 THEN 1 ELSE
			(CASE WHEN PS.LookupName = 'paid' THEN 1 ELSE (CASE WHEN OLB.TotalAmount <= 0 THEN 1 ELSE  0 END) END) END) AS BIT) AS IsCurrentBillPaid
		,OLB.BillToDate
		, OL.OrganizationId
		,OLB.TotalAmount AS RegularLicenseFee
		,(CASE WHEN @LicenseTypeName = 'premium' THEN @CurTotalPrice ELSE OL.EnterpriseLicensePrice END) AS LicenseFee
		,OLB.OrgLicenseBillId
		,PS.LookupName AS PaymentLookup
		,OLB.TotalAmount AS BillAmount
		,OL.CancelledDate AS CancelledDate
		,OL.ChargePerPlayer AS ChargePerPlayer
		,OL.WithUnlimitedStorage AS WithUnlimitedStorage
	INTO #Tmp_CurLicense
	FROM
		[dbo].[OrgLicense] OL WITH (NOLOCK)
	LEFT JOIN
		[dbo].[OrgLicenseBill] OLB WITH (NOLOCK)
		ON OL.OrgLicenseId = OLB.OrgLicenseId
		AND OL.LicenseRefNo = OLB.LicenseRefNo
		AND @CurDate BETWEEN CAST(OLB.BillFromDate AS DATE) AND CAST(OLB.BillToDate AS DATE)
	LEFT JOIN
		[dbo].[OrgLicensePaymentDtl] LPD WITH (NOLOCK)
		ON OLB.OrgLicenseBillId = LPD.OrgLicenseBillId
	LEFT JOIN
		[dbo].[OrgLicensePayment] LP WITH (NOLOCK)
		ON LP.OrgLicensePaymentId = LPD.OrgLicensePaymentId
	LEFT JOIN
		[dbo].[PaymentStatus] PS WITH (NOLOCK)
		ON PS.PaymentStatusId = LP.PaymentStatusId
	LEFT JOIN
		[dbo].[LicenseType] LT WITH (NOLOCK)
		ON LT.LicenseTypeId = OL.LicenseTypeId
	WHERE
		OL.OrganizationId = @OrganizationId
		AND ISNULL(CAST(OL.InactivatedDate AS DATE), @CurDate) >= @CurDate
		
	--select * from  #Tmp_CurLicense;
	-- get the due amount of organization
	SELECT  @DueAmount = SUM(TotalAmount)  
	FROM
		[dbo].[OrgLicenseBill] OLB WITH (NOLOCK)
	INNER JOIN
		[dbo].[OrgLicense] OL WITH (NOLOCK)
		ON OL.OrgLicenseId = OLB.OrgLicenseId
		AND OL.LicenseRefNo = OLB.LicenseRefNo
	LEFT JOIN
		[dbo].[OrgLicensePaymentDtl] OLPD WITH (NOLOCK)
		ON OLB.OrglicenseBillId = OLPD.OrgLicenseBillId
	LEFT JOIN
		[dbo].[OrgLicensePayment] OLP WITH (NOLOCK)
		ON OLP.OrglicensePaymentId = OLPD.OrglicensePaymentId
	LEFT JOIN
		[dbo].[PaymentStatus] PS WITH (NOLOCK)
		ON PS.PaymentStatusId = OLP.PaymentStatusId
		AND PS.LookupName = 'paid'
	WHERE
		OL.OrganizationId = @OrganizationId
		AND PS.PaymentStatusId IS NULL;
		
	-- get the first due date of organization
	SET @DueDate = (SELECT TOP 1 BillFromDate
						FROM
							[dbo].[OrgLicenseBill] OLB WITH (NOLOCK)
						INNER JOIN
							[dbo].[OrgLicense] OL WITH (NOLOCK)
							ON OL.OrgLicenseId = OLB.OrgLicenseId
							AND OL.LicenseRefNo = OLB.LicenseRefNo
						LEFT JOIN
							[dbo].[OrgLicensePaymentDtl] OLPD WITH (NOLOCK)
							ON OLB.OrglicenseBillId = OLPD.OrgLicenseBillId
						LEFT JOIN
							[dbo].[OrgLicensePayment] OLP WITH (NOLOCK)
							ON OLP.OrglicensePaymentId = OLP.OrglicensePaymentId
						LEFT JOIN
							[dbo].[PaymentStatus] PS WITH (NOLOCK)
							ON PS.PaymentStatusId = OLP.PaymentStatusId
							AND PS.LookupName = 'paid'
						WHERE
							OL.OrganizationId = @OrganizationId
							--AND OLB.IsRegularBill = 1
							AND PS.PaymentStatusId IS NULL
						ORDER BY BillFromDate);
						

	
	IF ISNULL(@RoleCheck,0) <> 1
	BEGIN
		-- IF ORGANIZAITON HAS License
		IF EXISTS (SELECT 1 FROM #Tmp_CurLicense WHERE OrganizationId = @OrganizationId)
		BEGIN
			SELECT LicenseTypeName, LicenseTypeLookUpName, IsTrial
				, TrialRemainingDays 
				,(CASE WHEN IsTrial = 1 THEN BillToDate ELSE NULL END) AS TrialEndDate
				,(CASE WHEN BillAmount = 0 THEN CAST(1 AS BIT) ELSE IsCurrentBillPaid END) AS IsCurrentBillPaid
				,OrgLicenseId, LicenseTypeId
				,LicenseDate
				, LicenseDescription, IsEnterPrise, NumberOfPlayers
				,IsPaymentUsingPPN, IsDirectDeposit, PaymentFrequency
				, IsActive, InactivatedDate, NumberOfPlayerLicense, EnterpriseLicensePrice, RegularLicenseFee
				,LicenseFee
				, '[' + ISNULL(STUFF((SELECT ', ' 
							+ '{"PPNPackageId":' + CAST (PP.PPNPackageId AS VARCHAR(10)) + ', '
							+ '"PackageName":"' + PP.PackageName + '", '
							+ '"PackagePrice":' + ISNULL(CAST ((CASE WHEN LicenseTypeLookUpName = 'premium' THEN
									(CASE WHEN PaymentFrequency = 'Monthly' THEN PP.MonthlyFee ELSE PP.YearlyFee END)
									ELSE NULL END )AS VARCHAR(20)),'') + ', '
							+ '"PackageLookupName":"' + PP.LookupName + '"} '						
							FROM 
								OrgLicensePackage OLP WITH (NOLOCK)
							INNER JOIN
								PPNPackage PP WITH (NOLOCK)
								ON PP.PPNPackageId = OLP.PPNPackageId
							WHERE
								OLP.OrgLicenseId = T.OrgLicenseId
								AND OLP.IsActive = 1
								AND PP.IsActive = 1
							ORDER BY
								PP.PackageName
							FOR XML PATH ('') , root('MyString'), type 
									).value('/MyString[1]','varchar(max)'
									), 1, 2,''),'') + ']' AS LicensePackage
				,ISNULL(@DueAmount,0) AS DueAmount
				,@DueDate AS DueDate
				,CancelledDate AS CancelledDate
				,ChargePerPlayer
				,WithUnlimitedStorage
			FROM 
				#Tmp_CurLicense T
			;
		END;
		ELSE
		BEGIN
			IF EXISTS (SELECT 1 FROM OrgLicense WHERE OrganizationId = @OrganizationId)
			BEGIN
				SELECT 'Basic' AS LicenseTypeName, 'coachbasic' AS LicenseTypeLookUpName, CAST(0 AS BIT) AS IsTrial
				,NULL TrialEndDate
				, NULL AS TrialRemainingDays
				, CAST (1 AS BIT) IsCurrentBillPaid
				,NULL OrgLicenseId,NULL LicenseTypeId
				, NULL LicenseDate
				,NULL LicenseDescription, CAST(0 AS BIT) IsEnterPrise, 0 NumberOfPlayers
				,NULL IsPaymentUsingPPN,NULL IsDirectDeposit,NULL PaymentFrequency
				,1 IsActive, NULL InactivatedDate, NULL NumberOfPlayerLicense, NULL EnterpriseLicensePrice, 0.0 AS RegularLicenseFee
				, 0.0 AS LicenseFee
				,'[]' AS LicensePackage
				,ISNULL(@DueAmount,0) AS DueAmount
				,@DueDate AS DueDate
					
			END;
			ELSE
			BEGIN
				SELECT NULL AS LicenseTypeName, NULL AS LicenseTypeLookUpName, NULL AS IsTrial
				,NULL AS TrialEndDate
				, NULL AS TrialRemainingDays
				,NULL AS IsCurrentBillPaid
				,NULL OrgLicenseId,NULL LicenseTypeId
				, NULL LicenseDate
				,NULL LicenseDescription, NULL IsEnterPrise, NULL NumberOfPlayers
				,NULL IsPaymentUsingPPN,NULL IsDirectDeposit,NULL PaymentFrequency
				,1 IsActive, NULL InactivatedDate, NULL NumberOfPlayerLicense, NULL EnterpriseLicensePrice, NULL AS RegularLicenseFee
				, NULL AS LicenseFee
				, NULL LicensePackage
				,ISNULL(@DueAmount,0) AS DueAmount
				,@DueDate AS DueDate
			 WHERE 1 = 0
					
			END;
		END;
	END;
	ELSE -- FOR COACH ROLE CHECK
	BEGIN
		-- IF OrgLicense current bill is paid
		IF EXISTS (SELECT 1 FROM #Tmp_CurLicense WHERE PaymentLookup = 'paid' OR BillAmount = 0 OR LicenseTypeLookUpName = 'enterprise' )  
		BEGIN
			PRINT 'MAN1'
			SELECT LicenseTypeName, LicenseTypeLookUpName, IsTrial
				, TrialRemainingDays 
				,(CASE WHEN IsTrial = 1 THEN BillToDate ELSE NULL END) AS TrialEndDate
				, CAST (1 AS BIT) IsCurrentBillPaid
				,OrgLicenseId, LicenseTypeId
				,LicenseDate
				, LicenseDescription, IsEnterPrise, NumberOfPlayers
				,IsPaymentUsingPPN, IsDirectDeposit, PaymentFrequency
				, IsActive, InactivatedDate, NumberOfPlayerLicense, EnterpriseLicensePrice, RegularLicenseFee
				,LicenseFee
				, '[' + ISNULL(STUFF((SELECT ', ' 
							+ '{"PPNPackageId":' + CAST (PP.PPNPackageId AS VARCHAR(10)) + ', '
							+ '"PackageName":"' + PP.PackageName + '", '
							+ '"PackagePrice":' + ISNULL(CAST ((CASE WHEN LicenseTypeLookUpName = 'premium' THEN
									(CASE WHEN PaymentFrequency = 'Monthly' THEN PP.MonthlyFee ELSE PP.YearlyFee END)
									ELSE NULL END )AS VARCHAR(20)),'') + ', '
							+ '"PackageLookupName":"' + PP.LookupName + '"} '						
							FROM 
								OrgLicensePackage OLP WITH (NOLOCK)
							INNER JOIN
								PPNPackage PP WITH (NOLOCK)
								ON PP.PPNPackageId = OLP.PPNPackageId
							WHERE
								OLP.OrgLicenseId = T.OrgLicenseId
								AND OLP.IsActive = 1
								AND PP.IsActive = 1
							ORDER BY
								PP.PackageName
							FOR XML PATH ('') , root('MyString'), type 
									).value('/MyString[1]','varchar(max)'
									), 1, 2,''),'') + ']' AS LicensePackage
				,ISNULL(@DueAmount,0) AS DueAmount
				,@DueDate AS DueDate
				,CancelledDate AS CancelledDate
				,ChargePerPlayer
				,WithUnlimitedStorage
			FROM 
				#Tmp_CurLicense T
			;
		END;
		ELSE
		BEGIN
			IF EXISTS (SELECT 1 FROM OrgLicense WHERE OrganizationId = @OrganizationId)
			BEGIN
				SELECT 'Basic' AS LicenseTypeName, 'coachbasic' AS LicenseTypeLookUpName, CAST(0 AS BIT) AS IsTrial
				,NULL TrialEndDate
				, NULL AS TrialRemainingDays
				, CAST(1 AS BIT) IsCurrentBillPaid
				,NULL OrgLicenseId,NULL LicenseTypeId
				, NULL LicenseDate
				,NULL LicenseDescription, CAST(0 AS BIT) IsEnterPrise, 0 NumberOfPlayers
				,NULL IsPaymentUsingPPN,NULL IsDirectDeposit,NULL PaymentFrequency
				,1 IsActive, NULL InactivatedDate, NULL NumberOfPlayerLicense, NULL EnterpriseLicensePrice, 0.0 AS RegularLicenseFee
				, 0.0 AS LicenseFee
				,'[]' AS LicensePackage
				,ISNULL(@DueAmount,0) AS DueAmount
				,@DueDate AS DueDate
			END;
			ELSE
			BEGIN
				SELECT NULL AS LicenseTypeName, NULL AS LicenseTypeLookUpName, NULL AS IsTrial
				,NULL AS TrialEndDate
				, NULL AS TrialRemainingDays
				,NULL AS IsCurrentBillPaid
				,NULL OrgLicenseId,NULL LicenseTypeId
				, NULL LicenseDate
				,NULL LicenseDescription, NULL IsEnterPrise, NULL NumberOfPlayers
				,NULL IsPaymentUsingPPN,NULL IsDirectDeposit,NULL PaymentFrequency
				,1 IsActive, NULL InactivatedDate, NULL NumberOfPlayerLicense, NULL EnterpriseLicensePrice
				,NULL AS RegularLicenseFee
				, NULL AS LicenseFee
				, NULL LicensePackage
				,ISNULL(@DueAmount,0) AS DueAmount
				,@DueDate AS DueDate
				where 1 = 0
					
			END;
		END;
	
	END;
	
	DROP TABLE #Tmp_CurLicense;
	
END;