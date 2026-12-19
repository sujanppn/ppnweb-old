/****** Object:  StoredProcedure [dbo].[sp.UpdatePaymentErrorLog]    Script Date: 6/22/2017 10:35:33 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
ALTER PROCEDURE [dbo].[sp.UpdatePaymentErrorLog] (
  @LogId          BIGINT = NULL
  ,@Module        VARCHAR(100) = NULL
  ,@ModuleId      BIGINT = NULL
  ,@Title         VARCHAR(100)
  ,@CardNumber    VARCHAR(512)
  ,@PaymentAmount DECIMAL(17, 2)
  ,@IsSystemPay   BIT
  ,@Reason        VARCHAR(2000)
  ,@UserId        INT
  ,@LoggedDate    DATETIME)
AS
  BEGIN
      -- SET NOCOUNT ON added to prevent extra result sets from
      -- interfering with SELECT statements.
      SET NOCOUNT ON;

      -- Insert statements for procedure here
      INSERT INTO PaymentFailureLog
                  (Module,
                   ModuleId,
                   Title,
                   CardNumber,
                   PaymentAmount,
                   IsSystemPay,
                   Reason,
                   UserId,
                   LoggedDate)
      VALUES      ( @Module,
                    @ModuleId,
                    @Title,
                    @CardNumber,
                    @PaymentAmount,
                    @IsSystemPay,
                    @Reason,
                    @UserId,
                    @LoggedDate)
  END