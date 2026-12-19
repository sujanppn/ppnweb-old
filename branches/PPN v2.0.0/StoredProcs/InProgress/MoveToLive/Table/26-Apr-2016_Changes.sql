
--============= 27-Apr-2016 ===============
INSERT INTO PBTemplateCategoryActivityType
(PBTemplateCategoryId, PBActivityTypeId, CreatedDate)
VALUES
((SELECT PBTemplateCategoryId FROM PBTemplateCategory WHERE LookupName = 'biometric'), (SELECT PBActivityTypeId FROM PBActivityType WHERE LookupName = 'biometric'), getutcdate());


ALTER TABLE PBTemplateCategory ADD ForActivityBuilder BIT;

UPDATE PBTemplateCategory
SET ForActivityBuilder = 1
where
	LookupName <> 'biometric';

UPDATE PBTemplateCategory
SET ForActivityBuilder = 0
where
	LookupName = 'biometric';
	

--===============
Select * From PBActivityCategory;
Declare @PbActivityTypeID Int

Set @PbActivityTypeID = (Select PBActivityTypeId From PBActivityType where LookupName = 'biometric') 

Insert Into PBActivityCategory (PBActivityTypeId, LookupName, ActivityCategoryName, DisplayOrder, IsActive, CreatedDate)
Values (@PbActivityTypeID, 'bodyweight', 'Body Weight',1,1,GETUTCDATE())

Insert Into PBActivityCategory (PBActivityTypeId, LookupName, ActivityCategoryName, DisplayOrder, IsActive, CreatedDate)
Values (@PbActivityTypeID, 'bloodpressure', 'Blood Pressure',1,1,GETUTCDATE())

Insert Into PBActivityCategory (PBActivityTypeId, LookupName, ActivityCategoryName, DisplayOrder, IsActive, CreatedDate)
Values (@PbActivityTypeID, 'bodyfatpercentage', 'Body Fat Percentage',1,1,GETUTCDATE())

Insert Into PBActivityCategory (PBActivityTypeId, LookupName, ActivityCategoryName, DisplayOrder, IsActive, CreatedDate)
Values (@PbActivityTypeID, 'height', 'Height',1,1,GETUTCDATE())

Insert Into PBActivityCategory (PBActivityTypeId, LookupName, ActivityCategoryName, DisplayOrder, IsActive, CreatedDate)
Values (@PbActivityTypeID, 'heartrate', 'Heart Rate',1,1,GETUTCDATE())

select * from PBActivityTypeCategory



--Declare @PbActivityTypeID Int
--Set @PbActivityTypeID = (Select PBActivityTypeId From PBActivityType where LookupName = 'biometric') 

Declare @PBTemplateCategoryId Int
Set @PBTemplateCategoryId = (Select PBTemplateCategoryId From PBTemplateCategory where LookupName = 'biometric') 

Declare @pbacid1 int, @pbacid2 int,@pbacid3 int,@pbacid4 int,@pbacid5 int
set @pbacid1=(select PBActivityCategoryId from PBActivityCategory where LookupName = 'bodyweight')
set @pbacid2=(select PBActivityCategoryId from PBActivityCategory where LookupName = 'bloodpressure')
set @pbacid3=(select PBActivityCategoryId from PBActivityCategory where LookupName = 'bodyfatpercentage')
set @pbacid4=(select PBActivityCategoryId from PBActivityCategory where LookupName = 'height')
set @pbacid5=(select PBActivityCategoryId from PBActivityCategory where LookupName = 'heartrate')



Insert Into PBActivityTypeCategory(PBTemplateCategoryId, PBActivityTypeId, PBActivityCategoryId, CreatedDate)
values (@PBTemplateCategoryId, @PbActivityTypeID,@pbacid1 ,GETUTCDATE())


Insert Into PBActivityTypeCategory(PBTemplateCategoryId, PBActivityTypeId, PBActivityCategoryId, CreatedDate)
values (@PBTemplateCategoryId, @PbActivityTypeID,@pbacid2,GETUTCDATE())

Insert Into PBActivityTypeCategory(PBTemplateCategoryId, PBActivityTypeId, PBActivityCategoryId, CreatedDate)
values (@PBTemplateCategoryId, @PbActivityTypeID,@pbacid3 ,GETUTCDATE())

