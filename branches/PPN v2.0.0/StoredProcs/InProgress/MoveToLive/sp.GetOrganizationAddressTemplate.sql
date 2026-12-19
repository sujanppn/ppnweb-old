/****** Object:  StoredProcedure [dbo].[sp.GetOrganizationAddressTemplate]    Script Date: 6/22/2017 7:40:16 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
/*
    Test:
    EXEC [dbo].[sp.GetOrganizationAddressTemplate] 98
*/
-- =============================================
CREATE PROCEDURE [dbo].[sp.GetOrganizationAddressTemplate](
  @OrganizationId INT)
AS
  BEGIN
      SET NOCOUNT ON;

      SELECT oi.[OrganizationName] AS [OrganizationName],
             addr.[Address1]       AS [Address1],
             addr.[City]           AS [City],
             sp.[StateName]        AS [StateName],
             addr.[ZipCode]        AS [ZipCode],
             oi.[EmailAddress]     AS [EmailAddress],
             addr.[AddressId]      AS [AddressId],
             oi.[ProfilePhoto]     AS [ProfilePhoto],
             addr.[PhoneNumber]    AS [PhoneNumber],
             addr.[Email]          AS [Email]
      FROM   [dbo].[Address] AS addr
             LEFT OUTER JOIN [dbo].[StateProvince] AS sp
                          ON addr.[StateId] = sp.[StateId]
             LEFT OUTER JOIN [dbo].[OrganizationInfo] AS oi
                          ON addr.[OrganizationId] = oi.[OrganizationId]
      WHERE  ( ( addr.[OrganizationId] = @OrganizationId )
                OR ( ( addr.[OrganizationId] IS NULL )
                     AND ( @OrganizationId IS NULL ) ) )
             AND ( addr.[DeletedDate] IS NULL )
  END 
