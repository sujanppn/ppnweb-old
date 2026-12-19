Alter Table NotificationTemplate
Add Module VARCHAR(50), [Action] VARCHAR(255)
Alter Table Notification
Add Module VARCHAR(50), [Action] VARCHAR(255)


Update NotificationTemplate Set TextMobile = '%COACHNAME%  has changed Event "%EVENTPREVIOUSNAME%" %INFORMATION%. Title : %EVENTNAME%. Datetime : from %FROMDATE% to %TODATE%. Location : %EVENTLOCATION%.' Where Code = 'CAL0010'

Update NotificationTemplate Set TextMobile = 'Your Tryout contract status has been changed to %CONTRACTSTATUS%. Event : %EVENTNAME%.' Where Code = 'CAL0015'
Update NotificationTemplate Set TextMobile = '%USERNAME%  has changed their status to Unavailable in the Event "%EVENTTITLE%". Reason: %REASONTEXT%. Unavailable from %FROMDATE% to %TODATE%' Where Code = 'UP0006'


---====== 09-Feb-2016 ========

 /*alter table [OrgPlayerContractStatus] add Note varchar(2048) null
 alter table [OrgPlayerContractStatus] add ContractPrice [money] NULL
 alter table [OrgPlayerContractStatus] add OrgContractTypeId int null
 alter table [OrgPlayerContractStatus] add RenewalDate datetime null
 alter table [OrgPlayerContractStatus] add IsMonthlyPayment bit null

 ALTER TABLE [dbo].[OrgPlayerContractStatus]  WITH CHECK ADD  CONSTRAINT [FK_OrgPlayerContractStatus_OrgContractTypeId] FOREIGN KEY([OrgContractTypeId])
REFERENCES [dbo].[OrgContractType] ([ContractTypeId])
GO

ALTER TABLE [dbo].[OrgPlayerContractStatus] CHECK CONSTRAINT [FK_OrgPlayerContractStatus_OrgContractTypeId]

alter table [OrgContractType] add ContractFile varchar(512);

alter table [dbo].[OrgPlayerContractStatus] add PaidAmount money null
*/

CREATE TABLE [dbo].[OrgContractType](
	[ContractTypeId] [int] IDENTITY(1,1) NOT NULL,
	[OrgId] [int] NOT NULL,
	[ContractName] [varchar](512) NULL,
	[Cost] [money] NULL,
	[IsActive] [bit] NULL,
	[CreatedBy] [int] NULL,
	[CreatedOnUtc] [datetime] NULL,
	[UpdatedOnUtc] [datetime] NULL,
	[UpdatedBy] [int] NULL,
	[DeletedBy] [int] NULL,
	[DeletedOnUtc] [nchar](10) NULL,
	[ContractFile] [varchar](512) NULL,
 CONSTRAINT [PK_OrgContractType] PRIMARY KEY CLUSTERED 
(
	[ContractTypeId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO

ALTER TABLE [dbo].[OrgContractType]  WITH CHECK ADD  CONSTRAINT [FK_OrgContractType_OrgContractType] FOREIGN KEY([OrgId])
REFERENCES [dbo].[OrganizationInfo] ([OrganizationId])
GO

ALTER TABLE [dbo].[OrgContractType] CHECK CONSTRAINT [FK_OrgContractType_OrgContractType]
GO

ALTER TABLE [dbo].[OrgContractType]  WITH CHECK ADD  CONSTRAINT [FK_OrgContractType_OrgContractType_UpdatedBy] FOREIGN KEY([UpdatedBy])
REFERENCES [dbo].[UserInfo] ([UserId])
GO

ALTER TABLE [dbo].[OrgContractType] CHECK CONSTRAINT [FK_OrgContractType_OrgContractType_UpdatedBy]
GO

ALTER TABLE [dbo].[OrgContractType]  WITH CHECK ADD  CONSTRAINT [FK_OrgContractType_UserInfo_CreatedBy] FOREIGN KEY([CreatedBy])
REFERENCES [dbo].[UserInfo] ([UserId])
GO

ALTER TABLE [dbo].[OrgContractType] CHECK CONSTRAINT [FK_OrgContractType_UserInfo_CreatedBy]
GO

ALTER TABLE [dbo].[OrgContractType]  WITH CHECK ADD  CONSTRAINT [FK_OrgContractType_UserInfo_DeletedBy] FOREIGN KEY([DeletedBy])
REFERENCES [dbo].[UserInfo] ([UserId])
GO

ALTER TABLE [dbo].[OrgContractType] CHECK CONSTRAINT [FK_OrgContractType_UserInfo_DeletedBy]
GO





update sp: sp.OrgPlayerContractStatus.Get
 sp.OrgPlayerContractStatus.Update
 sp.OrgContractType.Get
 sp.OrgContractType.Update
sp.OrgContractTypeDetail.Get

--====== 10-Feb-2016 ==========
alter table [OrgPlayerContractStatus] add ContractSignedDate datetime null

ALTER TABLE EventMeta ADD SeasonId INT;
ALTER TABLE EventMeta ADD CONSTRAINT Fk_EventMeta_OrgSeason FOREIGN KEY (SeasonId) 
	REFERENCES OrgSeason (SeasonId);

	
--====== 11-Feb-2016 ==========
Insert into MeasurementMap(MeasurementTypeId, MeasurementUnitId,CreatedDate)
VALUES
	((Select TypeId from MeasurementType Where MeasurementName = 'Speed'), (Select MeasurementId from MeasurementUnit Where UnitName = 'Kilometersperhour'), GETUTCDATE()),
	((Select TypeId from MeasurementType Where MeasurementName = 'Speed'), (Select MeasurementId from MeasurementUnit Where UnitName = 'Milesperhour'), GETUTCDATE())
	
Alter Table EventMeta
Add SeasonId INT

Alter Table EventMeta
Add Constraint Fk_EventMeta_OrgSeason_SeasonId Foreign Key (SeasonId) References OrgSeason(SeasonId)

Alter Table PBTemplateActivity
Add UseSet BIT
Alter Table PBActivity
Add UseSet BIT

--====== 12-Feb-2016 ==========
Insert into EmailAccount(Email, DisplayName, Host, Port, Username, Password, EnableSsl, UseDefaultCredentials)
Values
	('no-reply1@ppnsports.com','PPN Sports','smtp.gmail.com',587,'no-reply1@ppnsports.com','2014radiant!3live',1,0 )

Update MessageTemplate Set EmailAccountId = (Select Id from EmailAccount Where Email = 'no-reply1@ppnsports.com' ) Where Name in ('OrgInvitation','EventInviteesMail','EvaluationInviteesMail','EventSignupResponse','EventChangedNotifyMail','EventDeletedNotifyMail','TryoutStatusChangedNotifyMail','CoachAssignedToTeamNotifyMail','CoachDeletedFromTeamNotifyMail','EventStatusChangedNotifyMail')