Insert Into PBActivityTypeCategory(PBTemplateCategoryId, PBActivityTypeId, PBActivityCategoryId, CreatedDate)
values (@PBTemplateCategoryId, @PbActivityTypeID,@pbacid4 ,GETUTCDATE())

Insert Into PBActivityTypeCategory(PBTemplateCategoryId, PBActivityTypeId, PBActivityCategoryId, CreatedDate)
values (@PBTemplateCategoryId, @PbActivityTypeID, @pbacid5,GETUTCDATE())



Select * From PBActivity order by 1 desc

--update PbActivity
Update PBActivity Set 
PBActivityCategoryId = @pbacid1
Where ActivityName = 'Body Weight'

Update PBActivity Set 
PBActivityCategoryId = @pbacid2
Where ActivityName = 'Blood Pressure'

Update PBActivity Set 
PBActivityCategoryId = @pbacid3
Where ActivityName = 'Body Fat Percentage'

Update PBActivity Set 
PBActivityCategoryId = @pbacid4
Where ActivityName = 'Height'

Update PBActivity Set 
PBActivityCategoryId = @pbacid5
Where ActivityName = 'Heart Rate'

--========================

ALTER TABLE ActivityGroup ADD PBTemplateCategoryId INT;

ALTER TABLE ActivityGroup ADD CONSTRAINT FK_ActivityGroup_PBTemplateCategory FOREIGN KEY (PBTemplateCategoryId)
	REFERENCES PBTemplateCategory(PBTemplateCategoryId);
	
UPDATE ActivityGroup
SET
	PBTemplateCategoryId = (select PbTemplateCategoryid from PBTemplateCategory where LookupName = 'sports')
where SportsId IS NOT NULL

INSERT INTO ActivityGroup
(SportsId, ProgramTypeCode, ActivityGroupName, PBTemplateCategoryId, CreatedDate)
VALUES
((select SportsId FROM SportsType WHERE DefSportsId = 'soccer'), NULL, 'Biometric',(select PbTemplateCategoryid from PBTemplateCategory where LookupName = 'sports'),getutcdate()),
((select SportsId FROM SportsType WHERE DefSportsId = 'soccer'), NULL, 'Other',(select PbTemplateCategoryid from PBTemplateCategory where LookupName = 'sports'),getutcdate()),
((select SportsId FROM SportsType WHERE DefSportsId = 'baseball'), NULL, 'Biometric',(select PbTemplateCategoryid from PBTemplateCategory where LookupName = 'sports'),getutcdate()),
((select SportsId FROM SportsType WHERE DefSportsId = 'baseball'), NULL, 'Other',(select PbTemplateCategoryid from PBTemplateCategory where LookupName = 'sports'),getutcdate());


--============= 28-Apr-2016 ================

create table EventTournament
(
	EventMetaId			BIGINT NOT NULL
	,TournamentURL		VARCHAR(500)
	,CreatedDate		DATETIME
	,UpdatedDate		DATETIME
	,DeletedDate		DATETIME
);
ALTER TABLE EventTournament ADD CONSTRAINT PK_EventTournament	PRIMARY KEY (EventMetaId);
ALTER TABLE EventTournament ADD CONSTRAINT PK_EventTournament_EventMeta FOREIGN KEY (EventMetaId)
	REFERENCES EventMeta (EventMetaId);

--====== DeepShikha ===============
-- set Template Category for fitness
Update ActivityGroup 
Set PBTemplateCategoryId = (SELECT PBTemplateCategoryId FROM PBTemplateCategory where LookupName = 'fitness')
Where SportsId is null


