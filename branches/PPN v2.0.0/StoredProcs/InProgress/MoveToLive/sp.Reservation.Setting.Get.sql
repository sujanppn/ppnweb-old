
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
    EXEC  [dbo].[sp.Reservation.Setting.Get] 2, 'UserMustPayReservation'
*/
/*
UPDATEBY : MANOJ KUMAR SHRESTHA
UPDATEDATE : 28-JAN-2019
Description: @ShowFacilityInPulbicProfile field is added in 'OrgSettings' table.
*/

-- =============================================
ALTER PROCEDURE [dbo].[sp.Reservation.Setting.Get]
(@OrganizationId            INT=NULL,
 @SettingName      VARCHAR(100)=NULL,
 @RequestingUserId          INT=NULL
)
AS
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from
-- interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @UserMustPay BIT=1, @ShowFacilityInPulbicProfile BIT = 0, @SettingId   INT=0;
	
	IF NOT EXISTS
	(
		SELECT [OrganizationId]
		FROM [OrgSettings]
		WHERE [OrganizationId] = @OrganizationId
	)
	BEGIN
		SET @UserMustPay = 1
		 --SET @UserMustPay=0;
		 SET @SettingId=0;
		 SET @SettingName='UserMustPayReservation';
	END;
	ELSE
	BEGIN
	-- modify to @UserMustPay=[Value] later.
		SELECT 
		@UserMustPay=[Value],
		@ShowFacilityInPulbicProfile = ISNULL(ShowFacilityInPulbicProfile,0),
		@SettingId=[SettingId],
		@SettingName=[NAME]
		FROM [OrgSettings]
		WHERE [OrganizationId] = @OrganizationId
			AND [Name] = @SettingName;
	END;
	SELECT @UserMustPay AS Value,
		@ShowFacilityInPulbicProfile AS ShowFacilityInPulbicProfile,
		@SettingId AS   [SettingId],
		@SettingName AS [SettingName];
--SELECT ISNULL(@UserMustPay, 1) AS Value,
--       SettingId,
--       [Name]                  AS SettingName
--FROM   OrgSettings
--WHERE  OrganizationId = @OrganizationId
END; 
