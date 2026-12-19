--==================== 2-Aug-2016 ==============================

--Update and Insert SignUp flag, AttendanceFlag of InviteesAttendance that has Attended in Tryout
BEGIN TRANSACTION
Update IA SET IA.AttendanceFlag = 1
				FROM Tryouts T 
				LEFT JOIN InviteesAttendance IA 
				ON T.EventMetaId = IA.EventMetaId 
					AND T.UserId = IA.UserID 	
					AND IA.DeletedDate IS NULL
				WHERE
					T.HasAttended = 1
					AND T.DeletedDate IS NULL
					AND ISNULL(IA.AttendanceFlag,0) = 0

INSERT INTO InviteesAttendance (EventMetaId, UserID, IsSignUped, AcceptEvent, AttendanceFlag, SignUpDate, SignupBy)

Select T.EventMetaId, T.UserId, (CASE WHEN EM.IsSignUpRequired = 1 THEN 1 ELSE 0 END), (CASE WHEN EM.IsSignUpRequired <> 1 THEN 1 ELSE 0 END), 1, ISNULL(T.UpdatedDate, T.CreateDate), T.UserId
				FROM Tryouts T
				JOIN EventMeta EM ON T.EventMetaId = EM.EventMetaId
				LEFT JOIN InviteesAttendance IA 
				ON T.EventMetaId = IA.EventMetaId 
					AND T.UserId = IA.UserID 	
					AND IA.DeletedDate IS NULL
				WHERE
					T.HasAttended = 1
					AND T.DeletedDate IS NULL
					AND ISNULL(IA.AttendanceFlag,0) = 0
					AND IA.InviteesAttendanceId IS NULL

Select T.* FROM Tryouts T 
				LEFT JOIN InviteesAttendance IA 
				ON T.EventMetaId = IA.EventMetaId 
					AND T.UserId = IA.UserID 	
					AND IA.DeletedDate IS NULL
				WHERE
					T.HasAttended = 1
					AND T.DeletedDate IS NULL
					AND ISNULL(IA.AttendanceFlag,0) = 0
					AND IA.InviteesAttendanceId IS NULL
COMMIT TRANSACTION

--Update and Insert SignUp flag, AttendanceFlag of InviteesAttendance that has 'J' InviteesStatus in Tryout and has data of Evaluation and Event.CheckAttendance is true
Begin Transaction
Update IA SET IA.AttendanceFlag = 1, IA.IsSignUped = (CASE WHEN EM.IsSignUpRequired = 1 THEN 1 ELSE 0 END), IA.AcceptEvent = (CASE WHEN EM.IsSignUpRequired <> 1 THEN 1 ELSE 0 END) 
	from Tryouts T
	join EventMeta EM ON T.EventMetaId = EM.EventMetaId
	join PlayerActivityMeasurement PAM ON T.TryoutId = PAM.TryoutId
	LEFT JOIN InviteesAttendance IA 
				ON T.EventMetaId = IA.EventMetaId 
					AND T.UserId = IA.UserID 	
					AND IA.DeletedDate IS NULL
	Where
		EM.CheckAttendance  = 1
		AND EM.DeletedDate IS NULL
		AND T.InviteStatus = 'J' 
		AND T.DeletedDate IS NULL
		AND PAM.DeletedDate IS NULL

INSERT INTO InviteesAttendance (EventMetaId, UserID, IsSignUped, AcceptEvent, AttendanceFlag, SignUpDate, SignupBy)
Select DISTINCT T.EventMetaId, T.UserId, (CASE WHEN EM.IsSignUpRequired = 1 THEN 1 ELSE 0 END), (CASE WHEN EM.IsSignUpRequired <> 1 THEN 1 ELSE 0 END), 1, ISNULL(T.UpdatedDate, T.CreateDate), T.UserId
	from Tryouts T
	join EventMeta EM ON T.EventMetaId = EM.EventMetaId
	join PlayerActivityMeasurement PAM ON T.TryoutId = PAM.TryoutId
	LEFT JOIN InviteesAttendance IA 
				ON T.EventMetaId = IA.EventMetaId 
					AND T.UserId = IA.UserID 	
					AND IA.DeletedDate IS NULL
	Where
		EM.CheckAttendance  = 1
		AND EM.DeletedDate IS NULL
		AND T.InviteStatus = 'J' 
		AND T.DeletedDate IS NULL
		AND PAM.DeletedDate IS NULL
		AND IA.InviteesAttendanceId IS NULL
