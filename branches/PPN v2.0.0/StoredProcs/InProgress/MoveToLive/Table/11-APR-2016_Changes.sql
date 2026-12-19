--======== 11-APR-2016 =========
CREATE VIEW VW_EventInviteesUsers
AS
SELECT EI.EventMetaId, UI.UserId AS UserId, UI.UserName AS UserName
	FROM 
		[dbo].[EventInvitees] EI WITH (NOLOCK)
	INNER JOIN 
		[dbo].[OrgPlayer] OP WITH (NOLOCK)
		ON EI.InviteeCode = OP.PlayerId
	INNER JOIN 
		[dbo].[UserInfo] UI WITH (NOLOCK)
		ON OP.UserId = UI.UserId
	LEFT JOIN 
		VWTerminatedUser VTU
		ON OP.OrganizationId = VTU.OrganizationId
		AND OP.UserId = VTU.UserId
	WHERE EI.InviteeType = 'P'			-- SELECTING ONLY PLAYER
		AND VTU.OrgUserStatusId IS NULL
		AND EI.DeletedDate IS NULL
		AND OP.DeletedDate IS NULL
		AND UI.DeletedDate IS NULL
	UNION
	SELECT EI.EventMetaId, UI.UserId AS UserId, UI.UserName AS UserName
	FROM 
		[dbo].[EventInvitees] EI WITH (NOLOCK)
	INNER JOIN 
		[dbo].[OrganizationCoach] OC WITH (NOLOCK)
		ON EI.InviteeCode = OC.CoachId
	INNER JOIN 
		[dbo].[UserInfo] UI WITH (NOLOCK)
		ON OC.UserId = UI.UserId
	LEFT JOIN
		VWTerminatedUser VTU
		ON OC.OrganizationId = VTU.OrganizationId
		AND OC.UserId = VTU.UserId
	WHERE VTU.OrgUserStatusId IS NULL
		AND EI.InviteeType = 'C'			-- SELECTING ONLY COACH	
		AND EI.DeletedDate IS NULL
		AND OC.DeletedDate IS NULL
		AND UI.DeletedDate IS NULL
	UNION  -- SELECTING ONLY PLAYERS FROM TEAM
	SELECT EI.EventMetaId, UI.UserId AS UserId, UI.UserName AS UserName	
	FROM [dbo].[EventInvitees] EI WITH (NOLOCK)
		INNER JOIN [dbo].[OrgSeasonTeam] ST WITH (NOLOCK)
			ON EI.InviteeCode = ST.SeasonTeamId
		INNER JOIN [dbo].[OrgSeasonTeamRoster] TR WITH (NOLOCK)
			ON ST.SeasonTeamId = TR.SeasonTeamId
		INNER JOIN [dbo].[OrgPlayer] OP WITH (NOLOCK)
			ON TR.PlayerId = OP.PlayerId
		INNER JOIN [dbo].[UserInfo] UI WITH (NOLOCK)
			ON OP.UserId = UI.UserId
		LEFT JOIN
			VWTerminatedUser VTU
			ON OP.OrganizationId = VTU.OrganizationId
			AND OP.UserId = VTU.UserId
		WHERE EI.InviteeType = 'T'
		AND ST.RosterStatus ='A'
		AND VTU.OrgUserStatusId IS NULL
		AND TR.DeletedDate = NULL		
		AND EI.DeletedDate IS NULL
		AND OP.DeletedDate IS NULL
		AND UI.DeletedDate IS NULL
		AND ST.DeletedDate IS NULL
		