----activity group for Hockey
Insert Into ActivityGroup (SportsId, ActivityGroupName, CreatedDate, PbTemplateCategoryId) Values((select SportsId from SportsType where SportsName = 'Hockey'),'Stretching',GETUTCDATE(),(SELECT PBTemplateCategoryId FROM PBTemplateCategory where LookUpName = 'sports'))
Insert Into ActivityGroup (SportsId, ActivityGroupName, CreatedDate, PbTemplateCategoryId) Values((select SportsId from SportsType where SportsName = 'Hockey'),'Backchecking',GETUTCDATE(),(SELECT PBTemplateCategoryId FROM PBTemplateCategory where LookUpName = 'sports'))
Insert Into ActivityGroup (SportsId, ActivityGroupName, CreatedDate, PbTemplateCategoryId) Values((select SportsId from SportsType where SportsName = 'Hockey'),'Competitive',GETUTCDATE(),(SELECT PBTemplateCategoryId FROM PBTemplateCategory where LookUpName = 'sports'))
Insert Into ActivityGroup (SportsId, ActivityGroupName, CreatedDate, PbTemplateCategoryId) Values((select SportsId from SportsType where SportsName = 'Hockey'),'Goalie',GETUTCDATE(),(SELECT PBTemplateCategoryId FROM PBTemplateCategory where LookUpName = 'sports'))
Insert Into ActivityGroup (SportsId, ActivityGroupName, CreatedDate, PbTemplateCategoryId) Values((select SportsId from SportsType where SportsName = 'Hockey'),'Passing',GETUTCDATE(),(SELECT PBTemplateCategoryId FROM PBTemplateCategory where LookUpName = 'sports'))
Insert Into ActivityGroup (SportsId, ActivityGroupName, CreatedDate, PbTemplateCategoryId) Values((select SportsId from SportsType where SportsName = 'Hockey'),'Puck Control',GETUTCDATE(),(SELECT PBTemplateCategoryId FROM PBTemplateCategory where LookUpName = 'sports'))
Insert Into ActivityGroup (SportsId, ActivityGroupName, CreatedDate, PbTemplateCategoryId) Values((select SportsId from SportsType where SportsName = 'Hockey'),'Shooting',GETUTCDATE(),(SELECT PBTemplateCategoryId FROM PBTemplateCategory where LookUpName = 'sports'))
Insert Into ActivityGroup (SportsId, ActivityGroupName, CreatedDate, PbTemplateCategoryId) Values((select SportsId from SportsType where SportsName = 'Hockey'),'Skating',GETUTCDATE(),(SELECT PBTemplateCategoryId FROM PBTemplateCategory where LookUpName = 'sports'))
Insert Into ActivityGroup (SportsId, ActivityGroupName, CreatedDate, PbTemplateCategoryId) Values((select SportsId from SportsType where SportsName = 'Hockey'),'Small Area Game',GETUTCDATE(),(SELECT PBTemplateCategoryId FROM PBTemplateCategory where LookUpName = 'sports'))
Insert Into ActivityGroup (SportsId, ActivityGroupName, CreatedDate, PbTemplateCategoryId) Values((select SportsId from SportsType where SportsName = 'Hockey'),'Speed & Quickness',GETUTCDATE(),(SELECT PBTemplateCategoryId FROM PBTemplateCategory where LookUpName = 'sports'))
Insert Into ActivityGroup (SportsId, ActivityGroupName, CreatedDate, PbTemplateCategoryId) Values((select SportsId from SportsType where SportsName = 'Hockey'),'Stations',GETUTCDATE(),(SELECT PBTemplateCategoryId FROM PBTemplateCategory where LookUpName = 'sports'))
Insert Into ActivityGroup (SportsId, ActivityGroupName, CreatedDate, PbTemplateCategoryId) Values((select SportsId from SportsType where SportsName = 'Hockey'),'Stickhandling',GETUTCDATE(),(SELECT PBTemplateCategoryId FROM PBTemplateCategory where LookUpName = 'sports'))
Insert Into ActivityGroup (SportsId, ActivityGroupName, CreatedDate, PbTemplateCategoryId) Values((select SportsId from SportsType where SportsName = 'Hockey'),'Systems',GETUTCDATE(),(SELECT PBTemplateCategoryId FROM PBTemplateCategory where LookUpName = 'sports'))


---Biometric
Insert Into ActivityGroup ( ActivityGroupName, CreatedDate, PbTemplateCategoryId) 
Values('Biometric',GetUtcDate(),(SELECT PBTemplateCategoryId FROM PBTemplateCategory where LookUpName = 'biometric' ))

--deleting extra biometric
delete from ActivityGroup
where ActivityGroupName = 'Biometric' and PBTemplateCategoryId is not null and ActivityGroupId not in
(
Select distinct ActivityGroupId From PbActivity )

---insert biometric without templatecategoryid
Insert into ActivityGroup (ActivityGroupName,CreatedDate)
Values('Biometric',GETUTCDATE())


---inserting for test and evalution
Insert into ActivityGroup (ActivityGroupName,CreatedDate)
Values('Test',GETUTCDATE())

Insert into ActivityGroup (ActivityGroupName,CreatedDate)
Values('Evaluation',GETUTCDATE())




	

	