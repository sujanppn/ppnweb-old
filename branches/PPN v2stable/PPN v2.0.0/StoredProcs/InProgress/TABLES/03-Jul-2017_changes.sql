--== 03-Jul-2017 =============
ALTER TABLE PBTemplateActivity ADD AllowMultiRepsMeasurement BIT;

ALTER TABLE PBActivity ADD AllowNegativeMeasurement1 BIT, AllowNegativeMeasurement2 BIT,AllowNegativeMeasurement3 BIT;

--====04-Jul-2017 ============
ALTER TABLE OrgMembershipBill ADD BillDueDate DATETIME;

--======== 05-Jul-2017 ============

ALTER VIEW [dbo].[VW_UserProfile]
AS
SELECT UI.UserId , firstname , LastName
    ,  (UPPER(UI.LastName) + ', ' + CASE WHEN ISNULL(UI.FirstName,'') = ''  THEN '' ELSE UPPER(LEFT(UI.FirstName, 1)) + RIGHT(UI.FirstName,  LEN(UI.FirstName) - 1)END)  AS fullName
    ,  (ISNULL(UI.FirstName,'') + ' ' + ISNULL(UI.LastName,'') )  AS fullName1
    , UI.UserEmail, UI.EditionCategoryId, UP.BirthDate, UP.UserProfileImage, UP.SportsId, UP.Height, UP.Weight, UP.WeightUnitId
    ,UP.PhoneNumber, UP.CellNumber, UP.HighSchoolGraduation, UI.CreatedDate
FROM	   
    [dbo].[UserInfo] UI WITH (NOLOCK)
LEFT JOIN
    [dbo].[UserProfile] UP WITH (NOLOCK)
    ON UP.UserId = UI.UserId
	AND UP.DeletedDate IS NULL
WHERE
	UI.DeletedDate IS NULL
	
--======= 10-Jul-2017 ================
-- to get all users (deleted users also)	

ALTER  VIEW [dbo].[VW_AllUserProfile]
AS
SELECT UI.UserId , firstname , LastName
    ,  (UPPER(UI.LastName) + ', ' + CASE WHEN ISNULL(UI.FirstName,'') = ''  THEN '' ELSE UPPER(LEFT(UI.FirstName, 1)) + RIGHT(UI.FirstName,  LEN(UI.FirstName) - 1)END)  AS fullName
    ,  (ISNULL(UI.FirstName,'') + ' ' + ISNULL(UI.LastName,'') )  AS fullName1
    , UI.UserEmail, UI.EditionCategoryId, UP.BirthDate, UP.UserProfileImage, UP.SportsId, UP.Height, UP.Weight, UP.WeightUnitId
    ,UP.PhoneNumber, UP.CellNumber, UP.HighSchoolGraduation, UI.CreatedDate, UI.DeletedDate
FROM	   
    [dbo].[UserInfo] UI WITH (NOLOCK)
LEFT JOIN
    [dbo].[UserProfile] UP WITH (NOLOCK)
    ON UP.UserId = UI.UserId
	AND UP.DeletedDate IS NULL
	
--============
create NONCLUSTERED INDEX IX_EventInvitees_DeletedDate ON EventInvitees(InviteeCode,InviteeType) WHERE DeletedDate is not null;

--============= 12-Jul-2017 ============


ALTER VIEW [dbo].[VW_EventInvitees] AS
SELECT EI.EventMetaId, EI.InviteeType,EI.InviteeCode
    ,(CASE WHEN OP.PlayerId IS NOT NULL THEN OP.UserId WHEN OC.CoachId IS NOT NULL THEN OC.UserId WHEN OGM.OrgGroupMemberId IS NOT NULL THEN OGM.UserId
	   WHEN OST.TeamRosterId IS NOT NULL THEN OP1.UserId END) AS UserId
FROM	   
    EventInvitees EI
LEFT JOIN
    OrgPlayer OP
    ON OP.PlayerId = EI.InviteeCode
    AND EI.InviteeType = 'P'
LEFT JOIN
    OrganizationCoach OC
    ON OC.CoachId = EI.InviteeCode
    AND EI.InviteeType = 'C'
LEFT JOIN
    OrgSeasonTeamRoster OST
    ON OST.SeasonTeamId = EI.InviteeCode
    AND EI.InviteeType = 'T'
