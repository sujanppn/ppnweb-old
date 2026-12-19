
--== 21-Mar-2016 ==========
--data inserted into live and demo =
INSERT INTO SportsDominantPlace 
(SportsId, DominantPlaceName, ShortName, IsActive, CreatedDate)
Values
((select SportsId from SportsType where defSportsId = 'soccer'),'Foot', 'foot', 1, getutcdate());

--======= 23-Mar-2016 ==================
UPDATE SportsDominantPlace
	SET DominantPlaceName = 'Kicks', ShortName = 'kicks'
	WHERE ShortName = 'foot'
	
INSERT INTO PBActivityType
(LookupName, ActivityTypeName, DisplayOrder, IsActive, CreatedDate)
VALUES
('skill','Skill', 1, 1, GETUTCDATE());
	

INSERT INTO PBActivityCategory
(PBActivityTypeId, LookupName, ActivityCategoryName, DisplayOrder, IsActive, CreatedDate, SportsId)
VALUES
((SELECT PBActivityTypeId FROM PBActivityType WHERE LookupName = 'skill'), 'warmup', 'Warm Up', 1, 1, GETUTCDATE(),(Select SportsId FROM SportsType WHERE defSportsId = 'baseball')),
((SELECT PBActivityTypeId FROM PBActivityType WHERE LookupName = 'skill'), 'stretching', 'Stretching', 1, 1, GETUTCDATE(),(Select SportsId FROM SportsType WHERE defSportsId = 'baseball')),
((SELECT PBActivityTypeId FROM PBActivityType WHERE LookupName = 'skill'), 'throwing', 'Throwing', 1, 1, GETUTCDATE(),(Select SportsId FROM SportsType WHERE defSportsId = 'baseball')),
((SELECT PBActivityTypeId FROM PBActivityType WHERE LookupName = 'skill'), 'infield', 'Infield', 1, 1, GETUTCDATE(),(Select SportsId FROM SportsType WHERE defSportsId = 'baseball')),
((SELECT PBActivityTypeId FROM PBActivityType WHERE LookupName = 'skill'), 'outfield', 'Outfield', 1, 1, GETUTCDATE(),(Select SportsId FROM SportsType WHERE defSportsId = 'baseball')),
((SELECT PBActivityTypeId FROM PBActivityType WHERE LookupName = 'skill'), 'situationdefense', 'Situation-Defense', 1, 1, GETUTCDATE(),(Select SportsId FROM SportsType WHERE defSportsId = 'baseball')),
((SELECT PBActivityTypeId FROM PBActivityType WHERE LookupName = 'skill'), 'situationoffense', 'Situation-Offense', 1, 1, GETUTCDATE(),(Select SportsId FROM SportsType WHERE defSportsId = 'baseball')),
((SELECT PBActivityTypeId FROM PBActivityType WHERE LookupName = 'skill'), 'conditioning', 'Conditioning', 1, 1, GETUTCDATE(),(Select SportsId FROM SportsType WHERE defSportsId = 'baseball')),
((SELECT PBActivityTypeId FROM PBActivityType WHERE LookupName = 'skill'), 'defense', 'Defense', 1, 1, GETUTCDATE(),(Select SportsId FROM SportsType WHERE defSportsId = 'baseball'));


