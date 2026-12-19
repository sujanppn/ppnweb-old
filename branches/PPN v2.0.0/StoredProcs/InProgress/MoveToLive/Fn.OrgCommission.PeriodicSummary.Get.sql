/*THIS FUNCTION IS USED GET Orgnization commission of given time period
@Created By: Manoj Kumar Shrestha
Created Date: 10-Jul-2017
Test:

	
	SELECT [dbo].[Fn.OrgCommission.PeriodicSummary.Get] 
	(
		2,'01/01/2016','07/10/2017','eventpayment'
	) OrgCommission;
	
*/

/*
Updated By:  
Change Log Date: 
Desc: 
*/

ALTER FUNCTION [dbo].[Fn.OrgCommission.PeriodicSummary.Get]
(
	@OrganizationId INT = 0	
	,@FromDate 	DATETIME = NULL 
	,@ToDate 	DATETIME = NULL
	,@CommissionSource VARCHAR(50) = '' -- 'eventpayment', 'rentalreservation', 'playermembership', 'all'
)
RETURNS NUMERIC(10,2)  
AS
BEGIN

	DECLARE @OrgCommission NUMERIC(10,2) ;
	
	--============ commission from EventPayment ===========
	IF @CommissionSource IN ('eventpayment','all')  
	BEGIN
		--single payment -- credit card payment
		SET @OrgCommission = ISNULL((SELECT SUM(EP.OrgCommission)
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
									AND EM.StartDate BETWEEN @FromDate AND @ToDate 
									AND ISNULL(EP.IsGroupPayment,0) = 0 
									AND EP.PaymentMethodSystemName = 'creditCard'
									AND PS.LookupName = 'paid'),0);
		--single payment -- cash payment							
		SET @OrgCommission = @OrgCommission + ISNULL((SELECT SUM(EP.OrgCommission)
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
									AND EM.StartDate BETWEEN @FromDate AND @ToDate 
									AND ISNULL(EP.IsGroupPayment,0) = 0 
									AND EP.PaymentMethodSystemName = 'cashcheck'
									AND PS.LookupName in ('paid','pending')),0);
		
		-- group payment -- credit card payment
		SET @OrgCommission = @OrgCommission + ISNULL((SELECT SUM(EP.OrgCommission)
								FROM
									[dbo].[EventMeta]  EM WITH (NOLOCK)
								INNER JOIN
									[dbo].[EventPaymentDtl] EPD WITH (NOLOCK)
									ON EPD.EventMetaId = EM.EventMetaId
								INNER JOIN
									[dbo].[EventPayment] EP WITH (NOLOCK)
									ON EPD.EventPaymentId = EP.EventPaymentId
								INNER JOIN
									[dbo].[PaymentStatus] PS WITH (NOLOCK)
									ON PS.PaymentStatusId = EP.PaymentStatusId
								WHERE
									EM.OwnerOrganizationId = @OrganizationId
									AND EM.StartDate BETWEEN @FromDate AND @ToDate 
									AND ISNULL(EP.IsGroupPayment,0) = 1 
									AND EP.PaymentMethodSystemName = 'creditCard'
									AND PS.LookupName in ('paid')),0);
		-- group payment -- cash check payment
		SET @OrgCommission = @OrgCommission + ISNULL((SELECT SUM(EP.OrgCommission)
								FROM
									[dbo].[EventMeta]  EM WITH (NOLOCK)
								INNER JOIN
									[dbo].[EventPaymentDtl] EPD WITH (NOLOCK)
									ON EPD.EventMetaId = EM.EventMetaId
								INNER JOIN
									[dbo].[EventPayment] EP WITH (NOLOCK)
									ON EPD.EventPaymentId = EP.EventPaymentId
								INNER JOIN
									[dbo].[PaymentStatus] PS WITH (NOLOCK)
									ON PS.PaymentStatusId = EP.PaymentStatusId
								WHERE
									EM.OwnerOrganizationId = @OrganizationId
									AND EM.StartDate BETWEEN @FromDate AND @ToDate 
									AND ISNULL(EP.IsGroupPayment,0) = 1 
									AND EP.PaymentMethodSystemName = 'cashcheck'
									AND PS.LookupName in ('paid','pending')),0);
	END;
	
	--========= Commission from Reservation ==========
	IF @CommissionSource IN ('rentalreservation','all')
	BEGIN
		--single payment -- credit card payment
		SET @OrgCommission = ISNULL(@OrgCommission,0) +ISNULL((SELECT SUM(RP.OrgCommission)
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
									AND R.StartDate BETWEEN @FromDate AND @ToDate 
									AND ISNULL(RP.IsGroupPayment,0) = 0 
									AND RP.PaymentMethodSystemName = 'creditCard'
									AND PS.LookupName = 'paid'),0);
		--single payment -- cash payment							
		SET @OrgCommission = @OrgCommission + ISNULL((SELECT SUM(RP.OrgCommission)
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
									AND R.StartDate BETWEEN @FromDate AND @ToDate 
									AND ISNULL(RP.IsGroupPayment,0) = 0 
									AND RP.PaymentMethodSystemName = 'cashcheck'
									AND PS.LookupName in ('paid','pending')),0);
		
		-- group payment -- credit card payment
		SET @OrgCommission = @OrgCommission + ISNULL((SELECT SUM(RP.OrgCommission)
								FROM
									[dbo].[Reservation]  R  WITH (NOLOCK)
								INNER JOIN
									[dbo].[ReservationPaymentDetail] RPD WITH (NOLOCK)
									ON RPD.ReservationId = R.ReservationId
								INNER JOIN
									[dbo].[ReservationPayment] RP WITH (NOLOCK)
									ON RPD.ReservationPaymentId = RP.ReservationPaymentId
								INNER JOIN
									[dbo].[PaymentStatus] PS WITH (NOLOCK)
									ON PS.PaymentStatusId = RP.PaymentStatusId
								WHERE
									R.OrganizationId = @OrganizationId
									AND R.StartDate BETWEEN @FromDate AND @ToDate 
									AND ISNULL(RP.IsGroupPayment,0) = 1 
									AND RP.PaymentMethodSystemName = 'creditCard'
									AND PS.LookupName in ('paid')),0);
		-- group payment -- cash check payment
		SET @OrgCommission = @OrgCommission + ISNULL((SELECT SUM(RP.OrgCommission)
								FROM
									[dbo].[Reservation]  R  WITH (NOLOCK)
								INNER JOIN
									[dbo].[ReservationPaymentDetail] RPD WITH (NOLOCK)
									ON RPD.ReservationId = R.ReservationId
								INNER JOIN
									[dbo].[ReservationPayment] RP WITH (NOLOCK)
									ON RPD.ReservationPaymentId = RP.ReservationPaymentId
								INNER JOIN
									[dbo].[PaymentStatus] PS WITH (NOLOCK)
									ON PS.PaymentStatusId = RP.PaymentStatusId
								WHERE
									R.OrganizationId = @OrganizationId
									AND R.StartDate BETWEEN @FromDate AND @ToDate 
									AND ISNULL(RP.IsGroupPayment,0) = 1 
									AND RP.PaymentMethodSystemName =  'cashcheck'
									AND PS.LookupName in ('paid','pending')),0);
	END;
	
	--========= Commission from OrganizationMembership ==========
	IF @CommissionSource IN ('playermembership','all')
	BEGIN
		--credit card payment
		SET @OrgCommission = ISNULL(@OrgCommission,0) +ISNULL((SELECT SUM(OMP.OrgCommission)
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
									AND OMB.FromDate BETWEEN @FromDate AND @ToDate 
									AND OMP.PaymentMethodSystemName = 'creditCard'
									AND PS.LookupName = 'paid'),0);
		-- cash payment							
		SET @OrgCommission = ISNULL(@OrgCommission,0) +ISNULL((SELECT SUM(OMP.OrgCommission)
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
									AND OMB.FromDate BETWEEN @FromDate AND @ToDate 
									AND OMP.PaymentMethodSystemName = 'cashcheck'
									AND PS.LookupName in ('paid','pending')),0);
		
		
	END;
		
		
	RETURN (ISNULL(@OrgCommission,0));
END;