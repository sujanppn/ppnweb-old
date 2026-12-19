
ALTER TABLE PBActivity ADD TotalSets INT, TotalReps INT, Tempo VARCHAR(10), MeasurementTypeId2 INT, MeasurementUnitId2 INT, MeasurementTypeId3 INT, MeasurementUnitId3 INT ;

ALTER TABLE PBActivity ADD CONSTRAINT FK_PBActivity_MeasurementType2 FOREIGN KEY (MeasurementTypeId2)
	REFERENCES MeasurementType (TypeId);
ALTER TABLE PBActivity ADD CONSTRAINT FK_PBActivity_MeasurementUnit2 FOREIGN KEY (MeasurementUnitId2)
	REFERENCES MeasurementUnit (MeasurementId);
ALTER TABLE PBActivity ADD CONSTRAINT FK_PBActivity_MeasurementType3 FOREIGN KEY (MeasurementTypeId3)
	REFERENCES MeasurementType (TypeId);
ALTER TABLE PBActivity ADD CONSTRAINT FK_PBActivity_MeasurementUnit3 FOREIGN KEY (MeasurementTypeId3)
	REFERENCES MeasurementUnit (MeasurementId);
	
	
ALTER TABLE PBTemplateActivity ADD MeasurementTypeId2 INT, MeasurementUnitId2 INT, MeasurementTypeId3 INT, MeasurementUnitId3 INT ;

ALTER TABLE PBTemplateActivity ADD CONSTRAINT FK_PBTemplateActivityy_MeasurementType2 FOREIGN KEY (MeasurementTypeId2)
	REFERENCES MeasurementType (TypeId);
ALTER TABLE PBTemplateActivity ADD CONSTRAINT FK_PBTemplateActivity_MeasurementUnit2 FOREIGN KEY (MeasurementUnitId2)
	REFERENCES MeasurementUnit (MeasurementId);
ALTER TABLE PBTemplateActivity ADD CONSTRAINT FK_PBTemplateActivity_MeasurementType3 FOREIGN KEY (MeasurementTypeId3)
	REFERENCES MeasurementType (TypeId);
ALTER TABLE PBTemplateActivity ADD CONSTRAINT FK_PBTemplateActivity_MeasurementUnit3 FOREIGN KEY (MeasurementTypeId3)
	REFERENCES MeasurementUnit (MeasurementId);
	
--======== 26-JAN-2016 =========
ALTER TABLE PlayerActivitySet ADD MeasuredValue2 NUMERIC(9,2), MeasuredValue3 NUMERIC(9,2);
ALTER TABLE PlayerActivityMeasurement ADD MeasuredValue2 NUMERIC(9,2), MeasuredValue3 NUMERIC(9,2);

--===  27-Jan-2016 ========
ALTER TABLE OrgSeason ADD SeasonYear SMALLINT;

--======= 28-Jan-2016 ==========
-- Seasonwise player
CREATE TABLE SeasonPlayer 
(
	SeasonPlayerId		INT IDENTITY
	,SeasonId			INT
	,PlayerId			INT
	,CreatedBy			INT
	,CreatedDate		DATETIME
	,UpdatedBy			INT
	,UpdatedDate		DATETIME
	,DeletedBy			INT
	,DeletedDate		DATETIME
);
ALTER TABLE SeasonPlayer ADD CONSTRAINT Pk_SeasonPlayer PRIMARY KEY (SeasonPlayerId);
ALTER TABLE SeasonPlayer ADD CONSTRAINT Fk_SeasonPlayer_OrgSeason FOREIGN KEY (SeasonId)
	REFERENCES OrgSeason (SeasonId);
ALTER TABLE SeasonPlayer ADD CONSTRAINT Fk_SeasonPlayer_OrgPlayer FOREIGN KEY (PlayerId)
	REFERENCES OrgPlayer (PlayerId);
ALTER TABLE SeasonPlayer ADD CONSTRAINT Fk_SeasonPlayer_UserInfo1 FOREIGN KEY (CreatedBy)
	REFERENCES UserInfo (UserId);
ALTER TABLE SeasonPlayer ADD CONSTRAINT Fk_SeasonPlayer_UserInfo2 FOREIGN KEY (UpdatedBy)
	REFERENCES UserInfo (UserId);
ALTER TABLE SeasonPlayer ADD CONSTRAINT Fk_SeasonPlayer_UserInfo3 FOREIGN KEY (DeletedBy)
	REFERENCES UserInfo (UserId);

-- Player SeasonWise Eligible Team

CREATE TABLE PlayerSeasonalEligibleTeam
(
	SeasonalEligibleId	INT IDENTITY
	,PlayerId			INT
	,SeasonId			INT
	,EligibleSeasonTeamId	INT
	,CreatedBy			INT
	,CreatedDate		DATETIME
	,UpdatedBy			INT
	,UpdatedDate		DATETIME
	,DeletedBy			INT
	,DeletedDate		DATETIME
);
ALTER TABLE PlayerSeasonalEligibleTeam ADD CONSTRAINT Pk_PlayerSeasonalEligibleTeam PRIMARY KEY (SeasonalEligibleId);
ALTER TABLE PlayerSeasonalEligibleTeam ADD CONSTRAINT Fk_PlayerSeasonalEligibleTeam_OrgSeason FOREIGN KEY (SeasonId)
	REFERENCES OrgSeason (SeasonId);
