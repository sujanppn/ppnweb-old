
/*THIS FUNCTION IS USED GET Orgnization TransactionFee of given time period
@Created By: Manoj Kumar Shrestha
Created Date: 10-Jul-2017
Test:

	
	SELECT [dbo].[Fn.TransactionFee.PeriodicSummary.Get] 
	(
		2,'01/01/2016','07/10/2017','eventpayment'
	) TransactionFee;
	
*/

/*
Updated By:  
Change Log Date: 
Desc: 
*/

ALTER FUNCTION [dbo].[Fn.TransactionFee.PeriodicSummary.Get]
(
	@OrganizationId INT = 0	
	,@FromDate 	DATETIME = NULL 
	,@ToDate 	DATETIME = NULL
	,@CommissionSource VARCHAR(50) = '' -- 'eventpayment', 'rentalreservation', 'playermembership', 'all'
)
RETURNS NUMERIC(10,2)  
AS
BEGIN

	DECLARE @TransactionFee NUMERIC(10,2) ;
	
	--============ TransactionFee from EventPayment ===========
	IF @CommissionSource IN ('eventpayment','all')  
	BEGIN
		
		SET @TransactionFee = ISNULL((SELECT SUM(EP.TransactionFee)
								FROM
									[dbo].[EventMeta]  EM WITH (NOLOCK)
								INNER JOIN
									[dbo].[EventPayment] EP WITH (NOLOCK)
									ON EP.EventMetaId = EM.EventMetaId
								INNER JOIN
									[dbo].[PaymentStatus] PS WITH (NOLOCK)
									ON PS.PaymentStatusId = EP.PaymentStatusId
								WHERE
									EM.OwnerOrganizationId = @OrganizationId
									AND EP.PaidDate BETWEEN @FromDate AND @ToDate 
									AND PS.LookUpName NOT IN ('cancel','refund')
									AND EP.IsSettled = 1
									AND[EM].[DeletedDate] IS NULL
									),0);
		
	END;
	
	--========= Commission from Reservation ==========
	IF @CommissionSource IN ('rentalreservation','all')
	BEGIN
		SET @TransactionFee = ISNULL(@TransactionFee,0) +ISNULL((SELECT SUM(RP.TransactionFee)
								FROM
									[dbo].[Reservation]  R WITH (NOLOCK)
								INNER JOIN
									[dbo].[ReservationPayment] RP WITH (NOLOCK)
									ON RP.ReservationId = R.ReservationId
								INNER JOIN
									[dbo].[PaymentStatus] PS WITH (NOLOCK)
									ON PS.PaymentStatusId = RP.PaymentStatusId
								WHERE
									R.OrganizationId = @OrganizationId
									AND RP.PaidDate BETWEEN @FromDate AND @ToDate 
									AND PS.LookUpName NOT IN ('cancel','refund')
									AND[R].[DeletedDate] IS NULL),0);
		
	END;
	
	--========= Commission from OrganizationMembership ==========
	IF @CommissionSource IN ('playermembership','all')
	BEGIN
		--credit card payment
		SET @TransactionFee = ISNULL(@TransactionFee,0) +ISNULL((SELECT SUM(OMP.TransactionFee)
								FROM
									[dbo].[OrgMembershipRegistration]  OMR WITH (NOLOCK)
								INNER JOIN
									[dbo].[OrgMembershipBill] OMB WITH (NOLOCK)
									ON OMB.OrgMembershipRegistrationId = OMR.OrgMembershipRegistrationId
								INNER JOIN
									[dbo].[OrgMembershipPaymentdtl] OMPD WITH (NOLOCK)
									ON OMPD.OrgMembershipBillId = OMB.OrgMembershipBillId
								INNER JOIN
									[dbo].[OrgMembershipPayment] OMP WITH (NOLOCK)
									ON OMP.OrgMembershipPaymentId = OMPD.OrgMembershipPaymentId
								INNER JOIN
									[dbo].[PaymentStatus] PS WITH (NOLOCK)
									ON PS.PaymentStatusId = OMP.PaymentStatusId
								WHERE
									OMR.OrganizationId = @OrganizationId
									AND OMP.PaidDate BETWEEN @FromDate AND @ToDate 
									AND OMP.IsSettled = 1
									AND PS.LookUpName NOT IN ('cancel','refund')
									AND [OMR].[CancelledDate] IS NULL),0);
		
		
		
	END;
		
		
	RETURN (ISNULL(@TransactionFee,0));
END;