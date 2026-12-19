

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
/*
UPDATEBY : MANOJ KUMAR SHRESTHA
UPDATEDATE : 28-JAN-2019
Description: @ShowFacilityInPulbicProfile field is added in 'OrgSettings' table.
*/
-- =============================================
ALTER PROCEDURE [dbo].[sp.Reservation.Setting.Update] (
  @SettingId         INT = NULL
  ,@SettingName      VARCHAR(80) = NULL
  ,@Displayname      VARCHAR(100)
  ,@Value            BIT = NULL
  ,@OrganizationId   INT = NULL
  ,@ShowFacilityInPulbicProfile BIT = 0
  ,@RequestingUserId INT = NULL
  ,@ReturnPrimaryId  VARCHAR(25) = '' output
  ,@MsgType          VARCHAR(10) = '' output
  ,@MsgText          VARCHAR(200) = '' output)
AS
  BEGIN
      -- SET NOCOUNT ON added to prevent extra result sets from
      -- interfering with SELECT statements.
      SET NOCOUNT ON;

      DECLARE @IsAdmin VARCHAR(100) = (SELECT [dbo].[Fn.AdminUserRole.check](@RequestingUserId, @OrganizationId, 'Name'))

      IF @IsAdmin <> 'Org_Admin'
        BEGIN
            SET @ReturnPrimaryId = ''
            SET @MsgType = 'ERROR'
            SET @MsgText = 'Authorization failure. You are not authorized.'

            RETURN
        END

      IF( @SettingId > 0 )
        BEGIN
            UPDATE OrgSettings
            SET    NAME = @SettingName,
                   DisplayName = @Displayname,
				   ShowFacilityInPulbicProfile = @ShowFacilityInPulbicProfile,
                   Value = @Value,
                   UpdatedBy = @RequestingUserId,
                   UpdatedDate = GETUTCDATE()
            WHERE  SettingId = @SettingId

            SET @ReturnPrimaryId = ''
            SET @MsgType = 'OK'
            SET @MsgText = 'Setting Updated successfully.'
        END
      ELSE
        BEGIN
            INSERT INTO OrgSettings
                        (NAME,
                         DisplayName,
                         Value,
                         OrganizationId,
						 ShowFacilityInPulbicProfile,
                         CreatedBy,
                         CreatedDate)
            VALUES      (@SettingName,
                         @DisplayName,
                         @Value,
                         @OrganizationId,
						 @ShowFacilityInPulbicProfile,
                         @RequestingUserId,
                         GETUTCDATE())

            SET @ReturnPrimaryId =CONVERT(VARCHAR(25), @@IDENTITY)
            SET @MsgType = 'OK'
            SET @MsgText = 'Setting added successfully.'
        END
  END

