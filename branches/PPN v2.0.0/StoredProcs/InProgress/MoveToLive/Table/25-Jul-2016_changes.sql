--======== 25-Jul-2016 ============
ALTER VIEW  [dbo].[VWOrgLicense]
AS
SELECT 
	O.OrgLicenseId,O.OrganizationId, O.LicenseTypeId, O.LicenseSubTypeId, SUM(OD.NumberOfTeams) AS NumberOfTeams, SUM(OD.NumberOfPlayerLicense) AS NumberOfPlayerLicense, SUM(OD.NumberOfPlayers) AS NumberOfPlayers
FROM 
	dbo.OrgLicenseDtl OD WITH (NOLOCK)
INNER JOIN
	dbo.OrgLicense O WITH (NOLOCK)
	ON O.OrgLicenseId = OD.OrgLicenseId
WHERE
	CAST(GETUTCDATE() AS DATE) BETWEEN CAST(OD.EffectiveFromDate AS DATE) AND CAST(OD.EffectiveToDate AS DATE)
GROUP BY
	O.OrgLicenseId,O.OrganizationId, O.LicenseTypeId, O.LicenseSubTypeId

--======= Organization License For Player  =====
CREATE VIEW VWOrgLicenseForPlayer
AS
SELECT OL.OrgLicenseId, OL.OrganizationId, OL.LicenseTypeId, OL.LicenseSubTypeId
	,OLP.OrgLicenseForPlayerId, OLP.UserId, OLP.Remarks, OLP.EffectiveFromDate, OLP.EffectiveToDate
FROM 
	[dbo].[OrgLicense] OL WITH (NOLOCK)
INNER JOIN
	[dbo].[OrgLicenseForPlayer] OLP WITH (NOLOCK)
	ON OL.OrgLicenseId = OLP.OrgLicenseId
WHERE
	CAST(GETUTCDATE() AS DATE) BETWEEN CAST(OLP.EffectiveFromDate AS DATE) AND CAST(OLP.EffectiveToDate AS DATE)
	
--===== 26-Jul-2016 ============
create table RecruitingCoach(
RecruitingCoachId int Identity Not null,
CoachName varchar(300),
OrganizationId int,
Address varchar(300),
PhoneNo varchar(25),
Email varchar(300),
Institute varchar(300),
CoachTitleId int,
Notes varchar(max),
CreatedBy int,
CreatedDate datetime,
);

alter table RecruitingCoach
add constraint PkRecruitingCoach primary key (RecruitingCoachId);

alter table RecruitingCoach
add constraint FkRecruitingCoach_OrganizationId foreign key(OrganizationId) references organizationinfo(organizationid);

alter table RecruitingCoach
add constraint FkRecruitingCoach_CoachTitleId foreign key(CoachTitleId) references coachTitle(CoachTitleId);

alter table RecruitingCoach
add constraint FkRecruitingCoach_userid foreign key(CreatedBy) references userinfo(userid);

alter table RecruitingCoach
add SportsId int

alter table RecruitingCoach
add constraint FkRecruitingCoach_SportsId foreign key(SportsId) references sportstype(SportsId);


--===== 26-Jul-2016 ============
 CREATE TABLE PlayerLicensePayment
(
	PlayerLicensePaymentId		INT IDENTITY
	,PlayerLicenseId		INT
	,LicenseRate			MONEY
	,TotalMonth				INT
	,EffectiveFromDate		DATETIME
	,EffectiveToDate		DATETIME
	,TotalLicensePrice		MONEY
	,Remarks				 VARCHAR(500)
	,PaymentStatus varchar(20)
	,PaymentMethodSystemName varchar(max) 
	,VatNumber varchar(100) 
	,VatBillNumber varchar(100) 
	,VatAmount money 
	,DiscountAmt money 
	,CardType nvarchar(max) 
	,CardName nvarchar(max) 
	,CardNumber nvarchar(max) 
	,MaskedCreditCardNumber nvarchar(max) 
	,CardCvv2 nvarchar(max) 
	,CardExpirationMonth nvarchar(max) 
	,CardExpirationYear nvarchar(max) 
	,AuthorizationTransactionId nvarchar(max) 
	,AuthorizationTransactionCode nvarchar(max) 
	,AuthorizationTransactionResult nvarchar(max) 
	,CaptureTransactionId nvarchar(max) 
	,CaptureTransactionResult nvarchar(max) 
);
ALTER TABLE PlayerLicensePayment ADD CONSTRAINT PK_PlayerLicensePayment PRIMARY KEY (PlayerLicensePaymentId);
ALTER TABLE PlayerLicensePayment ADD CONSTRAINT PK_PlayerLicensePayment_PlayerLicense FOREIGN KEY (PlayerLicenseId)
	REFERENCES PlayerLicense(PlayerLicenseId);
	
	
	