Commit Transaction

--Update and Insert SignUp flag of InviteesAttendance that has 'J' InviteesStatus in Tryout
Begin Transaction
Update IA SET IA.IsSignUped = (CASE WHEN EM.IsSignUpRequired = 1 THEN 1 ELSE 0 END), IA.AcceptEvent = (CASE WHEN EM.IsSignUpRequired <> 1 THEN 1 ELSE 0 END)
--Select DISTINCT T.EventMetaId, T.UserId, (CASE WHEN EM.IsSignUpRequired = 1 THEN 1 ELSE 0 END), (CASE WHEN EM.IsSignUpRequired <> 1 THEN 1 ELSE 0 END), ISNULL(T.UpdatedDate, T.CreateDate), T.UserId
				FROM Tryouts T 
				JOIN EventMeta EM ON T.EventMetaId = EM.EventMetaId
				LEFT JOIN InviteesAttendance IA 
				ON T.EventMetaId = IA.EventMetaId 
					AND T.UserId = IA.UserID 	
					AND IA.DeletedDate IS NULL
				WHERE
					T.InviteStatus = 'J'
					AND T.DeletedDate IS NULL
					AND IA.IsSignUped = 0
					and IA.AcceptEvent = 0

INSERT INTO InviteesAttendance (EventMetaId, UserID, IsSignUped, AcceptEvent, SignUpDate, SignupBy)
Select DISTINCT T.EventMetaId, T.UserId, (CASE WHEN EM.IsSignUpRequired = 1 THEN 1 ELSE 0 END), (CASE WHEN EM.IsSignUpRequired <> 1 THEN 1 ELSE 0 END), ISNULL(T.UpdatedDate, T.CreateDate), T.UserId
				FROM Tryouts T 
				JOIN EventMeta EM ON T.EventMetaId = EM.EventMetaId
				LEFT JOIN InviteesAttendance IA 
				ON T.EventMetaId = IA.EventMetaId 
					AND T.UserId = IA.UserID 	
					AND IA.DeletedDate IS NULL
				WHERE
					T.InviteStatus = 'J'
					AND EM.DeletedDate IS NULL
					AND T.DeletedDate IS NULL
					AND IA.InviteesAttendanceId IS NULL
Commit Transaction

--========== 03-Aug-2016 =========
--==== 03-Aug-2016 =======
ALTER VIEW [dbo].[VWAvailableOrgPlayerLicense]
AS
SELECT VTL.OrgLicenseId, (VTL.TotalPlayerLicense - ISNULL(VTLU.TotalUsedLicense,0)) AS AvailablePlayerLicense
FROM
	VWTotalOrgPlayerLicense VTL
LEFT JOIN
	VWTotalOrgPlayerLicenseUsed VTLU
	ON VTL.OrgLicenseId = VTLU.OrgLicenseId
	
--====== NULL CASE HANDLE IN EFFECTIVE TO DATE
ALTER VIEW [dbo].[VWOrgLicenseForPlayer]
AS
SELECT OL.OrgLicenseId, OL.OrganizationId, OL.LicenseTypeId, OL.LicenseSubTypeId
	,OLP.OrgLicenseForPlayerId, OLP.UserId, OLP.Remarks, OLP.EffectiveFromDate, OLP.EffectiveToDate
FROM 
	[dbo].[OrgLicense] OL WITH (NOLOCK)
INNER JOIN
	[dbo].[OrgLicenseForPlayer] OLP WITH (NOLOCK)
	ON OL.OrgLicenseId = OLP.OrgLicenseId
WHERE
	CAST(GETUTCDATE() AS DATE) BETWEEN CAST(OLP.EffectiveFromDate AS DATE) AND CAST(ISNULL(OLP.EffectiveToDate,GETUTCDATE()) AS DATE)
