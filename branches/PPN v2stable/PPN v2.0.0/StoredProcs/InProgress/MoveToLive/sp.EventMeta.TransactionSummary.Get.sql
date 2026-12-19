-- =============================================
-- Author:		Suraj R. Shrestha
-- Create date: 14th Sept, 2017
-- Description:	Get the summay of Organization Payment Total provided UserId.
/*
Test:
 EXEC [dbo].[sp.EventMeta.TransactionSummary.Get] 871
 EXEC [dbo].[sp.EventMeta.TransactionSummary.Get] 3
 [dbo].[sp.EventMeta.TransactionDetail.Get] 918
*/
/*
Updated By: Manoj Kumar Shrestha
Change Log Date: 
Desc: 

*/

-- =============================================
ALTER PROCEDURE [dbo].[sp.EventMeta.TransactionSummary.Get]
(@UserId       [INT],
 @StartDate DATETIME=NULL,
 @EndDate   DATETIME=NULL
)
AS
	    BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from
-- interfering with SELECT statements.
	SET NOCOUNT ON;
	
	-- get all the organization of agent
	SELECT OrganizationId
	INTO #Tmp_AgentOrganization
	FROM 
		SalesAgent 
	WHERE
		UserId = @UserId;
		   
		   
	-- ADDED BY MANOJ ========= 23-Oct-2017 ======= START
	/*SELECT SA.OrganizationId, SA.CommissionPercent, SA.EffectiveDate,SA.EffectiveToDate, CT.LookupName 
	FROM 
		SalesAgent SA
	INNER JOIN
		SalesAgentDtl_V2 SAD
		ON SA.SalesAgentId = SAD.AgentId
	INNER JOIN
		CommissionType CT
		ON CT.Id = SAD.CommissionTypeId
	WHERE SA.UserId = @UserId;*/

	-- ADDED BY MANOJ ========= 23-Oct-2017 ======= END
	
		 /*  SELECT [SalesAgentId],
				[UserId],
				[OrganizationId],
				[CommissionPercent],
				[EffectiveDate],
				[EffectiveToDate],
				[PPNLicense],
				[TransactionFee]
		   FROM
		   (*/
			  SELECT SA.[SalesAgentId],
				    SA.[UserId],
				    SA.[OrganizationId],
					OI.OrganizationName,
				    MAX(SA.[CommissionPercent]) AS CommissionPercent,
				    MAX([EffectiveDate]) AS EffectiveDate,
				    MAX([EffectiveToDate]) AS EffectiveToDate,
				    ISNULL(MAX([tfee].[TxnFee]),0) AS TransactionFee,
					ISNULL(MAX(tfee.EventFee),0) AS EventFee,
					ISNULL(MAX(tfee.CreditCardFee),0) AS CreditCardFee,
					ISNULL(MAX(tfee.DiscountAmount),0) AS DiscountAmount,
					--MAX(tfee.RefundAmount) AS RefundAmount,
					ISNULL(MAX(OP.PPNLicense),0) AS PPNLicense
					,MAX(SA.CommissionPercent) AS CommissionPercent
					,CAST((ISNULL(MAX([tfee].[TxnFee]),0) * MAX(SA.CommissionPercent)/100) 
						+ (ISNULL(MAX(OP.PPNLicense),0) * MAX(SA.CommissionPercent)/100) AS NUMERIC(12,2)) AS Commission
			  FROM [SalesAgent] AS [SA]
			  INNER JOIN [SalesAgentDtl_V2] AS [SAD] ON [SA].[SalesAgentId] = [SAD].[AgentId]
			  INNER JOIN [CommissionType] AS [CT] ON [SAD].[CommissionTypeId] = [CT].[Id]
			  INNER JOIN 
					OrganizationInfo OI
					ON OI.OrganizationId = SA.OrganizationId
			  LEFT JOIN
			  (
				 SELECT [OrganizationId]
					,ISNULL(SUM(EventFee),0) AS  EventFee
					,ISNULL(SUM([TxnFee]),0) AS [TxnFee]
					,ISNULL(SUM(CreditCardFee),0) AS CreditCardFee
					,ISNULL(SUM(DiscountAmount),0) AS DiscountAmount
					--,SUM(RefundAmount) AS RefundAmount
				 FROM
				 (
					SELECT EM.[OwnerOrganizationId] AS [OrganizationId]
						,SUM(EP.EventFee) AS EventFee
						,SUM([EP].[TransactionFee]) AS [TxnFee]
						, SUM(EP.CreditCardFee) AS CreditCardFee
						,SUM(EP.DiscountAmount) AS DiscountAmount
						--,SUM(EPR.RefundedAmount) AS RefundAmount
					FROM 
						[EventMeta] AS [EM]
					INNER JOIN
						#Tmp_AgentOrganization T
						ON EM.OwnerOrganizationId = T.OrganizationId
					INNER JOIN [EventPayment] AS [EP] 
						ON [EM].[EventMetaId] = [EP].[EventMetaId]
					INNER JOIN
						PaymentStatus PS
						ON PS.PaymentStatusId = EP.PaymentStatusId
					/*LEFT JOIN
						EventPaymentRefund EPR
						ON EP.EventPaymentId = EPR.EventPaymentId*/
					WHERE
						EP.IsSettled = 1
						AND PS.LookUpName NOT IN ('cancel','refund')
						AND[EM].[DeletedDate] IS NULL
					GROUP BY EM.[OwnerOrganizationId]
					UNION ALL
					SELECT [OMR].[OrganizationId]
						,SUM(OMP.BillAmount) AS EventFee
						,SUM([OMP].[TransactionFee]) AS [TxnFee]
						, SUM(OMP.CreditCardFee) AS CreditCardFee
						,NULL AS DiscountAmount
						--,SUM(OMP.RefundedAmount) AS RefundAmount
					FROM 
						[OrgMembershipRegistration] AS [OMR]
					INNER JOIN
						#Tmp_AgentOrganization T
						ON OMR.OrganizationId = T.OrganizationId
					INNER JOIN 
						[OrgMembershipBill] AS [OMB] 
						ON [OMR].[OrgMembershipRegistrationId] = [OMB].[OrgMembershipRegistrationId]
					INNER JOIN 
						[OrgMembershipPaymentDtl] AS [OMPD] 
						ON [OMB].[OrgMembershipBillId] = [OMPD].[OrgMembershipBillId]
					INNER JOIN 
						[OrgMembershipPayment] AS [OMP] 
						ON [OMPD].[OrgMembershipPaymentId] = [OMP].[OrgMembershipPaymentId]
					INNER JOIN
						PaymentStatus PS
						ON PS.PaymentStatusId = OMP.PaymentStatusId
					/*LEFT JOIN
						OrgMembershipPaymentRefund OMPR
						ON OMP.OrgMembershipPaymentId = OMPR.OrgMembershipPaymentId*/
					WHERE 
						OMP.IsSettled = 1
						AND PS.LookUpName NOT IN ('cancel','refund')
						AND [OMR].[CancelledDate] IS NULL
					GROUP BY 
						[OMR].[OrganizationId]
					UNION ALL
					SELECT [R].[OrganizationId]
						,SUM(R.Amount) AS EventFee
						,SUM([RP].[TransactionFee]) AS [TxnFee]
						, SUM(RP.CreditCardFee) AS CreditCardFee
						,SUM(RP.DiscountAmount) AS DiscountAmount
						--,SUM(RPR.MaxRepayment) AS RefundAmount
						 
					FROM 
						[Reservation] AS [R]
					INNER JOIN 
						[ReservationPayment] AS [RP]
						ON [R].[ReservationId] = [RP].[ReservationId]
					INNER JOIN
						PaymentStatus PS
						ON PS.PaymentStatusId = RP.PaymentStatusId
					/*LEFT JOIN
						ReservationPaymentRefund RPR
						ON RP.ReservationPaymentId = RPR.ReservationPaymentId
						AND RPR.DeletedDate IS NULL*/
					WHERE 
						PS.LookUpName NOT IN ('cancel','refund')
						AND[R].[DeletedDate] IS NULL
					GROUP BY [R].[OrganizationId]
				 ) AS [t]
				 GROUP BY [t].[OrganizationId]
			  ) AS [tfee] 
			  ON 
			  [SA].[OrganizationId] = [tfee].[OrganizationId]
			  AND CT.LookUpName = 'TransactionFee'
			LEFT JOIN
				(SELECT OLP.OrganizationId, ISNULL(SUM(BillTotal),0) AS PPNLicense
				FROM
					OrgLicensePayment OLP
				INNER JOIN
					#Tmp_AgentOrganization T
					ON OLP.OrganizationId = T.OrganizationId
				INNER JOIN
					PaymentStatus PS
					ON PS.PaymentStatusId = OLP.PaymentStatusId
				WHERE
					PS.LookupName = 'paid'
				GROUP BY
					OLP.OrganizationId) AS OP
			ON OP.OrganizationId = SA.OrganizationId
			AND CT.LookUpName = 'PPNLicense'
			WHERE SA.UserId = @UserId
			GROUP BY 
				SA.[SalesAgentId], SA.[UserId],  [SA].[OrganizationId],OI.OrganizationName
		   /*) AS [p] PIVOT(SUM([TxnFee]) FOR [LookupName] IN([PPNLicense],
												  [TransactionFee])) AS [pvt]*/

