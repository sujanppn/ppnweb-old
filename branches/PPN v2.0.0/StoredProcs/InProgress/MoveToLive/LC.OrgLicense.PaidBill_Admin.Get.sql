
-- =============================================
-- Author:		Suraj R. Shrestha
-- Create date: 
-- Description:	Get all paid bill details.
-- =============================================
/*
Updated By: Manoj Kumar Shrestha	
Change Log Date: 16-Apr-2019
Desc: Refund is done based on Payment table (Prev. refund is done based on bill)
*/
ALTER PROCEDURE [dbo].[LC.OrgLicense.PaidBill_Admin.Get]
(@SearchText VARCHAR(50)='',
 @FromDate      DATETIME=NULL,
 @ToDate        DATETIME=NULL,
 @PageNumber         INT=1,
 @PageSize           INT=20,
 @ShowAll            BIT=0
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @TotalRecords      INT,	 @CurDate      DATETIME=GETUTCDATE();

	IF ISNULL(@FromDate, '') = ''
		AND ISNULL(@ToDate, '') = ''
	BEGIN
		SET @FromDate=DATEADD([MM], -1, @CurDate);
		SET @ToDate=@CurDate;
	END;
	ELSE
	BEGIN
		IF ISNULL(@FromDate, '') <> ''
			AND ISNULL(@ToDate, '') = ''
		BEGIN
			SET @ToDate=DATEADD([MM], 1, @FromDate);
		END;
		ELSE
		BEGIN
			IF ISNULL(@FromDate, '') = ''
				AND ISNULL(@ToDate, '') <> ''
			BEGIN
				SET @FromDate=DATEADD([MM], -1, @ToDate);
			END;
		END
	END

	SELECT ROW_NUMBER() OVER( ORDER BY OI.OrganizationName, OLP.PaidDate DESC) AS RowNumber,
		[OI].[OrganizationName],
		OI.OrganizationId,
		OLP.OrgLicensePaymentId,
		OLP.PaymentGUID,
		[OLP].[BillTotal] AS   [PaidAmount],
		[OLP].[PaidDate] AS    [PaidDate],
		CASE
			WHEN [OLP].[PaymentMethodSystemName] = 'CreditCard'
			THEN 'Credit Card'
			ELSE [OLP].[PaymentMethodSystemName]
			END AS             [PaymentBy],
		[PS].[PaymentStatusName],
		PS.PaymentStatusId
		,ISNULL(OLPR.RefundedAmount,0) AS RefundedAmount
		,OLPR.RefundedDate AS RefundedDate
		,OLPR.Remarks AS RefundRemarks
		
	INTO [#Tmp_LicensePaidBill]
	FROM 
		[OrganizationInfo] AS [OI]
	INNER JOIN 
		[OrgLicense] AS [OL] 
		ON [OL].[OrganizationId] = [OI].[OrganizationId]
	INNER JOIN 
		[OrgLicensePayment] AS [OLP] 
		ON [OI].[OrganizationId] = [OLP].[OrganizationId]
	INNER JOIN 
		[PaymentStatus] AS [PS] 
		ON [OLP].[PaymentStatusId] = [PS].[PaymentStatusId]
	LEFT JOIN
		OrgLicensePaymentRefund OLPR
		ON OLPR.OrgLicensePaymentId = OLP.OrgLicensePaymentId
	WHERE 
		[OLP].[PaidDate] BETWEEN @FromDate AND @ToDate
		AND ([OI].[OrganizationName] LIKE @SearchText+'%'
			OR @SearchText IS NULL
			OR @SearchText = '')
   ORDER BY [OrganizationName]

   SELECT @TotalRecords=COUNT(1)
   FROM [#Tmp_LicensePaidBill];

--PAGINATION AS PER GIVEN PARAMETER
   SELECT *
   FROM [#Tmp_LicensePaidBill]
   WHERE(@ShowAll = 1
		OR ([RowNumber] > ((@PageNumber - 1) * @PageSize)))
	   AND (@ShowAll = 1
		   OR ([RowNumber] <= (@PageNumber * @PageSize)));

   IF(ISNULL(@ShowAll, 0) <> 1)
	  BEGIN
		 SELECT @PageNumber AS                                                    [PageNumber],
			   @PageSize AS                                                      [PageSize],
			   @TotalRecords AS                                                  [TotalRecords],
			   CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS [TotalPages]
	  END

   DROP TABLE [#Tmp_LicensePaidBill];
END
