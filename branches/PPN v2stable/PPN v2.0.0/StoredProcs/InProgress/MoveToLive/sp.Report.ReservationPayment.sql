

-- =============================================
-- Author:		Abin
-- Create date: 6/16/2017 11:06:37 AM
-- Description:	Reservation payment report for org admin
/*

EXEC [dbo].[sp.Report.ReservationPayment]
    @OrganizationId = 113,
    @StartDate = '01/01/2017',
    @EndDate = '07/18/2017',
	@IsSettled = 0,
	@IsSystemRequest = 1
    

*/

-- =============================================
ALTER PROCEDURE [dbo].[sp.Report.ReservationPayment]
(@OrganizationId            INT=NULL,
 @StartDate            DATETIME=NULL,
 @EndDate              DATETIME=NULL,
 @RequestingUserId          INT=NULL,
 @IsSettled                 BIT=NULL,
 @Title            VARCHAR(100)=NULL,
 @PaidByName       VARCHAR(100)=NULL,
 @IsSystemRequest           BIT=NULL
)
AS
	    BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from
-- interfering with SELECT statements.
		   SET NOCOUNT ON;

		   SELECT [R].[ReservationId] AS                                                                                       [ReservationId],
				[RP].[ReservationPaymentId],
				[R].[Title] AS                                                                                               [ReservationTitle],
				[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier]([R].[Timezone], [R].[StartDate]) AS [StartDate],
				[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier]([R].[Timezone], [R].[EndDate]) AS   [EndDate],
				[RP].[ReservationFee] AS                                                                                     [ReservationFee],
				ISNULL([RP].[TransactionFee], 000) AS                                                                        [TransactionFee],
				ISNULL([RP].[CreditCardFee], 0.00) AS                                                                        [CreditCardFee],
				ISNULL([RP].[DiscountAmount], 0.00) AS                                                                       [DiscountAmount],
				ISNULL([RP].[RefundedAmount], 0.00) AS                                                                       [RefundedAmount],
				ISNULL([RP].[OrgCommission], 0.00) AS                                                                        [OrgCommission],
				[RP].[CheckOutPrice] AS                                                                                      [TotalAmount],
				(CASE WHEN [RP].[PaymentMethodSystemName] = 'creditcard' AND  PS.Lookupname = 'pending' THEN 'Payment Failed'
					ELSE [PS].[PaymentStatusName]  END) AS                                                                   [PaymentStatusName],
				[RP].[PaymentMethodSystemName] AS                                                                            [PaymentMethod],
				[RP].[PaidDate] AS                                                                                           [PaidDate],
				[UI].[fullName] AS                                                                                           [PaidBy],
				CAST([RP].[PaymentGUID] AS VARCHAR(50)) AS                                                                   [PaymentGUID],
				ISNULL([R].[IsBulkPayment], 0) AS                                                                            [IsBulkPayment],
				ISNULL([RP].[IsGroupPayment], 0) AS                                                                          [IsGroupPayment],
				ISNULL([R].[IsEntireLocation], 0) AS                                                                         [IsEntireLocation],
				ISNULL([R].[IsWholeDay], 0) AS                                                                               [IsWholeDay],
				CAST([R].[GroupId] AS VARCHAR(50)) AS                                                                        [GroupId],
				ISNULL([RP].[CheckOutPrice], 0.00) - ISNULL([RP].[TransactionFee], 0.00) - ISNULL([RP].[CreditCardFee], 0.00) + ISNULL([RP].[OrgCommission], 0.00) -
				ISNULL([RP].[RefundedAmount], 0.00) AS                                                                       [BalanceAmt],
				ISNULL([RP].[IsSettled], 0) AS                                                                               [IsSettled]
		   FROM [ReservationPayment] AS [RP]
		   INNER JOIN [Reservation] AS [R] ON [R].[ReservationId] = [RP].[ReservationId]
		   INNER JOIN [PaymentStatus] AS [PS] ON [PS].[PaymentStatusId] = [RP].[PaymentStatusId]
		   INNER JOIN [VW_UserProfile] AS [UI] ON [UI].[UserId] = [RP].[PaidBy]
		   WHERE [R].[OrganizationId] = @OrganizationId
			    AND ([RP].[PaidDate] BETWEEN @StartDate AND @EndDate)
			    AND ((@IsSettled IS NULL)
				    OR (@IsSettled IS NOT NULL
					   AND ISNULL([RP].[IsSettled], 0) = @IsSettled))
			    AND ([r].[Title] = @Title
				    OR @Title IS NULL
				    OR @Title = '')
			    AND (([ui].[fullName] LIKE @PaidByName+'%'
					OR [ui].[fullName1] LIKE @PaidByName+'%')
				    OR @PaidByName IS NULL
				    OR @PaidByName = '')
		   ORDER BY [RP].[PaidDate] DESC,
				  [R].[Title]

	    END 
