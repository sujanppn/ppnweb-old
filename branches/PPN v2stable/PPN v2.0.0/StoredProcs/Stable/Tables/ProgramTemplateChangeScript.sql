--===== CHANGES ON Program Template ==== 2015-Dec-11 ====



ALTER TABLE PBTemplateActivity ADD TotalSets INT, TotalReps INT, Tempo VARCHAR(10);

CREATE TABLE PlayerActivitySet
(
	PlayerActivitySetId		INT IDENTITY
	,TryOutId				INT
	,PBTemplateActivityId	INT
	--,PlayerActivityMeasurementId INT
	,SetOrder INT
	,MeasuredValue	NUMERIC(10,2)
	,Reps			INT
	,Duration		INT   	-- should be in second
	,CreatedBy		INT
	,CreatedDate	DATETIME
	,UpdatedBy		INT
	,UpdatedDate	DATETIME
	,DeletedBy		INT
	,DeletedDate	DATETIME
)

ALTER TABLE PlayerActivitySet ADD CONSTRAINT Pk_PlayerActivitySetId PRIMARY KEY (PlayerActivitySetId);
ALTER TABLE PlayerActivitySet ADD CONSTRAINT Fk_PlayerActivitySet_Tryouts FOREIGN KEY (TryOutId)
	REFERENCES TryOuts (TryOutId);
ALTER TABLE PlayerActivitySet ADD CONSTRAINT Fk_PlayerActivitySet_PBTemplateActivity FOREIGN KEY (PBTemplateActivityId)
	REFERENCES PBTemplateActivity (PBTemplateActivityId);
/*ALTER TABLE PlayerActivitySet ADD CONSTRAINT Fk_PlayerActivitySet_PlayerActivityMeasurement FOREIGN KEY (PlayerActivityMeasurementId);
	REFERENCES PlayerActivityMeasurement (PlayerActivityMeasurementId);*/
ALTER TABLE PlayerActivitySet ADD CONSTRAINT Fk_PlayerActivitySet_UserInfo1 FOREIGN KEY (CreatedBy)
	REFERENCES UserInfo (UserId);	
ALTER TABLE PlayerActivitySet ADD CONSTRAINT Fk_PlayerActivitySet_UserInfo2 FOREIGN KEY (UpdatedBy)
	REFERENCES UserInfo (UserId);
ALTER TABLE PlayerActivitySet ADD CONSTRAINT Fk_PlayerActivitySet_UserInfo3 FOREIGN KEY (DeletedBy)
	REFERENCES UserInfo (UserId);	
	
--=========
ALTER TABLE EvaluationScoreSettings ADD UseColorCode BIT;

ALTER TABLE GOPlayerGoal ADD IsComplete BIT;

--===========
update DocumentType Set Displayorder = 100 where DocumentName = 'Others'

--==========

delete from PBActivityCategory where PBActivityTypeId In (Select PBActivityTypeId from PBActivityType where Lookupname in ('Biometric', 'other'));
Delete from PBActivityType where Lookupname in ('Biometric', 'other');

-- mapping table of PBTemplateCategory and PBActivityType
CREATE TABLE PBTemplateCategoryActivityType
(
	PBTemplateCategoryId INT NOT NULL
	,PBActivityTypeId	INT NOT NULL
	,CreatedDate	DATETIME
	,UpdatedDate	DATETIME
	,DeletedDate	DATETIME
);
ALTER TABLE PBTemplateCategoryActivityType ADD CONSTRAINT PK_PBTemplateCategoryActivityType PRIMARY KEY (PBTemplateCategoryId,PBActivityTypeId );
ALTER TABLE PBTemplateCategoryActivityType ADD CONSTRAINT FK_PBTemplateCategoryActivityType_PBTemplateCategory FOREIGN KEY (PBTemplateCategoryId)
	REFERENCES PBTemplateCategory(PBTemplateCategoryId);
ALTER TABLE PBTemplateCategoryActivityType ADD CONSTRAINT PK_PBTemplateCategoryActivityType_PBActivityType FOREIGN KEY (PBActivityTypeId)
	REFERENCES PBActivityType(PBActivityTypeId);


