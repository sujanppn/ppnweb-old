/* THIS PROCEDURE IS USED TO get all the bill list of organization
Created by:      Manoj Kumar Shrestha
Created Date:    12-JUL-2016
Desc:            get data from [dbo].[OrgLicense] , OrgLicenseBill
Test: 
EXEC [dbo].[Lc.OrgLicenseBill.GetList]
	@OrganizationId = 0
	,@OrgLicenseBillId	 = 1
	,@DueBillOnly	 = 1
	,@RequestingUserId	 = 0
	,@PageNumber  = 1
	,@PageSize  = 20
	,@ShowAll  = 0


*/

/*
Updated By: Manoj Kumar Shrestha	
Change Log Date: 11-Aug-2017
Desc: Current License bill only ( OLB.LicenseRefNo = OL.LicenseRefNo)
*/

ALTER PROCEDURE [dbo].[Lc.OrgLicenseBill.GetList]
(
	@OrganizationId	INT = 0
	,@OrgLicenseBillId	INT = 0
	,@DueBillOnly	BIT = 0
	,@PaidBillOnly	BIT = 0 
	,@FromDate  DATETIME = NULL
	,@ToDate DATETIME = NULL
	,@LicenseAmount NUMERIC(12,2) = NULL
	,@RequestingUserId	INT = 0
	,@PageNumber INT = 1
	,@PageSize INT = 20
	,@ShowAll INT = 0
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @TotalRecords INT = 0, @CurDate DATETIME = GETUTCDATE();
	
	CREATE TABLE #Tmp_LicenseBill 
	(RowNumber INT, BillId INT, OrgLicenseId INT, BillFromDate DATE, BillToDate DATE, TotalAmount NUMERIC(12,2)
	, BillCreatedDate DATETIME, IsTrial BIT, BillState VARCHAR(30), BillDetail VARCHAR(MAX)
	,OrganizationId INT ,OrganizationName VARCHAR(100), LicenseTypeId INT, LicenseTypeName VARCHAR(100)
	,IsIntroductory BIT, Remarks VARCHAR(MAX), OrgLicensePaymentId INT, PaymentMethodSystemName VARCHAR(60)
	, MaskedCreditCardNumber VARCHAR(MAX), LicenseDescription VARCHAR(300), PaidDate DATETIME, PaidBy INT, PaidByName VARCHAR(300)
	,ChargePerPlayer BIT, WithUnlimitedStorage BIT)
	
	-- PENDING BILL ONLY
	IF ISNULL(@DueBillOnly,0) = 1
	BEGIN
		INSERT INTO #Tmp_LicenseBill 
		( RowNumber,BillId, OrgLicenseId, BillFromDate, BillToDate, TotalAmount	,BillCreatedDate
		, IsTrial,BillState,BillDetail,OrganizationId,OrganizationName,LicenseTypeId,LicenseTypeName, IsIntroductory
		,Remarks, OrgLicensePaymentId, PaymentMethodSystemName,MaskedCreditCardNumber
		, LicenseDescription,PaidDate,PaidBy,PaidByName, ChargePerPlayer,WithUnlimitedStorage)
		SELECT ROW_NUMBER() OVER (ORDER BY OLB.BillFromDate DESC) AS RowNumber
			,OLB.OrgLicenseBillId AS BillId, OLB.OrgLicenseId, OLB.BillFromDate, OLB.BillToDate, OLB.TotalAmount
			,OLB.CreatedDate AS BillCreatedDate, OLB.IsTrial
			,(CASE WHEN OLPD.OrgLicenseBillId IS NULL THEN 'Not Paid' ELSE PS.PaymentStatusName END) AS BillState
			,'[' +ISNULL((SELECT STUFF((SELECT ', ' 
							+ '{"DtlId":'+ CAST(OLBD.OrgLicenseBillDtlId AS VARCHAR(10)) + ','
							+ '"BillFor":"' + OLBD.BillFor + '",'
							+ '"BillForDisplayeName":"' + (CASE WHEN P.PPNPackageId IS NOT NULL THEN P.PackageName  
								WHEN OLBD.BillFor = 'Number Of Player License' THEN 'Player License' + ' (' +CAST(OLBD.Quantity AS VARCHAR(10))+')'
								ELSE OLBD.BillFor + ' (' +CAST(OLBD.Quantity AS VARCHAR(10))+')' END)
							+ '",'
							+ '"Quantity":' + CAST(ISNULL(OLBD.Quantity,1) AS VARCHAR(10)) + ','
							+ '"Amount":' + CAST(OLBD.TotalAmount AS VARCHAR(20)) + '}'
				FROM 
					OrgLicenseBillDtl OLBD
				LEFT JOIN
					PPNPackage P
					ON P.LookUpName = OLBD.BillFor
				WHERE
					OLBD.OrgLicenseBillId = OLB.OrgLicenseBillId
				AND OLBD.BillFor NOT IN('NumberOfPlayers','Number Of Players')
				FOR XML PATH ('') , root('MyString'), type 
						 ).value('/MyString[1]','varchar(max)'),1,2,'')),'')
				+ ']' AS BillDetail
			, OI.OrganizationId
			,OI.OrganizationName
			,LT.LicenseTypeId
			,LT.LicenseTypeName
			, CAST((CASE WHEN OL.HasIntroductoryPlan	= 1 AND ISNULL(OL.IntroductoryPlanCancelDate,OLB.BillFromDate) >= OLB.BillFromDate THEN 1 
				ELSE 0 END) AS BIT) AS IsIntroductory
			, ISNULL((SELECT STUFF((SELECT ', ' 
							+(CASE WHEN P.PPNPackageId IS NOT NULL THEN P.PackageName  
								WHEN OLBD.BillFor = 'Number Of Player License' THEN
										'Player License' + ' (' +CAST(OLBD.Quantity AS VARCHAR(10))+')' 
								WHEN OLBD.BillFor = 'Number Of Players' AND OL.ChargePerPlayer = 1 THEN 
										'Number Of player' + ' (' +CAST(OLBD.Quantity AS VARCHAR(10))+')'
								ELSE OLBD.BillFor + ' (' +CAST(OLBD.Quantity AS VARCHAR(10))+')' END) 
				FROM 
					OrgLicenseBillDtl OLBD
				LEFT JOIN
					PPNPackage P
					ON P.LookUpName = OLBD.BillFor
				WHERE
					OLBD.OrgLicenseBillId = OLB.OrgLicenseBillId
					AND OLBD.BillFor NOT IN('NumberOfPlayers','Number Of Players')
				FOR XML PATH ('') , root('MyString'), type 
						 ).value('/MyString[1]','varchar(max)'),1,2,'')),'') AS Remarks
			,OLP.OrgLicensePaymentId
			,OLP.PaymentMethodSystemName
			,OLP.MaskedCreditCardNumber
			,LT.LicenseDescription
			,OLP.PaidDate
			,OLP.PaidBy
			, (UI.FullName) 
			,OL.ChargePerPlayer
			,OL.WithUnlimitedStorage
		FROM
			[dbo].[OrgLicenseBill] OLB WITH (NOLOCK)
		INNER JOIN
			[dbo].[OrgLicense] OL WITH (NOLOCK)
			ON OLB.OrgLicenseId = OL.OrgLicenseId
			AND OLB.LicenseRefNo = OL.LicenseRefNo
		INNER JOIN
			[dbo].[OrganizationInfo] OI WITH (NOLOCK)
			ON OI.OrganizationId = OL.OrganizationId
		INNER JOIN
			[dbo].[LicenseType] LT WITH (NOLOCK)
			ON LT.LicenseTypeId = OL.LicenseTypeId
		LEFT JOIN
			(SELECT OrgLicenseBillId,MAX(OrgLicensePaymentId) AS OrgLicensePaymentId
			FROM
				OrgLicensePaymentDtl 
			GROUP BY OrgLicenseBillId) AS OLPD
			ON OLPD.OrgLicenseBillId = OLB.OrgLicenseBillId
		LEFT JOIN
			OrgLicensePayment OLP
			ON OLP.OrgLicensePaymentId = OLPD.OrgLicensePaymentId
		LEFT JOIN
			PaymentStatus PS WITH (NOLOCK)
			ON PS.PaymentStatusId = OLP.PaymentStatusId
			--AND PS.LookUpName NOT IN ('pending','cancel')
		LEFT JOIN 
			VW_UserProfile UI
			ON UI.UserId = OLP.PaidBy				
		WHERE 
			OL.OrganizationId = CASE WHEN ISNULL(@OrganizationId,0) = 0 THEN OL.OrganizationId ELSE @OrganizationId END
			AND OLB.OrgLicenseBillId = CASE WHEN ISNULL(@OrgLicenseBillId,0) = 0 THEN OLB.OrgLicenseBillId ELSE @OrgLicenseBillId END
			AND OLB.BillFromDate BETWEEN (CASE WHEN @FromDate IS NULL THEN OLB.BillFromDate ELSE @FromDate END)
								AND (CASE WHEN @ToDate IS NULL THEN OLB.BillFromDate ELSE @ToDate END)
			AND OLB.TotalAmount > 0
			AND OLB.TotalAmount = CASE WHEN ISNULL(@LicenseAmount,0) = 0 THEN OLB.TotalAmount  ELSE @LicenseAmount END
			AND (OLPD.OrgLicenseBillId IS NULL OR PS.LookUpName IN ('pending','cancel'));
	END;
	ELSE IF ISNULL(@PaidBillOnly,0) = 1
	BEGIN
		INSERT INTO #Tmp_LicenseBill 
		( RowNumber,BillId, OrgLicenseId, BillFromDate, BillToDate, TotalAmount	,BillCreatedDate
		, IsTrial,BillState,BillDetail,OrganizationId,OrganizationName,LicenseTypeId,LicenseTypeName, IsIntroductory
		,Remarks, OrgLicensePaymentId, PaymentMethodSystemName,MaskedCreditCardNumber
		, LicenseDescription,PaidDate,PaidBy,PaidByName, ChargePerPlayer,WithUnlimitedStorage)
		SELECT ROW_NUMBER() OVER (ORDER BY OLB.BillFromDate DESC) AS RowNumber
			,OLB.OrgLicenseBillId AS BillId, OLB.OrgLicenseId, OLB.BillFromDate, OLB.BillToDate, OLB.TotalAmount
			,OLB.CreatedDate AS BillCreatedDate, OLB.IsTrial
			,(CASE WHEN OLPD.OrgLicensePaymentDtlId IS NULL THEN 'Not Paid' ELSE PS.PaymentStatusName END) AS BillState
			,'[' +ISNULL((SELECT STUFF((SELECT ', ' 
							+ '{"DtlId":'+ CAST(OLBD.OrgLicenseBillDtlId AS VARCHAR(10)) + ','
							+ '"BillFor":"' + OLBD.BillFor + '",'
							+ '"Quantity":' + CAST(ISNULL(OLBD.Quantity,1) AS VARCHAR(10)) + ','
							+ '"Amount":' + CAST(OLBD.TotalAmount AS VARCHAR(20)) + '}'
				FROM 
					OrgLicenseBillDtl OLBD
				WHERE
					OLBD.OrgLicenseBillId = OLB.OrgLicenseBillId
				FOR XML PATH ('') , root('MyString'), type 
						 ).value('/MyString[1]','varchar(max)'),1,2,'')),'')
				+ ']' AS BillDetail
			, OI.OrganizationId
			,OI.OrganizationName
			,LT.LicenseTypeId
			,LT.LicenseTypeName
			, CAST((CASE WHEN OL.HasIntroductoryPlan	= 1 AND ISNULL(OL.IntroductoryPlanCancelDate,OLB.BillFromDate) >= OLB.BillFromDate THEN 1 
				ELSE 0 END) AS BIT) AS IsIntroductory
			, ISNULL((SELECT STUFF((SELECT ', ' 
							+(CASE WHEN P.PPNPackageId IS NOT NULL THEN P.PackageName  
								WHEN OLBD.BillFor = 'Number Of Player License' THEN '
										Player License' + ' (' +CAST(OLBD.Quantity AS VARCHAR(10))+')'
								WHEN OLBD.BillFor = 'Number Of Players' AND OL.ChargePerPlayer = 1 THEN 
										'Number Of player' + ' (' +CAST(OLBD.Quantity AS VARCHAR(10))+')'
								ELSE OLBD.BillFor + ' (' +CAST(OLBD.Quantity AS VARCHAR(10))+')' END) 
				FROM 
					OrgLicenseBillDtl OLBD
				LEFT JOIN
					PPNPackage P
					ON P.LookUpName = OLBD.BillFor
				WHERE
					OLBD.OrgLicenseBillId = OLB.OrgLicenseBillId
					AND OLBD.BillFor NOT IN('NumberOfPlayers','Number Of Players')
				FOR XML PATH ('') , root('MyString'), type 
						 ).value('/MyString[1]','varchar(max)'),1,2,'')),'') AS Remarks
			,OLP.OrgLicensePaymentId
			,OLP.PaymentMethodSystemName
			,OLP.MaskedCreditCardNumber
			,LT.LicenseDescription
			,OLP.PaidDate
			,OLP.PaidBy
			, (UI.FullName)
			,OL.ChargePerPlayer
			,OL.WithUnlimitedStorage
		FROM
			[dbo].[OrgLicenseBill] OLB WITH (NOLOCK)
		INNER JOIN
			[dbo].[OrgLicense] OL WITH (NOLOCK)
			ON OLB.OrgLicenseId = OL.OrgLicenseId
			AND OLB.LicenseRefNo = OL.LicenseRefNo
		INNER JOIN
			[dbo].[OrganizationInfo] OI WITH (NOLOCK)
			ON OI.OrganizationId = OL.OrganizationId
		INNER JOIN
			[dbo].[LicenseType] LT WITH (NOLOCK)
			ON LT.LicenseTypeId = OL.LicenseTypeId
		INNER JOIN
			OrgLicensePaymentDtl OLPD
			ON OLPD.OrgLicenseBillId = OLB.OrgLicenseBillId
		INNER JOIN
			OrgLicensePayment OLP
			ON OLP.OrgLicensePaymentId = OLPD.OrgLicensePaymentId
		INNER JOIN
			PaymentStatus PS WITH (NOLOCK)
			ON PS.PaymentStatusId = OLP.PaymentStatusId
		LEFT JOIN 
			VW_UserProfile UI
			ON UI.UserId = OLP.PaidBy	
		WHERE 
			OL.OrganizationId = CASE WHEN ISNULL(@OrganizationId,0) = 0 THEN OL.OrganizationId ELSE @OrganizationId END
			AND OLB.OrgLicenseBillId = CASE WHEN ISNULL(@OrgLicenseBillId,0) = 0 THEN OLB.OrgLicenseBillId ELSE @OrgLicenseBillId END
			AND OLB.BillFromDate BETWEEN (CASE WHEN @FromDate IS NULL THEN OLB.BillFromDate ELSE @FromDate END)
								AND (CASE WHEN @ToDate IS NULL THEN OLB.BillFromDate ELSE @ToDate END)
			AND OLB.TotalAmount > 0
			AND OLB.TotalAmount = CASE WHEN ISNULL(@LicenseAmount,0) = 0 THEN OLB.TotalAmount  ELSE @LicenseAmount END
			AND PS.LookupName <> 'pending'
			;
	END;
	ELSE
	BEGIN	
		INSERT INTO #Tmp_LicenseBill 
		( RowNumber,BillId, OrgLicenseId, BillFromDate, BillToDate, TotalAmount	,BillCreatedDate
		, IsTrial,BillState,BillDetail,OrganizationId,OrganizationName,LicenseTypeId,LicenseTypeName, IsIntroductory
		,Remarks, OrgLicensePaymentId, PaymentMethodSystemName,MaskedCreditCardNumber
		, LicenseDescription,PaidDate,PaidBy,PaidByName,ChargePerPlayer,WithUnlimitedStorage)
		SELECT ROW_NUMBER() OVER (ORDER BY OLB.BillFromDate DESC) AS RowNumber
			,OLB.OrgLicenseBillId AS BillId, OLB.OrgLicenseId, OLB.BillFromDate, OLB.BillToDate, OLB.TotalAmount
			,OLB.CreatedDate AS BillCreatedDate, OLB.IsTrial
			, (CASE WHEN OLPD.OrgLicenseBillId IS NULL THEN 'Not Paid' ELSE PS.PaymentStatusName END) AS BillState
			,'[' + ISNULL((SELECT STUFF((SELECT ', ' 
							+ '{"DtlId":'+ CAST(OLBD.OrgLicenseBillDtlId AS VARCHAR(10)) + ','
							+ '"BillFor":"' + OLBD.BillFor + '",'
							+ '"Quantity":' + CAST(ISNULL(OLBD.Quantity,1) AS VARCHAR(10)) + ','
							+ '"Amount":' + CAST(OLBD.TotalAmount AS VARCHAR(20)) + '}'
				FROM 
					OrgLicenseBillDtl OLBD
				WHERE
					OLBD.OrgLicenseBillId = OLB.OrgLicenseBillId
				FOR XML PATH ('') , root('MyString'), type 
						 ).value('/MyString[1]','varchar(max)'),1,2,'')),'')
				+ ']' AS BillDetail
			, OI.OrganizationId
			,OI.OrganizationName
			,LT.LicenseTypeId
			,LT.LicenseTypeName
			, CAST((CASE WHEN OL.HasIntroductoryPlan	= 1 AND ISNULL(OL.IntroductoryPlanCancelDate,OLB.BillFromDate) >= OLB.BillFromDate THEN 1 
				ELSE 0 END) AS BIT) AS IsIntroductory
			, ISNULL((SELECT STUFF((SELECT ', ' 
							+(CASE WHEN P.PPNPackageId IS NOT NULL THEN P.PackageName  
								WHEN OLBD.BillFor = 'Number Of Player License' THEN 
										'Player License' + ' (' +CAST(OLBD.Quantity AS VARCHAR(10))+')'
								WHEN OLBD.BillFor = 'Number Of Players' AND OL.ChargePerPlayer = 1 THEN 
										'Number Of player' + ' (' +CAST(OLBD.Quantity AS VARCHAR(10))+')'
								ELSE OLBD.BillFor + ' (' +CAST(OLBD.Quantity AS VARCHAR(10))+')' END)  
				FROM 
					OrgLicenseBillDtl OLBD
				LEFT JOIN
					PPNPackage P
					ON P.LookUpName = OLBD.BillFor
				WHERE
					OLBD.OrgLicenseBillId = OLB.OrgLicenseBillId
					AND OLBD.BillFor NOT IN('NumberOfPlayers','Number Of Players')
				FOR XML PATH ('') , root('MyString'), type 
						 ).value('/MyString[1]','varchar(max)'),1,2,'')),'') AS Remarks
			,OLP.OrgLicensePaymentId
			,OLP.PaymentMethodSystemName
			,OLP.MaskedCreditCardNumber
			,LT.LicenseDescription
			,OLP.PaidDate
			,OLP.PaidBy
			, (UI.FullName) 			
			,OL.ChargePerPlayer
			,OL.WithUnlimitedStorage
		FROM
			[dbo].[OrgLicenseBill] OLB WITH (NOLOCK)
		INNER JOIN
			[dbo].[OrgLicense] OL WITH (NOLOCK)
			ON OLB.OrgLicenseId = OL.OrgLicenseId
			AND OLB.LicenseRefNo = OL.LicenseRefNo
		INNER JOIN
			[dbo].[OrganizationInfo] OI WITH (NOLOCK)
			ON OI.OrganizationId = OL.OrganizationId
		INNER JOIN
			[dbo].[LicenseType] LT WITH (NOLOCK)
			ON LT.LicenseTypeId = OL.LicenseTypeId
		LEFT JOIN
			(SELECT OrgLicenseBillId,MAX(OrgLicensePaymentId) AS OrgLicensePaymentId
			FROM
				OrgLicensePaymentDtl 
			GROUP BY OrgLicenseBillId) AS OLPD
			ON OLPD.OrgLicenseBillId = OLB.OrgLicenseBillId
		LEFT JOIN
			OrgLicensePayment OLP
			ON OLP.OrgLicensePaymentId = OLPD.OrgLicensePaymentId
		LEFT JOIN
			PaymentStatus PS WITH (NOLOCK)
			ON PS.PaymentStatusId = OLP.PaymentStatusId
		LEFT JOIN 
			VW_UserProfile UI
			ON UI.UserId = OLP.PaidBy
		WHERE 
			OL.OrganizationId = CASE WHEN ISNULL(@OrganizationId,0) = 0 THEN OL.OrganizationId ELSE @OrganizationId END
			AND OLB.OrgLicenseBillId = CASE WHEN ISNULL(@OrgLicenseBillId,0) = 0 THEN OLB.OrgLicenseBillId ELSE @OrgLicenseBillId END
			AND OLB.BillFromDate BETWEEN (CASE WHEN @FromDate IS NULL THEN OLB.BillFromDate ELSE @FromDate END)
								AND (CASE WHEN @ToDate IS NULL THEN OLB.BillFromDate ELSE @ToDate END)
			AND OLB.TotalAmount > 0
			AND OLB.TotalAmount = CASE WHEN ISNULL(@LicenseAmount,0) = 0 THEN OLB.TotalAmount  ELSE @LicenseAmount END;
	END;
	
	-- Paging
	SELECT * FROM #Tmp_LicenseBill
	WHERE 
		(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
		AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	ORDER BY RowNumber
	
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #Tmp_LicenseBill

	IF (ISNULL(@ShowAll,0) <> 1)
	BEGIN
		 SELECT
			 @PageNumber AS PageNumber
			 ,@PageSize AS PageSize
			 ,@TotalRecords AS TotalRecords
			 ,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END
	
	DROP TABLE #Tmp_LicenseBill;
	
END;
	
	