ALTER TABLE PlayerSeasonalEligibleTeam ADD CONSTRAINT Fk_PlayerSeasonalEligibleTeam_OrgPlayer FOREIGN KEY (PlayerId)
	REFERENCES OrgPlayer (PlayerId);
ALTER TABLE PlayerSeasonalEligibleTeam ADD CONSTRAINT Fk_PlayerSeasonalEligibleTeam_OrgSeasonTeam FOREIGN KEY (EligibleSeasonTeamId)
	REFERENCES OrgSeasonTeam (SeasonTeamId);
ALTER TABLE PlayerSeasonalEligibleTeam ADD CONSTRAINT Fk_PlayerSeasonalEligibleTeam_UserInfo1 FOREIGN KEY (CreatedBy)
	REFERENCES UserInfo (UserId);
ALTER TABLE PlayerSeasonalEligibleTeam ADD CONSTRAINT Fk_PlayerSeasonalEligibleTeam_UserInfo2 FOREIGN KEY (UpdatedBy)
	REFERENCES UserInfo (UserId);
ALTER TABLE PlayerSeasonalEligibleTeam ADD CONSTRAINT Fk_PlayerSeasonalEligibleTeam_UserInfo3 FOREIGN KEY (DeletedBy)
	REFERENCES UserInfo (UserId);
	
ALTER TABLE OrgSeason ADD SeasonState VARCHAR(10); -- 'PAST', 'CURRENT', 'FUTURE'


--=========29-Jan-2016 =========
ALTER TABLE OrgSeason ADD SeasonStartDate DATE, SeasonEndDate DATE, RegisterStartDate DATE, RegisterEndDate DATE;

SET DATEFORMAT mdy;
UPDATE
	OrgSeason
SET
	SeasonStartDate = CAST(SeasonStartMonth AS VARCHAR(2)) + '/' + CAST(SeasonStartDay AS VARChaR(2)) + '/' + '2015'
	,SeasonEndDate = CAST(SeasonEndMonth AS VARCHAR(2)) + '/' + CAST(SeasonEndDay AS VARChaR(2)) + '/' + CASE WHEN SeasonEndMonth < SeasonStartMonth THEN '2016' ELSE '2015' END
	,RegisterStartDate  = CAST(RegisterStartMonth AS VARCHAR(2)) + '/' + CAST(RegisterStartDay AS VARChaR(2)) + '/' + '2015'
	,RegisterEndDate  = CAST(RegisterEndMonth AS VARCHAR(2)) + '/' + CAST(RegisterEndDay AS VARChaR(2)) + '/' + CASE WHEN RegisterEndMonth < RegisterStartMonth THEN '2016' ELSE '2015' END

-- First Check throughly then after fire this script	
-ALTER TABLE OrgSeason DROP COLUMN IsCurrentSeason, SeasonYear, SeasonStartMonth, SeasonStartDay, SeasonEndMonth, SeasonEndDay, RegisterStartMonth
	, RegisterStartDay,RegisterEndMonth, RegisterEndDay;

--====== 01-Feb-2016 ===========
ALTER TABLE OrgSeason ADD SeasonColor VARCHAR(8);

ALTER TABLE UserProfile ADD HighSchoolGraduation SMALLINT;

--======= 03-Feb-2016 ==========
INSERT INTO SeasonPlayer
(SeasonId, PlayerId, CreatedBy, CreatedDate)
select distinct SeasonId, PlayerId ,Null, GetUtcDate()
from  
	OrgSeasonTeamRoster O
INNER JOIN
	OrgSeasonTeam OT
	on o.SeasonTeamId = OT.SeasonTeamId
	
--select * into tmp_season from OrgSeason

select * from Tmp_season

alter table OrgSeason add ref_seasonId INT;
/*
INSERT INTO OrgSeason
(OrganizationId, SeasonName, IsActive, CreatedBy, CreatedDate, SeasonStartDate, SeasonEndDate,RegisterStartDate, RegisterEndDate, ref_SeasonId)
select OrganizationId, SeasonName, IsActive, CreatedBy, GETUTCDATE(), DATEADD(YEAR,1,SeasonStartDate), DATEADD(YEAR,1,SeasonEndDate),DATEADD(YEAR,1,RegisterStartDate)
, DATEADD(YEAR,1,RegisterEndDate), SeasonId
from Tmp_season

Update OST
SET OST.SeasonId = OS.SeasonId
FROM OrgSeasonTeam OST
INNER JOIN
 OrgSeason OS
 ON OST.seasonId = os.ref_seasonId
WHERE
	OST.SeasonYear = 2016
	*/
---================ 04-Feb-2016 ==========

ALTER TABLE OrgSeasonTeam ALTER COLUMN SeasonYear SMALLINT NULL;
Create Index IX_EventMeta_DeletedDate ON EventMeta(DeletedDate)