GO
--=========NULL CASE HANDLE IN EFFECTIVE TO DATE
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
	CAST(GETUTCDATE() AS DATE) BETWEEN CAST(OD.EffectiveFromDate AS DATE) AND CAST(ISNULL(OD.EffectiveToDate,GETUTCDATE()) AS DATE)
GROUP BY
	O.OrgLicenseId,O.OrganizationId, O.LicenseTypeId, O.LicenseSubTypeId

--==== NULL CASE HANDLE IN EFFECTIVE TO DATE
ALTER VIEW [dbo].[VWPlayerLicenseCurrent]
AS
SELECT P.PlayerLicenseId, P.LicenseTypeId, P.UserId, P.PlayerLicenseName, 
	PD.PlayerLicenseDtlId, PD.LicensePrice, PD.Remarks, PD.PaidDate, PD.IsUsedAsTrial,PD.EffectiveFromDate, PD.EffectiveToDate
FROM 
	[dbo].[PlayerLicense] P WITH (NOLOCK)
INNER JOIN
	[dbo].[PlayerLicenseDtl] PD WITH (NOLOCK)
	ON P.PlayerLicenseId = PD.PlayerLicenseId
WHERE
	CAST(GETUTCDATE() AS DATE) BETWEEN CAST(PD.EffectiveFromDate AS DATE) AND CAST(ISNULL(PD.EffectiveToDate,GETUTCDATE()) AS DATE)
	
--=====
ALTER VIEW [dbo].[VWPlayerOrgLicense]
AS
SELECT PL.PlayerLicenseId AS LicenseId, PL.UserId As UserId, PL.LicenseTypeId As LicenseTypeId
, PLO.PlayerLicenseForOrgId AS PlayerOrgLicenseId, PLO.OrganizationId AS OrganizationId, PLO.Remarks, CAST(0 AS BIT) IsOwnedByOrg
FROM
	[dbo].[PlayerLicense] PL WITH (NOLOCK)
INNER JOIN
	[dbo].[PlayerLicenseForOrg] PLO WITH (NOLOCK)
	ON PL.PlayerLicenseId = PLO.PlayerLicenseId
WHERE
	CAST(GETUTCDATE() AS DATE) BETWEEN CAST(PLO.EffectiveFromDate AS DATE) AND CAST(ISNULL(PLO.EffectiveToDate, GETUTCDATE()) AS DATE)
UNION ALL
SELECT OL.OrgLicenseId AS LicenseId, OLP.UserId As UserId, OL.LicenseTypeId As LicenseTypeId
,OLP.OrgLicenseForPlayerId AS PlayerOrgLicenseId, OL.OrganizationId As OrganizationId, OLP.Remarks, CAST(1 AS BIT) IsOwnedByOrg
FROM 
	[dbo].[OrgLicense] OL WITH (NOLOCK)
INNER JOIN
	[dbo].[OrgLicenseForPlayer] OLP WITH (NOLOCK)
	ON OL.OrgLicenseId = OLP.OrgLicenseId
WHERE 
	CAST(GETUTCDATE() AS DATE) BETWEEN CAST(OLP.EffectiveFromDate AS DATE) AND CAST(ISNULL(OLP.EffectiveToDate, GETUTCDATE()) AS DATE)

	
--=======	
ALTER TABLE OrgLicenseBill Drop column IsProceedForPayment;

ALTER TABLE OrgLicenseBill ADD OrgLicenseDtlId INT;
ALTER TABLE OrgLicenseBill ADD CONSTRAINT Fk_OrgLicenseBill_OrgLicenseDtl FOREIGN KEY (OrgLicenseDtlId)
	REFERENCES OrgLicenseDtl(OrgLicenseDtlId);
ALTER TABLE OrgLicenseBill ADD BillState VARCHAR(20); -- 'NEW', 'CANCELLED', 'ONPROGRESS', 'PAID','PARTIALPAID'



