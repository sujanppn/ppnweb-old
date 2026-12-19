/****** Object:  StoredProcedure [dbo].[sp.GetOrganizationSetting]    Script Date: 6/22/2017 7:41:35 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
/*
Description:
	   Setting for Organization reservation
	   either payment for the reservation is compulsory 
	   or not.
	   Default payment is not compulsory.

Test:
    EXEC  [dbo].[sp.GetOrganizationSetting] 98, 'UserMustPay'
*/
-- =============================================
CREATE PROCEDURE [dbo].[sp.GetOrganizationSetting] (
  @OrganizationId    INT = NULL,
  @SettingName varchar(100) = NULL
  ,@RequestingUserId INT = NULL)
AS
  BEGIN
      -- SET NOCOUNT ON added to prevent extra result sets from
      -- interfering with SELECT statements.
      SET NOCOUNT ON;

      DECLARE @UserMustPay BIT = 0

      IF NOT EXISTS (SELECT OrganizationId
                     FROM   OrganizationInfo
                     WHERE  OrganizationId = @OrganizationId)
        BEGIN
            SET @UserMustPay = NULL
        END
      ELSE
        BEGIN
            SELECT @UserMustPay = [Value]
            FROM   OrgSettings
            WHERE  OrganizationId = @OrganizationId AND [Name] = @SettingName
        END

      SELECT @UserMustPay AS UserMustPay
  END