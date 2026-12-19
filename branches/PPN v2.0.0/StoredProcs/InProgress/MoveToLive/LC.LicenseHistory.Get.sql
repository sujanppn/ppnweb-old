
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
/*
    Test: 
    EXEC [dbo].[LC.LicenseHistory.Get] 409
*/

-- =============================================
ALTER PROCEDURE [dbo].[LC.LicenseHistory.Get]
(
	@OrganizationId INT
	,@PageNumber INT = 1
	,@PageSize INT = 20
	,@ShowAll INT = 1
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @OrganizationName VARCHAR(100)
	DECLARE @TotalRecords INT = 0
	
	SELECT @OrganizationName=[OrganizationName]
	FROM 
		[OrganizationInfo]
	WHERE [OrganizationId] = @OrganizationId;
	
	CREATE TABLE  #Tmp_LicenseHistory
	(
		RowNumber 		INT IDENTITY
		,OrganizationId		INT
		,OrganizationName 	VARCHAR(500)
		,LicenseTypeName	VARCHAR(500)
		,PaymentFrequency	VARCHAR(100)
		,PaidDate		DATETIME
		,BilledAmount	NUMERIC(12,2)
		,PaymentStatus	VARCHAR(40)
		,PaymentMethodSystemName	VARCHAR(100)
		,BillFromDate	DATE
		,BillToDate		DATE
		,TotalAmount	NUMERIC(12,2)
	);
	
	-- Advance License bill
	INSERT INTO  #Tmp_LicenseHistory
	(OrganizationId,OrganizationName ,LicenseTypeName,PaymentFrequency,PaidDate,BilledAmount
	,PaymentStatus,PaymentMethodSystemName,BillFromDate,BillToDate,TotalAmount)
	SELECT TOP 1 
		@OrganizationId AS          [OrganizationId],
		@OrganizationName AS        [OrganizationName],
		[LT].[LicenseTypeName],
		[OLA].[PaymentFrequency],
		[PaidDate],
		[OLB].[TotalAmount] AS      [BilledAmount],         
		[PS].[PaymentStatusName] AS [PaymentStatus],
		[PaymentMethodSystemName],
		[OLB].[BillFromDate],
		[OLB].[BillToDate],
		[OLP].[BillTotal] AS        [TotalAmount]
	FROM 
		[OrgLicenseAdvance] AS [OLA]
	INNER JOIN
		OrgLicense 	OL
		ON OL.OrgLicenseId = OLA.OrgLicenseId
	INNER JOIN 
		[LicenseType] AS [LT] 
		ON [OLA].[LicenseTypeId] = [LT].[LicenseTypeId]
	LEFT JOIN 
		[OrgLicenseBill] AS [OLB] 
		ON [OL].[OrgLicenseId] = [OLB].[OrgLicenseId]
	LEFT JOIN 
		[OrgLicensePaymentDtl] AS [OLPD] 
		ON [OLB].[OrgLicenseBillId] = [OLPD].[OrgLicenseBillId]
	LEFT JOIN 
		[OrgLicensePayment] AS [OLP] 
		ON [OL].[OrganizationId] = [OLP].[OrganizationId]
		AND [OLPD].[OrgLicensePaymentId] = [OLP].[OrgLicensePaymentId]
	LEFT JOIN 
		[PaymentStatus] AS [ps] 
		ON [OLP].[PaymentStatusId] = [ps].[PaymentStatusId]
	WHERE 
		[OL].[OrganizationId] = @OrganizationId
		AND OLB.IsAdvanceBill = 1
	ORDER BY OLA.OrgLicenseAdvanceId DESC;
	
	-- CURRENT LICENSE BILL
	INSERT INTO  #Tmp_LicenseHistory
	(OrganizationId,OrganizationName ,LicenseTypeName,PaymentFrequency,PaidDate,BilledAmount
	,PaymentStatus,PaymentMethodSystemName,BillFromDate,BillToDate,TotalAmount)
	SELECT @OrganizationId AS          [OrganizationId],
		@OrganizationName AS        [OrganizationName],
		[LT].[LicenseTypeName],
		[OL].[PaymentFrequency],
		[PaidDate],
		[OLB].[TotalAmount] AS      [BilledAmount],         
		[PS].[PaymentStatusName] AS [PaymentStatus],
		[PaymentMethodSystemName],
		[OLB].[BillFromDate],
		[OLB].[BillToDate],
		[OLP].[BillTotal] AS        [TotalAmount]
	FROM 
		[OrgLicense] AS [OL]
	INNER JOIN 
		[LicenseType] AS [LT] 
		ON [OL].[LicenseTypeId] = [LT].[LicenseTypeId]
	LEFT JOIN 
		[OrgLicenseBill] AS [OLB] 
		ON [OL].[OrgLicenseId] = [OLB].[OrgLicenseId]
		AND OL.LicenseRefNo = OLB.LicenseRefNo
	LEFT JOIN 
		[OrgLicensePaymentDtl] AS [OLPD] 
		ON [OLB].[OrgLicenseBillId] = [OLPD].[OrgLicenseBillId]
	LEFT JOIN 
		[OrgLicensePayment] AS [OLP] 
		ON [OL].[OrganizationId] = [OLP].[OrganizationId]
		AND [OLPD].[OrgLicensePaymentId] = [OLP].[OrgLicensePaymentId]
	LEFT JOIN 
		[PaymentStatus] AS [ps] 
		ON [OLP].[PaymentStatusId] = [ps].[PaymentStatusId]
	WHERE 
		[OL].[OrganizationId] = @OrganizationId
		AND ISNULL(OLB.IsAdvanceBill,0) = 0
	ORDER BY [OLB].[BillFromDate] DESC;
	
	-- Previous License Bill
	INSERT INTO  #Tmp_LicenseHistory
	(OrganizationId,OrganizationName ,LicenseTypeName,PaymentFrequency,PaidDate,BilledAmount
	,PaymentStatus,PaymentMethodSystemName,BillFromDate,BillToDate,TotalAmount)
	SELECT @OrganizationId AS          [OrganizationId],
		@OrganizationName AS        [OrganizationName],
		[LT].[LicenseTypeName],
		[OL].[PaymentFrequency],
		[PaidDate],
		[OLB].[TotalAmount] AS      [BilledAmount],         
		[PS].[PaymentStatusName] AS [PaymentStatus],
		[PaymentMethodSystemName],
		[OLB].[BillFromDate],
		[OLB].[BillToDate],
		[OLP].[BillTotal] AS        [TotalAmount]
	FROM 
		[OrgLicenseLog] AS [OL]
	INNER JOIN 
		[LicenseType] AS [LT] 
		ON [OL].[LicenseTypeId] = [LT].[LicenseTypeId]
	LEFT JOIN 
		[OrgLicenseBill] AS [OLB] 
		ON [OL].[OrgLicenseId] = [OLB].[OrgLicenseId]
		AND OL.LicenseRefNo = OLB.LicenseRefNo
	LEFT JOIN 
		[OrgLicensePaymentDtl] AS [OLPD] 
		ON [OLB].[OrgLicenseBillId] = [OLPD].[OrgLicenseBillId]
	LEFT JOIN 
		[OrgLicensePayment] AS [OLP] 
		ON [OL].[OrganizationId] = [OLP].[OrganizationId]
		AND [OLPD].[OrgLicensePaymentId] = [OLP].[OrgLicensePaymentId]
	LEFT JOIN 
		[PaymentStatus] AS [ps] 
		ON [OLP].[PaymentStatusId] = [ps].[PaymentStatusId]
	WHERE 
		[OL].[OrganizationId] = @OrganizationId
	ORDER BY [OLB].[BillFromDate] DESC;
	
	-- Paging
	SELECT * FROM #Tmp_LicenseHistory
	WHERE 
		(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
		AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	ORDER BY RowNumber
	
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #Tmp_LicenseHistory

	IF (ISNULL(@ShowAll,0) <> 1)
	BEGIN
		 SELECT
			 @PageNumber AS PageNumber
			 ,@PageSize AS PageSize
			 ,@TotalRecords AS TotalRecords
			 ,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END
	
	DROP TABLE #Tmp_LicenseHistory;
   
   
END;