--====== 04-Aug-2016 ===========
--== PAYMENT TABLE ==
CREATE TABLE LicensePayement
(
	LicensePaymentId		INT IDENTITY
	,OrgLicenseBillId		INT
	,OrgLicenseExceedBillId	INT
	,PlayerLicenseBillId	INT
	,PaidAmt				MONEY
	,PaidDate				DATETIME
	,PaidBy					INT
	,Remarks				VARCHAR(500)
	,PaymentStatus			varchar(20) NULL
	,PaymentMethodSystemName	varchar(max) NULL
	,BillingAddressId		int NULL
	,VatNumber				varchar(30) NULL
	,VatBillNumber			varchar(30) NULL
	,VatAmount				money NULL
	,DiscountAmt			money NULL
	,CardType				nvarchar(max) NULL
	,CardName				nvarchar(max) NULL
	,CardNumber				nvarchar(max) NULL
	,MaskedCreditCardNumber nvarchar(max) NULL
	,CardCvv2				nvarchar(max) NULL
	,CardExpirationMonth	nvarchar(max) NULL
	,CardExpirationYear		nvarchar(max) NULL
	,AuthorizationTransactionId		nvarchar(max) NULL
	,AuthorizationTransactionCode	nvarchar(max) NULL
	,AuthorizationTransactionResult nvarchar(max) NULL
	,CaptureTransactionId			nvarchar(max) NULL
	,CaptureTransactionResult	nvarchar(max) NULL
)
ALTER TABLE LicensePayement ADD CONSTRAINT PK_LicensePayment PRIMARY KEY (LicensePaymentId);
ALTER TABLE LicensePayement ADD CONSTRAINT FK_LicensePayment_OrgLicenseBill FOREIGN KEY (OrgLicenseBillId)
	REFERENCES OrgLicenseBill(OrgLicenseBillId);
ALTER TABLE LicensePayement ADD CONSTRAINT FK_LicensePayment_OrgLicenseExceedBill FOREIGN KEY (OrgLicenseExceedBillId)
	REFERENCES OrgLicenseExceedBill(OrgLicenseExceedBillId);
ALTER TABLE LicensePayement ADD CONSTRAINT FK_LicensePayment_PlayerLicenseBill FOREIGN KEY (PlayerLicenseBillId)
	REFERENCES PlayerLicenseBill(PlayerLicenseBillId);
ALTER TABLE LicensePayement ADD CONSTRAINT FK_LicensePayment_UserInfo FOREIGN KEY (PaidBy)
	REFERENCES UserInfo(UserId);

--==========
ALTER TABLE OrgLicenseExceedBill ADD BillState VARCHAR(20)
ALTER TABLE OrgLicenseExceedBill Drop column IsProceedForPayment;

ALTER TABLE PlayerLicenseBill Drop column IsProceedForPayment;
ALTER TABLE PlayerLicenseBill ADD PlayerLicenseDtlId INT;
ALTER TABLE PlayerLicenseBill ADD CONSTRAINT Fk_OrgLicenseBill_PlayerLicenseDtl FOREIGN KEY (PlayerLicenseDtlId)
	REFERENCES PlayerLicenseDtl(PlayerLicenseDtlId);
ALTER TABLE PlayerLicenseBill ADD BillState VARCHAR(20);

--====== 05-Aug-2016 ==========
ALTER TABLE PlayerLicenseDtl DROP COLUMN PaymentStatus,	PaymentMethodSystemName,BillingAddressId,VatNumber,VatBillNumber,VatAmount,DiscountAmt,CardType,CardName
	,CardNumber,MaskedCreditCardNumber,CardCvv2,CardExpirationMonth,CardExpirationYear,AuthorizationTransactionId,AuthorizationTransactionCode
	,AuthorizationTransactionResult,CaptureTransactionId,CaptureTransactionResult;

--====== 05-Aug-2016 ===========

CREATE TABLE OrgEmailAccount
(
	OrgEmailAccountId INT Identity Primary Key,
	OrganizationId INT FOREIGN KEY REFERENCES OrganizationInfo(OrganizationId),
	EmailAccountId INT NOT NULL FOREIGN KEY REFERENCES EmailAccount(Id)
)