INSERT INTO PBActivityCategory
(PBActivityTypeId, LookupName, ActivityCategoryName, DisplayOrder, IsActive, CreatedDate, SportsId)
VALUES
((SELECT PBActivityTypeId FROM PBActivityType WHERE LookupName = 'skill'), 'dribbling', 'Dribbling', 1, 1, GETUTCDATE(),(Select SportsId FROM SportsType WHERE defSportsId = 'soccer')),
((SELECT PBActivityTypeId FROM PBActivityType WHERE LookupName = 'skill'), 'passing', 'Passing', 1, 1, GETUTCDATE(),(Select SportsId FROM SportsType WHERE defSportsId = 'soccer')),
((SELECT PBActivityTypeId FROM PBActivityType WHERE LookupName = 'skill'), 'receiving', 'Receiving', 1, 1, GETUTCDATE(),(Select SportsId FROM SportsType WHERE defSportsId = 'soccer')),
((SELECT PBActivityTypeId FROM PBActivityType WHERE LookupName = 'skill'), 'heading', 'Heading', 1, 1, GETUTCDATE(),(Select SportsId FROM SportsType WHERE defSportsId = 'soccer')),
((SELECT PBActivityTypeId FROM PBActivityType WHERE LookupName = 'skill'), 'crossing', 'Crossing', 1, 1, GETUTCDATE(),(Select SportsId FROM SportsType WHERE defSportsId = 'soccer')),
((SELECT PBActivityTypeId FROM PBActivityType WHERE LookupName = 'skill'), 'possession', 'Possession', 1, 1, GETUTCDATE(),(Select SportsId FROM SportsType WHERE defSportsId = 'soccer')),
((SELECT PBActivityTypeId FROM PBActivityType WHERE LookupName = 'skill'), 'defending', 'Defending', 1, 1, GETUTCDATE(),(Select SportsId FROM SportsType WHERE defSportsId = 'soccer')),
((SELECT PBActivityTypeId FROM PBActivityType WHERE LookupName = 'skill'), 'attacking', 'Attacking', 1, 1, GETUTCDATE(),(Select SportsId FROM SportsType WHERE defSportsId = 'soccer')),
((SELECT PBActivityTypeId FROM PBActivityType WHERE LookupName = 'skill'), 'shooting', 'Shooting', 1, 1, GETUTCDATE(),(Select SportsId FROM SportsType WHERE defSportsId = 'soccer')),
((SELECT PBActivityTypeId FROM PBActivityType WHERE LookupName = 'skill'), 'goalkeeping', 'Goal Keeping', 1, 1, GETUTCDATE(),(Select SportsId FROM SportsType WHERE defSportsId = 'soccer')),
((SELECT PBActivityTypeId FROM PBActivityType WHERE LookupName = 'skill'), 'warmup', 'Warm-Up', 1, 1, GETUTCDATE(),(Select SportsId FROM SportsType WHERE defSportsId = 'soccer')),
((SELECT PBActivityTypeId FROM PBActivityType WHERE LookupName = 'skill'), 'fun', 'Fun', 1, 1, GETUTCDATE(),(Select SportsId FROM SportsType WHERE defSportsId = 'soccer')),
((SELECT PBActivityTypeId FROM PBActivityType WHERE LookupName = 'skill'), 'offense', 'Offense', 1, 1, GETUTCDATE(),(Select SportsId FROM SportsType WHERE defSportsId = 'soccer')),
((SELECT PBActivityTypeId FROM PBActivityType WHERE LookupName = 'skill'), 'stretching', 'Stretching', 1, 1, GETUTCDATE(),(Select SportsId FROM SportsType WHERE defSportsId = 'soccer')),
((SELECT PBActivityTypeId FROM PBActivityType WHERE LookupName = 'skill'), 'situation', 'Situation', 1, 1, GETUTCDATE(),(Select SportsId FROM SportsType WHERE defSportsId = 'soccer')),
((SELECT PBActivityTypeId FROM PBActivityType WHERE LookupName = 'skill'), 'indoor', 'Indoor', 1, 1, GETUTCDATE(),(Select SportsId FROM SportsType WHERE defSportsId = 'soccer'))

--================


--========== 28-Mar-2016 ============
CREATE TABLE Survey
(
	SurveyId			INT IDENTITY
	,SurveyCode			VARCHAR(30)
	,SurveyName			VARCHAR(60)
	,SurveyDescription	VARCHAR(MAX)
	,OrganizationId		INT
	,IsActive 			BIT
	,CreatedDate		DATETIME
	,CreatedBy			INT
	,UpdatedDate		DATETIME
	,UpdatedBy			INT
	,DeletedDate		DATETIME
	,DeletedBy			INT
);
ALTER TABLE Survey ADD CONSTRAINT PK_Survey PRIMARY KEY (SurveyId);
ALTER TABLE Survey ADD CONSTRAINT FK_Survey_OrganizationInfo FOREIGN KEY (OrganizationId)
	REFERENCES OrganizationInfo(OrganizationId);
ALTER TABLE Survey ADD CONSTRAINT FK_Survey_UserInfo1 FOREIGN KEY (CreatedBy)
	REFERENCES UserInfo(UserId);
ALTER TABLE Survey ADD CONSTRAINT FK_Survey_UserInfo2 FOREIGN KEY (UpdatedBy)
	REFERENCES UserInfo(UserId);
ALTER TABLE Survey ADD CONSTRAINT FK_Survey_UserInfo3 FOREIGN KEY (DeletedBy)
	REFERENCES UserInfo(UserId);