CREATE TABLE OrgLicensePayment
(
	OrgLicensePaymentId		INT IDENTITY
	,OrgLicenseId			INT
	,NumberOfTeams			INT
	,TeamRate				MONEY
	,NumberOfPlayers		INT
	,PlayerRate				MONEY
	,NumberOfPlayerLicense	INT
	,PlayerLicenseRate		MONEY
	,TotalMonth				INT
	,EffectiveFromDate		DATETIME
	,EffectiveToDate		DATETIME
	,TotalLicensePrice		MONEY
	,Remarks				 VARCHAR(500)
	,PaymentStatus varchar(20)
	,PaymentMethodSystemName varchar(max) 
	,VatNumber varchar(100) 
	,VatBillNumber varchar(100) 
	,VatAmount money 
	,DiscountAmt money 
	,CardType nvarchar(max) 
	,CardName nvarchar(max) 
	,CardNumber nvarchar(max) 
	,MaskedCreditCardNumber nvarchar(max) 
	,CardCvv2 nvarchar(max) 
	,CardExpirationMonth nvarchar(max) 
	,CardExpirationYear nvarchar(max) 
	,AuthorizationTransactionId nvarchar(max) 
	,AuthorizationTransactionCode nvarchar(max) 
	,AuthorizationTransactionResult nvarchar(max) 
	,CaptureTransactionId nvarchar(max) 
	,CaptureTransactionResult nvarchar(max) 
);
ALTER TABLE OrgLicensePayment ADD CONSTRAINT PK_OrgLicensePayment PRIMARY KEY (OrgLicensePaymentId);
ALTER TABLE OrgLicensePayment ADD CONSTRAINT PK_OrgLicensePayment_OrgLicense FOREIGN KEY (OrgLicenseId)
	REFERENCES OrgLicense(OrgLicenseId);
	
	
--============== 

select OrganizationId, UserId, MAX(Effectivedate) EffectiveDate from OrgUserStatus  
where 
	organizationid = 2 
	AND CAST(EffectiveDate AS DATE) < CAST(GETUTCDATE() AS DATE)
group by  OrganizationId, UserId

--============== 27-Jul -2016 =========
ALTER TABLE DateTimeUtil.Timezone ADD ShortName VARCHAR(10);
UPDATE
	DateTimeUtil.Timezone
SET 
	ShortName = 'NPT'
	,StandardName = 'Nepal Normalzeit'
WHERE 
	Identifier = 'Nepal Standard Time';
UPDATE
	DateTimeUtil.Timezone
SET 
	ShortName = 'CST'
	,StandardName = 'Central Normalzeit'
WHERE 
	Identifier = 'Central Standard Time';

UPDATE
	DateTimeUtil.Timezone
SET 
	ShortName = 'HST'
	,StandardName = 'Hawaii Normalzeit'
WHERE 
	Identifier = 'Hawaiian Standard Time';

UPDATE
	DateTimeUtil.Timezone
SET 
	ShortName = 'AKST'
	,StandardName = 'Alaska Normalzeit'
WHERE 
	Identifier = 'Alaskan Standard Time';

UPDATE
	DateTimeUtil.Timezone
SET 
	ShortName = 'PST'
	,StandardName = 'Pacific Normalzeit'
WHERE 
	Identifier = 'Pacific Standard Time';

UPDATE
	DateTimeUtil.Timezone
SET 
	StandardName = 'Mountain Normalzeit'
	,ShortName = 'MST'
WHERE 
	Identifier = 'Mountain Standard Time';

UPDATE
	DateTimeUtil.Timezone
SET 
	ShortName = 'EST'
	,StandardName = 'Eastern Normalzeit'
