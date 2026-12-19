Alter Table OrgPlayerContractStatus
Add IsMembershipContract BIT Default 0

--=== 29-Mar-2016 ===========

ALTER TABLE EventMeta ADD SurveyId INT;

ALTER TABLE EventMeta ADD CONSTRAINT FK_EventMeta_Survey FOREIGN KEY (SurveyId) 
	REFERENCES Survey(SurveyId);
	
--======== After user singup or accept the event (if survey then) insert data in this table
CREATE TABLE UserSurvey
(
	UserSurveyId		INT IDENTITY
	,UserId				INT
	,SurveyId			INT
	,EventMetaId		BIGINT
	,IsSubmitted		BIT
	,CreatedDate		DATETIME
	,CreatedBy			INT
	,UpdatedDate		DATETIME
	,UpdatedBy			INT
	,DeletedDate		DATETIME
	,DeletedBy			INT
);
ALTER TABLE UserSurvey ADD CONSTRAINT PK_UserSurvey PRIMARY KEY (UserSurveyId);
ALTER TABLE UserSurvey ADD CONSTRAINT FK_UserSurvey_Survey FOREIGN KEY (SurveyId)
	REFERENCES Survey(SurveyId);
ALTER TABLE UserSurvey ADD CONSTRAINT FK_UserSurvey_UserInfo0 FOREIGN KEY (UserId)
	REFERENCES UserInfo(UserId);
ALTER TABLE UserSurvey ADD CONSTRAINT FK_UserSurvey_UserInfo1 FOREIGN KEY (CreatedBy)
	REFERENCES UserInfo(UserId);
ALTER TABLE UserSurvey ADD CONSTRAINT FK_UserSurvey_UserInfo2 FOREIGN KEY (UpdatedBy)
	REFERENCES UserInfo(UserId);
ALTER TABLE UserSurvey ADD CONSTRAINT FK_UserSurvey_UserInfo3 FOREIGN KEY (DeletedBy)
	REFERENCES UserInfo(UserId);

CREATE TABLE UserSurveyAns
(
	UserSurveyAnsId		INT IDENTITY
	,UserSurveyId		INT
	,QuestionId			INT
	,AnsOptionId		INT
	,AnsText			VARCHAR(MAX)
	,CreatedDate		DATETIME
	,UpdatedDate		DATETIME
	,DeletedDate		DATETIME
);
ALTER TABLE UserSurveyAns ADD CONSTRAINT PK_UserSurveyAns PRIMARY KEY (UserSurveyAnsId);
ALTER TABLE UserSurveyAns ADD CONSTRAINT FK_UserSurveyAns_UserSurvey FOREIGN KEY (UserSurveyId)
	REFERENCES UserSurvey(UserSurveyId);
ALTER TABLE UserSurveyAns ADD CONSTRAINT FK_UserSurveyAns_ServeyQuestion FOREIGN KEY (QuestionId)
	REFERENCES SurveyQuestion(QuestionId);
ALTER TABLE UserSurveyAns ADD CONSTRAINT FK_UserSurveyAns_QuestionOption FOREIGN KEY (AnsOptionId)
	REFERENCES QuestionOption(QuestionOptionId);
	
--============ 30-Mar-2016 =============

INSERT INTO PBActivityTypeCategory
(PBTemplateCategoryId, SportsId, PBActivityTypeId, PBActivityCategoryId, createdDate)
SELECT
(SELECT PBTemplateCategoryId FROM PBTemplateCategory WHERE LookupName = 'sports'), (Select SportsId FROM SportsType where DefSportsId = 'soccer'),
	(SELECT PBActivityTypeId FROM PBActivityType WHERE LookupName = 'skill'), 
	PBActivityCategoryId, GETUTCDATE()
FROM PBActivityCategory
WHERE PBActivityTypeId = (SELECT PBActivityTypeId FROM PBActivityType WHERE LookupName = 'skill')
AND SportsId = (Select SportsId FROM SportsType where DefSportsId = 'soccer')

--======= for baseball

INSERT INTO PBActivityTypeCategory
(PBTemplateCategoryId, SportsId, PBActivityTypeId, PBActivityCategoryId, createdDate)
SELECT
(SELECT PBTemplateCategoryId FROM PBTemplateCategory WHERE LookupName = 'sports'), (Select SportsId FROM SportsType where DefSportsId = 'baseball'),
	(SELECT PBActivityTypeId FROM PBActivityType WHERE LookupName = 'skill'), 
	PBActivityCategoryId, GETUTCDATE()
FROM PBActivityCategory
WHERE PBActivityTypeId = (SELECT PBActivityTypeId FROM PBActivityType WHERE LookupName = 'skill')
AND SportsId = (Select SportsId FROM SportsType where DefSportsId = 'baseball')