-- mapping table of PBTemplateCategory, Sports, PBActivityType and PBActivityCategory	
CREATE TABLE PBActivityTypeCategory
(
	PBActivityTypeCategoryId INT IDENTITY
	,PBTemplateCategoryId 	INT NOT NULL
	,SportsId				INT
	,PBActivityTypeId		INT NOT NULL
	,PBActivityCategoryId 	INT NOT NULL
	,CreatedDate	DATETIME
	,UpdatedDate	DATETIME
	,DeletedDate	DATETIME
);
ALTER TABLE PBActivityTypeCategory ADD CONSTRAINT PK_PBActivityTypeCategory PRIMARY KEY (PBActivityTypeCategoryId );
ALTER TABLE PBActivityTypeCategory ADD CONSTRAINT FK_PBActivityTypeCategory_PBTemplateCategory FOREIGN KEY (PBTemplateCategoryId)
	REFERENCES PBTemplateCategory(PBTemplateCategoryId);
ALTER TABLE PBActivityTypeCategory ADD CONSTRAINT PK_PBActivityTypeCategory_PBActivityType FOREIGN KEY (PBActivityTypeId)
	REFERENCES PBActivityType(PBActivityTypeId);
ALTER TABLE PBActivityTypeCategory ADD CONSTRAINT PK_PBActivityTypeCategory_PBActivityCategory FOREIGN KEY (PBActivityCategoryId)
	REFERENCES PBActivityCategory(PBActivityCategoryId);
ALTER TABLE PBActivityTypeCategory ADD CONSTRAINT PK_PBActivityTypeCategory_SportsType FOREIGN KEY (SportsId)
	REFERENCES SportsType(SportsId);
	
	
-- ALTER TABLE PBActivityCategory DROP COLUMN PBActivityTypeId;
-- ALTER TABLE PBActivityCategory DROP COLUMN SportsId;


INSERT INTO PBTemplateCategoryActivityType (PBTemplateCategoryId, PBActivityTypeId, CreatedDate)
VALUES
	((select PBTemplateCategoryId FROM PBTemplateCategory WHERE LookupName = 'Sports'), (select PBActivityTypeId FROM PBActivityType WHERE LookupName = 'Drill'), GetUTCDate()),
	((select PBTemplateCategoryId FROM PBTemplateCategory WHERE LookupName = 'Sports'), (select PBActivityTypeId FROM PBActivityType WHERE LookupName = 'Exercise'), GetUTCDate()),
	((select PBTemplateCategoryId FROM PBTemplateCategory WHERE LookupName = 'Sports'), (select PBActivityTypeId FROM PBActivityType WHERE LookupName = 'Intangible'), GetUTCDate()),
	((select PBTemplateCategoryId FROM PBTemplateCategory WHERE LookupName = 'Fitness'), (select PBActivityTypeId FROM PBActivityType WHERE LookupName = 'Exercise'), GetUTCDate());
	
--========

