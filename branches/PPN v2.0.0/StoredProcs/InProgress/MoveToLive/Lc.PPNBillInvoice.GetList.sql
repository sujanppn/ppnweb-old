
/* This procedure is used to get bill list
Created by:      Manoj Kumar Shrestha
Created Date:    25-Aug-2016
Desc:            To Get Data From [dbo].[PPNBill] 

Test: 

EXEC [dbo].[Lc.PPNBillInvoice.GetList]
	@PPNBillId = 0
	,@BillNumber = ''
	,@BillType = ''
	,@OrganizationId = 2
	,@RequestingUserId = 0
	,@UserId = 0
	,@BillState = ''
	,@FromDate  = NULL
	,@ToDate  = NULL
	,@Field		= NULL
	,@Dir	 = NULL	
	,@PageNumber = 1
	,@PageSize = 2
	,@ShowDeleted = 0
	,@ShowAll = 1

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[Lc.PPNBillInvoice.GetList]
(
	@PPNBillId INT = 0
	,@BillNumber VARCHAR(12) = ''
	,@BillType VARCHAR(30) = ''
	,@OrganizationId INT = 0
	,@RequestingUserId INT = 0
	,@UserId INT = 0
	,@BillState VARCHAR(20) = ''
	,@FromDate DATETIME = NULL
	,@ToDate DATETIME = NULL
	,@Field		VARCHAR(50) = NULL
	,@Dir		VARCHAR(6) = NULL
	,@PageNumber INT = 1
	,@ShowDeleted SMALLINT = 0
	,@PageSize INT = 20
	,@ShowAll INT = 0
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @TotalRecords INT = 0;
	
	CREATE TABLE #TBL_PPNBill (InvoiceNumber INT, InvoiceDate DATETIME, BillType VARCHAR(30)
		,BillOf VARCHAR(60), OrganizationId INT, UserId INT
		, TotalAmount MONEY, BillBy INT, BillByFullName VARCHAR(200), Remarks VARCHAR(500), BillState VARCHAR(30)
		,RemainingAmount MONEY,DueDate DATETIME, LicenseTypeName VARCHAR(60),LicenseSubTypeName VARCHAR(60)
		,PaidDate DATETIME);
	
	IF ISNULL(@OrganizationId,0) <> 0
	BEGIN 
		INSERT INTO #TBL_PPNBill
		(InvoiceNumber, InvoiceDate, BillType, BillOf, OrganizationId, UserId
		, TotalAmount, BillBy, BillByFullName, Remarks, BillState
		,RemainingAmount,DueDate, LicenseTypeName,LicenseSubTypeName, PaidDate )
		SELECT
			ISNULL(P.[PPNBillId],0) AS InvoiceNumber
			--,ISNULL(P.[BillNumber],'') AS BillNumber
			,P.[BillDate] AS InvoiceDate
			,ISNULL(P.[BillType],'') AS BillType
			, (CASE WHEN P.[BillType] = 'ORGLICENSE' THEN 'PPNLicense' 
				WHEN P.[BillType] = 'ACTIVEPLAYER' THEN 'Player Activation' END) AS BillOf
			,ISNULL(P.[OrganizationId],0) AS OrganizationId
			,ISNULL(P.[UserId],0) AS UserId
			--,ISNULL(CONVERT(VARCHAR(10),P.[EffectiveFromDate],1),'') AS EffectiveFromDate
			--,ISNULL(P.[TotalMonth],0) AS TotalMonth
			--,ISNULL(CONVERT(VARCHAR(10),P.[EffectiveToDate],1),'') AS EffectiveToDate
			,(ISNULL(P.[TotalAmount],0.0) + ISNULL(P.[VatAmount],0.0)) AS TotalAmount
			--,ISNULL(P.[VatAmount],0.0) AS VatAmount			
			,ISNULL(P.[BillBy],0) AS BillBy
			, (UI.FirstName + ' ' + UI.LastName) AS BillByFullName
			,ISNULL(P.[Remarks],'') AS Remarks
			,ISNULL(P.[BillState],'') AS BillState
			,ISNULL(P.[RemainingAmount],(P.TotalAmount + P.VatAmount)) AS RemainingAmount
			,(CASE WHEN P.BillType = 'ACTIVEPLAYER' THEN DATEADD(DD,OD.Cutoffdays,P.EffectiveToDate)
				ELSE DATEADD(DD,OD.Cutoffdays,P.EffectiveFromDate) END) AS DueDate
			,LT.LicenseTypeName AS LicenseTypeName
			,LST.LicenseSubTypeName AS LicenseSubTypeName
			, VBP.PaidDate
		FROM 
			[dbo].[PPNBill] P  WITH(NOLOCK) 
		INNER JOIN
			[dbo].[OrglicenseDtl] OD WITH (NOLOCK)
			ON P.LicenseDtlId = OD.OrgLicenseDtlId
		INNER JOIN
			[dbo].[OrgLicense] OL WITH (NOLOCK)
			ON OD.OrgLicenseId = OL.OrgLicenseId
		INNER JOIN
			[dbo].[LicenseType] LT WITH (NOLOCK)
			ON OL.LicenseTypeId = LT.LicenseTypeId
		LEFT JOIN
			[dbo].[LicenseSubType] LST WITH (NOLOCK)
			ON OL.LicenseSubTypeId = LST.LicenseSubTypeId
		LEFT JOIN
			[dbo].[UserInfo] UI WITH (NOLOCK)
			ON P.BillBy = UI.UserId
		LEFT JOIN
			VWBillWithPaidDate VBP
			ON P.PPNBillId = VBP.PPNBillId
		WHERE 
			(ISNULL(@PPNBillId,0) = 0 OR P.PPNBillId = @PPNBillId)
			AND (ISNULL(@BillNumber,'') = '' OR P.BillNumber = @BillNumber)
			AND (ISNULL(@BillType,'') = '' OR P.BillType = @BillType)
			AND (ISNULL(@OrganizationId,0) = 0 OR P.OrganizationId = @OrganizationId)
			AND (ISNULL(@BillState,'') = '' OR P.BillState = @BillState)
			AND P.BillDate BETWEEN ISNULL(@FromDate, P.BillDate) AND ISNULL(@ToDate, P.BillDate);
	END;
	ELSE
	BEGIN
		INSERT INTO #TBL_PPNBill
		(InvoiceNumber, InvoiceDate, BillType, BillOf, OrganizationId, UserId
		, TotalAmount, BillBy, BillByFullName, Remarks, BillState
		,RemainingAmount,DueDate, LicenseTypeName,LicenseSubTypeName,PaidDate )
		SELECT
			ISNULL(P.[PPNBillId],0) AS InvoiceNumber
			--,ISNULL(P.[BillNumber],'') AS BillNumber
			,P.[BillDate] AS InvoiceDate
			,ISNULL(P.[BillType],'') AS BillType
			, (CASE WHEN P.[BillType] = 'PLAYERLICENSE' THEN 'PPNLicense'  END) AS BillOf
			,ISNULL(P.[OrganizationId],0) AS OrganizationId
			,ISNULL(P.[UserId],0) AS UserId
			--,ISNULL(CONVERT(VARCHAR(10),P.[EffectiveFromDate],1),'') AS EffectiveFromDate
			--,ISNULL(P.[TotalMonth],0) AS TotalMonth
			--,ISNULL(CONVERT(VARCHAR(10),P.[EffectiveToDate],1),'') AS EffectiveToDate
			,(ISNULL(P.[TotalAmount],0.0) + ISNULL(P.[VatAmount],0.0)) AS TotalAmount
			--,ISNULL(P.[VatAmount],0.0) AS VatAmount			
			,ISNULL(P.[BillBy],0) AS BillBy
			, (UI.FirstName + ' ' + UI.LastName) AS BillByFullName
			,ISNULL(P.[Remarks],'') AS Remarks
			,ISNULL(P.[BillState],'') AS BillState
			,ISNULL(P.[RemainingAmount],(P.TotalAmount + P.VatAmount)) AS RemainingAmount
			,DATEADD(DD,OD.Cutoffdays,P.EffectiveToDate) AS DueDate
			,LT.LicenseTypeName AS LicenseTypeName
			,NULL AS LicenseSubTypeName
			, VBP.PaidDate
		FROM 
			[dbo].[PPNBill] P  WITH(NOLOCK) 
		INNER JOIN
			[dbo].[PlayerlicenseDtl] OD WITH (NOLOCK)
			ON P.LicenseDtlId = OD.PlayerLicenseDtlId
		INNER JOIN
			[dbo].[PlayerLicense] OL WITH (NOLOCK)
			ON OD.PlayerLicenseId = OL.PlayerLicenseId
		INNER JOIN
			[dbo].[LicenseType] LT WITH (NOLOCK)
			ON OL.LicenseTypeId = LT.LicenseTypeId
		LEFT JOIN
			[dbo].[UserInfo] UI WITH (NOLOCK)
			ON P.BillBy = UI.UserId
		LEFT JOIN
			VWBillWithPaidDate VBP
			ON P.PPNBillId = VBP.PPNBillId
		WHERE 
			(ISNULL(@PPNBillId,0) = 0 OR P.PPNBillId = @PPNBillId)
			AND (ISNULL(@BillNumber,'') = '' OR P.BillNumber = @BillNumber)
			AND (ISNULL(@BillType,'') = '' OR P.BillType = @BillType)
			AND (ISNULL(@UserId,0) = 0 OR P.UserId = @UserId)
			AND (ISNULL(@BillState,'') = '' OR P.BillState = @BillState)
			AND P.BillDate BETWEEN ISNULL(@FromDate, P.BillDate) AND ISNULL(@ToDate, P.BillDate);
	END;
	
	-- ADDED FOR SORTING PURPOSE ONLY ======
	SELECT * INTO #TBL_PPNBill1 FROM #TBL_PPNBill WHERE 1 = 0;
	
	ALTER TABLE #TBL_PPNBill1 ADD RowNumber INT IDENTITY;	
	
	DECLARE @SQL NVARCHAR(MAX) = N'INSERT INTO #TBL_PPNBill1
									SELECT * FROM #TBL_PPNBill ORDER BY  '
									+ (CASE WHEN ISNULL(@Field,'') = '' THEN 'InvoiceNumber' ELSE @Field END) + ' '+
									(CASE WHEN ISNULL(@Dir,'') = '' THEN 'ASC' ELSE @Dir END) 
									
	EXECUTE sp_executeSQL      -- Dynamic T-SQL
			@SQL	
	-- ADDED FOR SORTING PURPOSE ONLY ====== END
	
	SELECT * FROM #TBL_PPNBill1
	WHERE 
	(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
	AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #TBL_PPNBill

	IF (ISNULL(@ShowAll,0) <> 1)
	BEGIN
		SELECT
			@PageNumber AS PageNumber
			,@PageSize AS PageSize
			,@TotalRecords AS TotalRecords
			,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END
END