WHERE 
	Identifier = 'Eastern Standard Time';
	

INSERT INTO MeasurementMap
(MeasurementTypeId, MeasurementUnitId, IsActive, IsDefault, CreatedBy,CreatedDate)
VALUES
((SELECT TypeId FROM MeasurementType WHERE LookUpName = 'percent'), 
	(SELECT MeasurementId FROM MeasurementUnit WHERE LookUpName = 'numeric')
	,1, null, null, GETUTCDATE())



Update MessageTemplate
Set Body = '<p>Do not reply to this message. Your message will not be received.</p><p>Hi %FULLNAME%,</p>

<p>&nbsp; &nbsp; &nbsp; &nbsp; &nbsp; You have been invited to the &nbsp;"%EVENTNAME%" on &nbsp;%EVENTDATE%.</p>

<p>To join the event, please click <a href="%WEBURL%/WEB/JoinEvent?confirm=%ConfirmGuid%&guid=%EventGuid%&&iid=%EventId%">here</a>.</p>
<p>%CUSTOMMESSAGE%</p>
<p>%FROMNAME%</p>

<p>%ORGNAME%</p>
<br/><br/><p>Don''t want to receive email from us? <a href="%WEBURL%/Unsubscribe?id=%UnsubEmail%">Unsubscribe</a></p>'

Where Name ='EvaluationInviteesMail'

--==========
--===============28-JUL-2016 ==========
CREATE TABLE PlayerLicenseBill
(
	PlayerLicenseBillId		INT IDENTITY
	,PlayerLicenseId		INT
	,LicenseRate			MONEY
	,TotalMonth				INT
	,EffectiveFromDate		DATETIME
	,EffectiveToDate		DATETIME
	,TotalLicensePrice		MONEY
	,Remarks				VARCHAR(500)
	,IsProceedForPayMent	BIT
);
ALTER TABLE PlayerLicenseBill ADD CONSTRAINT PK_PlayerLicenseBill PRIMARY KEY (PlayerLicenseBillId);
ALTER TABLE PlayerLicenseBill ADD CONSTRAINT PK_PlayerLicenseBill_PlayerLicense FOREIGN KEY (PlayerLicenseId)
	REFERENCES PlayerLicense(PlayerLicenseId);
	
	
	
CREATE TABLE OrgLicenseBill
(
	OrgLicenseBillId		INT IDENTITY
	,OrgLicenseId			INT
	,NumberOfTeams			INT
	,TeamRate				MONEY
	,NumberOfPlayers		INT
	,PlayerRate				MONEY
	,NumberOfPlayerLicense	INT
	,PlayerLicenseRate		MONEY
	,TotalMonth				INT
	,EffectiveFromDate		DATETIME
	,EffectiveToDate		DATETIME
	,TotalLicensePrice		MONEY
	,Remarks				VARCHAR(500)
	,IsProceedForPayMent	BIT
);
ALTER TABLE OrgLicenseBill ADD CONSTRAINT PK_OrgLicenseBill PRIMARY KEY (OrgLicenseBillId);
ALTER TABLE OrgLicenseBill ADD CONSTRAINT PK_OrgLicenseBill_OrgLicense FOREIGN KEY (OrgLicenseId)
	REFERENCES OrgLicense(OrgLicenseId);
	
CREATE TABLE OrgLicenseExceedBill
(
	OrgLicenseExceedBillId		INT IDENTITY
	,OrgLicenseId			INT
	,ExceedPlayers		INT
	,PlayerRate				MONEY
	,TotalMonth				INT
	,EffectiveFromDate		DATETIME
	,EffectiveToDate		DATETIME
	,TotalLicensePrice		MONEY
	,Remarks				VARCHAR(500)
	,IsProceedForPayMent	BIT
);
ALTER TABLE OrgLicenseExceedBill ADD CONSTRAINT PK_OrgLicenseExceedBill PRIMARY KEY (OrgLicenseExceedBillId);
ALTER TABLE OrgLicenseExceedBill ADD CONSTRAINT PK_OrgLicenseExceedBill_OrgLicense FOREIGN KEY (OrgLicenseId)
	REFERENCES OrgLicense(OrgLicenseId);
