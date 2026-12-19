--===== 14-Jul-2016 ==============

-- count the total Player license for the OrgLicense
CREATE VIEW VWTotalOrgPlayerLicense
AS
SELECT OrgLicenseId, SUM(ISNULL(NumberOfPlayerLicense,0)) TotalPlayerLicense
FROM
	[dbo].[OrgLicenseDtl] WITH (NOLOCK)
WHERE
	CAST(GETUTCDATE() AS DATE) BETWEEN CAST(EffectiveFromDate AS DATE) AND CAST(ISNULL(EffectiveToDate,GETUTCDATE()) AS DATE)
GROUP BY OrgLicenseId

-- count the Total Player License used FROM OrgLicense
CREATE VIEW VWTotalOrgPlayerLicenseUsed
AS
SELECT OrgLicenseId, COUNT(OrgLicenseForPlayerId) AS TotalUsedLicense
FROM
	[dbo].[OrgLicenseForPlayer] WITH (NOLOCK)
WHERE
	CAST(GETUTCDATE() AS DATE) BETWEEN CAST(EffectiveFromDate AS DATE) AND CAST(ISNULL(EffectiveToDate,GETUTCDATE()) AS DATE)
GROUP BY OrgLicenseId

--=========
CREATE VIEW VWAvailableOrgPlayerLicense
AS
SELECT VTL.OrgLicenseId, (VTL.TotalPlayerLicense - VTLU.TotalUsedLicense) AS AvailablePlayerLicense
FROM
	VWTotalOrgPlayerLicense VTL
INNER JOIN
	VWTotalOrgPlayerLicenseUsed VTLU
	ON VTL.OrgLicenseId = VTLU.OrgLicenseId

--========================= 15-Jul-2016 ===========================================

Insert into NotificationTemplate(Code, TriggerCondition, Title, Text, TextMobile, SendIN, Sender)
Values
	 ('SUR0001','Survey not completed', 'Survey not filled yet', 'You haven''t filled the survey form for event %EVENTNAME%','You haven''t filled the survey form for event %EVENTNAME%', 'web','Organization')
	 

--========================= 18-Jul-2016 ===========================================

Update NotificationTemplate Set TextMobile = '%EVENTNAME% starts in %REMINDERTIME% minutes. StartDate: %STARTDATE%' Where Code = 'CAL0018'

ALTER TABLE LicenseTypeDtl ADD PlayerLicenseRate MONEY;

UPDATE
  LicenseTypeDtl
SET 
	PlayerLicenseRate = 5
WHERE LicenseTypeId = (select LicenseTypeId FROM LicenseType where LookupName ='enterprise');

--=======


ALTER VIEW [dbo].[VWLicense]
AS
WITH License AS
(SELECT ROW_NUMBER() OVER (PARTITION BY LD.LicenseTypeId,LD.LicenseSubTypeId ORDER BY LD.EffectiveDate DESC) AS RowNumber,
	L.LicenseTypeId, L.EditionCategoryId, L.LicenseTypeName, L.LookupName AS LicenseTypeLookUp, L.LicenseDescription, L.CssClass, L.IsActive,
	LS.LicenseSubTypeId, LS.LicenseSubTypeName, LS.LookupName AS LicenseSubTypeLookup,
	LD.LicenseTypeDtlId, LD.BasePrice, LD.PricePerAdditionTeam,LD.PricePerAdditionPlayer, LD.MaxPlayerAllowed,LD.IsDiscountPercent, LD.DiscountValue
	, LD.IsTrialAllowed, LD.TrialDays, LD.EffectiveDate, LD.Remarks, LD.PlayerLicenseRate
FROM 
	[dbo].[LicenseType] L WITH (NOLOCK)
INNER JOIN
	[dbo].[LicenseTypeDtl] LD WITH (NOLOCK)
	ON L.LicenseTypeId = LD.LicenseTypeId
LEFT JOIN
	[dbo].[LicenseSubType] LS WITH (NOLOCK)
	ON LS.LicenseSubTypeId = LD.LicenseSubTypeId
	AND LS.IsActive = 1
WHERE
	CAST(GETUTCDATE() AS DATE) >= CAST(LD.EffectiveDate AS DATE)
)
SELECT LicenseTypeId, EditionCategoryId, LicenseTypeName, LicenseTypeLookUp, LicenseDescription, CssClass, IsActive,
	LicenseSubTypeId, LicenseSubTypeName, LicenseSubTypeLookup,
	LicenseTypeDtlId, BasePrice, PricePerAdditionTeam, PricePerAdditionPlayer, MaxPlayerAllowed,IsDiscountPercent, DiscountValue
	, IsTrialAllowed, TrialDays, EffectiveDate, Remarks,PlayerLicenseRate
