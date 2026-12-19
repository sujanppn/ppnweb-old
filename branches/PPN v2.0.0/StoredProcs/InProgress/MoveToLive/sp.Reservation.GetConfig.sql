/****** Object:  StoredProcedure [dbo].[sp.Reservation.GetConfig]    Script Date: 6/22/2017 4:29:24 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
ALTER PROCEDURE [dbo].[sp.Reservation.GetConfig] (
  @OrganizationId    INT = NULL
  ,@RequestingUserId INT = NULL
  ,@ConfigJson       VARCHAR(Max) = NULL output)
AS
  BEGIN
      -- SET NOCOUNT ON added to prevent extra result sets from
      -- interfering with SELECT statements.
      SET NOCOUNT ON;

      DECLARE @CurrentDateUTC      DATETIME = GETUTCDATE(),
              @Count               INT = 0,
              @IsDiscountAvailable BIT = 0

      SELECT @Count = count(DiscountId)
      FROM   Discount AS d
             INNER JOIN DiscountType AS dt
                     ON d.DiscountTypeId = dt.DiscountTypeId
      WHERE  OrganizationId = @OrganizationId
             AND LookupName = 'reservation'
             AND ( @CurrentDateUTC BETWEEN EffectiveDate AND EffectiveToDate )

      IF( @Count > 0 )
        SET @IsDiscountAvailable = 1

      SET @ConfigJson = '{ "IsDiscountAvailable":'
                        + cast(ISNULL(@IsDiscountAvailable, 0) AS VARCHAR)
                        + '}'
  END
