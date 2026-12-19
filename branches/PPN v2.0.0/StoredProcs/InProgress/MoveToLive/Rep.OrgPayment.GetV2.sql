
/*
Created by:      RAJ SILWAL
Created Date:    9/30/2016
Desc:            To Get Data From [dbo].[OrgPayment] 
Test: 
DECLARE @LastBalance	NUMERIC(12,2)
EXEC [dbo].[Rep.OrgPayment.GetV2]
	@OrganizationId  = 2
	,@StartDate ='2017/3/1'
	,@EndDate =NULL
	,@RequestingUserId  = 0
	,@LastBalance = @LastBalance OUTPUT
SELECT @LastBalance AS LastBalance

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/


ALTER PROCEDURE [dbo].[Rep.OrgPayment.GetV2]
(
	@OrganizationId INT = 0
	,@StartDate DATETIME=NULL
	,@EndDate DATETIME=NULL
	,@RequestingUserId INT = 0
	,@LastBalance	NUMERIC(12,2) = NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @TotalRecords INT = 0;
    CREATE TABLE #Tmp_PaymentTable
	(
		 RowNumber Int
		,YearNumber INT
		,MonthName VARCHAR(20)
		,MonthNumber INT
		,OrganizationName VARCHAR(200)
		,SettledAmount NUMERIC(12,2)
		,TotalcollectedByPPN NUMERIC(12,2)
		,EventPaymentCollection NUMERIC(12,2)
		,OrgMembershipCollection NUMERIC(12,2)
		,ReservationCollection NUMERIC(12,2)
		,ReceivedFromPPN NUMERIC(12,2)
	);


	

	DECLARE @TEMPOrganizationName VARCHAR(200);
	SELECT @TEMPOrganizationName =  OrganizationName FROM OrganizationInfo Where OrganizationId=@OrganizationId;
	
	DECLARE @PlayerPaidAmt DECIMAL(18,2), @PaymentCancelCharge DECIMAL(18,2), @CashNChequeCharge DECIMAL(18,2)
	DECLARE @SettlePlayerPaidAmt DECIMAL(18,2), @SettlePaymentCancelCharge DECIMAL(18,2), @SettleCashNChequeCharge DECIMAL(18,2)
	DECLARE @NotSettlePlayerPaidAmt DECIMAL(18,2), @NotSettlePaymentCancelCharge DECIMAL(18,2), @NotSettleCashNChequeCharge DECIMAL(18,2)

	DECLARE @MNTH INT = 1, @EventPaymentCollection DECIMAL(18,2)=0,@OrgMembershipCollection DECIMAL(18,2)=0
		,@TotalAmntFrmPPN DECIMAL(18,2)=0, @Balance DECIMAL(18,2)=0, @ReservationCollection NUMERIC(12,2) = 0
		,@SettledAmount NUMERIC(12,2);
	
	SET @StartDate = CAST(CAST(YEAR(@StartDate) AS VARCHAR(4)) + '-01-01' AS DATE)

	WHILE(@MNTH<=12)
	BEGIN
			--SET @EndDate=DATEADD(day,-1,DATEADD(month,1,@StartDate))
			--select @StartDate , @EndDate
		
		IF (DATEPART(Year,getutcdate()) < (DATEPART(Year,@StartDate)))
			BREAK;

		ELSE IF (DATEPART(Year,getutcdate()) = (DATEPART(Year,@StartDate)))
		BEGIN
			IF(datepart(month,getutcdate())<@MNTH)
				BREAK;
		END;

		--============== EVENT Payment Calculation ========= Start ========
		-- Event Paid Case -- EVENT PAYMENT
		SET @PlayerPaidAmt = ISNULL((SELECT SUM(ISNULL(NetPayAmt,0) + ISNULL(OrgCommission,0) - ISNULL(R.RefundedAmount,0))
								FROM
									[dbo].[EventPayment] EP WITH (NOLOCK)
								INNER JOIN
									[dbo].[EventMeta] EM WITH (NOLOCK)
									ON EP.EventMetaId = EM.EventMetaId
								INNER JOIN
									[dbo].[PaymentStatus] PS WITH (NOLOCK)
									ON EP.PaymentStatusId= PS.PaymentStatusID
								LEFT JOIN
									(SELECT  EP1.EventPaymentId, SUM(ER.RefundedAmount) AS RefundedAmount
									FROM	
										EventPaymentRefund ER
									INNER JOIN
										EventPayment EP1
										ON EP1.EventPaymentId = ER.EventPaymentId
									GROUP BY EP1.EventPaymentId) R
									ON EP.EventPaymentId = R.EventPaymentId
								WHERE
									EM.OwnerOrganizationId = @OrganizationId
								AND	PS.LookUpName IN ('paid','partiallyrefunded','refunded')
								AND EP.PaymentMethodSystemName = 'creditcard'
								AND datepart(month,EP.PaidDate)= @Mnth
								AND datepart(year,EP.PaidDate)=datepart(year,@StartDate)),0);
		
		
		-- Event Partially refunded case
		/*SET @PlayerPaidAmt = @PlayerPaidAmt + ISNULL((SELECT SUM(ISNULL(NetPayAmt,0) + ISNULL(OrgCommission,0) - ISNULL(EP.RefundedAmount,0))
												FROM
													[dbo].[EventPayment] EP WITH (NOLOCK)
												INNER JOIN
													[dbo].[EventMeta] EM WITH (NOLOCK)
													ON EP.EventMetaId = EM.EventMetaId
												INNER JOIN
													[dbo].[PaymentStatus] PS WITH (NOLOCK)
													ON EP.PaymentStatusId= PS.PaymentStatusID
												WHERE
													EM.OwnerOrganizationId = @OrganizationId
												AND	PS.LookUpName='partiallyrefunded'
												AND EP.PaymentMethodSystemName = 'creditcard'
												AND (EP.CheckOutPrice - EP.RefundedAmount) >= (EP.TransactionFee + EP.CreditCardFee)
												AND datepart(month,EP.PaidDate)=@Mnth
												AND datepart(year,EP.PaidDate)=datepart(year,@StartDate)),0);*/
		
		-- payment done by cash/cheque case
		SET @CashNChequeCharge = ISNULL((SELECT ISNULL(SUM(ISNULL(TransactionFee,0) - ISNULL(OrgCommission,0)),0)
									FROM
										[dbo].[EventPayment] EP WITH (NOLOCK)
									INNER JOIN
										[dbo].[EventMeta] EM WITH (NOLOCK)
										ON EP.EventMetaId = EM.EventMetaId
									INNER JOIN
										[dbo].[PaymentStatus] PS WITH (NOLOCK)
										ON EP.PaymentStatusId= PS.PaymentStatusID
									WHERE
										EM.OwnerOrganizationId = @OrganizationId
									AND	PS.LookUpName IN ('refunded', 'partialrefunded','paid','pending')
									AND EP.PaymentMethodSystemName = 'cashcheck'
									AND datepart(month,EP.PaidDate)= @Mnth
									AND datepart(year,EP.PaidDate)=datepart(year,@StartDate)),0);
		
		-- Event Refunded case (transactionfee and credit card fee will pay by organization)
		/*SET @PaymentCancelCharge =  ISNULL((SELECT SUM(ISNULL(TransactionFee,0) + ISNULL(CreditCardFee,0))
									FROM
										[dbo].[EventPayment] EP WITH (NOLOCK)
									INNER JOIN
										[dbo].[EventMeta] EM WITH (NOLOCK)
										ON EP.EventMetaId = EM.EventMetaId
									INNER JOIN
										[dbo].[PaymentStatus] PS WITH (NOLOCK)
										ON EP.PaymentStatusId= PS.PaymentStatusID
									WHERE
										EM.OwnerOrganizationId = @OrganizationId
									AND	PS.LookUpName='refunded'
									AND EP.PaymentMethodSystemName = 'creditcard'
									AND datepart(month,EP.PaidDate)=@Mnth
									AND datepart(year,EP.PaidDate)=datepart(year,@StartDate)),0);*/
		
		-- Event Partially Refunded case 
		/*SET @PaymentCancelCharge = @PaymentCancelCharge + ISNULL((SELECT SUM(ISNULL(TransactionFee,0) + ISNULL(CreditCardFee,0))
														FROM
															[dbo].[EventPayment] EP WITH (NOLOCK)
														INNER JOIN
															[dbo].[EventMeta] EM WITH (NOLOCK)
															ON EP.EventMetaId = EM.EventMetaId
														INNER JOIN
															[dbo].[PaymentStatus] PS WITH (NOLOCK)
															ON EP.PaymentStatusId= PS.PaymentStatusID
														WHERE
															EM.OwnerOrganizationId = @OrganizationId
														AND	PS.LookUpName='partiallyrefunded'
														AND EP.PaymentMethodSystemName = 'creditcard'
														AND (EP.CheckOutPrice - EP.RefundedAmount) < (EP.TransactionFee + EP.CreditCardFee)
														AND datepart(month,EP.PaidDate)=@Mnth
														AND datepart(year,EP.PaidDate)=datepart(year,@StartDate)),0);*/

		--SELECT @PlayerPaidAmt, @PaymentCancelCharge, @CashNChequeCharge
		SET @EventPaymentCollection = @PlayerPaidAmt - @CashNChequeCharge ;   -- - @PaymentCancelCharge 
		--TOTALAMNT
			
			
		-- CALCULATING SETTLE AMOUNT OF THE MONTH
		-- Event Paid Case
		/*SELECT @SettledAmount = SUM(OPD.PaidAmount)
		FROM
			[dbo].[EventPayment] EP WITH (NOLOCK)
		INNER JOIN	
			[dbo].[OrgPaymentDtl] OPD WITH (NOLOCK)
			ON OPD.EventPaymentId = EP.EventPaymentId
		INNER JOIN
			[dbo].[OrgPayment] OP WITH (NOLOCK)
			ON OP.OrgPaymentId = OPD.OrgPaymentId
		WHERE
			OP.OrganizationId = @OrganizationId
		AND datepart(month,EP.PaidDate)= @Mnth
		AND datepart(year,EP.PaidDate)=datepart(year,@StartDate);*/
		
		-- fully paid 
		SET @SettlePlayerPaidAmt = ISNULL((SELECT SUM(ISNULL(EP.NetPayAmt,0) + ISNULL(EP.OrgCommission,0) - ISNULL(R.RefundedAmount,0))
									FROM 
										EventPayment EP
									INNER JOIN
										EventMeta EM
										ON EM.eventMetaId = ep.EventMetaId
									INNER JOIN
										[dbo].[PaymentStatus] PS WITH (NOLOCK)
										ON EP.PaymentStatusId= PS.PaymentStatusID
									LEFT JOIN
										(SELECT  EP1.EventPaymentId, SUM(ER.RefundedAmount) AS RefundedAmount
										FROM	
											EventPaymentRefund ER
										INNER JOIN
											EventPayment EP1
											ON EP1.EventPaymentId = ER.EventPaymentId
										GROUP BY EP1.EventPaymentId) R
										ON EP.EventPaymentId = R.EventPaymentId
									WHERE EM.OwnerOrganizationId = @OrganizationId
										AND ISNULL(EP.Issettled,0) = 1
										AND	PS.LookUpName IN ('paid','partiallyrefunded','refunded')
										AND EP.PaymentMethodSystemName = 'creditcard'
										AND datepart(month,EP.PaidDate)= @Mnth
										AND datepart(year,EP.PaidDate)=datepart(year,@StartDate)),0);
		
		-- Event Partially refunded case
		/*SET @SettlePlayerPaidAmt = @SettlePlayerPaidAmt + ISNULL((SELECT SUM(ISNULL(NetPayAmt,0) + ISNULL(OrgCommission,0))
												FROM
													[dbo].[EventPayment] EP WITH (NOLOCK)
												INNER JOIN
													[dbo].[EventMeta] EM WITH (NOLOCK)
													ON EP.EventMetaId = EM.EventMetaId
												INNER JOIN
													[dbo].[PaymentStatus] PS WITH (NOLOCK)
													ON EP.PaymentStatusId= PS.PaymentStatusID
												WHERE
													EM.OwnerOrganizationId = @OrganizationId
													AND ISNULL(EP.Issettled,0) = 1
													AND	PS.LookUpName='partiallyrefunded'
													AND EP.PaymentMethodSystemName = 'creditcard'
													AND (EP.CheckOutPrice - EP.RefundedAmount) >= (EP.TransactionFee + EP.CreditCardFee)
													AND datepart(month,EP.PaidDate)=@Mnth
													AND datepart(year,EP.PaidDate)=datepart(year,@StartDate)),0);*/
		
		-- payment done by cash/cheque case
		SET @SettleCashNChequeCharge = ISNULL((SELECT SUM(ISNULL(TransactionFee,0) - ISNULL(OrgCommission,0))
										FROM
											[dbo].[EventPayment] EP WITH (NOLOCK)
										INNER JOIN
											[dbo].[EventMeta] EM WITH (NOLOCK)
											ON EP.EventMetaId = EM.EventMetaId
										INNER JOIN
											[dbo].[PaymentStatus] PS WITH (NOLOCK)
											ON EP.PaymentStatusId= PS.PaymentStatusID
										WHERE
											EM.OwnerOrganizationId = @OrganizationId
											AND ISNULL(EP.Issettled,0) = 1
											AND	PS.LookUpName IN ('refunded', 'partialrefunded','paid','pending')
											AND EP.PaymentMethodSystemName = 'cashcheck'
											AND datepart(month,EP.PaidDate)= @Mnth
											AND datepart(year,EP.PaidDate)=datepart(year,@StartDate)),0);
		
		-- Event Refunded case (transactionfee and credit card fee will pay by organization)
		/*SET @SettlePaymentCancelCharge = ISNULL((SELECT SUM(ISNULL(TransactionFee,0) + ISNULL(CreditCardFee,0))
										FROM
											[dbo].[EventPayment] EP WITH (NOLOCK)
										INNER JOIN
											[dbo].[EventMeta] EM WITH (NOLOCK)
											ON EP.EventMetaId = EM.EventMetaId
										INNER JOIN
											[dbo].[PaymentStatus] PS WITH (NOLOCK)
											ON EP.PaymentStatusId= PS.PaymentStatusID
										WHERE
											EM.OwnerOrganizationId = @OrganizationId
											AND ISNULL(EP.Issettled,0) = 1
											AND	PS.LookUpName='refunded'
											AND EP.PaymentMethodSystemName = 'creditcard'
											AND datepart(month,EP.PaidDate)=@Mnth
											AND datepart(year,EP.PaidDate)=datepart(year,@StartDate)),0);*/
		
		-- Event Partially Refunded case 
		/*SET @SettlePaymentCancelCharge = @SettlePaymentCancelCharge + ISNULL((SELECT SUM(ISNULL(TransactionFee,0) + ISNULL(CreditCardFee,0))
															FROM
																[dbo].[EventPayment] EP WITH (NOLOCK)
															INNER JOIN
																[dbo].[EventMeta] EM WITH (NOLOCK)
																ON EP.EventMetaId = EM.EventMetaId
															INNER JOIN
																[dbo].[PaymentStatus] PS WITH (NOLOCK)
																ON EP.PaymentStatusId= PS.PaymentStatusID
															WHERE
																EM.OwnerOrganizationId = @OrganizationId
																AND ISNULL(EP.Issettled,0) = 1
																AND	PS.LookUpName='partiallyrefunded'
																AND EP.PaymentMethodSystemName = 'creditcard'
																AND (EP.CheckOutPrice - EP.RefundedAmount) < (EP.TransactionFee + EP.CreditCardFee)
																AND datepart(month,EP.PaidDate)=@Mnth
																AND datepart(year,EP.PaidDate)=datepart(year,@StartDate)),0);*/
		--========= EVENT PAYMENT Calculation ========= END =============
			
		--================== OrgMembership Payment ========= start ======
		SET @PlayerPaidAmt = ISNULL((SELECT SUM(ISNULL(PaidAmount,0) - ISNULL(OMP.TransactionFee,0) - ISNULL(OMP.CreditCardFee,0) + ISNULL(OrgCommission,0) - ISNULL(R.RefundedAmount,0))
								FROM
									[dbo].[OrgMembershipPayment] OMP WITH (NOLOCK)
								INNER JOIN
									[dbo].[OrgMembershipBill] OMB WITH (NOLOCK)
									ON OMB.OrgMembershipBillId = OMP.OrgMembershipBillId
								INNER JOIN
									[dbo].[OrgMembershipRegistration] OMR WITH (NOLOCK)
									ON OMR.OrgMembershipRegistrationId = OMB.OrgMembershipRegistrationId
								INNER JOIN
									[dbo].[PaymentStatus] PS WITH (NOLOCK)
									ON OMP.PaymentStatusId= PS.PaymentStatusID
								LEFT JOIN
									(SELECT  OMP1.OrgMembershipPaymentId, SUM(MR.RefundedAmount) AS RefundedAmount
									FROM	
										OrgMembershipPaymentRefund MR
									INNER JOIN
										OrgMembershipPayment OMP1
										ON OMP1.OrgMembershipPaymentId = MR.OrgMembershipPaymentId
									GROUP BY OMP1.OrgMembershipPaymentId) AS R
									ON OMP.OrgMembershipPaymentId = R.OrgMembershipPaymentId
								WHERE
									OMR.OrganizationId = @OrganizationId
									AND	PS.LookUpName IN ('paid','partiallyrefunded','refunded')
									AND OMP.PaymentMethodSystemName = 'creditcard'
									AND datepart(month,OMP.PaidDate)= @Mnth
									AND datepart(year,OMP.PaidDate)=datepart(year,@StartDate)),0);
		
		
		-- Event Partially refunded case
		/*SET @PlayerPaidAmt = @PlayerPaidAmt 
							+ ISNULL((SELECT SUM(ISNULL(PaidAmount,0) - ISNULL(TransactionFee,0) - ISNULL(CreditCardFee,0) + ISNULL(OrgCommission,0))
								FROM
									[dbo].[OrgMembershipPayment] OMP WITH (NOLOCK)
								INNER JOIN
									[dbo].[OrgMembershipBill] OMB WITH (NOLOCK)
									ON OMB.OrgMembershipBillId = OMP.OrgMembershipBillId
								INNER JOIN
									[dbo].[OrgMembershipRegistration] OMR WITH (NOLOCK)
									ON OMR.OrgMembershipRegistrationId = OMB.OrgMembershipRegistrationId
								INNER JOIN
									[dbo].[PaymentStatus] PS WITH (NOLOCK)
									ON OMP.PaymentStatusId= PS.PaymentStatusID
								WHERE
									OMR.OrganizationId = @OrganizationId
									AND	PS.LookUpName='partiallyrefunded'
									AND OMP.PaymentMethodSystemName = 'creditcard'
									AND (OMP.PaidAmount - OMP.RefundedAmount) >= (OMP.TransactionFee + OMP.CreditCardFee)
									AND datepart(month,OMP.PaidDate)= @Mnth
									AND datepart(year,OMP.PaidDate)=datepart(year,@StartDate)),0);*/
		
		
		
		-- payment done by cash/cheque case
		SET @CashNChequeCharge = ISNULL((SELECT SUM(ISNULL(OMP.TransactionFee,0) - ISNULL(OMP.OrgCommission,0))
								FROM
									[dbo].[OrgMembershipPayment] OMP WITH (NOLOCK)
								INNER JOIN
									[dbo].[OrgMembershipBill] OMB WITH (NOLOCK)
									ON OMB.OrgMembershipBillId = OMP.OrgMembershipBillId
								INNER JOIN
									[dbo].[OrgMembershipRegistration] OMR WITH (NOLOCK)
									ON OMR.OrgMembershipRegistrationId = OMB.OrgMembershipRegistrationId
								INNER JOIN
									[dbo].[PaymentStatus] PS WITH (NOLOCK)
									ON OMP.PaymentStatusId= PS.PaymentStatusID
								WHERE
									OMR.OrganizationId = @OrganizationId
									AND	PS.LookUpName IN ('refunded', 'partialrefunded','paid','pending')
									AND OMP.PaymentMethodSystemName = 'cashcheck'
									AND datepart(month,OMP.PaidDate)= @Mnth
									AND datepart(year,OMP.PaidDate)=datepart(year,@StartDate)),0);
		
		
		-- Event Refunded case (transactionfee and credit card fee will pay by organization)
		/*SET @PaymentCancelCharge =  ISNULL((SELECT SUM(ISNULL(TransactionFee,0) + ISNULL(CreditCardFee,0))
									FROM
										[dbo].[OrgMembershipPayment] OMP WITH (NOLOCK)
									INNER JOIN
										[dbo].[OrgMembershipBill] OMB WITH (NOLOCK)
										ON OMB.OrgMembershipBillId = OMP.OrgMembershipBillId
									INNER JOIN
										[dbo].[OrgMembershipRegistration] OMR WITH (NOLOCK)
										ON OMR.OrgMembershipRegistrationId = OMB.OrgMembershipRegistrationId
									INNER JOIN
										[dbo].[PaymentStatus] PS WITH (NOLOCK)
										ON OMP.PaymentStatusId= PS.PaymentStatusID
									WHERE
										OMR.OrganizationId = @OrganizationId
										AND	PS.LookUpName='refunded'
										AND OMP.PaymentMethodSystemName = 'creditcard'
										AND datepart(month,OMP.PaidDate)=@Mnth
										AND datepart(year,OMP.PaidDate)=datepart(year,@StartDate)),0);*/
		
		-- Event Partially Refunded case 
		/*SET @PaymentCancelCharge = @PaymentCancelCharge 
								+ ISNULL((SELECT SUM(ISNULL(TransactionFee,0) + ISNULL(CreditCardFee,0))
									FROM
										[dbo].[OrgMembershipPayment] OMP WITH (NOLOCK)
									INNER JOIN
										[dbo].[OrgMembershipBill] OMB WITH (NOLOCK)
										ON OMB.OrgMembershipBillId = OMP.OrgMembershipBillId
									INNER JOIN
										[dbo].[OrgMembershipRegistration] OMR WITH (NOLOCK)
										ON OMR.OrgMembershipRegistrationId = OMB.OrgMembershipRegistrationId
									INNER JOIN
										[dbo].[PaymentStatus] PS WITH (NOLOCK)
										ON OMP.PaymentStatusId= PS.PaymentStatusID
									WHERE
										OMR.OrganizationId = @OrganizationId
										AND	PS.LookUpName='partiallyrefunded'
										AND OMP.PaymentMethodSystemName = 'creditcard'
										AND (OMP.PaidAmount - OMP.RefundedAmount) < (OMP.TransactionFee + OMP.CreditCardFee)
										AND datepart(month,OMP.PaidDate)=@Mnth
										AND datepart(year,OMP.PaidDate)=datepart(year,@StartDate)),0);*/
		

		--SELECT @PlayerPaidAmt, @PaymentCancelCharge, @CashNChequeCharge
		SET @OrgMembershipCollection = @PlayerPaidAmt - @CashNChequeCharge  -- - @PaymentCancelCharge 
				
		-- fully paid 
		SET @SettlePlayerPaidAmt = @SettlePlayerPaidAmt +
								ISNULL((SELECT SUM(ISNULL(PaidAmount,0) - ISNULL(OMP.TransactionFee,0) - ISNULL(OMP.CreditCardFee,0) 
									+ ISNULL(OMP.OrgCommission,0)  - ISNULL(R.RefundedAmount,0))
									FROM
										[dbo].[OrgMembershipPayment] OMP WITH (NOLOCK)
									INNER JOIN
										[dbo].[OrgMembershipBill] OMB WITH (NOLOCK)
										ON OMB.OrgMembershipBillId = OMP.OrgMembershipBillId
									INNER JOIN
										[dbo].[OrgMembershipRegistration] OMR WITH (NOLOCK)
										ON OMR.OrgMembershipRegistrationId = OMB.OrgMembershipRegistrationId
									INNER JOIN
										[dbo].[PaymentStatus] PS WITH (NOLOCK)
										ON OMP.PaymentStatusId= PS.PaymentStatusID
									LEFT JOIN
										(SELECT  OMP1.OrgMembershipPaymentId, SUM(MR.RefundedAmount) AS RefundedAmount
										FROM	
											OrgMembershipPaymentRefund MR
										INNER JOIN
											OrgMembershipPayment OMP1
											ON OMP1.OrgMembershipPaymentId = MR.OrgMembershipPaymentId
										GROUP BY OMP1.OrgMembershipPaymentId) AS R
										ON OMP.OrgMembershipPaymentId = R.OrgMembershipPaymentId
									WHERE
										OMR.OrganizationId = @OrganizationId
										AND ISNULL(OMP.Issettled,0) = 1
										AND	PS.LookUpName IN ('paid','partiallyrefunded','refunded')
										AND OMP.PaymentMethodSystemName = 'creditcard'
										AND datepart(month,OMP.PaidDate)=@Mnth
										AND datepart(year,OMP.PaidDate)=datepart(year,@StartDate)),0);
		
		
		-- Event Partially refunded case
		/*SET @SettlePlayerPaidAmt = @SettlePlayerPaidAmt 
								+ ISNULL((SELECT SUM(ISNULL(PaidAmount,0) - ISNULL(TransactionFee,0) - ISNULL(CreditCardFee,0) + ISNULL(OrgCommission,0))
									FROM
										[dbo].[OrgMembershipPayment] OMP WITH (NOLOCK)
									INNER JOIN
										[dbo].[OrgMembershipBill] OMB WITH (NOLOCK)
										ON OMB.OrgMembershipBillId = OMP.OrgMembershipBillId
									INNER JOIN
										[dbo].[OrgMembershipRegistration] OMR WITH (NOLOCK)
										ON OMR.OrgMembershipRegistrationId = OMB.OrgMembershipRegistrationId
									INNER JOIN
										[dbo].[PaymentStatus] PS WITH (NOLOCK)
										ON OMP.PaymentStatusId= PS.PaymentStatusID
									WHERE
										OMR.OrganizationId = @OrganizationId
										AND ISNULL(OMP.Issettled,0) = 1
										AND	PS.LookUpName='partiallyrefunded'
										AND OMP.PaymentMethodSystemName = 'creditcard'
										AND (OMP.PaidAmount - OMP.RefundedAmount) >= (OMP.TransactionFee + OMP.CreditCardFee)
										AND datepart(month,OMP.PaidDate)=@Mnth
										AND datepart(year,OMP.PaidDate)=datepart(year,@StartDate)),0);*/
		
		
		-- payment done by cash/cheque case
		SET @SettleCashNChequeCharge = @SettleCashNChequeCharge +
										ISNULL((SELECT SUM(ISNULL(OMP.TransactionFee,0) - ISNULL(OMP.OrgCommission,0))
										FROM
											[dbo].[OrgMembershipPayment] OMP WITH (NOLOCK)
										INNER JOIN
											[dbo].[OrgMembershipBill] OMB WITH (NOLOCK)
											ON OMB.OrgMembershipBillId = OMP.OrgMembershipBillId
										INNER JOIN
											[dbo].[OrgMembershipRegistration] OMR WITH (NOLOCK)
											ON OMR.OrgMembershipRegistrationId = OMB.OrgMembershipRegistrationId
										INNER JOIN
											[dbo].[PaymentStatus] PS WITH (NOLOCK)
											ON OMP.PaymentStatusId= PS.PaymentStatusId
										WHERE
											OMR.OrganizationId = @OrganizationId
											AND ISNULL(OMP.Issettled,0) = 1
											AND	PS.LookUpName IN ('refunded', 'partialrefunded','paid','pending')
											AND OMP.PaymentMethodSystemName = 'cashcheck'
											AND datepart(month,OMP.PaidDate)= @Mnth
											AND datepart(year,OMP.PaidDate)=datepart(year,@StartDate)),0);
		
		-- Event Refunded case (transactionfee and credit card fee will pay by organization)
		/*SET @SettlePaymentCancelCharge = @SettlePaymentCancelCharge + 
									ISNULL((SELECT SUM(ISNULL(TransactionFee,0) + ISNULL(CreditCardFee,0))
										FROM
											[dbo].[OrgMembershipPayment] OMP WITH (NOLOCK)
										INNER JOIN
											[dbo].[OrgMembershipBill] OMB WITH (NOLOCK)
											ON OMB.OrgMembershipBillId = OMP.OrgMembershipBillId
										INNER JOIN
											[dbo].[OrgMembershipRegistration] OMR WITH (NOLOCK)
											ON OMR.OrgMembershipRegistrationId = OMB.OrgMembershipRegistrationId
										INNER JOIN
											[dbo].[PaymentStatus] PS WITH (NOLOCK)
											ON OMP.PaymentStatusId= PS.PaymentStatusId
										WHERE
											OMR.OrganizationId = @OrganizationId
											AND ISNULL(OMP.Issettled,0) = 1
											AND	PS.LookUpName='refunded'
											AND OMP.PaymentMethodSystemName = 'creditcard'
											AND datepart(month,OMP.PaidDate)=@Mnth
											AND datepart(year,OMP.PaidDate)=datepart(year,@StartDate)),0);*/
		
		-- Event Partially Refunded case 
		/*SET @SettlePaymentCancelCharge = @SettlePaymentCancelCharge + ISNULL((SELECT SUM(ISNULL(TransactionFee,0) + ISNULL(CreditCardFee,0))
															FROM
																[dbo].[OrgMembershipPayment] OMP WITH (NOLOCK)
															INNER JOIN
																[dbo].[OrgMembershipBill] OMB WITH (NOLOCK)
																ON OMB.OrgMembershipBillId = OMP.OrgMembershipBillId
															INNER JOIN
																[dbo].[OrgMembershipRegistration] OMR WITH (NOLOCK)
																ON OMR.OrgMembershipRegistrationId = OMB.OrgMembershipRegistrationId
															INNER JOIN
																[dbo].[PaymentStatus] PS WITH (NOLOCK)
																ON OMP.PaymentStatusId= PS.PaymentStatusId
															WHERE
																OMR.OrganizationId = @OrganizationId
																AND ISNULL(OMP.Issettled,0) = 1
																AND	PS.LookUpName='partiallyrefunded'
																AND OMP.PaymentMethodSystemName = 'creditcard'
																AND (OMP.PaidAmount - OMP.RefundedAmount) < (OMP.TransactionFee + OMP.CreditCardFee)
																AND datepart(month,OMP.PaidDate)=@Mnth
																AND datepart(year,OMP.PaidDate)=datepart(year,@StartDate)),0);*/
			
		--================== OrgMembership Payment ========= END ======	
		
		--================== Station Reservation Payment ========= start ======
		SET @PlayerPaidAmt = ISNULL((SELECT SUM(ISNULL(CheckoutPrice,0) - ISNULL(TransactionFee,0) - ISNULL(CreditCardFee,0)
						+ ISNULL(OrgCommission,0)- ISNULL(RP.RefundedAmount,0))
								FROM
									[dbo].[ReservationPayment] RP WITH (NOLOCK)
								INNER JOIN
									[dbo].[Reservation] R WITH (NOLOCK)
									ON R.ReservationId = RP.ReservationId
								INNER JOIN
									[dbo].[PaymentStatus] PS WITH (NOLOCK)
									ON RP.PaymentStatusId= PS.PaymentStatusID
								WHERE
									R.OrganizationId = @OrganizationId
									AND	PS.LookUpName IN ('refunded', 'partialrefunded','paid')
									AND RP.PaymentMethodSystemName = 'creditcard'
									AND datepart(month,RP.PaidDate)= @Mnth
									AND datepart(year,RP.PaidDate)=datepart(year,@StartDate)),0);
		
		
		-- Event Partially refunded case
		/*SET @PlayerPaidAmt = @PlayerPaidAmt 
							+ ISNULL((SELECT SUM(ISNULL(CheckoutPrice,0) - ISNULL(TransactionFee,0) - ISNULL(CreditCardFee,0) 
								+ ISNULL(OrgCommission,0) - ISNULL(RP.RefundedAmount,0))
								FROM
									[dbo].[ReservationPayment] RP WITH (NOLOCK)
								INNER JOIN
									[dbo].[Reservation] R WITH (NOLOCK)
									ON R.ReservationId = RP.ReservationId
								INNER JOIN
									[dbo].[PaymentStatus] PS WITH (NOLOCK)
									ON RP.PaymentStatusId= PS.PaymentStatusID
								WHERE
									R.OrganizationId = @OrganizationId
									AND	PS.LookUpName='partiallyrefunded'
									AND RP.PaymentMethodSystemName = 'creditcard'
									AND (RP.CheckOutPrice - RP.RefundedAmount) >= (RP.TransactionFee + RP.CreditCardFee)
									AND datepart(month,RP.PaidDate)= @Mnth
									AND datepart(year,RP.PaidDate)=datepart(year,@StartDate)),0);*/
		
		
		
		-- payment done by cash/cheque case
		SET @CashNChequeCharge = ISNULL((SELECT SUM(ISNULL(TransactionFee,0) - ISNULL(OrgCommission,0))
								FROM
									[dbo].[ReservationPayment] RP WITH (NOLOCK)
								INNER JOIN
									[dbo].[Reservation] R WITH (NOLOCK)
									ON R.ReservationId = RP.ReservationId
								INNER JOIN
									[dbo].[PaymentStatus] PS WITH (NOLOCK)
									ON RP.PaymentStatusId= PS.PaymentStatusId
								WHERE
									R.OrganizationId = @OrganizationId
									AND	PS.LookUpName IN ('refunded', 'partialrefunded','paid','pending')
									AND RP.PaymentMethodSystemName = 'cashcheck'
									AND datepart(month,RP.PaidDate)= @Mnth
									AND datepart(year,RP.PaidDate)=datepart(year,@StartDate)),0);
		
		
		-- Event Refunded case (transactionfee and credit card fee will pay by organization)
		/*SET @PaymentCancelCharge =  ISNULL((SELECT SUM(ISNULL(TransactionFee,0) + ISNULL(CreditCardFee,0))
									FROM
										[dbo].[ReservationPayment] RP WITH (NOLOCK)
									INNER JOIN
										[dbo].[Reservation] R WITH (NOLOCK)
										ON R.ReservationId = RP.ReservationId
									INNER JOIN
										[dbo].[PaymentStatus] PS WITH (NOLOCK)
										ON RP.PaymentStatusId= PS.PaymentStatusId
									WHERE
										R.OrganizationId = @OrganizationId
										AND	PS.LookUpName='refunded'
										AND RP.PaymentMethodSystemName = 'creditcard'
										AND datepart(month,RP.PaidDate)=@Mnth
										AND datepart(year,RP.PaidDate)=datepart(year,@StartDate)),0);*/
		
		-- Event Partially Refunded case 
		/*SET @PaymentCancelCharge = @PaymentCancelCharge 
								+ ISNULL((SELECT SUM(ISNULL(TransactionFee,0) + ISNULL(CreditCardFee,0))
									FROM
										[dbo].[ReservationPayment] RP WITH (NOLOCK)
									INNER JOIN
										[dbo].[Reservation] R WITH (NOLOCK)
										ON R.ReservationId = RP.ReservationId
									INNER JOIN
										[dbo].[PaymentStatus] PS WITH (NOLOCK)
										ON RP.PaymentStatusId= PS.PaymentStatusId
									WHERE
										R.OrganizationId = @OrganizationId
										AND	PS.LookUpName='partiallyrefunded'
										AND RP.PaymentMethodSystemName = 'creditcard'
										AND (RP.CheckOutPrice - RP.RefundedAmount) < (RP.TransactionFee + RP.CreditCardFee)
										AND datepart(month,RP.PaidDate)=@Mnth
										AND datepart(year,RP.PaidDate)=datepart(year,@StartDate)),0);*/
		

		--SELECT @PlayerPaidAmt, @PaymentCancelCharge, @CashNChequeCharge
		SET @ReservationCollection = @PlayerPaidAmt  - @CashNChequeCharge ;  -- - @PaymentCancelCharge
				
		-- fully paid 
		SET @SettlePlayerPaidAmt = @SettlePlayerPaidAmt +
								ISNULL((SELECT SUM(ISNULL(CheckoutPrice,0) - ISNULL(TransactionFee,0) - ISNULL(CreditCardFee,0) 
								+ ISNULL(OrgCommission,0) - ISNULL(RP.RefundedAmount,0))
									FROM
										[dbo].[ReservationPayment] RP WITH (NOLOCK)
									INNER JOIN
										[dbo].[Reservation] R WITH (NOLOCK)
										ON R.ReservationId = RP.ReservationId
									INNER JOIN
										[dbo].[PaymentStatus] PS WITH (NOLOCK)
										ON RP.PaymentStatusId= PS.PaymentStatusId
									WHERE
										R.OrganizationId = @OrganizationId
										AND ISNULL(RP.Issettled,0) = 1
										AND	PS.LookUpName IN ('refunded', 'partialrefunded','paid')
										AND RP.PaymentMethodSystemName = 'creditcard'
										AND datepart(month,RP.PaidDate)=@Mnth
										AND datepart(year,RP.PaidDate)=datepart(year,@StartDate)),0);
		
		
		-- Event Partially refunded case
		/*SET @SettlePlayerPaidAmt = @SettlePlayerPaidAmt 
								+ ISNULL((SELECT SUM(ISNULL(CheckoutPrice,0) - ISNULL(TransactionFee,0) - ISNULL(CreditCardFee,0) 
								+ ISNULL(OrgCommission,0) - ISNULL(RP.RefundedAmount,0))
									FROM
										[dbo].[ReservationPayment] RP WITH (NOLOCK)
									INNER JOIN
										[dbo].[Reservation] R WITH (NOLOCK)
										ON R.ReservationId = RP.ReservationId
									INNER JOIN
										[dbo].[PaymentStatus] PS WITH (NOLOCK)
										ON RP.PaymentStatusId= PS.PaymentStatusId
									WHERE
										R.OrganizationId = @OrganizationId
										AND ISNULL(RP.Issettled,0) = 1
										AND	PS.LookUpName='partiallyrefunded'
										AND RP.PaymentMethodSystemName = 'creditcard'
										AND (RP.CheckOutPrice - RP.RefundedAmount) >= (RP.TransactionFee + RP.CreditCardFee)
										AND datepart(month,RP.PaidDate)=@Mnth
										AND datepart(year,RP.PaidDate)=datepart(year,@StartDate)),0);*/
		
		
		-- payment done by cash/cheque case
		SET @SettleCashNChequeCharge = @SettleCashNChequeCharge +
										ISNULL((SELECT SUM(ISNULL(TransactionFee,0) - ISNULL(OrgCommission,0))
										FROM
											[dbo].[ReservationPayment] RP WITH (NOLOCK)
										INNER JOIN
											[dbo].[Reservation] R WITH (NOLOCK)
											ON R.ReservationId = RP.ReservationId
										INNER JOIN
											[dbo].[PaymentStatus] PS WITH (NOLOCK)
											ON RP.PaymentStatusId= PS.PaymentStatusId
										WHERE
											R.OrganizationId = @OrganizationId
											AND ISNULL(RP.Issettled,0) = 1
											AND	PS.LookUpName IN ('refunded', 'partialrefunded','paid','pending')
											AND RP.PaymentMethodSystemName = 'cashcheck'
											AND datepart(month,RP.PaidDate)= @Mnth
											AND datepart(year,RP.PaidDate)=datepart(year,@StartDate)),0);
		
		-- Event Refunded case (transactionfee and credit card fee will pay by organization)
		/*SET @SettlePaymentCancelCharge = @SettlePaymentCancelCharge + 
									ISNULL((SELECT SUM(ISNULL(TransactionFee,0) + ISNULL(CreditCardFee,0))
										FROM
											[dbo].[ReservationPayment] RP WITH (NOLOCK)
										INNER JOIN
											[dbo].[Reservation] R WITH (NOLOCK)
											ON R.ReservationId = RP.ReservationId
										INNER JOIN
											[dbo].[PaymentStatus] PS WITH (NOLOCK)
											ON RP.PaymentStatusId= PS.PaymentStatusId
										WHERE
											R.OrganizationId = @OrganizationId
											AND ISNULL(RP.Issettled,0) = 1
											AND	PS.LookUpName='refunded'
											AND RP.PaymentMethodSystemName = 'creditcard'
											AND datepart(month,RP.PaidDate)=@Mnth
											AND datepart(year,RP.PaidDate)=datepart(year,@StartDate)),0);*/
		
		-- Event Partially Refunded case 
		/*SET @SettlePaymentCancelCharge = @SettlePaymentCancelCharge + ISNULL((SELECT SUM(ISNULL(TransactionFee,0) + ISNULL(CreditCardFee,0))
															FROM
																[dbo].[ReservationPayment] RP WITH (NOLOCK)
															INNER JOIN
																[dbo].[Reservation] R WITH (NOLOCK)
																ON R.ReservationId = RP.ReservationId
															INNER JOIN
																[dbo].[PaymentStatus] PS WITH (NOLOCK)
																ON RP.PaymentStatusId= PS.PaymentStatusId
															WHERE
																R.OrganizationId = @OrganizationId
																AND ISNULL(RP.Issettled,0) = 1
																AND	PS.LookUpName='partiallyrefunded'
																AND RP.PaymentMethodSystemName = 'creditcard'
																AND (RP.CheckOutPrice - RP.RefundedAmount) < (RP.TransactionFee + RP.CreditCardFee)
																AND datepart(month,RP.PaidDate)=@Mnth
																AND datepart(year,RP.PaidDate)=datepart(year,@StartDate)),0);*/
			
		--================== Reservation Payment ========= END ======	
		
			
		SELECT @TotalAmntFrmPPN = ISNULL(SUM(ISNULL(Amount,0)),0)
		FROM 
			[dbo].[OrgPayment] WITH (NOLOCK)
		WHERE
		   OrganizationId = @OrganizationId
			--AND CreatedDate between @startDate and @EndDate
			AND datepart(month,PaidDate)=@Mnth
			AND datepart(year,PaidDate)=datepart(year,@StartDate);

		SET @TotalAmntFrmPPN = (SELECT SUM(ISNULL(Amount,0)) 
								FROM
									[dbo].[Settlement] WITH (NOLOCK)
								WHERE
									OrganizationId = @OrganizationId
									AND YEAR(PaidDate)= YEAR(@StartDate)
									AND MONTH(PaidDate)= @Mnth)
		
		SET @SettledAmount = @SettlePlayerPaidAmt  - @SettleCashNChequeCharge   -- - @SettlePaymentCancelCharge
		
		
		DECLARE @MonthName VARCHAR(20);
		SELECT @MonthName =   DATENAME(month,@StartDate);
		

		INSERT INTO #Tmp_PaymentTable (RowNumber,YearNumber,  MonthName, MonthNumber, OrganizationName
			,SettledAmount
			,TotalCollectedByPPN
			, EventPaymentCollection, OrgMembershipCollection, ReservationCollection, ReceivedFromPPN)  
		VALUES (@MNTH,Year(@StartDate), @MonthName, MONTH(@StartDate) ,@TEMPOrganizationName
			,@SettledAmount
			, ISNULL(@EventPaymentCollection,0) + ISNULL(@OrgMembershipCollection,0) + ISNULL(@ReservationCollection,0)
			,@EventPaymentCollection,  @OrgMembershipCollection, @ReservationCollection, @TotalAmntFrmPPN)
			
		
		SET @StartDate= DATEADD(month, 1, @StartDate);
		SET @MNTH = @MNTH + 1;
	END
	
	--======== OUTSIDE OF LOOP ==========
	--======= EVENT PAYMENT ====== START =============
	-- to calculate not settled amount
	-- fully paid 
	SET @NotSettlePlayerPaidAmt = ISNULL((SELECT SUM(ISNULL(EP.NetPayAmt,0) + ISNULL(EP.OrgCommission,0))
								FROM 
									EventPayment EP
								INNER JOIN
									EventMeta EM
									ON EM.eventMetaId = ep.EventMetaId
								INNER JOIN
									[dbo].[PaymentStatus] PS WITH (NOLOCK)
									ON EP.PaymentStatusId= PS.PaymentStatusID
								WHERE EM.OwnerOrganizationId = @OrganizationId
									AND ISNULL(EP.Issettled,0) = 0
									AND	PS.LookUpName='paid'
									AND EP.PaymentMethodSystemName = 'creditcard'),0);
	
	-- Event Partially refunded case
	SET @NotSettlePlayerPaidAmt = @NotSettlePlayerPaidAmt +
								ISNULL((SELECT SUM(ISNULL(NetPayAmt,0) + ISNULL(OrgCommission,0))
								FROM
									[dbo].[EventPayment] EP WITH (NOLOCK)
								INNER JOIN
									[dbo].[EventMeta] EM WITH (NOLOCK)
									ON EP.EventMetaId = EM.EventMetaId
								INNER JOIN
									[dbo].[PaymentStatus] PS WITH (NOLOCK)
									ON EP.PaymentStatusId= PS.PaymentStatusID
								WHERE
									EM.OwnerOrganizationId = @OrganizationId
									AND ISNULL(EP.Issettled,0) = 0
									AND	PS.LookUpName='partiallyrefunded'
									AND EP.PaymentMethodSystemName = 'creditcard'
									AND (EP.CheckOutPrice - EP.RefundedAmount) >= (EP.TransactionFee + EP.CreditCardFee)),0);
	
	-- payment done by cash/cheque case
	SET @NotSettleCashNChequeCharge =  ISNULL((SELECT SUM(ISNULL(TransactionFee,0) - ISNULL(OrgCommission,0))
									FROM
										[dbo].[EventPayment] EP WITH (NOLOCK)
									INNER JOIN
										[dbo].[EventMeta] EM WITH (NOLOCK)
										ON EP.EventMetaId = EM.EventMetaId
									INNER JOIN
										[dbo].[PaymentStatus] PS WITH (NOLOCK)
										ON EP.PaymentStatusId= PS.PaymentStatusID
									WHERE
										EM.OwnerOrganizationId = @OrganizationId
										AND ISNULL(EP.Issettled,0) = 0
										AND	PS.LookUpName IN ('refunded', 'partialrefunded','paid','pending')
										AND EP.PaymentMethodSystemName = 'cashcheck'),0);
	
	-- Event Refunded case (transactionfee and credit card fee will pay by organization)
	SET @NotSettlePaymentCancelCharge = ISNULL((SELECT SUM(ISNULL(TransactionFee,0) + ISNULL(CreditCardFee,0))
										FROM
											[dbo].[EventPayment] EP WITH (NOLOCK)
										INNER JOIN
											[dbo].[EventMeta] EM WITH (NOLOCK)
											ON EP.EventMetaId = EM.EventMetaId
										INNER JOIN
											[dbo].[PaymentStatus] PS WITH (NOLOCK)
											ON EP.PaymentStatusId= PS.PaymentStatusID
										WHERE
											EM.OwnerOrganizationId = @OrganizationId
											AND ISNULL(EP.Issettled,0) = 0
											AND	PS.LookUpName='refunded'
											AND EP.PaymentMethodSystemName = 'creditcard'),0);
	
	-- Event Partially Refunded case 
	SET  @NotSettlePaymentCancelCharge = @NotSettlePaymentCancelCharge + 
										ISNULL((SELECT SUM(ISNULL(TransactionFee,0) + ISNULL(CreditCardFee,0))
										FROM
											[dbo].[EventPayment] EP WITH (NOLOCK)
										INNER JOIN
											[dbo].[EventMeta] EM WITH (NOLOCK)
											ON EP.EventMetaId = EM.EventMetaId
										INNER JOIN
											[dbo].[PaymentStatus] PS WITH (NOLOCK)
											ON EP.PaymentStatusId= PS.PaymentStatusID
										WHERE
											EM.OwnerOrganizationId = @OrganizationId
											AND ISNULL(EP.Issettled,0) = 0
											AND	PS.LookUpName='partiallyrefunded'
											AND EP.PaymentMethodSystemName = 'creditcard'
											AND (EP.CheckOutPrice - EP.RefundedAmount) < (EP.TransactionFee + EP.CreditCardFee)),0);
	--======= EVENT PAYMENT ====== END =============
	
	--======= OrgMembership PAYMENT ====== START =============
	-- to calculate not settled amount
	-- fully paid 
	SET @NotSettlePlayerPaidAmt = @NotSettlePlayerPaidAmt + ISNULL((SELECT SUM(ISNULL(OMP.PaidAmount,0) -ISNULL(OMP.TransactionFee,0) 
									-ISNULL(OMP.CreditCardFee,0) + ISNULL(OMP.OrgCommission,0))
								FROM 
									[dbo].[OrgMembershipPayment] OMP WITH (NOLOCK)
								INNER JOIN
									[dbo].[OrgMembershipBill] OMB WITH (NOLOCK)
									ON OMB.OrgMembershipBillId = OMP.OrgMembershipBillId
								INNER JOIN
									[dbo].[OrgMembershipRegistration] OMR WITH (NOLOCK)
									ON OMR.OrgMembershipRegistrationId = OMB.OrgMembershipRegistrationId
								INNER JOIN
									[dbo].[PaymentStatus] PS WITH (NOLOCK)
									ON OMP.PaymentStatusId= PS.PaymentStatusId
								WHERE OMR.OrganizationId = @OrganizationId
									AND ISNULL(OMP.Issettled,0) = 0
									AND	PS.LookUpName='paid'
									AND OMP.PaymentMethodSystemName = 'creditcard'),0);
	
	-- Event Partially refunded case
	SET @NotSettlePlayerPaidAmt = @NotSettlePlayerPaidAmt +
								ISNULL((SELECT SUM(ISNULL(OMP.PaidAmount,0) -ISNULL(OMP.TransactionFee,0) 
									-ISNULL(OMP.CreditCardFee,0) + ISNULL(OMP.OrgCommission,0))
								FROM 
									[dbo].[OrgMembershipPayment] OMP WITH (NOLOCK)
								INNER JOIN
									[dbo].[OrgMembershipBill] OMB WITH (NOLOCK)
									ON OMB.OrgMembershipBillId = OMP.OrgMembershipBillId
								INNER JOIN
									[dbo].[OrgMembershipRegistration] OMR WITH (NOLOCK)
									ON OMR.OrgMembershipRegistrationId = OMB.OrgMembershipRegistrationId
								INNER JOIN
									[dbo].[PaymentStatus] PS WITH (NOLOCK)
									ON OMP.PaymentStatusId= PS.PaymentStatusId
								WHERE OMR.OrganizationId = @OrganizationId
									AND ISNULL(OMP.Issettled,0) = 0
									AND	PS.LookUpName='partiallyrefunded'
									AND OMP.PaymentMethodSystemName = 'creditcard'
									AND (OMP.PaidAmount - OMP.RefundedAmount) >= (OMP.TransactionFee + OMP.CreditCardFee)),0);
	
	-- payment done by cash/cheque case
	SET @NotSettleCashNChequeCharge = @NotSettleCashNChequeCharge +
									ISNULL((SELECT ISNULL(SUM(ISNULL(OMP.TransactionFee,0) - ISNULL(OMP.OrgCommission,0)),0)
									FROM
										[dbo].[OrgMembershipPayment] OMP WITH (NOLOCK)
									INNER JOIN
										[dbo].[OrgMembershipBill] OMB WITH (NOLOCK)
										ON OMB.OrgMembershipBillId = OMP.OrgMembershipBillId
									INNER JOIN
										[dbo].[OrgMembershipRegistration] OMR WITH (NOLOCK)
										ON OMR.OrgMembershipRegistrationId = OMB.OrgMembershipRegistrationId
									INNER JOIN
										[dbo].[PaymentStatus] PS WITH (NOLOCK)
										ON OMP.PaymentStatusId= PS.PaymentStatusId
									WHERE
										OMR.OrganizationId = @OrganizationId
										AND ISNULL(OMP.Issettled,0) = 0
										AND	PS.LookUpName IN ('refunded', 'partialrefunded','paid','pending')
										AND OMP.PaymentMethodSystemName = 'cashcheck'),0);
	
	-- Event Refunded case (transactionfee and credit card fee will pay by organization)
	SET @NotSettlePaymentCancelCharge = @NotSettlePaymentCancelCharge +
										ISNULL((SELECT ISNULL(SUM(ISNULL(OMP.TransactionFee,0) + ISNULL(OMP.CreditCardFee,0)),0)
										FROM
											[dbo].[OrgMembershipPayment] OMP WITH (NOLOCK)
										INNER JOIN
											[dbo].[OrgMembershipBill] OMB WITH (NOLOCK)
											ON OMB.OrgMembershipBillId = OMP.OrgMembershipBillId
										INNER JOIN
											[dbo].[OrgMembershipRegistration] OMR WITH (NOLOCK)
											ON OMR.OrgMembershipRegistrationId = OMB.OrgMembershipRegistrationId
										INNER JOIN
											[dbo].[PaymentStatus] PS WITH (NOLOCK)
											ON OMP.PaymentStatusId= PS.PaymentStatusId
										WHERE
											OMR.OrganizationId = @OrganizationId
											AND ISNULL(OMP.Issettled,0) = 0
											AND	PS.LookUpName='refunded'
											AND OMP.PaymentMethodSystemName = 'creditcard'),0);
	
	-- Event Partially Refunded case 
	SET  @NotSettlePaymentCancelCharge = @NotSettlePaymentCancelCharge + 
										ISNULL((SELECT ISNULL(SUM(ISNULL(OMP.TransactionFee,0) + ISNULL(OMP.CreditCardFee,0)),0)
										FROM
											[dbo].[OrgMembershipPayment] OMP WITH (NOLOCK)
										INNER JOIN
											[dbo].[OrgMembershipBill] OMB WITH (NOLOCK)
											ON OMB.OrgMembershipBillId = OMP.OrgMembershipBillId
										INNER JOIN
											[dbo].[OrgMembershipRegistration] OMR WITH (NOLOCK)
											ON OMR.OrgMembershipRegistrationId = OMB.OrgMembershipRegistrationId
										INNER JOIN
											[dbo].[PaymentStatus] PS WITH (NOLOCK)
											ON OMP.PaymentStatusId= PS.PaymentStatusId
										WHERE
											OMR.OrganizationId = @OrganizationId
											AND ISNULL(OMP.Issettled,0) = 0
											AND	PS.LookUpName='partiallyrefunded'
											AND OMP.PaymentMethodSystemName = 'creditcard'
											AND (OMP.PaidAmount - OMP.RefundedAmount) < (OMP.TransactionFee + OMP.CreditCardFee)),0);
	--======= OrgMembership PAYMENT ====== END =============
	
	--======= RESERVATION PAYMENT ====== START =============
	-- to calculate not settled amount
	-- fully paid 
	SET @NotSettlePlayerPaidAmt = @NotSettlePlayerPaidAmt + ISNULL((SELECT SUM(ISNULL(RP.CheckoutPrice,0) -ISNULL(RP.TransactionFee,0) 
									-ISNULL(RP.CreditCardFee,0) + ISNULL(RP.OrgCommission,0))
								FROM 
									[dbo].[ReservationPayment] RP WITH (NOLOCK)
								INNER JOIN
									[dbo].[Reservation] R WITH (NOLOCK)
									ON R.ReservationId = RP.ReservationId
								INNER JOIN
									[dbo].[PaymentStatus] PS WITH (NOLOCK)
									ON RP.PaymentStatusId= PS.PaymentStatusId
								WHERE
									R.OrganizationId = @OrganizationId
									AND ISNULL(RP.Issettled,0) = 0
									AND	PS.LookUpName='paid'
									AND RP.PaymentMethodSystemName = 'creditcard'),0);
	
	-- Event Partially refunded case
	SET @NotSettlePlayerPaidAmt = @NotSettlePlayerPaidAmt +
								ISNULL((SELECT SUM(ISNULL(RP.CheckoutPrice,0) -ISNULL(RP.TransactionFee,0) 
									-ISNULL(RP.CreditCardFee,0) + ISNULL(RP.OrgCommission,0))
								FROM 
									[dbo].[ReservationPayment] RP WITH (NOLOCK)
								INNER JOIN
									[dbo].[Reservation] R WITH (NOLOCK)
									ON R.ReservationId = RP.ReservationId
								INNER JOIN
									[dbo].[PaymentStatus] PS WITH (NOLOCK)
									ON RP.PaymentStatusId= PS.PaymentStatusId
								WHERE
									R.OrganizationId = @OrganizationId
									AND ISNULL(RP.Issettled,0) = 0
									AND	PS.LookUpName='partiallyrefunded'
									AND RP.PaymentMethodSystemName = 'creditcard'
									AND (RP.CheckOutPrice - RP.RefundedAmount) >= (RP.TransactionFee + RP.CreditCardFee)),0);
	
	-- payment done by cash/cheque case
	SET @NotSettleCashNChequeCharge = @NotSettleCashNChequeCharge +
									ISNULL((SELECT ISNULL(SUM(ISNULL(TransactionFee,0) - ISNULL(OrgCommission,0)),0)
									FROM
										[dbo].[ReservationPayment] RP WITH (NOLOCK)
									INNER JOIN
										[dbo].[Reservation] R WITH (NOLOCK)
										ON R.ReservationId = RP.ReservationId
									INNER JOIN
										[dbo].[PaymentStatus] PS WITH (NOLOCK)
										ON RP.PaymentStatusId= PS.PaymentStatusId
									WHERE
										R.OrganizationId = @OrganizationId
										AND ISNULL(RP.Issettled,0) = 0
										AND	PS.LookUpName IN ('refunded', 'partialrefunded','paid','pending')
										AND RP.PaymentMethodSystemName = 'cashcheck'),0);
	
	-- Event Refunded case (transactionfee and credit card fee will pay by organization)
	SET @NotSettlePaymentCancelCharge = @NotSettlePaymentCancelCharge +
										ISNULL((SELECT ISNULL(SUM(ISNULL(TransactionFee,0) + ISNULL(CreditCardFee,0)),0)
										FROM
											[dbo].[ReservationPayment] RP WITH (NOLOCK)
										INNER JOIN
											[dbo].[Reservation] R WITH (NOLOCK)
											ON R.ReservationId = RP.ReservationId
										INNER JOIN
											[dbo].[PaymentStatus] PS WITH (NOLOCK)
											ON RP.PaymentStatusId= PS.PaymentStatusId
										WHERE
											R.OrganizationId = @OrganizationId
											AND ISNULL(RP.Issettled,0) = 0
											AND	PS.LookUpName='refunded'
											AND RP.PaymentMethodSystemName = 'creditcard'),0);
	
	-- Event Partially Refunded case 
	SET  @NotSettlePaymentCancelCharge = @NotSettlePaymentCancelCharge + 
										ISNULL((SELECT ISNULL(SUM(ISNULL(TransactionFee,0) + ISNULL(CreditCardFee,0)),0)
										FROM
											[dbo].[ReservationPayment] RP WITH (NOLOCK)
										INNER JOIN
											[dbo].[Reservation] R WITH (NOLOCK)
											ON R.ReservationId = RP.ReservationId
										INNER JOIN
											[dbo].[PaymentStatus] PS WITH (NOLOCK)
											ON RP.PaymentStatusId= PS.PaymentStatusId
										WHERE
											R.OrganizationId = @OrganizationId
											AND ISNULL(RP.Issettled,0) = 0
											AND	PS.LookUpName='partiallyrefunded'
											AND RP.PaymentMethodSystemName = 'creditcard'
											AND (RP.CheckOutPrice - RP.RefundedAmount) < (RP.TransactionFee + RP.CreditCardFee)),0);
	--======= RESERVATION PAYMENT ====== END =============
	
	
	SET @LastBalance = ISNULL(@NotSettlePlayerPaidAmt,0) - ISNULL(@NotSettlePaymentCancelCharge,0) - ISNULL(@NotSettleCashNChequeCharge,0)
	

	 SELECT RowNumber 
		,YearNumber
		,MonthName
		,MonthNumber
		,OrganizationName 
		,CONVERT(VARCHAR(20),CAST(SettledAmount AS NUMERIC(16,2))) AS SettledAmount
		,CONVERT(VARCHAR(20),CAST(TotalCollectedByPPN AS NUMERIC(16,2))) AS CollectedByPPN
		,CONVERT(VARCHAR(20),CAST(EventPaymentCollection AS NUMERIC(16,2))) AS EventPaymentCollection
		,CONVERT(VARCHAR(20),CAST(OrgMembershipCollection AS NUMERIC(16,2))) AS OrgMembershipCollection
		,CONVERT(VARCHAR(20),CAST(ReservationCollection AS NUMERIC(16,2))) AS ReservationCollection
		,CONVERT(VARCHAR(20),CAST(ReceivedFromPPN  AS NUMERIC(16,2)) ) AS ReceivedFromPPN
	FROM 
	#Tmp_PaymentTable
	ORDER BY RowNumber;


	DROP TABLE #Tmp_PaymentTable;
		
	
END