LEFT JOIN
    OrgPlayer OP1
    ON OP1.PlayerId = OST.PlayerId
    AND OP1.DeletedDate IS NULL
LEFT JOIN
    OrgGroupMember OGM
    ON OGM.OrgGroupId = EI.InviteeCode
    AND EI.InviteeType = 'G'
WHERE
    EI.DeletedDate IS NULL
	
ALTER TABLE EVENTMETA ADD RecurrenceEndDate DATETIME;


--============ 19-Jul-2017 ===
/*
CREATE TABLE [dbo].[OrgMembershipPaymentDtl](
	[OrgMembershipPaymentDtlId] [int] IDENTITY(1,1) NOT NULL,
	[OrgMembershipPaymentId] [int] NULL,
	[OrgMembershipBillId] [int] NULL,
 CONSTRAINT [PK_OrgMembershipPaymentDtl] PRIMARY KEY CLUSTERED 
(
	[OrgMembershipPaymentDtlId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

ALTER TABLE [dbo].[OrgMembershipPaymentDtl]  WITH CHECK ADD  CONSTRAINT [FK_OrgMembershipPaymentDtl_OrgMembershipBill] FOREIGN KEY([OrgMembershipBillId])
REFERENCES [dbo].[OrgMembershipBill] ([OrgMembershipBillId])
GO

ALTER TABLE [dbo].[OrgMembershipPaymentDtl] CHECK CONSTRAINT [FK_OrgMembershipPaymentDtl_OrgMembershipBill]
GO

ALTER TABLE [dbo].[OrgMembershipPaymentDtl]  WITH CHECK ADD  CONSTRAINT [FK_OrgMembershipPaymentDtl_OrgMembershipPayment] FOREIGN KEY([OrgMembershipPaymentId])
REFERENCES [dbo].[OrgMembershipPayment] ([OrgMembershipPaymentId])
GO

ALTER TABLE [dbo].[OrgMembershipPaymentDtl] CHECK CONSTRAINT [FK_OrgMembershipPaymentDtl_OrgMembershipPayment]
GO*/

--================= 21-Jul-2017 ==============

CREATE TABLE [dbo].[OrgSalesAgentPayment](
	[OrgSalesAgentPaymentId] INT IDENTITY(1,1) NOT NULL,
	[OrganizationId] INT NULL,
	SalesAgentId 			INT,
	[Amount] NUMERIC(12,2),
	[ReferenceFile] [VARCHAR](max) NULL,
	[ReferenceFileCode] [VARCHAR](200) NULL,
	[CreatedDate] [DATETIME] NULL,
	[CreatedBy] [int] NULL,
	[PaidDate] [datetime] NULL,
	[PaidBy] [int] NULL,
	[ApprovedBy] [int] NULL,
	[ApprovedDate] [datetime] NULL,
	[PaymentType] [VARCHAR](30) NULL,
	[TransactionNo] [VARCHAR](50) NULL,
	[BankName] [varchar](100) NULL,
	[AccountName] [varchar](50) NULL,
	[BankBranchAddress] [varchar](500) NULL,
	[AccountNumber] [varchar](50) NULL,
	[PaymentStatusId] [int] NULL,
	[RefundedAmount] [money] NULL,
 );
 
ALTER TABLE [dbo].[OrgSalesAgentPayment] ADD  CONSTRAINT PKOrgSalesAgentPayment PRIMARY KEY (OrgSalesAgentPaymentId);

ALTER TABLE [dbo].[OrgSalesAgentPayment] ADD  CONSTRAINT [FKOrgSalesAgentPayment_UserInfo1] FOREIGN KEY([CreatedBy])
	REFERENCES [dbo].[UserInfo] ([UserId])

ALTER TABLE [dbo].[OrgSalesAgentPayment] ADD  CONSTRAINT [FKOrgSalesAgentPayment_OrganizationInfo] FOREIGN KEY([OrganizationId])
	REFERENCES [dbo].[OrganizationInfo] ([OrganizationId]);
ALTER TABLE [dbo].[OrgSalesAgentPayment] ADD  CONSTRAINT [FKOrgSalesAgentPayment_SalesAgent] FOREIGN KEY([SalesAgentId])
	REFERENCES [dbo].[SalesAgent] ([SalesAgentId]);