ALTER TABLE PlayerLicenseDtl DROP COLUMN PaymentStatus,	PaymentMethodSystemName,BillingAddressId,VatNumber,VatBillNumber,VatAmount,DiscountAmt,CardType,CardName
	,CardNumber,MaskedCreditCardNumber,CardCvv2,CardExpirationMonth,CardExpirationYear,AuthorizationTransactionId,AuthorizationTransactionCode
	,AuthorizationTransactionResult,CaptureTransactionId,CaptureTransactionResult;
	
--=========08-Aug-2016 =============
INSERT INTO MeasurementType
(MeasurementName,ShortName, DisplayOrder, IsActive, CreatedBy, CreatedDate, LookupName)
VALUES
('Balls','Balls',1,1,NULL,GETUTCDATE(), 'balls'),
('Strikes','Skrikes',1,1,null,GETUTCDATE(),'strikes')


INSERT INTO MeasurementMap 
(MeasurementTypeId, MeasurementUnitId, IsActive, CreatedDate)
values
((select typeId from MeasurementType where LookupName = 'Balls'), (select MeasurementId from MeasurementUnit where LookupName = 'number'),1, GETUTCDATE()),
((select typeId from MeasurementType where LookupName = 'Strikes'), (select MeasurementId from MeasurementUnit where LookupName = 'number'),1, GETUTCDATE())

--======== 10-Aug-2016 ==========
ALTER TABLE OrgUserStatus ADD EffectiveToDate	DATETIME;

--=== to update effective to date from previous data ===
UPDATE 
	OU
SET OU.EffectiveToDate = a.EndDate
FROM 
	OrgUserStatus OU
INNER JOIN
(
SELECT *, LEAD(EffectiveDate) OVER (PARTITION BY OrganizationId, UserId order by EffectiveDate) AS EndDate
FROM OrgUserStatus) A
ON OU.OrgUserStatusId = A.OrgUserStatusId

--=== 11-Aug-2016 =======

ALTER TABLE OrgLicenseExceedBill ADD BillDate DATETIME;
-- renaming the table 
exec sp_rename 'LicensePayement','OrgLicensePayment'

exec sp_rename 'OrgLicensePayment.LicensePaymentId','OrgLicensePaymentId','COLUMN'


--========== 12-Aug-2016 ============

exec sp_rename 'OrgLicensePayment.PaidAmt','TotalAmount','COLUMN'


ALTER TABLE orgLicensePayment ADD OrganizationId INT;
ALTER TABLE orgLicensePayment ADD UserId INT;

ALTER TABLE orgLicensePayment ADD CONSTRAINT FK_orgLicensePayment_OrganizationInfo FOREIGN KEY (OrganizationId)
	REFERENCES OrganizationInfo (OrganizationId);
ALTER TABLE orgLicensePayment ADD CONSTRAINT FK_orgLicensePayment_UserInfo1 FOREIGN KEY (UserId)
	REFERENCES UserInfo (UserId);

CREATE TABLE orgLicensePaymentDtl
(
	OrgLicensePaymentDtlId		INT IDENTITY
	,OrgLicensePaymentId		INT
	,OrgLicenseBillId			INT
	,OrgLicenseExceedBillId		INT
	,Amount						MONEY
	,Remarks					VARCHAR(500)
);
ALTER TABLE orgLicensePaymentDtl ADD CONSTRAINT PK_orgLicensePaymentDtl PRIMARY KEY (OrgLicensePaymentDtlId);
ALTER TABLE orgLicensePaymentDtl ADD CONSTRAINT FK_orgLicensePaymentDtl_OrgLicensePayment FOREIGN KEY (OrgLicensePaymentId)
	REFERENCES OrgLicensePayment(OrgLicensePaymentId);
ALTER TABLE orgLicensePaymentDtl ADD CONSTRAINT FK_orgLicensePaymentDtl_OrgLicenseBill FOREIGN KEY (OrgLicenseBillId)
	REFERENCES OrgLicenseBill(OrgLicenseBillId);
ALTER TABLE orgLicensePaymentDtl ADD CONSTRAINT FK_orgLicensePaymentDtl_OrgLicenseExceedBill FOREIGN KEY (OrgLicenseExceedBillId)
	REFERENCES OrgLicenseExceedBill(OrgLicenseExceedBillId);

