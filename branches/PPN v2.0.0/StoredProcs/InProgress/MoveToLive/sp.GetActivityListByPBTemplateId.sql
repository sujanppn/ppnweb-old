
/*
Created by: Sunil
Created on: 6/27/2016
Desc: Get the list of SP with task remainings. 

EXEC [dbo].[sp.GetActivityListByPBTemplateId] 69


*/
ALTER PROCEDURE [dbo].[sp.GetActivityListByPBTemplateId]
	(
	@PBTemplateId INT= NULL,
	@RequestingUserId INT = 0
	)
AS 
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	
SELECT PBActivityId AS Id,ActivityName AS Value FROM dbo.PBActivity 
	WHERE PBActivityId IN(
	 SELECT PBActivityId FROM dbo.PBTemplateActivity 
		WHERE PBTemplateActivitySectionId IN
			(SELECT PBTemplateActivitySectionId FROM PBTemplateActivitySection 
			WHERE PBTemplateActivityGroupId IN 
				(SELECT PBTemplateActivityGroupId FROM dbo.PBTemplateActivityGroup WHERE PBTemplateId=@PBTemplateId AND DeletedDate IS NULL)	
			AND DeletedDate IS NULL
			)
	AND DeletedDate IS NULL
)AND DeletedDate IS NULL AND IsActive =1
END



