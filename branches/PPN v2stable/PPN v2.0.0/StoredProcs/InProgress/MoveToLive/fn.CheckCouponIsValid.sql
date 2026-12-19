/****** Object:  UserDefinedFunction [dbo].[fn.CheckCouponIsValid]    Script Date: 6/22/2017 5:28:38 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date, ,>
-- Description:	Checks if the provided Coupon is valid or not
-- =============================================
ALTER FUNCTION [dbo].[fn.CheckCouponIsValid](
  @CouponCode      VARCHAR(10)
  ,@OrganizationId INT
  ,@LookupName     VARCHAR(50))
RETURNS BIT
AS
  BEGIN
      -- Declare the return variable here
      DECLARE @CouponIsValid BIT = 0
      DECLARE @CurrentUTCDate DATETIME = GETUTCDATE()

      IF EXISTS (SELECT 1
                 FROM   Discount AS d
                        INNER JOIN DiscountType AS dt
                                ON d.DiscountTypeId = dt.DiscountTypeId
                 WHERE  CouponCode = @CouponCode
                        AND OrganizationId = @OrganizationId
                        AND dt.LookupName = @LookupName
                        AND @CurrentUTCDate BETWEEN EffectiveDate AND EffectiveToDate)
        BEGIN
            SET @CouponIsValid = 1
        END

      RETURN @CouponIsValid
  END 