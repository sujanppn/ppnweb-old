

/*THIS FUNCTION IS USED GET Orgnization commission on transaction fee
@Created By: Manoj Kumar Shrestha
Created Date: 29-Sep-2016
Test:

	
	SELECT [dbo].[Fn.EventOrgCommission.Get] 
	(
		4066
	) OrgCommission;
	
*/

/*
Updated By:  
Change Log Date: 
Desc: 
*/

ALTER FUNCTION [dbo].[Fn.EventOrgCommission.Get]
(
	@EventMetaId BIGINT = 0
	,@CouponCode VARCHAR(50) = ''
	
)
RETURNS NUMERIC(10,2)  
AS
BEGIN

	DECLARE @OrganizationId INT, @EventFee NUMERIC(15,2) , @TransactionFeesByInvitee BIT, @OrgCommission NUMERIC(15,2) , @TransactionFee NUMERIC(15,2) 
		,@DiscountAmount NUMERIC(15,2) ;
	
	SELECT @OrganizationId = OwnerOrganizationId, @EventFee = FeeAmount
		, @TransactionFeesByInvitee = TransactionFeesByInvitee
	FROM
		[dbo].[EventMeta] WITH (NOLOCK)
	WHERE
		EventMetaId = @EventMetaId;
		
	SET @EventFee = @EventFee ;
		
	-- Getting DiscountAmount 
	--SET  @DiscountAmount =  [dbo].[Fn.EventDiscountAmt.Get] (@EventMetaId,@CouponCode);
	
	--SET @EventFee = ISNULL(@EventFee,0) - @DiscountAmount;
	
	-- Check if event fee is -ve
	IF SIGN(@EventFee) = -1
		SET @EventFee = 0
	
	-- IF TRANSACTION FEE WILL Paid by Player (Invitees)
	IF @TransactionFeesByInvitee = 1
	BEGIN
		SET @TransactionFee = [dbo].[fn.EventfeeForPPN.Get] (@EventFee)
		IF ISNULL(@OrganizationId,0) <> 0
		BEGIN
			SELECT @OrgCommission = @TransactionFee * ISNULL(PTC.OrgCommissionPercent, PTF.OrgCommissionPercent) /100
			FROM
				[dbo].[PPNTransactionFee] PTF WITH (NOLOCK)
			LEFT JOIN
				[dbo].[PPNTranOrgCommission] PTC WITH (NOLOCK)
				ON PTF.PPNTransactionFeeId = PTC.PPNTransactionFeeId
				AND PTC.OrganizationId = @OrganizationId
			WHERE
				UpToCost = (SELECT Min(UpToCost) FROM
												[dbo].[PPNTransactionFee]
											WHERE UpToCost >= @EventFee)
												
			IF @OrgCommission IS NULL
			BEGIN
				SELECT @OrgCommission = @TransactionFee * ISNULL(PTC.OrgCommissionPercent, PTF.OrgCommissionPercent)/100
				FROM
					[dbo].[PPNTransactionFee] PTF WITH (NOLOCK)
				LEFT JOIN
					[dbo].[PPNTranOrgCommission] PTC WITH (NOLOCK)
					ON PTF.PPNTransactionFeeId = PTC.PPNTransactionFeeId
					AND PTC.OrganizationId = @OrganizationId
				WHERE
					UpToCost = (SELECT Max(UpToCost) FROM
													[dbo].[PPNTransactionFee]
												WHERE
													UpToCost < @EventFee)
			END;
			
			
		END;
		
	END;
	
	RETURN (ISNULL(@OrgCommission,0));
END;