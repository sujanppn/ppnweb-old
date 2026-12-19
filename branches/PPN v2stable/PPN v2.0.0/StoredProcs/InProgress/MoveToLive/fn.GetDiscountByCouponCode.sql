/****** Object:  UserDefinedFunction [dbo].[fn.GetDiscountByCouponCode]    Script Date: 6/22/2017 5:30:17 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
ALTER FUNCTION [dbo].[fn.GetDiscountByCouponCode] (
  @CouponCode VARCHAR(10)
  ,@Amount    DECIMAL(17, 2))
RETURNS DECIMAL(17, 2)
AS
  BEGIN
      -- Declare the return variable here
      DECLARE @DiscountAmount        DECIMAL(17, 2),
              @CurrentUtcDate        DATETIME = GETUTCDATE(),
              @UsePercentage         BIT,
              @DiscountPercentage    NUMERIC(18, 4),
              @MaximumDiscountAmount NUMERIC(18, 4)

      SELECT @UsePercentage = d.UsePercentage,
             @DiscountPercentage = d.DiscountPercentage,
             @MaximumDiscountAmount = d.MaximumDiscountAmount,
             @DiscountAmount = d.DiscountAmount
      FROM   Discount AS d
             INNER JOIN DiscountType AS dt
                     ON d.DiscountTypeId = dt.DiscountTypeId
      WHERE  CouponCode = @CouponCode
             AND @CurrentUtcDate BETWEEN EffectiveDate AND EffectiveToDate

      IF @UsePercentage = 1
        BEGIN
            SET @DiscountAmount = @Amount * ( @DiscountPercentage / 100 )

            IF ( @DiscountAmount > @MaximumDiscountAmount )
              BEGIN
                  SET @DiscountAmount = @MaximumDiscountAmount
              END
        END

      -- Return the result of the function
      RETURN @DiscountAmount
  END