
/*THIS PROCEDURE IS USED TO GET PBActivity List which is allowed to use for Player Activity Log
@Created By: Manoj Kumar Shrestha
Created Date: 15-May-2018
Test: 

EXEC [dbo].[Sp.PlayerActivityLogAllowed.Get]
	@OrganizationId  = 2504
	,@RequestingUserId = NULL
*/
/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[Sp.PlayerActivityLogAllowed.Get]
(
	@OrganizationId            INT=0,
	@RequestingUserId          INT=NULL
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	
	SELECT 
		PA.PBActivityId, PA.ActivityName, 
		PA.MeasurementTypeId, 
		(SELECT MeasurementName FROM dbo.MeasurementType MT WHERE MT.TypeId = PA.MeasurementTypeId) AS MeasurementName1,
		PA.MeasurementUnitId,
		(SELECT ShortName FROM dbo.MeasurementUnit MU WHERE MU.MeasurementId = PA.MeasurementUnitId) AS MeasurementUnitShortName1,
		PA.MeasurementTypeId2, 
		(SELECT MeasurementName FROM dbo.MeasurementType MT WHERE MT.TypeId = PA.MeasurementTypeId2) AS MeasurementName2,
		PA.MeasurementUnitId2,
		(SELECT ShortName FROM dbo.MeasurementUnit MU WHERE MU.MeasurementId = PA.MeasurementUnitId2) AS MeasurementUnitShortName2,
		PA.MeasurementTypeId3, 
		(SELECT MeasurementName FROM dbo.MeasurementType MT WHERE MT.TypeId = PA.MeasurementTypeId3) AS MeasurementName3,
		PA.MeasurementUnitId3,
		(SELECT ShortName FROM dbo.MeasurementUnit MU WHERE MU.MeasurementId = PA.MeasurementUnitId3) AS MeasurementUnitShortName3,
		PA.AllowNegativeMeasurement1,
		PA.AllowNegativeMeasurement2,
		PA.AllowNegativeMeasurement3
	FROM
		dbo.PBActivity PA
	WHERE
		PA.OrganizationId = @OrganizationId
		AND PA.UseInPlayerActivityLog = 1
		AND PA.DeletedDate IS NULL;

		   
END;
