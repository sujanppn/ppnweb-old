
CREATE TABLE ActivityImport
(
	Id				NUMERIC(10,2)
	,Name 	NVARCHAR(100)
	,AlternateName NVARCHAR(40)
	,SkillLevel		NVARCHAR(40)
	,Description	NVARCHAR(3000)
	,Category 	NVARCHAR(60)
	,BodyPart			NVARCHAR(40)
	,MeasurementType	NVARCHAR(40)
)


--============ inserting flexibility and balance in activityCategory
select * from PBActivityCategory;

INSERT INTO PBActivityCategory 
(PBActivityTypeId, LookupName, ActivityCategoryName, DisplayOrder, IsActive, CreatedDate)
values
((select PBActivityTypeId from PBActivityType where LookupName = 'exercise'), 'flexibility', 
'Flexibility', 1, 1, getutcdate());

INSERT INTO PBActivityCategory 
(PBActivityTypeId, LookupName, ActivityCategoryName, DisplayOrder, IsActive, CreatedDate)
values
((select PBActivityTypeId from PBActivityType where LookupName = 'exercise'), 'balance', 'Balance', 
1, 1, getutcdate());
--========


--=== inserting all activities to the mjordan
INSERT INTO PBActivity
(ActivityName, Description, PBActivityTypeId, PBActivityCategoryId, IntensityId
, MinimumAge, SuggestedDuration, MeasurementTypeId, MeasurementUnitId
, SecurityType, CreatedBy, CreatedDate, PBSkillLevelId, IsPublished, PBTemplateCategoryId, IsActive)
SELECT a.Name, a.Description,(Select PBActivityTypeId FROM PBActivityType where LookupName = 'Exercise'), 
(select PBActivityCategoryId FROM PBActivityCategory WHERE LookupName = a.Category and PbActivityTypeId = (Select PBActivityTypeId FROM PBActivityType where LookupName = 'Exercise'))
, (Select IntensityId from Intensity where LookupName = 'Moderate')
,10, 600, (Select TypeId FROM MeasurementType where LookUpName = a.MeasurementType), (Select MeasurementId FROM MeasurementUnit WHERE LookUpName = 'pound')
,'PR', (select UserId FROM UserInfo WHERE UserName = 'mjordan'), GETUTCDATE(),
(select PBSkillLevelId FROM PBSkillLevel where LookupName = a.SkillLevel), 1, 
(select PBTemplateCategoryId FROM PBTemplateCategory where LookupName = 'fitness'), 1
from ActivityImport a

--============== inserting activity type and activity Category map
INSERT INTO PBActivityTypeCategory
( PBTemplateCategoryId, SportsId, PBActivityTypeId,PBActivityCategoryId,CreatedDate)
VALUES
( (SELECT PBTemplateCategoryId FROM PBTemplateCategory where LookupName = 'fitness'), NULL,
 (SELECT PBActivityTypeId FROM PBActivityType WHERE LookupName = 'exercise'), (SELECT PBActivityCategoryId FROM PBActivityCategory where LookupName = 'flexibility'), GETUTCDATE()),
( (SELECT PBTemplateCategoryId FROM PBTemplateCategory where LookupName = 'fitness'), NULL,
 (SELECT PBActivityTypeId FROM PBActivityType WHERE LookupName = 'exercise'), (SELECT PBActivityCategoryId FROM PBActivityCategory where LookupName = 'balance'), GETUTCDATE()),
( (SELECT PBTemplateCategoryId FROM PBTemplateCategory where LookupName = 'fitness'), NULL,
 (SELECT PBActivityTypeId FROM PBActivityType WHERE LookupName = 'exercise')
 , (SELECT PBActivityCategoryId FROM PBActivityCategory where LookupName = 'Continuous training'), GETUTCDATE());
 
 
 
 