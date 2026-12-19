--================ 03-Oct-2016 =============

CREATE TABLE [dbo].[OrgPayment](
	[OrgPaymentId] [int] IDENTITY(1,1) NOT NULL,
	[OrganizationId] [int] NULL,
	[Amount] [money] NULL,
	[ReferenceFile] [varchar](max) NULL,
	[ReferenceFileCode] [varchar](200) NULL,
	[CreatedDate] [datetime] NULL,
	[CreatedBy] [int] NULL,
	[PaidDate] [datetime] NULL,
	[PaidBy] [int] NULL,
	[ApprovedBy] [int] NULL,
	[ApprovedDate] [datetime] NULL,
	[PaymentType] [varchar](30) NULL,
	[TransactionNo] [varchar](50) NULL,
 CONSTRAINT [PKOrgPaymentAmount_OrgPaymentAmountId] PRIMARY KEY CLUSTERED 
(
	[OrgPaymentId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO

ALTER TABLE [dbo].[OrgPayment]  WITH CHECK ADD  CONSTRAINT [FKOrgPaymentAmount_CreatedBy] FOREIGN KEY([CreatedBy])
REFERENCES [dbo].[UserInfo] ([UserId])
GO

ALTER TABLE [dbo].[OrgPayment] CHECK CONSTRAINT [FKOrgPaymentAmount_CreatedBy]
GO

ALTER TABLE [dbo].[OrgPayment]  WITH CHECK ADD  CONSTRAINT [FKOrgPaymentAmount_OrganizationId] FOREIGN KEY([OrganizationId])
REFERENCES [dbo].[OrganizationInfo] ([OrganizationId])
GO

ALTER TABLE [dbo].[OrgPayment] CHECK CONSTRAINT [FKOrgPaymentAmount_OrganizationId]
GO

--============
EXEC sp_rename 'OrgPaymentAmount', 'OrgPayment'

EXEC sp_rename 'OrgPayment.OrgPaymentAmountId', 'OrgPaymentId', 'COLUMN'

ALTER TABLE OrgPayment ADD PaidBy INT, ApprovedBy INT, ApprovedDate DATETIME, PaymentType VARCHAR(30), TransactionNo VARCHAR(50);


--============ 04-Oct-2016 =========================
EXEC sp_rename 'PPNTransactionFee.Id', 'PPNTransactionFeeId', 'COLUMN';

EXEC sp_rename 'PPNTransactionFee.OrgCommission', 'OrgCommissionPercent', 'COLUMN'

ALTER TABLE PPNTransactionFee ALTER COLUMN OrgCommissionPercent NUMERIC(5,2)

ALTER TABLE PPNTransactionFee DROP constraint FKPPNTransactionFee_OrgId;
ALTER TABLE PPNTransactionFee DROP COLUMN OrgId;

TRUNCATE TABLE PPNTransactionFee;

select * INTO ManTran from PPNTransactionFee where orgId is null

INSERT INTO PPNTransactionFee
(UpToCost, TransactionFee, OrgCommissionPercent)
SELECT UpToCost, TransactionFee, OrgCommissionPercent FROM ManTran

-- DEFINE EVENT TRANSACTION COMMISSION FOR ORGANIZATION
CREATE TABLE PPNTranOrgCommission
(
	PPNTranOrgCommissionId	INT IDENTITY
	, PPNTransactionFeeId	INT
	, OrganizationId		INT
	, OrgCommissionPercent	NUMERIC(5,2)
	, CreatedDate			DATETIME
);

ALTER TABLE PPNTranOrgCommission ADD CONSTRAINT PK_PPNTranOrgCommission PRIMARY KEY (PPNTranOrgCommissionId);
ALTER TABLE PPNTranOrgCommission ADD CONSTRAINT FK_PPNTranOrgCommission_PPNTransactionFee FOREIGN KEY (PPNTransactionFeeId)
	REFERENCES PPNTransactionFee(PPNTransactionFeeId);
ALTER TABLE PPNTranOrgCommission ADD CONSTRAINT FK_PPNTranOrgCommission_OrganizationInfo FOREIGN KEY (OrganizationId)
	REFERENCES OrganizationInfo (OrganizationId);
	
--============ 05-Oct-2016 ==============
ALTER TABLE OrgPayment ADD BankName VARCHAR(100), AccountName VARCHAR(50), BankBranchAddress VARCHAR(500), AccountNumber VARCHAR(50);


--=========== 06-Oct-2016 ===============
CREATE TABLE LicenseSubTypePlayerRangeFee
(
	PlayerRangeFeeId		INT IDENTITY
	,LicenseSubTypeId		INT
	,MinPlayer				INT
	,MaxPlayer				INT
	,LicenseFee				MONEY
	,CreatedDate			DATETIME
	,UpdatedDate			DATETIME
);

ALTER TABLE LicenseSubTypePlayerRangeFee ADD CONSTRAINT PK_LicenseSubTypePlayerRangeFee PRIMARY KEY (PlayerRangeFeeId);
ALTER TABLE LicenseSubTypePlayerRangeFee ADD CONSTRAINT FK_LicenseSubTypePlayerRangeFee_LicenseSubType FOREIGN KEY (LicenseSubTypeId)
	REFERENCES LicenseSubType(LicenseSubTypeId);
	

INSERT INTO LicenseSubTypePlayerRangeFee
(LicenseSubTypeId, MinPlayer, MaxPlayer, LicenseFee, CreatedDate)
VALUES
((SELECT LicenseSubTypeId FROM LicenseSubType WHERE LookupName = 'ppnbundlewithadmin'), 1, 20, 0, GETUTCDATE())
,((SELECT LicenseSubTypeId FROM LicenseSubType WHERE LookupName = 'ppnbundlewithadmin'), 21, 50, 50, GETUTCDATE())
,((SELECT LicenseSubTypeId FROM LicenseSubType WHERE LookupName = 'ppnbundlewithadmin'), 51, 100, 90, GETUTCDATE())
,((SELECT LicenseSubTypeId FROM LicenseSubType WHERE LookupName = 'ppnbundlewithadmin'), 101, 150, 120, GETUTCDATE())
,((SELECT LicenseSubTypeId FROM LicenseSubType WHERE LookupName = 'ppnbundlewithadmin'), 151, 200, 150, GETUTCDATE())
,((SELECT LicenseSubTypeId FROM LicenseSubType WHERE LookupName = 'ppnbundlewithadmin'), 201, 300, 210, GETUTCDATE())
,((SELECT LicenseSubTypeId FROM LicenseSubType WHERE LookupName = 'ppnbundlewithadmin'), 301, 400, 260, GETUTCDATE())
,((SELECT LicenseSubTypeId FROM LicenseSubType WHERE LookupName = 'ppnbundlewithadmin'), 401, 500, 300, GETUTCDATE());