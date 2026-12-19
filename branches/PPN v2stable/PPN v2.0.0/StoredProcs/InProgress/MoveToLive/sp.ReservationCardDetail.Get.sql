/****** Object:  StoredProcedure [dbo].[sp.ReservationCardDetail.Get]    Script Date: 6/22/2017 4:51:10 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
ALTER PROCEDURE [dbo].[sp.ReservationCardDetail.Get](
 @BillingAddressId int)
AS
  BEGIN
      -- SET NOCOUNT ON added to prevent extra result sets from
      -- interfering with SELECT statements.
      SET NOCOUNT ON;

      SELECT 
             A.FirstName                          AS FirstName,
             A.LastName                           AS LastName,
             A.Email                              AS Email,
             A.City                               AS City,
             A.ZipCode                            AS ZipPostalCode,
             OI.OrganizationName                  AS Company,
             C.CountryName                        AS Country,
             S.StateName                          AS StateProvince,
             A.Address1,
             C.TwoLetterIsoCode                   AS CountryTwoLetterIsoCode
			 ,S.Abbreviation AS StateProvinceAbbreviation
      FROM   [dbo].[Address] A WITH (NOLOCK)
             LEFT JOIN [dbo].[OrganizationInfo] OI WITH (NOLOCK)
                    ON A.OrganizationId = OI.OrganizationId
                       AND OI.DeletedDate IS NULL
             LEFT JOIN [dbo].[Country] C WITH (NOLOCK)
                    ON A.CountryId = C.CountryId
                       AND C.DeletedDate IS NULL
             LEFT JOIN [dbo].[StateProvince] S WITH (NOLOCK)
                    ON A.StateId = S.StateId
                       AND S.DeletedDate IS NULL
      WHERE  A.AddressId = @BillingAddressId
  END 