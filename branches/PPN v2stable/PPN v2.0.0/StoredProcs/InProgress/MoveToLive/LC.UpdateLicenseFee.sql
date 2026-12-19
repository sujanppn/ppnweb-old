-- ================================================
-- Template generated from Template Explorer using:
-- Create Procedure (New Menu).SQL
--
-- Use the Specify Values for Template Parameters 
-- command (Ctrl-Shift-M) to fill in the parameter 
-- values below.
--
-- This block of comments will not be included in
-- the definition of the procedure.
-- ================================================
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[LC.UpdateLicenseFee]
(@LicenseTypeId          INT            = NULL,
 @LicenseTypeName        VARCHAR(100)   = NULL,
 @Description            VARCHAR(500)   = NULL,
 @EffectiveDate          DATETIME       = NULL,
 @CutOffDays             INT            = NULL,
 @PlayerMonthlyFee       DECIMAL(17, 2)  = NULL,
 @PlayerYearlyFee        DECIMAL(17, 2)  = NULL,
 @IntroductoryMonthlyFee DECIMAL(17, 2)  = NULL,
 @IntroductoryYearlyFee  DECIMAL(17, 2)  = NULL,
 @PricePerAdditionPlayer DECIMAL(17, 2)  = NULL,
 @IsFree                 BIT            = NULL,
 @IsIntroductory         BIT            = NULL,
 @MsgType                VARCHAR(10)    = NULL OUTPUT,
 @MsgText                VARCHAR(200)   = NULL OUTPUT
)
AS
         BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
             SET NOCOUNT ON;
             BEGIN TRY
                 BEGIN TRANSACTION Update_LicenseFee;
                 BEGIN
                     DECLARE @CurrentUtcDate DATETIME= GETUTCDATE();
                     UPDATE LicenseType
                       SET
                           LicenseDescription = @Description,
                           IsFree = @IsFree,
                           IsIntroductory = @IsIntroductory,
                           UpdatedDate = @CurrentUtcDate
                     WHERE LicenseTypeId = @LicenseTypeId;
                     UPDATE LicenseTypeDtl
                       SET
                           EffectiveDate = @EffectiveDate,
                           PricePerAdditionPlayer = @PricePerAdditionPlayer,
                           PlayerMonthlyFee = @PlayerMonthlyFee,
                           YearlyFeePerPlayer = @PlayerYearlyFee,
                           IntroductoryMonthlyFee = @IntroductoryMonthlyFee,
                           IntroductoryYearlyFee = @IntroductoryYearlyFee,
                           CutoffDays = @CutOffDays,
                           UpdatedDate = @CurrentUtcDate
                     WHERE LicenseTypeId = @LicenseTypeId;
                 END;
                 COMMIT TRANSACTION Update_LicenseFee;
                 SET @MsgType = 'OK';
                 SET @MsgText = 'License Fee modified successfully.';
             END TRY
             BEGIN CATCH
                 ROLLBACK TRANSACTION Update_LicenseFee;
                 SET @MsgType = 'ERROR';
                 SET @MsgText = 'Unable to modify License Fee.';
             END CATCH;
         END;
GO
