
/*
Created by: Raj Silwal
Created on: 8/5/2016
Desc: Get the list of SP with task remainings. 

EXEC [dbo].[sp.GetActivityDetailsByPBTemplateId] 69


*/
ALTER PROCEDURE [dbo].[sp.GetActivityDetailsByPBTemplateId]
	(
	@PBTemplateId INT= NULL,
	@RequestingUserId INT = 0
	)
AS 
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;



	SELECT  PA.PBActivityId ,
		PA.ActivityName ,
		(CASE WHEN PA.DefaultRankingMeasurement = 3 THEN MT3.MeasurementName 
			WHEN PA.DefaultRankingMeasurement = 2 THEN MT2.MeasurementName 
			ELSE MT1.MeasurementName END) AS MeasurementType,  --SELECTING ONLY DEFAULT MEASUREMENT
			
		(CASE WHEN PA.DefaultRankingMeasurement = 3 THEN ISNULL(MU3.ShortName, MU3.UnitName)
			WHEN PA.DefaultRankingMeasurement = 2 THEN ISNULL(MU2.ShortName, MU2.UnitName) 
			ELSE ISNULL(MU1.ShortName, MU1.UnitName) END)	AS MeasurementUnit	
	FROM    
		dbo.PBActivity PA
	INNER JOIN	
		dbo.PBTemplateActivity PTA
		ON PA.PBActivityId = PTA.PBActivityId
	INNER JOIN	
		PBTemplateActivitySection PTS
		ON PTS.PBTemplateActivitySectionId= PTA.PBTemplateActivitySectionId
	INNER JOIN	
		PBTemplateActivityGroup PTG
		ON PTG.PBTemplateActivityGroupId= PTS.PBTemplateActivityGroupId
	LEFT JOIN dbo.MeasurementType MT1 ON PA.MeasurementTypeId = MT1.TypeId
	LEFT JOIN dbo.MeasurementType MT2 ON PA.MeasurementTypeId2 = MT2.TypeId
	LEFT JOIN dbo.MeasurementType MT3 ON PA.MeasurementTypeId3 = MT3.TypeId
	LEFT JOIN dbo.MeasurementUnit MU1 ON PA.MeasurementUnitId = MU1.MeasurementId
	LEFT JOIN dbo.MeasurementUnit MU2 ON PA.MeasurementUnitId2 = MU2.MeasurementId
	LEFT JOIN dbo.MeasurementUnit MU3 ON PA.MeasurementUnitId3 = MU3.MeasurementId
	WHERE	
		PTG.PBTemplateId=@PBTemplateId
		AND PA.IsActive =1
		AND PA.DeletedDate IS NULL
		AND PTG.DeletedDate IS NULL
		AND PTS.DeletedDate IS NULL
		AND PTA.DeletedDate IS NULL
	ORDER BY	
		ISNULL(PTG.DisplayOrder,0), ISNULL(PTS.DisplayOrder,0), PTA.DisplayOrder
		
				
		
END