-- SELECT [SA].[UserId],
--[SA].[SalesAgentId],
--[SA].[OrganizationId],
--[OI].[OrganizationName],
--[SA].[CommissionPercent],
--[UP].[FullName],
--[EMS].[EventFee],
--[EMS].[TransactionFee],
--[EMS].[CreditCardFee],
--[EMS].[DiscountAmount],
--[EMS].[CheckoutPrice],
--[EMS].[RefundedAmount],
--[EMS].[TransactionFee] * ([CommissionPercent] / 100) AS [CommissionAmount],
--[EMS].[LastPaidOn]
-- FROM [SalesAgent] AS [SA]
-- INNER JOIN [OrganizationInfo] AS [OI] ON [SA].[OrganizationId] = [OI].[OrganizationId]
-- INNER JOIN [VW_UserProfile] AS [UP] ON [SA].[UserId] = [UP].[UserId]
-- LEFT JOIN
-- (
-- SELECT [EM].[OwnerOrganizationId],
--    SUM([EP].[EventFee]) AS        [EventFee],
--    SUM([EP].[TransactionFee]) AS  [TransactionFee],
--    SUM([EP].[CreditCardFee]) AS   [CreditCardFee],
--    SUM([EP].[DiscountAmount]) AS  [DiscountAmount],
--    SUM([EP].[CheckoutPrice]) AS   [CheckoutPrice],
--    SUM([EPR].[RefundedAmount]) AS [RefundedAmount],
--    MAX([EP].[PaidDate]) AS        [LastPaidOn]
-- FROM [EventMeta] AS [EM]
-- INNER JOIN [EventPayment] AS [EP] ON [EM].[EventMetaId] = [EP].[EventMetaId]
-- INNER JOIN [PaymentStatus] AS [PS] ON [EP].[PaymentStatusId] = [PS].[PaymentStatusId]
-- LEFT JOIN
-- (
-- SELECT [EventPaymentId],
--	   SUM([RefundedAmount]) AS [RefundedAmount]
-- FROM [EventPaymentRefund]
-- GROUP BY [EventPaymentId]
-- ) AS [EPR] ON [EP].[EventPaymentId] = [EPR].[EventPaymentId]
-- WHERE [EP].[CheckoutPrice] > 0
--   AND (([EP].[PaymentMethodSystemName] = 'CreditCard'
--	    AND [PS].[PaymentStatusName] NOT IN('Pending', 'Refunded'))
-- OR ([EP].[PaymentMethodSystemName] <> 'CreditCard')
-- AND [PS].[PaymentStatusName] NOT IN('Refunded'))
-- AND ([EP].[PaidDate] BETWEEN @StartDate AND @EndDate
--  OR @StartDate IS NULL
--  OR @EndDate IS NULL)
-- GROUP BY [EM].[OwnerOrganizationId]
-- ) AS [EMS] ON [SA].[OrganizationId] = [EMS].[OwnerOrganizationId]
-- WHERE [SA].[UserId] = @UserId
-- SELECT [OI].[OrganizationName],
--[OI].[OrganizationId],
--SUM([EP].[EventFee]) AS       [EventFee],
--SUM([EP].[TransactionFee]) AS [TransactionFee],
--SUM([EP].[CreditCardFee]) AS  [CreditCardFee],
--SUM([EP].[DiscountAmount]) AS [DiscountAmount],
--SUM([EP].[CheckoutPrice]) AS  [CheckoutPrice],
--SUM([EP].[RefundedAmount]) AS [RefundedAmount],
--MAX([EP].[PaidDate]) AS       [LastPaidOn],
--0.00 as CommissionAmount
-- FROM [OrganizationCoach] AS [OC]
-- INNER JOIN [OrganizationInfo] AS [OI] ON [OC].[OrganizationId] = [OI].[OrganizationId]
-- INNER JOIN [EventMeta] AS [EM] ON [OC].[OrganizationId] = [EM].[OwnerOrganizationId]
-- INNER JOIN [EventPayment] AS [EP] ON [EM].[EventMetaId] = [EP].[EventMetaId]
-- INNER JOIN [VW_UserProfile] AS [UP] ON [EP].[PaidBy] = [UP].[UserId]
-- INNER JOIN [PaymentStatus] AS [PS] ON [EP].[PaymentStatusId] = [PS].[PaymentStatusId]
-- LEFT JOIN
-- (
-- SELECT [EventPaymentId],
--    SUM([RefundedAmount]) AS [RefundedAmount]
-- FROM [EventPaymentRefund]
-- GROUP BY [EventPaymentId]
-- ) AS [EPR] ON [EP].[EventPaymentId] = [EPR].[EventPaymentId]
-- WHERE [OC].[UserId] = @UserId
--   AND [EP].[CheckoutPrice] > 0
--   AND (([EP].[PaymentMethodSystemName] = 'CreditCard'
--	AND [PS].[PaymentStatusName] NOT IN('Pending', 'Refunded'))
-- OR ([EP].[PaymentMethodSystemName] <> 'CreditCard')
-- AND [PS].[PaymentStatusName] NOT IN('Refunded'))
-- AND ([EP].[PaidDate] BETWEEN @StartDate AND @EndDate
--  OR @StartDate IS NULL
--  OR @EndDate IS NULL)
-- GROUP BY [OI].[OrganizationId],
--  [OI].[OrganizationName]
-- ORDER BY [OI].[OrganizationName]
	    END