FROM License
WHERE 
	RowNumber = 1
	
--========================= 19-Jul-2016 ===========================================

Alter Table OrganizationInfo
Add PPNDomain VARCHAR(200)

Update OrganizationInfo Set PPNDomain = OrganizationName

Alter Table OrganizationInfo
Add Constraint UC_PPNDomain UNIQUE (PPNDomain)

--========= 20-Jul-2016 ======

SELECT * FROM OrgDesignation

INSERT INTO OrgDesignation (DesignationName, DisplayOrder, IsActive, CreatedDate)
VALUES
	('Area Director', 1, 1, GETUTCDATE()),
	('State Director', 1, 1, GETUTCDATE()),
	('Regional Director', 1, 1, GETUTCDATE()),
	('National Director', 1, 1, GETUTCDATE()),
	('College Scout', 1, 1, GETUTCDATE());


INSERT INTO OrgDesignation (DesignationName, DisplayOrder, IsActive, CreatedDate)
VALUES
	('Vendor', 1, 1, GETUTCDATE()),
	('State Coach', 1, 1, GETUTCDATE()),
	('National Team Coach', 1, 1, GETUTCDATE()),
	('Sports Performance Director', 1, 1, GETUTCDATE());

--======== 21-Jul-2016 =======

ALTER VIEW  [dbo].[VWActiveOrgLicenseEffectiveDate]
AS
SELECT 
	O.OrgLicenseId,O.OrganizationId, O.LicenseTypeId,O.LicenseSubTypeId, O.IsEnterPrise, MIN(OD.EffectiveFromDate) AS EffectiveFromDate
	,MAX(OD.EffectiveToDate) AS EffectiveToDate
FROM 
	dbo.OrgLicenseDtl OD WITH (NOLOCK)
INNER JOIN
	dbo.OrgLicense O WITH (NOLOCK)
	ON O.OrgLicenseId = OD.OrgLicenseId
WHERE
	CAST(GETUTCDATE() AS DATE) BETWEEN CAST(OD.EffectiveFromDate AS DATE) AND CAST(OD.EffectiveToDate AS DATE)
GROUP BY
	O.OrgLicenseId,O.OrganizationId, O.LicenseTypeId, O.LicenseSubTypeId, O.IsEnterPrise
	
-- to add multiple designation for organization management
CREATE TABLE [dbo].[OrganizationManagementDetail](
	[OrgManagementDetailId] [int] IDENTITY(1,1) NOT NULL,
	[ManagementId] [int] NULL,
	[DesignationId] [int] NULL,
	[CreatedBy] [int] NULL,
	[CreatedDate] [datetime] NULL,
PRIMARY KEY CLUSTERED 
(
	[OrgManagementDetailId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

ALTER TABLE [dbo].[OrganizationManagementDetail]  WITH CHECK ADD FOREIGN KEY([DesignationId])
REFERENCES [dbo].[OrgDesignation] ([DesignationId])
GO

ALTER TABLE [dbo].[OrganizationManagementDetail]  WITH CHECK ADD FOREIGN KEY([ManagementId])
REFERENCES [dbo].[OrganizationManagement] ([ManagementId])
GO


--========
ALTER TABLE PlayerLicenseDtl ADD TotalPeriodInMonth INT;

--== 22-Jul-2016 =======
create table RecruitingCoach(
RecruitingCoachId int Identity Not null,
OrganizationId int,
Address varchar(300),
PhoneNo varchar(25),
Email varchar(300),
Institute varchar(300),
DesignationId int,
Notes varchar(max),
CreatedBy int,
CreatedDate datetime,
);

alter table RecruitingCoach
add constraint PkRecruitingCoach primary key (RecruitingCoachId);

alter table RecruitingCoach
add constraint FkRecruitingCoach_OrganizationInfo foreign key(OrganizationId) references organizationinfo(organizationid);

alter table RecruitingCoach
add constraint FkRecruitingCoach_OrgDesignation foreign key(DesignationId) references orgdesignation(DesignationId);

alter table RecruitingCoach
add constraint FkRecruitingCoach_UserInfo foreign key(CreatedBy) references userinfo(userid);


Alter Table UserLibrary
Add ShowInProfile BIT, IsPublic BIT
GO
sp_rename 'UserLibrary.FileSizeInKB', 'FileSizeInBytes', 'column'
GO
Alter Table UserLibrary
Alter Column FileSizeInBytes BIGINT
Go
Alter Table UserLibrary
Add FileGuid UNIQUEIDENTIFIER
GO

--========
ALTER TABLE OrgPlayer ADD Notes VARCHAR(1024)