
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================

ALTER PROCEDURE [dbo].[LC.GetLiceseFee](
    @LicenseTypeId int = NULL
)
AS
         BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
             SET NOCOUNT ON;
             SELECT lt.LicenseTypeId,
                    lt.LicenseTypeName,
                    lt.IsIntroductory,
                    ISNULL(lt.LicenseDescription, '') AS LicenseDescription,
                    IsFree,
                    ltd.EffectiveDate,
                    ltd.CutoffDays,
                    ltd.PricePerAdditionPlayer,
                    ltd.PlayerMonthlyFee,
                    ltd.YearlyFeePerPlayer,
                    ltd.IntroductoryMonthlyFee,
                    ltd.IntroductoryYearlyFee
             FROM LicenseType AS lt
                  INNER JOIN LicenseTypeDtl AS ltd ON lt.LicenseTypeId = ltd.LicenseTypeId
			   WHERE lt.LicenseTypeId = @LicenseTypeId OR ISNULL(@LicenseTypeId, 0) = 0
		  ORDER BY LT.LicenseTypeName, LTD.EffectiveDate DESC
         END;
