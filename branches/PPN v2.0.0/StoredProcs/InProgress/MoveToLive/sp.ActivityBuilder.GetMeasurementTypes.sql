/* This procedure is used to get measurement type list of an Activity
Created by:      Vivek Shrestha
Created Date:    25-May-2016
Desc:            To Get Measurement Data From PBActivity
Test: 

EXEC [dbo].[sp.ActivityBuilder.GetMeasurementTypes]
 @PBActivityId = 130
,@RequestingUserId = 335
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.ActivityBuilder.GetMeasurementTypes]
(
	@PBActivityId		INT
	,@RequestinguserId	INT = 0
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	SELECT TypeId AS Id, MeasurementName AS Value FROM MeasurementType Where TypeId IN(
		SELECT items FROM [dbo].[SplitBy]((
			SELECT CAST (ISNULL(MeasurementTypeId,0) AS VARCHAR(10)) + ',' + CAST(ISNULL(MeasurementTypeId2,0) AS VARCHAR(10))  + ',' + CAST(ISNULL(MeasurementTypeId3,0) AS VARCHAR(10)) FROM PBActivity PBA
				WHERE PBA.PBActivityId = @PBActivityId AND PBA.DeletedDate IS NULL),',')
	)
END