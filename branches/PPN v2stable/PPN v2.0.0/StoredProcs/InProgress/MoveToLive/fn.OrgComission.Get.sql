CREATE FUNCTION [dbo].[fn.OrgComission.Get]
(
	@FeeAmount NUMERIC(15,2)  = 0,
	@OrganizationId int = 0
)
RETURNS NUMERIC(15,2)  
AS
BEGIN
	
	DECLARE @OrgCommissionPercent numeric(5, 2), @OrgCommissionFee NUMERIC(15,2) ;
	
	IF ISNULL(@FeeAmount,0) = 0
		SET @OrgCommissionFee = 0
	ELSE
	BEGIN
		  Select @OrgCommissionPercent = OrgCommissionPercent from PPNTranOrgCommission WHERE OrganizationId = @OrganizationId

		  IF(ISNULL(@OrgCommissionPercent , 0) > 0)
		  BEGIN
			 SET @OrgCommissionFee = @FeeAmount * (@OrgCommissionFee / 100)
			 RETURN (ISNULL(@OrgCommissionFee,0.00));
		  END

		SELECT @OrgCommissionPercent = OrgCommissionPercent
		FROM
			[dbo].[PPNTransactionFee]
		WHERE
			UpToCost = (SELECT Min(UpToCost) FROM
											[dbo].[PPNTransactionFee]
										WHERE
											UpToCost >= @FeeAmount);
		IF @OrgCommissionPercent IS NULL
		BEGIN
			SELECT @OrgCommissionPercent = OrgCommissionPercent
			FROM
				[dbo].[PPNTransactionFee]
			WHERE
				UpToCost = (SELECT Max(UpToCost) FROM
												[dbo].[PPNTransactionFee]
											WHERE
												UpToCost < @FeeAmount)
		END;
	END;
	
	
	RETURN (ISNULL(@OrgCommissionFee,0.00));
END; 