INSERT INTO PBActivityTypeCategory (PBTemplateCategoryId,SportsId, PBActivityTypeId, PBActivityCategoryId, CreatedDate)
VALUES
	((select PBTemplateCategoryId FROM PBTemplateCategory WHERE LookupName = 'Sports'), (select SportsId from SportsType where DefSportsId = 'baseball') 
	, (select PBActivityTypeId FROM PBActivityType WHERE LookupName = 'Drill')
	,(select PBActivityCategoryId from PBActivityCategory WHERE LookupName = 'Warm up')
	, GetUTCDate()),
	((select PBTemplateCategoryId FROM PBTemplateCategory WHERE LookupName = 'Sports'), (select SportsId from SportsType where DefSportsId = 'baseball') 
	, (select PBActivityTypeId FROM PBActivityType WHERE LookupName = 'Drill')
	,(select PBActivityCategoryId from PBActivityCategory WHERE LookupName = 'Stretching')
	, GetUTCDate()),
	((select PBTemplateCategoryId FROM PBTemplateCategory WHERE LookupName = 'Sports'), (select SportsId from SportsType where DefSportsId = 'baseball') 
	, (select PBActivityTypeId FROM PBActivityType WHERE LookupName = 'Drill')
	,(select PBActivityCategoryId from PBActivityCategory WHERE LookupName = 'Throwing')
	, GetUTCDate()),
	((select PBTemplateCategoryId FROM PBTemplateCategory WHERE LookupName = 'Sports'), (select SportsId from SportsType where DefSportsId = 'baseball') 
	, (select PBActivityTypeId FROM PBActivityType WHERE LookupName = 'Drill')
	,(select PBActivityCategoryId from PBActivityCategory WHERE LookupName = 'Infield')
	, GetUTCDate()),
	((select PBTemplateCategoryId FROM PBTemplateCategory WHERE LookupName = 'Sports'), (select SportsId from SportsType where DefSportsId = 'baseball') 
	, (select PBActivityTypeId FROM PBActivityType WHERE LookupName = 'Drill')
	,(select PBActivityCategoryId from PBActivityCategory WHERE LookupName = 'Outfield')
	, GetUTCDate()),
	((select PBTemplateCategoryId FROM PBTemplateCategory WHERE LookupName = 'Sports'), (select SportsId from SportsType where DefSportsId = 'baseball') 
	, (select PBActivityTypeId FROM PBActivityType WHERE LookupName = 'Drill')
	,(select PBActivityCategoryId from PBActivityCategory WHERE LookupName = 'Situations-Defense')
	, GetUTCDate()),
	((select PBTemplateCategoryId FROM PBTemplateCategory WHERE LookupName = 'Sports'), (select SportsId from SportsType where DefSportsId = 'baseball') 
	, (select PBActivityTypeId FROM PBActivityType WHERE LookupName = 'Drill')
	,(select PBActivityCategoryId from PBActivityCategory WHERE LookupName = 'Situations-Offense')
	, GetUTCDate()),
	((select PBTemplateCategoryId FROM PBTemplateCategory WHERE LookupName = 'Sports'), (select SportsId from SportsType where DefSportsId = 'baseball') 
	, (select PBActivityTypeId FROM PBActivityType WHERE LookupName = 'Drill')
	,(select PBActivityCategoryId from PBActivityCategory WHERE LookupName = 'Conditioning')
	, GetUTCDate()),
	((select PBTemplateCategoryId FROM PBTemplateCategory WHERE LookupName = 'Sports'), (select SportsId from SportsType where DefSportsId = 'baseball') 
	, (select PBActivityTypeId FROM PBActivityType WHERE LookupName = 'Drill')
	,(select PBActivityCategoryId from PBActivityCategory WHERE LookupName = 'Defense')
	, GetUTCDate()),
	((select PBTemplateCategoryId FROM PBTemplateCategory WHERE LookupName = 'Fitness'), Null
	, (select PBActivityTypeId FROM PBActivityType WHERE LookupName = 'Exercise')
	,(select PBActivityCategoryId from PBActivityCategory WHERE LookupName = 'Aerobic Training')
	, GetUTCDate()),
	((select PBTemplateCategoryId FROM PBTemplateCategory WHERE LookupName = 'Fitness'), Null
	, (select PBActivityTypeId FROM PBActivityType WHERE LookupName = 'Exercise')
	,(select PBActivityCategoryId from PBActivityCategory WHERE LookupName = 'Strength Training')
	, GetUTCDate()),
	((select PBTemplateCategoryId FROM PBTemplateCategory WHERE LookupName = 'Fitness'), Null
	, (select PBActivityTypeId FROM PBActivityType WHERE LookupName = 'Exercise')
	,(select PBActivityCategoryId from PBActivityCategory WHERE LookupName = 'Agility Training')
	, GetUTCDate()),
	((select PBTemplateCategoryId FROM PBTemplateCategory WHERE LookupName = 'Fitness'), Null
	, (select PBActivityTypeId FROM PBActivityType WHERE LookupName = 'Exercise')
	,(select PBActivityCategoryId from PBActivityCategory WHERE LookupName = 'Interval Training')
	, GetUTCDate());
	
	--====== 16-Dec-2015 =========
	--delete from PBActivityCategory where SportsId IS NULL AND pbActivityTypeId <> 2
	
	/*ALTER TABLE PBActivity ADD SportsId INT;
	
	ALTER TABLE PBActivity ADD CONSTRAINT FK_PBActivity_SportsType FOREIGN KEY (SportsId) 
		REFERENCES SportsType(SportsId);*/
	
	-- CHANGES ON 52 LIVE ONLY 'sp.PlayerPublicProfile.get'
	
	
	
