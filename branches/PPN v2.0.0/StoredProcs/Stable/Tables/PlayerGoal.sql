--=========== Goal Measurement === FOR PLAYER ONLY======

CREATE TABLE GOPlayerGoal
(
	PlayerGoalId	INT IDENTITY
	,UserId			INT NOT NULL
	,GoalName		VARCHAR(300)
	,PBTemplateCategoryId 	INT
	,PBActivityId			INT	NOT NULL
	,InitialMeasurement		NUMERIC(10,2)
	,TargetMeasurement		NUMERIC(10,2)
	,MeasurementTypeId		INT
	,MeasurementUnitId		INT
	,StartDate			DATETIME
	,TargetDate			DATETIME
	,CreatedBy			INT
	,CreatedDate		DATETIME
	,UpdatedBy			INT
	,UPdatedDate		DATETIME
	,DeletedBy			INT
	,DeletedDate		DATETIME
);
ALTER TABLE GOPlayerGoal ADD CONSTRAINT Pk_GOPlayerGoal PRIMARY KEY (PlayerGoalId);
ALTER TABLE GOPlayerGoal ADD CONSTRAINT Fk_GOPlayerGoal_UserInfo0 FOREIGN KEY (UserId)
	REFERENCES UserInfo(UserId);
ALTER TABLE GOPlayerGoal ADD CONSTRAINT Fk_GOPlayerGoal_PBTemplateCategory FOREIGN KEY (PBTemplateCategoryId)
	REFERENCES PBTemplateCategory(PBTemplateCategoryId);
ALTER TABLE GOPlayerGoal ADD CONSTRAINT Fk_GOPlayerGoal_PBActivity FOREIGN KEY (PBActivityId)
	REFERENCES PBActivity(PBActivityId);
ALTER TABLE GOPlayerGoal ADD CONSTRAINT Fk_GOPlayerGoal_MeasurementType FOREIGN KEY (MeasurementTypeId)
	REFERENCES MeasurementType(TypeId);
ALTER TABLE GOPlayerGoal ADD CONSTRAINT Fk_GOPlayerGoal_MeasurementUnit FOREIGN KEY (MeasurementUnitId)
	REFERENCES MeasurementUnit(MeasurementId);
ALTER TABLE GOPlayerGoal ADD CONSTRAINT Fk_GOPlayerGoal_UserInfo1 FOREIGN KEY (CreatedBy)
	REFERENCES UserInfo(UserId);
ALTER TABLE GOPlayerGoal ADD CONSTRAINT Fk_GOPlayerGoal_UserInfo2 FOREIGN KEY (UpdatedBy)
	REFERENCES UserInfo(UserId);
ALTER TABLE GOPlayerGoal ADD CONSTRAINT Fk_GOPlayerGoal_UserInfo3 FOREIGN KEY (DeletedBy)
	REFERENCES UserInfo(UserId);
	
--========= Day by day measurement of the player goal 
CREATE TABLE GOPlayerGoalMeasurement
(
	PlayerGoalMeasurementId	INT IDENTITY
	,PlayerGoalId	INT NOT NULL
	,MeasuredDate	DATETIME
	,MeasuredValue	NUMERIC(10,2)
	--,MeasurementTypeId	INT
	--,MeasurementUnitId	INT
	,CreatedBy			INT
	,CreatedDate		DATETIME
	,UpdatedBy			INT
	,UPdatedDate		DATETIME
	,DeletedBy			INT
	,DeletedDate		DATETIME
);
ALTER TABLE GOPlayerGoalMeasurement ADD CONSTRAINT Pk_GOPlayerGoalMeasurement PRIMARY KEY (PlayerGoalMeasurementId);
ALTER TABLE GOPlayerGoalMeasurement ADD CONSTRAINT Fk_GOPlayerGoalMeasurement_GOPlayerGoal FOREIGN KEY (PlayerGoalId)
	REFERENCES GOPlayerGoal(PlayerGoalId);
ALTER TABLE GOPlayerGoalMeasurement ADD CONSTRAINT Fk_GOPlayerGoalMeasurement_UserInfo1 FOREIGN KEY (CreatedBy)
	REFERENCES UserInfo(UserId);
ALTER TABLE GOPlayerGoalMeasurement ADD CONSTRAINT Fk_GOPlayerGoalMeasurement_UserInfo2 FOREIGN KEY (UpdatedBy)
	REFERENCES UserInfo(UserId);
ALTER TABLE GOPlayerGoalMeasurement ADD CONSTRAINT Fk_GOPlayerGoalMeasurement_UserInfo3 FOREIGN KEY (DeletedBy)
	REFERENCES UserInfo(UserId);