--========== List of Event in which survey is not submitted by all users who are in invitee list ===
ALTER VIEW VW_SurveyUnsubmittedEvent
AS
SELECT E.EventMetaId
, CAST([TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (E.EventTimeZone, E.EndDate ) AS DATE) SurveyEndDate
FROM 
	EventMeta E
INNER JOIN
	VW_EventInviteesUsers EI
	ON E.EventMetaId = EI.EventMetaId
LEFT JOIN
	UserSurvey US
	ON EI.EventMetaId = US.EventMetaId
	AND EI.UserId = US.UserId
WHERE
	ISNULL(E.SurveyId,0) <> 0
	AND ISNULL(US.IsSubmitted,0) =0
	--AND CAST(E.EndDate AS DATE) BETWEEN DATEADD(day,-1,CAST(GETUTCDATE() AS DATE)) AND CAST(GETUTCDATE() AS DATE)
GROUP BY 
	E.EventMetaId,E.EndDate, E.EventTimeZone

CREATE TABLE SurveyReminderLog
(
	SurveyReminderLogId INT IDENTITY
	,EventMetaId		BIGINT
	,ReminderType		VARCHAR(10)		-- 'TODAY', 'YESTERDAY', 'WEEK'
	,ReminderDate		DATETIME

)
ALTER TABLE SurveyReminderLog ADD CONSTRAINT PK_SurveyReminderLog PRIMARY KEY (SurveyReminderLogId);
ALTER TABLE SurveyReminderLog ADD CONSTRAINT FK_SurveyReminderLog_EventMeta FOREIGN KEY (EventMetaId)
	REFERENCES EventMeta(EventMetaId);
	
	
--=========== 12-Apr-20016 ============
ALTER TABLE BodyParts ADD LookupName VARCHAR(40);

UPDATE BodyParts
set LookupName = lower(BodypartName)

UPDATE BodyParts
set LookupName = replace(LookupName,' ','');


ALTER TABLE PBTemplateActivity ADD AccuracyMEasureTypeId INT;

ALTER TABLE PBTemplateActivity ADD CONSTRAINT FK_PBTemplateActivity_AccuracyMEasureType FOREIGN KEY (AccuracyMEasureTypeId)
	REFERENCES AccuracyMEasureType(AccuracyMEasureTypeId);

--===== 14-Apr-2016 ===============

INSERT INTO MeasurementType
(MeasurementName, ShortName, DisplayOrder, IsActive, LookUpName)
VALUES
('Numeric','Num',1,1,'numeric');

INSERT INTO MeasurementUnit
(UnitName, ShortName, DisplayOrder, IsActive, CreatedDate, LookUpName)
VALUES
('Numeric','Num', 1, 1, GETUTCDATE(), 'numeric');

--========== 15-Apr-2016 =============

CREATE TABLE BodyPainType
(
	BodyPainTypeId	INT IDENTITY
	,BodyPainTypeName		VARCHAR(30)
	,LookupName			VARCHAR(30)
	,IsActive			BIT
	,CreatedDate		DATETIME
	,UpdatedDate		DATETIME
	,DeletedDate		DATETIME
);
ALTER TABLE BodyPainType ADD CONSTRAINT PK_BodyPainType PRIMARY KEY (BodyPainTypeId);

ALTER TABLE UserSurveyAnsBodyparts ADD Severity INT;

ALTER TABLE UserSurveyAnsBodyparts ADD BodyPainTypeId INT;

ALTER TABLE UserSurveyAnsBodyparts ADD CONSTRAINT FK_UserSurveyAnsBodyparts_BodyPainType FOREIGN KEY (BodyPainTypeId)
	REFERENCES BodyPainType(BodyPainTypeId)
	

INSERT INTO BodyPainType
(BodyPainTypeName, LookupName, IsActive, CreatedDate)
VALUES
('Tightness', 'tightness', 1, GETUTCDATE()),
('Soreness', 'soreness', 1, GETUTCDATE()),
('Pain', 'pain', 1, GETUTCDATE());



INSERT INTO Position
(PositionName, ShortName, SportsId, PositionColor, PositionIcon, DisplayOrder, PositionNumber, IsActive, CreatedDate)
VALUES
('Goal Tender', 'GT', (Select SportsId FROM SportsType where defSportsId = 'hockey'), NULL, NULL, 1, NULL, 1, GETUTCDATE()),
('Right Defense', 'RD', (Select SportsId FROM SportsType where defSportsId = 'hockey'), NULL, NULL, 2, NULL, 1, GETUTCDATE()),
('Left Defense', 'LD', (Select SportsId FROM SportsType where defSportsId = 'hockey'), NULL, NULL, 3, NULL, 1, GETUTCDATE()),
('Right Wing', 'RW', (Select SportsId FROM SportsType where defSportsId = 'hockey'), NULL, NULL, 4, NULL, 1, GETUTCDATE()),
('Left Wing', 'LW', (Select SportsId FROM SportsType where defSportsId = 'hockey'), NULL, NULL, 5, NULL, 1, GETUTCDATE()),
('Center', 'CEN', (Select SportsId FROM SportsType where defSportsId = 'hockey'), NULL, NULL, 6, NULL, 1, GETUTCDATE());

---============== 18-Apr-2016 ===========
INSERT INTO TeamSkillLevel
(SportsId,	 TeamSkillName, DisplayOrder, ShortName, IsActive, CreatedDate)
VALUES
(NULL, 'A', 1,'A', 1, GETUTCDATE()),
(NULL, 'AA', 1,'AA', 1, GETUTCDATE()),
(NULL, 'AAA', 1,'AAA', 1, GETUTCDATE()),
(NULL, 'B', 1,'B', 1, GETUTCDATE()),
(NULL, 'C', 1,'C', 1, GETUTCDATE())



UPDATE Position
SET 
	PositionName = 'Goal Tender'
WHERE PositionName = 'GoalTender';

UPDATE Position
SET 
	PositionName = 'Right Defense'
WHERE PositionName = 'RightDefense';

UPDATE Position
SET 
	PositionName = 'Left Defense'
WHERE PositionName = 'LeftDefense';

UPDATE Position
SET 
	PositionName = 'Right Wing'
WHERE PositionName = 'RightWing';

UPDATE Position
SET 
	PositionName = 'Left Wing'
WHERE PositionName = 'LeftWing';

--===========
ALTER TABLE PPNEdition ADD LookupName VARCHAR(30);


UPDATE PPNEdition
SET
	LookupName = 'playerfree'
WHERE EditionName = 'The Free'
AND EditionCategoryId = 1

UPDATE PPNEdition
SET
	LookupName = 'playerGold'
WHERE EditionName = 'The Gold'
AND EditionCategoryId = 1

UPDATE PPNEdition
SET
	LookupName = 'playerBest'
WHERE EditionName = 'The Best'
AND EditionCategoryId = 1

UPDATE PPNEdition
SET
	LookupName = 'playerAwesome'
WHERE EditionName = 'The Awesome'
AND EditionCategoryId = 1



UPDATE PPNEdition
SET
	LookupName = 'Coachfree'
WHERE EditionName = 'The Free'
AND EditionCategoryId = 2

UPDATE PPNEdition
SET
	LookupName = 'CoachGold'
WHERE EditionName = 'The Gold'
AND EditionCategoryId = 2

UPDATE PPNEdition
SET
	LookupName = 'CoachBest'
WHERE EditionName = 'The Best'
AND EditionCategoryId = 2

UPDATE PPNEdition
SET
	LookupName = 'CoachAwesome'
WHERE EditionName = 'The Awesome'
AND EditionCategoryId = 2


--=============== 19-Apr-2016 ==============

INSERT INTO MeasurementMap
(MeasurementTypeId, MeasurementUnitId, IsActive, CreatedDate)
Values
((select TypeId FROM MeasurementType where LookUpName = 'numeric'), (SELECT MeasurementId FROM MeasurementUnit where LookUpName = 'numeric'), 1, GETUTCDATE());


  INSERT INTO bodyParts
  (BodyPartName, LookupName, CreatedDate)
  VALUES
  ('Top','top', GETUTCDATE()),
  ('Eyes','eyes', GETUTCDATE()),
  ('Ears','ears', GETUTCDATE()),
  ('Nose','nose', GETUTCDATE()),
  ('Teeth','teeth', GETUTCDATE()),
  ('Jaw','jaw', GETUTCDATE()),
  ('Shoulder','shoulder', GETUTCDATE()),
  ('Elbow','elbow', GETUTCDATE()),
  ('Forearm','forearm', GETUTCDATE()),
  ('Wrist','wrist', GETUTCDATE()),
  ('Fingers','finger', GETUTCDATE()),
  ('Ribs','ribs', GETUTCDATE()),
  ('Upper back','upperback', GETUTCDATE()),
  ('Lower back','lowerback', GETUTCDATE()),
   ('Gluteus','gluteus', GETUTCDATE()),
  ('Quads','quads', GETUTCDATE()),
  ('Adductors','adductor', GETUTCDATE()),
  ('Knee','knee', GETUTCDATE()),
  ('Calf','calf', GETUTCDATE()),
  ('Ankle','ankle', GETUTCDATE()),
  ('Foot','foot', GETUTCDATE()),
  ('Toes','toes', GETUTCDATE());

 --============= 20-Apr-2016 ===================
ALTER TABLE OrgSeasonTeam ADD DefaultFormation VARCHAR(50);

Insert into BodyParts (BodyPartName, CreatedDate, LookupName)
Values
	('Abdominal', GETUTCDATE(), 'abdominal'),
	('Shin', GETUTCDATE(), 'shin'),
	('Ankle', GETUTCDATE(), 'ankle')

UPDATE BodyParts SET BodyPartName = 'Left Bicep', LookupName='leftbicep' Where LookupName = 'biceps'
UPDATE BodyParts SET BodyPartName = 'Left Hamstring', LookupName='lefthamstring' Where LookupName = 'hamstrings'

Insert into BodyParts (BodyPartName, CreatedDate, LookupName)
Values
	('Right Bicep', GETUTCDATE(), 'rightbicep'),
	('Right Hamstring', GETUTCDATE(), 'righthamstring')
	

Update BodyParts Set BodyPartName = 'Left Ankle', LookupName = 'leftankle' Where LookupName = 'leftankle(front)'
Update BodyParts Set BodyPartName = 'Right Ankle', LookupName = 'rightankle' Where LookupName = 'rightankle(front)'

UPDATE BodyParts SET BodyPartName = 'Left Shin', LookupName='leftshin' Where LookupName = 'shin'

Insert into BodyParts (BodyPartName, CreatedDate, LookupName)
Values
	('Right Shin', GETUTCDATE(), 'rightshin')

update Survey set SurveyName='Feedback Survey'  where SurveyCode='feedbak2016'
update Position set PositionName='Goalie' where PositionId=18
insert into Uniforms values(4,'Skate','HockeySkate','number','hockeyskate',1,GETUTCDATE(),null,null)

Insert Into CoachSpeciality ( Speciality, IsActive, SportsId)
Values
	('Skating',1,(Select SportsId from SportsType Where DefSportsId = 'hockey')),
	('Goalie',1,(Select SportsId from SportsType Where DefSportsId = 'hockey')),
	('Defense',1,(Select SportsId from SportsType Where DefSportsId = 'hockey')),
	('Shooting',1,(Select SportsId from SportsType Where DefSportsId = 'hockey')),
	('Special Teams',1,(Select SportsId from SportsType Where DefSportsId = 'hockey')),
	('Scout',1, NULL)
	
 --================= 21-APR-2016 ===============
 
INSERT INTO PBActivityTypeCategory
(PBTemplateCategoryId, SportsId, PBActivityTypeId, PBActivityCategoryId, CreatedDate)
VALUES
((SELECT PBTemplateCategoryId FROM PBTemplateCategory where LookupName = 'sports'), NULL
,(SELECT PBActivityTypeId FROM PBActivityType WHERE  LookupName = 'Exercise')
,(SELECT PBActivityCategoryId FROM PBActivityCategory WHERE  LookupName = 'Aerobic Training'), GETUTCDATE()),
((SELECT PBTemplateCategoryId FROM PBTemplateCategory where LookupName = 'sports'), NULL
,(SELECT PBActivityTypeId FROM PBActivityType WHERE  LookupName = 'Exercise')
,(SELECT PBActivityCategoryId FROM PBActivityCategory WHERE  LookupName = 'Strength Training'), GETUTCDATE()),
((SELECT PBTemplateCategoryId FROM PBTemplateCategory where LookupName = 'sports'), NULL
,(SELECT PBActivityTypeId FROM PBActivityType WHERE  LookupName = 'Exercise')
,(SELECT PBActivityCategoryId FROM PBActivityCategory WHERE  LookupName = 'Agility Training'), GETUTCDATE()),
((SELECT PBTemplateCategoryId FROM PBTemplateCategory where LookupName = 'sports'), NULL
,(SELECT PBActivityTypeId FROM PBActivityType WHERE  LookupName = 'Exercise')
,(SELECT PBActivityCategoryId FROM PBActivityCategory WHERE  LookupName = 'Interval Training'), GETUTCDATE()),
((SELECT PBTemplateCategoryId FROM PBTemplateCategory where LookupName = 'sports'), NULL
,(SELECT PBActivityTypeId FROM PBActivityType WHERE  LookupName = 'Exercise')
,(SELECT PBActivityCategoryId FROM PBActivityCategory WHERE  LookupName = 'flexibility'), GETUTCDATE()),
((SELECT PBTemplateCategoryId FROM PBTemplateCategory where LookupName = 'sports'), NULL
,(SELECT PBActivityTypeId FROM PBActivityType WHERE  LookupName = 'Exercise')
,(SELECT PBActivityCategoryId FROM PBActivityCategory WHERE  LookupName = 'Continuous training'), GETUTCDATE()),
((SELECT PBTemplateCategoryId FROM PBTemplateCategory where LookupName = 'sports'), NULL
,(SELECT PBActivityTypeId FROM PBActivityType WHERE  LookupName = 'Exercise')
,(SELECT PBActivityCategoryId FROM PBActivityCategory WHERE  LookupName = 'balance'), GETUTCDATE())

--================ 22-Apr-2016 =============
UPDATE BodyParts
SET DeletedDate = GETUTCDATE()
WHERE
	LookupName IN ('abscore','back','glutes','calves','lowerabs','upperabs','upperchest','midchest','totalbody','forearms','abs','torso','arms');
	
UPDATE BodyParts
SET DeletedDate = GETUTCDATE()
WHERE
	LookupName IN ('shoulder','quads')
	
	
--=========== BY DeepShikha ============== BEGIN
Update BodyParts set BodyPartName ='Left Chest', LookupName='leftchest'    Where LookupName = 'chest'
Update BodyParts set BodyPartName ='Left Shoulders', LookupName='leftshoulders'    Where LookupName='shoulders'
Update BodyParts set BodyPartName ='Left Lats', LookupName='leftlats'    Where LookupName='lats'
Update BodyParts set BodyPartName ='Left Quadracepts', LookupName='leftquadracepts'    Where LookupName='quadracepts'
Update BodyParts set BodyPartName ='Left Triceps', LookupName='lefttriceps'    Where LookupName='triceps'

Update BodyParts set BodyPartName ='Left Trapezius', LookupName='lefttrapezius'    Where LookupName='tapezius'
Update BodyParts set BodyPartName ='Left Oblique', LookupName='leftoblique'    Where LookupName='oblique'
Update BodyParts set BodyPartName ='Left Hips Thighs', LookupName='lefthipsthighs'    Where LookupName='hipsthighs'
Update BodyParts set BodyPartName ='Left Groin', LookupName='leftgroin'    Where LookupName='groin'

Update BodyParts set BodyPartName ='Left Ankle (front)', LookupName='leftankle(front)'    Where LookupName='ankle'
Update BodyParts set BodyPartName ='Left Eyes', LookupName='lefteyes'    Where LookupName='eyes'
Update BodyParts set BodyPartName ='Left Ears', LookupName='leftears'    Where LookupName='ears'
Update BodyParts set BodyPartName ='Left Elbow', LookupName='leftelbow'    Where LookupName='elbow'
Update BodyParts set BodyPartName ='Left Forearm', LookupName='leftforearm'    Where LookupName='forearm'
Update BodyParts set BodyPartName ='Left Wrist', LookupName='leftwrist'    Where LookupName='wrist'
Update BodyParts set BodyPartName ='Left Fingers', LookupName='leftfinger'    Where LookupName='finger'
Update BodyParts set BodyPartName ='Left Gluteus', LookupName='leftgluteus'    Where LookupName='gluteus'
Update BodyParts set BodyPartName ='Left Adductors', LookupName='leftadductor'    Where LookupName='adductor'
Update BodyParts set BodyPartName ='Left Knee', LookupName='leftknee'    Where LookupName='knee'
Update BodyParts set BodyPartName ='Left Calf', LookupName='leftcalf'    Where LookupName='calf'
Update BodyParts set BodyPartName ='Left Foot', LookupName='leftfoot'    Where LookupName='foot'
Update BodyParts set BodyPartName ='Left Toes', LookupName='lefttoes'    Where LookupName='toes'

--Insert Into BodyParts(BodyPartName, LookupName) Values ('Right Chest','rightchest')
--Insert Into BodyParts(BodyPartName, LookupName) Values ('Right Shoulders','rightshoulders')
--Insert Into BodyParts(BodyPartName, LookupName) Values ('Right Lats','rightlats')
--Insert Into BodyParts(BodyPartName, LookupName) Values ('Right Quadracepts','rightquadracepts')
--Insert Into BodyParts(BodyPartName, LookupName) Values ('Right Triceps','righttriceps')
--Insert Into BodyParts(BodyPartName, LookupName) Values ('Right Trapezius','righttrapezius')
--Insert Into BodyParts(BodyPartName, LookupName) Values ('Right Oblique','rightoblique')
--Insert Into BodyParts(BodyPartName, LookupName) Values ('Right Hips Thighs','righthipsthighs')
--Insert Into BodyParts(BodyPartName, LookupName) Values ('Right Groin','rightgroin')
--Insert Into BodyParts(BodyPartName, LookupName) Values ('Right Ankle (front)','rightankle(front)')
--Insert Into BodyParts(BodyPartName, LookupName) Values ('Right Eyes','righteyes')
--Insert Into BodyParts(BodyPartName, LookupName) Values ('Right Ears','rightears')
--Insert Into BodyParts(BodyPartName, LookupName) Values ('Right Elbow','rightelbow')
--Insert Into BodyParts(BodyPartName, LookupName) Values ('Right Forearm','rightforearm')
--Insert Into BodyParts(BodyPartName, LookupName) Values ('Right Wrist','rightwrist')
--Insert Into BodyParts(BodyPartName, LookupName) Values ('Right Fingers','rightfinger')
--Insert Into BodyParts(BodyPartName, LookupName) Values ('Right Gluteus','rightgluteus')
--Insert Into BodyParts(BodyPartName, LookupName) Values ('Right Adductors','rightadductor')
--Insert Into BodyParts(BodyPartName, LookupName) Values ('Right Knee','rightknee')
--Insert Into BodyParts(BodyPartName, LookupName) Values ('Right Calf','rightcalf')
--Insert Into BodyParts(BodyPartName, LookupName) Values ('Right Foot','rightfoot')
--Insert Into BodyParts(BodyPartName, LookupName) Values ('Right Toes','righttoes')

Update Bodyparts Set CreatedDate =GETUTCDATE()  where CreatedDate is null

--========== By DeepShikah ============= END ===========

--====== Bodyparts update ============
UPDATE	BodyParts
SET
	BodyPartName = replace (BodyPartName,'Quadracepts','Quadriceps')
	,LookupName = replace (LookupName,'quadracepts','quadriceps')
WHERE
	BodyPartName LIKE '%Quadracepts%'
	
Update BodyParts
set DeletedDate = GETUTCDATE()
where LookupName like '%foot%'

Update BodyParts
set DeletedDate = GETUTCDATE()
where LookupName like '%achilles(back)%'

Update BodyParts
set DeletedDate = GETUTCDATE()
where LookupName like '%tapezius%' -- 'trapezius'

--=========
INSERT INTO ActivityGroup
(SportsId, ProgramTypeCode, ActivityGroupName, CreatedDate)
VALUES
(NULL, NULL, 'Biometric', GETUTCDATE()),
(NULL, NULL, 'Other', GETUTCDATE());


INSERT INTO BodyParts
(BodyPartName, LookupName, CreatedDate)
VALUES
('Left Outer Back', 'leftouterback', getutcdate()),
('Right Outer Back', 'rightouterback', getutcdate());

	
INSERT INTO SportsDominantPlace
(SportsId, DominantPlaceName, ShortName, IsActive, CreatedDate)
Values
((Select SportsId FROM SportsType where DefSportsId = 'hockey'), 'Shoots', 'shoots',1, GETUTCDATE()),
((Select SportsId FROM SportsType where DefSportsId = 'hockey'), 'Catches', 'catches',1, GETUTCDATE());

--======= deepshikha === begin
--added column in ParentActivityId
Alter Table PbActivity 
Add ParentActivityId Int

--added ForeignKeyConstraint
Alter Table PbActivity
Add Constraint FK_PBActivity_PBActivity  Foreign Key(ParentActivityId) References PbActivity(PBActivityId)

Select * From PBActivity

Select *  From PBTemplateCategory
Select * From PBActivityType

--PBTemplateCategory
Insert Into PBTemplateCategory(PBTemplateCategoryName, LookupName, DisplayOrder, IsActive, CreatedDate) 
Values ('Biometric','biometric',1,1,GETUTCDATE())

--PBActivityType
Insert Into PBActivityType(LookupName,ActivityTypeName,DisplayOrder,IsActive,CreatedDate)
values ('biometric','Biometric',1,1,GETUTCDATE())

Select * From PBActivityCategory 

--PBActivityCategory
Begin
Declare @PbActivityTypeID Int

Set @PbActivityTypeID = (Select PBActivityTypeId From PBActivityType where LookupName = 'biometric') 

Insert Into PBActivityCategory (PBActivityTypeId, LookupName, ActivityCategoryName, DisplayOrder, IsActive, CreatedDate)
Values (@PbActivityTypeID, 'biometric', 'Biometric',1,1,GETUTCDATE())

End
select * from BioCategory

Select *  From PBActivity

--PBActivity
Begin

Declare @PbActivityTypeID Int
Set @PbActivityTypeID = (Select PBActivityTypeId From PBActivityType where LookupName = 'biometric') 

Declare @PBActivityCategoryId Int
Set @PBActivityCategoryId = (Select PBActivityCategoryId From PBActivityCategory where LookupName = 'biometric') 

Declare @PBTemplateCategoryId Int
Set @PBTemplateCategoryId = (Select PBTemplateCategoryId From PBTemplateCategory where LookupName = 'biometric') 

Insert Into PBActivity(ActivityName,PBActivityTypeId,PBActivityCategoryId,PBTemplateCategoryId,SecurityType) Values('Body Weight',@PbActivityTypeID,@PBActivityCategoryId,@PBTemplateCategoryId,'SY')
Insert Into PBActivity(ActivityName,PBActivityTypeId,PBActivityCategoryId,PBTemplateCategoryId,SecurityType) Values('Blood Pressure',@PbActivityTypeID,@PBActivityCategoryId,@PBTemplateCategoryId,'SY')
Insert Into PBActivity(ActivityName,PBActivityTypeId,PBActivityCategoryId,PBTemplateCategoryId,SecurityType) Values('Body Fat Percentage',@PbActivityTypeID,@PBActivityCategoryId,@PBTemplateCategoryId,'SY')
Insert Into PBActivity(ActivityName,PBActivityTypeId,PBActivityCategoryId,PBTemplateCategoryId,SecurityType) Values('Height',@PbActivityTypeID,@PBActivityCategoryId,@PBTemplateCategoryId,'SY')
Insert Into PBActivity(ActivityName,PBActivityTypeId,PBActivityCategoryId,PBTemplateCategoryId,SecurityType) Values('Heart Rate',@PbActivityTypeID,@PBActivityCategoryId,@PBTemplateCategoryId,'SY')


End
--======= deepshikha === end


INSERT INTO PBActivityTypeCategory
(PBTemplateCategoryId, SportsId, PBActivityTypeId, PBActivityCategoryId, CreatedDate)
VAlues
((Select PBTemplateCategoryId FROM PBTemplateCategory where LookupName = 'biometric'), null,
	(Select PBActivityTypeId FROM PBActivityType where LookupName = 'biometric'),
	(Select PBActivityCategoryId FROM PBActivityCategory where LookupName = 'biometric'), GETUTCDATE());
