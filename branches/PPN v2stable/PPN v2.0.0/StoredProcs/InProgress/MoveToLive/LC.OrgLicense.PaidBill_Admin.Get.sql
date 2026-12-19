
-- =============================================
-- Author:		Suraj R. Shrestha
-- Create date: 
-- Description:	Get all paid bill details.
-- =============================================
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
		   DECLARE @TotalRecords      INT,
				 @CurDate      DATETIME=GETUTCDATE();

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

		   SELECT ROW_NUMBER() OVER( ORDER BY OI.OrganizationName, OLB.BillFromDate DESC) AS RowNumber,
				[OI].[OrganizationName],
				OI.OrganizationId,
				OLP.OrgLicensePaymentId,
				OLB.OrgLicenseBillId,
				[OLB].[BillFromDate],
				[OLB].[BillToDate],
				[OLB].[TotalAmount] AS [BillAmount],
				[OLP].[BillTotal] AS   [PaidAmount],
				[OLP].[PaidDate] AS    [PaidDate],
				CASE
				    WHEN [OLP].[PaymentMethodSystemName] = 'CreditCard'
				    THEN 'Credit Card'
				    ELSE [OLP].[PaymentMethodSystemName]
				    END AS             [PaymentBy],
				[PS].[PaymentStatusName],
				OLPD.RefundedAmount AS RefundedAmount,
				OLPD.RefundedDate AS RefundedDate,
				OLPD.RefundedBy AS RefundedBy,
				OLPD.RefundRemarks AS RefundRemarks
		   INTO [#Tmp_LicensePaidBill]
		   FROM [OrganizationInfo] AS [OI]
		   INNER JOIN [OrgLicense] AS [OL] ON [OL].[OrganizationId] = [OI].[OrganizationId]
		   INNER JOIN [OrgLicenseBill] AS [OLB] ON [OL].[OrgLicenseId] = [OLB].[OrgLicenseId]
										   AND [OL].[LicenseRefNo] = [OLB].[LicenseRefNo]
		   INNER JOIN [OrgLicensePaymentDtl] AS [OLPD] ON [OLB].[OrgLicenseBillId] = [OLPD].[OrgLicenseBillId]
		   INNER JOIN [OrgLicensePayment] AS [OLP] ON [OLPD].[OrgLicensePaymentId] = [OLP].[OrgLicensePaymentId]
		   INNER JOIN [PaymentStatus] AS [PS] ON [OLP].[PaymentStatusId] = [PS].[PaymentStatusId]
		   WHERE [PS].[LookupName] IN ( 'Paid','Refunded')
			    AND [OLP].[PaidDate] BETWEEN @FromDate AND @ToDate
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