-- intangible --== psychological 
INSERT INTO PBActivityCategory
(PBActivityTypeId, LookupName, ActivityCategoryName, DisplayOrder, IsActive, CreatedDate, SportsId)
Values
((SELECT PBActivityTypeId FROM PBActivityType WHERE LookupName = 'Intangible'), 'psychological', 'Psychological', 1, 1, getutcdate(), Null);

--
INSERT INTO PBActivityTypeCategory
(PBTemplateCategoryId, SportsId, PBActivityTypeId, PBActivityCategoryId, createdDate)
SELECT
(SELECT PBTemplateCategoryId FROM PBTemplateCategory WHERE LookupName = 'sports'), null,
	(SELECT PBActivityTypeId FROM PBActivityType WHERE LookupName = 'intangible'), 
	PBActivityCategoryId, GETUTCDATE()
FROM PBActivityCategory
WHERE PBActivityTypeId = (SELECT PBActivityTypeId FROM PBActivityType WHERE LookupName = 'Intangible');

--========== Activity Group for Soccer =========

INSERT INTO ActivityGroup
(SportsId, ProgramTypeCode, ActivityGroupName, CreatedDate)
Values
((SELECT SportsId FROM SportsType where DefSportsId = 'soccer'), null, 'Technical Skills', GETUTCDATE()),
((SELECT SportsId FROM SportsType where DefSportsId = 'soccer'), null, 'Tactical Skills', GETUTCDATE()),
((SELECT SportsId FROM SportsType where DefSportsId = 'soccer'), null, 'Physical', GETUTCDATE()),
((SELECT SportsId FROM SportsType where DefSportsId = 'soccer'), null, 'Psychological', GETUTCDATE());

-- activity category added for soccer and baseball =
INSERT INTO PBActivityCategory
(PBActivityTypeId, LookupName, ActivityCategoryName, DisplayOrder, IsActive, CreatedDate, SportsId)
Values
((Select PBActivityTypeId FROM PBActivityType where LookupName = 'drill'),'running', 'Running', 1, 1, GETUTCDATE(), 
	(Select SportsId FROM SportsType WHERE DefSportsId = 'soccer')),
((Select PBActivityTypeId FROM PBActivityType where LookupName = 'drill'),'tactical', 'Tactical', 1, 1, GETUTCDATE(), 
	(Select SportsId FROM SportsType WHERE DefSportsId = 'soccer')),
((Select PBActivityTypeId FROM PBActivityType where LookupName = 'drill'),'decisionmaking', 'Decision Making', 1, 1, GETUTCDATE(), 
	(Select SportsId FROM SportsType WHERE DefSportsId = 'soccer')),
((Select PBActivityTypeId FROM PBActivityType where LookupName = 'drill'),'running', 'Running', 1, 1, GETUTCDATE(), 
	(Select SportsId FROM SportsType WHERE DefSportsId = 'baseball')),
((Select PBActivityTypeId FROM PBActivityType where LookupName = 'drill'),'tactical', 'Tactical', 1, 1, GETUTCDATE(), 
	(Select SportsId FROM SportsType WHERE DefSportsId = 'baseball')),
((Select PBActivityTypeId FROM PBActivityType where LookupName = 'drill'),'decisionmaking', 'Decision Making', 1, 1, GETUTCDATE(), 
	(Select SportsId FROM SportsType WHERE DefSportsId = 'baseball'));
	
	
--========= 31-Mar-2016 ============


ALTER VIEW [dbo].[VWOrgPlayerlatestcontractStatus]
AS
WITH PS AS (
SELECT Row_Number() OVER (partition by OrganizationId, UserId order by EffectiveDate Desc) AS RowNumber,
OrgPlayerContractStatusId, OrganizationId, UserId, ContractStatusId, EffectiveDate, EffectiveToDate
,CreatedBy, CreatedDate, UpdatedBy, UpdatedDate, DeletedBy, DeletedDate, Note, ContractPrice,
OrgContractTypeId, RenewalDate, IsMonthlyPayment, PaidAmount, ContractSignedDate
FROM OrgPlayerContractStatus
WHERE 
	IsMembershipContract = 1
	AND DeletedDate IS NULL)
SELECT RowNumber,
OrgPlayerContractStatusId, OrganizationId, UserId, ContractStatusId, EffectiveDate, EffectiveToDate
,CreatedBy, CreatedDate, UpdatedBy, UpdatedDate, DeletedBy, DeletedDate, Note, ContractPrice,
OrgContractTypeId, RenewalDate, IsMonthlyPayment, PaidAmount, ContractSignedDate
FROM PS
WHERE RowNumber = 1;