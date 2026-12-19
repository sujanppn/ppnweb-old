
/*THIS FUNCTION IS USED GET Orgnization commission ( FOR MULTIPLE INDIVIDUAL EVENT IN ONE TRANSACTION)
@Created By: Manoj Kumar Shrestha
Created Date: 16-Jan-2017
Test:

	
	SELECT [dbo].[Fn.GroupEventOrgCommission.Get] 
	(
		2
		,1
		,300
	) OrgCommission;
	
*/

/*
Updated By:  
Change Log Date: 
Desc: 
*/

ALTER FUNCTION [dbo].[Fn.GroupEventOrgCommission.Get]
(
	@OrganizationId INT = 0
	,@TransactionFeesByInvitee BIT = 0
	,@TotalAmount	NUMERIC(15,2) = 0
	
)
RETURNS NUMERIC(10,2)  
AS
BEGIN

	DECLARE @OrgCommission NUMERIC(15,2) , @TransactionFee NUMERIC(15,2) 
		,@DiscountAmount NUMERIC(15,2) ;
	
	-- Check if event fee is -ve
	IF SIGN(@TotalAmount) = -1
		SET @TotalAmount = 0
	
	-- IF TRANSACTION FEE WILL Paid by Player (Invitees)
	IF @TransactionFeesByInvitee = 1
	BEGIN
		SET @TransactionFee = [dbo].[fn.EventfeeForPPN.Get] (@TotalAmount)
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
											WHERE UpToCost >= @TotalAmount)
												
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
													UpToCost < @TotalAmount)
			END;
			
			
		END;
		
	END;
	
	RETURN (ISNULL(@OrgCommission,0));
END;