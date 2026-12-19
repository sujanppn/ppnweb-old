Create Table PBTemplateActivitySection
(
	PBTemplateActivitySectionId INT IDENTITY,
	PBTemplateActivityGroupId INT,
	SectionName VARCHAR(200),
	DisplayOrder INT,
	CreatedBy int constraint Fk_PBTemplateActivitySection_UserInfo1 Foreign Key references UserInfo(UserId),
	CreatedDate datetime,		
	UpdatedBy int constraint Fk_PBTemplateActivitySection_UserInfo2 Foreign Key references UserInfo(UserId),
	UpdatedDate datetime,		
	DeletedBy int constraint Fk_PBTemplateActivitySection_UserInfo3 Foreign Key references UserInfo(UserId),
	DeletedDate datetime
)

Alter Table PBTemplateActivitySection
Add Constraint Pk_PBTemplateActivitySection PRIMARY KEY (PBTemplateActivitySectionId)

Alter Table PBTemplateActivity
Add PBTemplateActivitySectionId INT CONSTRAINT Fk_PBTemplateActivity_PBTemplateActivitySection Foreign Key references PBTemplateActivitySection(PBTemplateActivitySectionId)

Alter Table PBTemplateActivityGroup
Add DisplayOrder INT

Insert Into PBTemplateActivitySection (PBTemplateActivityGroupId, SectionName, DisplayOrder,CreatedBy, CreatedDate)
Select PBTemplateActivityGroupId, SituationName, 1, ISNULL(MAX(CreatedBy),3), ISNULL(MAX(CreatedDate), GETUTCDATE()) from PBTemplateActivity
Where DeletedDate IS NULL
Group By PBTemplateActivityGroupId, SituationName

--Select * from PBTemplateActivity A JOIN PBTemplateActivitySection S ON A.PBTemplateActivityGroupId = S.PBTemplateActivityGroupId AND A.SituationName = S.SectionName

Begin Transaction
Update A Set A.PBTemplateActivitySectionId = S.PBTemplateActivitySectionId from PBTemplateActivity A JOIN PBTemplateActivitySection S ON A.PBTemplateActivityGroupId = S.PBTemplateActivityGroupId AND A.SituationName = S.SectionName
Select * FRom PBTemplateActivity
--Rollback Transaction
Commit Transaction

--================== 17-Jun-2016 ==========================

Update NotificationTemplate Set TextMobile = '%EVENTSTATUSCHANGEDNOTE% %COACHNAME%  has changed Event "%EVENTPREVIOUSNAME%" %INFORMATION%. Title : %EVENTNAME%. Datetime : from %FROMDATE% to %TODATE%. Location : %EVENTLOCATION%.' Where Code = 'CAL0010'

--================== 22-Jun-2016 ==========================

Update MessageTemplate Set Body = '<p>Do not reply to this message. Your message will not be received.</p><p>Hi %FULLNAME%,</p>

<p>&nbsp; &nbsp; &nbsp; &nbsp; &nbsp; You have been invited to the &nbsp;"%EVENTNAME%" on &nbsp;%EVENTSTARTDATETIME% %EVENTLOCATION%.</p>

<p>To join the event, please click <a href="%WEBURL%/WEB/JoinEvent?confirm=%ConfirmGuid%&guid=%EventGuid%&&iid=%EventId%">here</a>.</p>
<p>%CUSTOMMESSAGE%</p>
<p>%FROMNAME%</p>

<p>%ORGNAME%</p>
<br/><br/><p>Don''t want to receive email from us? <a href="%WEBURL%/Unsubscribe?id=%UnsubEmail%">Unsubscribe</a></p>' WHERE Name = 'EvaluationInviteesMail'