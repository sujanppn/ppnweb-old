/****** Object:  Table [dbo].[OrgPlayerContractDoc]    Script Date: 4/4/2016 6:16:35 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [dbo].[OrgPlayerContractDoc](
	[OrgPlayerContractDocId] [int] IDENTITY(1,1) NOT NULL,
	[OrgPlayerContractStatusId] [int] NOT NULL,
	[ContractFile] [varchar](512) NULL,
	[Notes] [varchar](512) NULL,
	[CreatedBy] [int] NULL,
	[UpdatedBy] [int] NULL,
	[DeletedBy] [int] NULL,
	[CreatedOnUtc] [datetime] NULL,
	[UpdateOnUtc] [datetime] NULL,
	[DeletedOnUtc] [datetime] NULL,
	[IsSent] [bit] NULL,
	[ContractDocCode] [uniqueidentifier] NULL,
	[SignedContractFile] [varchar](max) NULL,
	[SignedContractDocCode] [uniqueidentifier] NULL,
	[SignedOn] [datetime] NULL,
	[SignedNotes] [varchar](1024) NULL,
 CONSTRAINT [PK_OrgPlayerContractDoc] PRIMARY KEY CLUSTERED 
(
	[OrgPlayerContractDocId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO

ALTER TABLE [dbo].[OrgPlayerContractDoc] ADD  DEFAULT (newid()) FOR [ContractDocCode]
GO

ALTER TABLE [dbo].[OrgPlayerContractDoc]  WITH CHECK ADD  CONSTRAINT [FK_OrgPlayerContractDoc_OrgPlayerContractStatus] FOREIGN KEY([OrgPlayerContractStatusId])
REFERENCES [dbo].[OrgPlayerContractStatus] ([OrgPlayerContractStatusId])
GO

ALTER TABLE [dbo].[OrgPlayerContractDoc] CHECK CONSTRAINT [FK_OrgPlayerContractDoc_OrgPlayerContractStatus]
GO


Alter Table OrgPlayerContractStatus
Add IsHistory BIT

--=== 04-APR-2016 ==============

ALTER TABLE SportsType ADD EnableForProgram BIT;


INSERT INTO SportsType
(DefSportsId, SportsName, IsActive, CreatedDate, EnableForProgram)
VALUES
('cricket', 'Cricket', 0, GETUTCDATE(), 1),
('cycling', 'Cycling', 0, GETUTCDATE(), 1),
('golf', 'Golf', 0, GETUTCDATE(), 1),
('lacrosse','Lacrosse', 0, GETUTCDATE(), 1),
('tennis', 'Tennis', 0, GETUTCDATE(), 1),
('running', 'Running', 0, GETUTCDATE(), 1),
('swimming', 'Swimming', 0, GETUTCDATE(), 1),
('wresting','Wresting', 0, GETUTCDATE(), 1);

update SportsType set EnableForProgram = 1;

ALTER TABLE QuestionOption ADD HasBodyParts BIT;


UPDATE QuestionOption
	SET HasBodyParts = 1
	where QuestionOptionId in (29,31)

--===================
CREATE TABLE UserSurveyAnsBodyparts
(
	UserSurveyAnsBodypartId INT IDENTITY
	, UserSurveyAnsId	INT
	, BodyPartId		INT
	, CreatedDate		DATETIME
	, UpdatedDate		DATETIME
	, DeletedDate		DATETIME
);
ALTER TABLE UserSurveyAnsBodyparts ADD CONSTRAINT PK_UserSurveyAnsBodyparts PRIMARY KEY (UserSurveyAnsBodypartId);
ALTER TABLE UserSurveyAnsBodyparts ADD CONSTRAINT FK_UserSurveyAnsBodyparts_UserSurveyAns FOREIGN KEY (UserSurveyAnsId)
	REFERENCES UserSurveyAns(UserSurveyAnsId);
ALTER TABLE UserSurveyAnsBodyparts ADD CONSTRAINT FK_UserSurveyAnsBodyparts_Bodyparts FOREIGN KEY (BodyPartId)
	REFERENCES BodyParts(BodyPartId);
	
--========== 06-Apr-2016 ===============
ALTER TABLE EventMeta ADD HasSurvey BIT;

ALTER TABLE GameRosterplayerPosition
ADD PositionSerialNo INT;

--======= for demo purpose only
INSERT INTO survey
(SurveyName, SurveyDescription, OrganizationId, SurveyCode, CreatedDate)
Values
('Exercise Feedback', 'FeedBack after training', 10,'Exercisefeedbak2016', GETUTCDATE());


INSERT INTO SurveyQuestion
(SurveyId,Question, QuestionTypeId, QuestionNumber, CreatedDate)
VALUES
(2, 'How do you feel over all today?', (select questionTypeId FROM QuestionType WHERE LookupName = 'number'),1, GETUTCDATE()),
(2, 'How hard was Exercise today?', (select questionTypeId FROM QuestionType WHERE LookupName = 'number'),2, GETUTCDATE()),
(2, 'How was your energy during exercise?', (select questionTypeId FROM QuestionType WHERE LookupName = 'number'),3, GETUTCDATE()),
(2, 'Did you complete all pre-exercise requirements?', (select questionTypeId FROM QuestionType WHERE LookupName = 'radio'),4, GETUTCDATE()),
(2, 'Did you complete all post exercise requirements?', (select questionTypeId FROM QuestionType WHERE LookupName = 'radio'),5, GETUTCDATE()),
(2, 'Did you feel any sore/tight muscles?', (select questionTypeId FROM QuestionType WHERE LookupName = 'radio'),6, GETUTCDATE()),
(2, 'Did You Suffer any injuries today?', (select questionTypeId FROM QuestionType WHERE LookupName = 'radio'),7, GETUTCDATE());

update SurveyQuestion
set PageNumber = 1 where surveyId = 2


INSERT INTO QuestionOption
(QuestionId, OptionText, DisplayOrder, CanWrite, CreatedDate,HasBodyParts)
Values
(9, '1', 1, 0, GETUTCDATE(),0),
(9, '10', 2, 0, GETUTCDATE(),0),
(10, '1', 1, 0, GETUTCDATE(),0),
(10, '10', 2, 0, GETUTCDATE(),0),
(11, '1', 1, 0, GETUTCDATE(),0),
(11, '5', 2, 0, GETUTCDATE(),0),
(12, 'Yes', 1, 0, GETUTCDATE(),0),
(12, 'No', 2, 1, GETUTCDATE(),0),
(13, 'Yes', 1, 0, GETUTCDATE(),0),
(13, 'No', 2, 1, GETUTCDATE(),0),
(14, 'Yes', 1, 1, GETUTCDATE(),0),
(14, 'No', 2, 0, GETUTCDATE(),0),
(15, 'Yes', 1, 0, GETUTCDATE(),0),
(15, 'No', 2, 1, GETUTCDATE(),1);


--============ for demo purpose ===== end 


---============= 07-Apr-2016 =============

CREATE TABLE AccuracyMeasureType
(
	AccuracyMeasuretypeId	INT IDENTITY
	,AccuracyMeasureName	VARCHAR(60)
	,LookupName				VARCHAR(60)
	,IsActive			BIT
	,CreatedDate		DATETIME
	,UpdatedDate		DATETIME
	,DeletedDate		DATETIME
);
ALTER TABLE AccuracyMeasureType ADD CONSTRAINT PK_AccuracyMeasureType PRIMARY KEY(AccuracyMeasureTypeId);

INSERT INTO AccuracyMeasureType
(AccuracyMeasureName, LookupName, IsActive, CreatedDate)
VALUES
('make/miss', 'make/miss', 1, GETUTCDATE()),
('ball/strike', 'ball/strike', 1, GETUTCDATE()),
('hit/miss', 'hit/miss', 1, GETUTCDATE()),
('complete/incomplete', 'complete/incomplete', 1, GETUTCDATE()),
('catch/drop', 'catch/drop', 1, GETUTCDATE());


ALTER TABLE PBActivity ADD AccuracyMeasureTypeId INT;

ALTER TABLE PBActivity ADD CONSTRAINT Fk_PBActivity_AccuracyMeasureType FOREIGN KEY (AccuracyMeasureTypeId)
	REFERENCES AccuracyMeasureType (AccuracyMeasureTypeId);

--========== 08-Apr-20106 ========
ALTER TABLE GameRoster
	ADD RosterFormation VARCHAR(30);
	
ALTER TABLE GameLineUpCard ADD PositionSerialNo INT;

Drop Table EventCoachAttendance
Create Table EventCoachAttendance
(
	EventCoachAttendanceId INT NOT NULL IDENTITY,
	EventCoachId INT,
	CreatedBy INT,
	CreatedDate DATETIME,
	UpdatedBy INT,
	UpdatedDate DATETIME,
	DeletedBy INT,
	DeletedDate DATETIME
)

Alter Table EventCoachAttendance
ADD CONSTRAINT Pk_EventCoachAttendance PRIMARY KEY (EventCoachAttendanceId)

Alter Table EventCoachAttendance
ADD CONSTRAINT Fk_EventCoachAttendance_EventCoachId FOREIGN KEY (EventCoachId) REFERENCES EventCoach (EventCoachId)
Alter Table EventCoachAttendance
ADD CONSTRAINT Fk_EventCoachAttendance_CreatedBy FOREIGN KEY (CreatedBy) REFERENCES UserInfo (UserId)
Alter Table EventCoachAttendance
ADD CONSTRAINT Fk_EventCoachAttendance_UpdatedBy FOREIGN KEY (UpdatedBy) REFERENCES UserInfo (UserId)
Alter Table EventCoachAttendance
ADD CONSTRAINT Fk_EventCoachAttendance_DeletedBy FOREIGN KEY (DeletedBy) REFERENCES UserInfo (UserId)