CREATE TABLE [dbo].[QuestionType](
	[QuestionTypeId] [int] IDENTITY(1,1) NOT NULL,
	[QuestionTypeName] [varchar](40) NULL,
	[LookupName] [varchar](40) NULL,
	[DisplayOrder] [int] NULL,
	[CreatedDate] [datetime] NULL,
	[UpdatedDate] [datetime] NULL,
	[DeletedDate] [datetime] NULL,
 CONSTRAINT [PK_QuestionType] PRIMARY KEY CLUSTERED 
(
	[QuestionTypeId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
INSERT [dbo].[QuestionType] ([QuestionTypeId], [QuestionTypeName], [LookupName], [DisplayOrder], [CreatedDate], [UpdatedDate], [DeletedDate]) VALUES (5, N'Grid', N'grid', 1, CAST(0x0000A5D400A5724C AS DateTime), NULL, NULL)
GO
INSERT [dbo].[QuestionType] ([QuestionTypeId], [QuestionTypeName], [LookupName], [DisplayOrder], [CreatedDate], [UpdatedDate], [DeletedDate]) VALUES (6, N'Priority', N'priority', 1, CAST(0x0000A5D400A5724C AS DateTime), NULL, NULL)
GO
INSERT [dbo].[QuestionType] ([QuestionTypeId], [QuestionTypeName], [LookupName], [DisplayOrder], [CreatedDate], [UpdatedDate], [DeletedDate]) VALUES (7, N'Division', N'division', 1, CAST(0x0000A5D400A5724C AS DateTime), NULL, NULL)
GO
INSERT [dbo].[QuestionType] ([QuestionTypeId], [QuestionTypeName], [LookupName], [DisplayOrder], [CreatedDate], [UpdatedDate], [DeletedDate]) VALUES (8, N'Number', N'number', 1, CAST(0x0000A5D400A5724C AS DateTime), NULL, NULL)
GO
INSERT [dbo].[QuestionType] ([QuestionTypeId], [QuestionTypeName], [LookupName], [DisplayOrder], [CreatedDate], [UpdatedDate], [DeletedDate]) VALUES (9, N'Date', N'date', 1, CAST(0x0000A5D400A5724C AS DateTime), NULL, NULL)
GO
INSERT [dbo].[QuestionType] ([QuestionTypeId], [QuestionTypeName], [LookupName], [DisplayOrder], [CreatedDate], [UpdatedDate], [DeletedDate]) VALUES (10, N'Time', N'time', 1, CAST(0x0000A5D400A5724C AS DateTime), NULL, NULL)
GO
INSERT [dbo].[QuestionType] ([QuestionTypeId], [QuestionTypeName], [LookupName], [DisplayOrder], [CreatedDate], [UpdatedDate], [DeletedDate]) VALUES (11, N'Email', N'email', 1, CAST(0x0000A5D400A5724C AS DateTime), NULL, NULL)
GO
INSERT [dbo].[QuestionType] ([QuestionTypeId], [QuestionTypeName], [LookupName], [DisplayOrder], [CreatedDate], [UpdatedDate], [DeletedDate]) VALUES (12, N'Range', N'range', 1, CAST(0x0000A5D400A5724C AS DateTime), NULL, NULL)
GO
INSERT [dbo].[QuestionType] ([QuestionTypeId], [QuestionTypeName], [LookupName], [DisplayOrder], [CreatedDate], [UpdatedDate], [DeletedDate]) VALUES (13, N'URL', N'url', 1, CAST(0x0000A5D400A5724C AS DateTime), NULL, NULL)
GO
SET IDENTITY_INSERT [dbo].[QuestionType] OFF
GO

--=========
CREATE TABLE SurveyQuestion
(
	QuestionId			INT IDENTITY
	,SurveyId			INT
	,Question			VARCHAR(1000)
	,QuestionTypeId		INT
	,QuestionNumber		INT
	,CreatedDate		DATETIME
	,CreatedBy			INT
	,UpdatedDate		DATETIME
	,UpdatedBy			INT
	,DeletedDate		DATETIME
	,DeletedBy			INT
);
ALTER TABLE SurveyQuestion ADD PageNumber INT;

ALTER TABLE SurveyQuestion ADD CONSTRAINT PK_SurveyQuestion PRIMARY KEY (QuestionId);
ALTER TABLE SurveyQuestion ADD CONSTRAINT FK_SurveyQuestion_Survey FOREIGN KEY (SurveyId)
	REFERENCES Survey(SurveyId);
ALTER TABLE SurveyQuestion ADD CONSTRAINT FK_SurveyQuestion_QuestionType FOREIGN KEY (QuestionTypeId)
	REFERENCES QuestionType(QuestionTypeId);
ALTER TABLE SurveyQuestion ADD CONSTRAINT FK_SurveyQuestion_UserInfo1 FOREIGN KEY (CreatedBy)
	REFERENCES UserInfo(UserId);
ALTER TABLE SurveyQuestion ADD CONSTRAINT FK_SurveyQuestion_UserInfo2 FOREIGN KEY (UpdatedBy)
	REFERENCES UserInfo(UserId);
ALTER TABLE SurveyQuestion ADD CONSTRAINT FK_SurveyQuestion_UserInfo3 FOREIGN KEY (DeletedBy)
	REFERENCES UserInfo(UserId);

--================
CREATE TABLE QuestionOption
(
	QuestionOptionId	INT IDENTITY
	,QuestionId			INT
	,OptionText			VARCHAR(100)
	,DisplayOrder		INT
	,CanWrite			BIT		-- if true, user can write the text
	,CreatedDate		DATETIME
	,CreatedBy			INT
	,UpdatedDate		DATETIME
	,UpdatedBy			INT
	,DeletedDate		DATETIME
	,DeletedBy			INT
);
ALTER TABLE QuestionOption ADD CONSTRAINT PK_QuestionOption PRIMARY KEY (QuestionOptionId);
ALTER TABLE QuestionOption ADD CONSTRAINT FK_QuestionOption_SurveyQuestion FOREIGN KEY (QuestionId)
	REFERENCES SurveyQuestion(QuestionId);
ALTER TABLE QuestionOption ADD CONSTRAINT FK_QuestionOption_UserInfo1 FOREIGN KEY (CreatedBy)
	REFERENCES UserInfo(UserId);
ALTER TABLE QuestionOption ADD CONSTRAINT FK_QuestionOption_UserInfo2 FOREIGN KEY (UpdatedBy)
	REFERENCES UserInfo(UserId);
ALTER TABLE QuestionOption ADD CONSTRAINT FK_QuestionOption_UserInfo3 FOREIGN KEY (DeletedBy)
	REFERENCES UserInfo(UserId);

--===================
INSERT INTO survey
(SurveyName, SurveyDescription, OrganizationId, SurveyCode, CreatedDate)
Values
('FeedBack Survey', 'FeedBack of Training', 10,'feedbak2016', GETUTCDATE());


INSERT INTO SurveyQuestion
(SurveyId,Question, QuestionTypeId, QuestionNumber, CreatedDate)
VALUES
(1, 'How do you feel over all today?', (select questionTypeId FROM QuestionType WHERE LookupName = 'number'),1, GETUTCDATE()),
(1, 'How hard was training today?', (select questionTypeId FROM QuestionType WHERE LookupName = 'number'),2, GETUTCDATE()),
(1, 'How well did you eat last night?', (select questionTypeId FROM QuestionType WHERE LookupName = 'number'),3, GETUTCDATE()),
(1, 'How was your energy during training?', (select questionTypeId FROM QuestionType WHERE LookupName = 'number'),4, GETUTCDATE()),
(1, 'Did you complete all pre-training requirements?', (select questionTypeId FROM QuestionType WHERE LookupName = 'radio'),5, GETUTCDATE()),
(1, 'Did you complete all post trainiing requirements?', (select questionTypeId FROM QuestionType WHERE LookupName = 'radio'),6, GETUTCDATE()),
(1, 'Did you feel any sore/tight muscles?', (select questionTypeId FROM QuestionType WHERE LookupName = 'radio'),7, GETUTCDATE()),
(1, 'Did You Suffer any injuries today?', (select questionTypeId FROM QuestionType WHERE LookupName = 'radio'),8, GETUTCDATE());



INSERT INTO QuestionOption
(QuestionId, OptionText, DisplayOrder, CanWrite, CreatedDate)
Values
(1, '1', 1, 0, GETUTCDATE()),
(1, '10', 2, 0, GETUTCDATE()),
(2, '1', 1, 0, GETUTCDATE()),
(2, '10', 2, 0, GETUTCDATE()),
(3, '1', 1, 0, GETUTCDATE()),
(3, '5', 2, 0, GETUTCDATE()),
(4, '1', 1, 0, GETUTCDATE()),
(4, '5', 2, 0, GETUTCDATE()),
(5, 'Yes', 1, 0, GETUTCDATE()),
(5, 'No', 2, 0, GETUTCDATE()),
(6, 'Yes', 1, 0, GETUTCDATE()),
(6, 'No', 2, 0, GETUTCDATE()),
(7, 'Yes', 1, 1, GETUTCDATE()),
(7, 'No', 2, 0, GETUTCDATE()),
(8, 'Yes', 1, 1, GETUTCDATE()),
(8, 'No', 2, 0, GETUTCDATE());