--====
ALTER TABLE OrgLicenseBill ADD RemainingAmount MONEY;
ALTER TABLE OrgLicenseExceedBill ADD RemainingAmount MONEY;
ALTER TABLE PlayerLicenseBill ADD RemainingAmount MONEY;


ALTER VIEW  [dbo].[VWOrgLicenseEffectiveDate]
AS
SELECT 
	O.OrgLicenseId,O.OrganizationId, O.LicenseTypeId,O.LicenseSubTypeId, O.IsEnterPrise, MIN(OD.EffectiveFromDate) AS EffectiveFromDate
	,MAX(OD.EffectiveToDate) AS EffectiveToDate
FROM 
	dbo.OrgLicenseDtl OD WITH (NOLOCK)
INNER JOIN
	dbo.OrgLicense O WITH (NOLOCK)
	ON O.OrgLicenseId = OD.OrgLicenseId
GROUP BY
	O.OrgLicenseId,O.OrganizationId, O.LicenseTypeId,O.LicenseSubTypeId, O.IsEnterPrise

--====== 12-Aug-2016 ===========

Alter Table OrganizationInfo
Add ParentId INT Foreign Key References OrganizationInfo (OrganizationId)

Update MessageTemplate Set Body =
'<p>Do not reply to this message. Your message will not be received.</p><p>Hi,</p>%EVENTSTATUSCHANGEDNOTE%<p>Event "%EVENTPREVIOUSNAME%" %INFORMATION% has changed.<p> <p>Title : %EVENTNAME% </p><p>Date(s) : %EVENTDATE%</p><p>Location : %EVENTLOCATION%</p> %CUSTOMMESSAGE% <br/><br/><p>Don''t want to receive email from us? <a href="%WEBURL%/Unsubscribe?id=%UnsubEmail%">Unsubscribe</a></p>'
Where Name = 'EventChangedNotifyMail'


Update NotificationTemplate Set Text = '%EVENTSTATUSCHANGEDNOTE% Event "%EVENTPREVIOUSNAME%" %INFORMATION% has changed. <p>Title : %EVENTNAME% </p><p>Date(s) : %EVENTDATE%</p><p>Location : %EVENTLOCATION%</p>',
TextMobile = '%EVENTSTATUSCHANGEDNOTE% Event "%EVENTPREVIOUSNAME%" %INFORMATION% has changed. Title : %EVENTNAME%. Date(s) : %EVENTDATE%. Location : %EVENTLOCATION%.' Where Code = 'CAL0010'

Update NotificationTemplate Set Text = 'Calendar Invitation for "%EVENTNAME%". <p>Date(s) : %EVENTDATE%.</p><p>Location : %EVENTLOCATION%.</p> <br/> <a href="%EventUrl%">Click here to join event</a>',
TextMobile = 'Calendar Invitation for "%EVENTNAME%". Date(s) : %EVENTDATE%. Location : %EVENTLOCATION%.' Where Code = 'CAL0001'


Update MessageTemplate Set Body =
'<p>Do not reply to this message. Your message will not be received.</p><p>Hi %FULLNAME%,</p>

<p>&nbsp; &nbsp; &nbsp; &nbsp; &nbsp; You have been invited to the &nbsp;"%EVENTNAME%" on Date(s):&nbsp;%EVENTDATE%.</p>

<p>To join the event, please click <a href="%WEBURL%/WEB/JoinEvent?confirm=%ConfirmGuid%&guid=%EventGuid%&&iid=%EventId%">here</a>.</p>
<p>%CUSTOMMESSAGE%</p>
<p>%FROMNAME%</p>

<p>%ORGNAME%</p>
<br/><br/><p>Don''t want to receive email from us? <a href="%WEBURL%/Unsubscribe?id=%UnsubEmail%">Unsubscribe</a></p>' Where Name = 'EvaluationInviteesMail'


--========== 12-Aug-2016 ============

	
update OrganizationInfo SET PPNDomain = '6Tools' where organizationId = 2;
update OrganizationInfo SET PPNDomain = 'starstripes' where organizationId = 29;
