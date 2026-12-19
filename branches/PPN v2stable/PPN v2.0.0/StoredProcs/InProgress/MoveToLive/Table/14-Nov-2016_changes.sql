
--============ 14-Nov-2016 ==================================
-- discount Type : for Event, System, or any other
CREATE TABLE DiscountType
(
	DiscountTypeId		INT IDENTITY
	,DiscountTypeName	VARCHAR(100)
	,IsSystem			BIT
	,IsActive			BIT
	,LookupName			VARCHAR(100)
	,CreatedBy			INT
	,CreatedDate		DATETIME
);
ALTER TABLE DiscountType ADD CONSTRAINT PK_DiscountType PRIMARY KEY (DiscountTypeId);
ALTER TABLE DiscountType ADD CONSTRAINT FK_DiscountType_UserInfo FOREIGN KEY (CreatedBy)
	REFERENCES UserInfo(UserId);


CREATE TABLE Discount
(
	DiscountId		INT IDENTITY
	,DiscountName	VARCHAR(200)
	,OrganizationId		INT
	,DiscountTypeId		INT
	,UsePercentage	BIT
	,DiscountPercentage	NUMERIC(18,4)
	,DiscountAmount		NUMERIC(18,4)
	,MaximumDiscountAmount	NUMERIC(18,4)
	,EffectiveDate			DATETIME
	,EffectiveToDate		DATETIME
	,RequiresCouponCode		BIT
	,CouponCode			VARCHAR(100)
	,LimitationTimes	INT
	,CreatedBy			INT
	,CreatedDate		DATETIME
);
ALTER TABLE Discount ADD CONSTRAINT PK_Discount PRIMARY KEY (DiscountId);
ALTER TABLE Discount ADD CONSTRAINT FK_Discount_OrganizationInfo FOREIGN KEY (OrganizationId)
	REFERENCES OrganizationInfo (OrganizationId);
ALTER TABLE Discount ADD CONSTRAINT FK_Discount_DiscountType FOREIGN KEY (DiscountTypeId)
	REFERENCES DiscountType (DiscountTypeId);
ALTER TABLE Discount ADD CONSTRAINT FK_Discount_UserInfo FOREIGN KEY (CreatedBy)
	REFERENCES UserInfo (UserId);
	
	
INSERT INTO DiscountType
(DiscountTypeName,IsSystem, IsActive, LookupName,  CreatedBy, CreatedDate)
VALUES
('Event', 0, 1,'event', null, GETUTCDATE());

-- DISCOUNT AND EVENT MAP
CREATE TABLE DiscountAppliedToEvents
(
	DiscountAppliedToEventsId 	INT IDENTITY
	,DiscountId				INT
	,EventMetaId			BIGINT
	,CreatedBy				INT
	,CreatedDate			DATETIME
	,UpdatedBy				INT
	,UpdatedDate			DATETIME
);
ALTER TABLE DiscountAppliedToEvents ADD CONSTRAINT PK_DiscountAppliedToEvents PRIMARY KEY (DiscountAppliedToEventsId);
ALTER TABLE DiscountAppliedToEvents ADD CONSTRAINT FK_DiscountAppliedToEvents_Discount FOREIGN KEY (DiscountId)
	REFERENCES Discount (DiscountId);
ALTER TABLE DiscountAppliedToEvents ADD CONSTRAINT FK_DiscountAppliedToEvents_EventMeta FOREIGN KEY (EventMetaId)
	REFERENCES EventMeta (EventMetaId);
ALTER TABLE DiscountAppliedToEvents ADD CONSTRAINT FK_DiscountAppliedToEvents_UserInfo FOREIGN KEY (CreatedBy)
	REFERENCES UserInfo (UserId);
ALTER TABLE DiscountAppliedToEvents ADD CONSTRAINT FK_DiscountAppliedToEvents_UserInfo1 FOREIGN KEY (UpdatedBy)
	REFERENCES UserInfo (UserId);
	
-- HISTORY OF DISCOUNT GIVEN
CREATE TABLE DiscountHistory
(
	DiscountHistoryId	INT IDENTITY
	,DiscountId			INT
	,EventPaymentId		INT
	,CreatedBy			INT
	,CreatedDate		DATETIME
);
ALTER TABLE DiscountHistory ADD CONSTRAINT PK_DiscountHistory PRIMARY KEY (DiscountHistoryId);
ALTER TABLE DiscountHistory ADD CONSTRAINT FK_DiscountHistory_Discount FOREIGN KEY (DiscountId)
	REFERENCES Discount (DiscountId);
ALTER TABLE DiscountHistory ADD CONSTRAINT FK_DiscountHistory_EventPayment FOREIGN KEY (EventPaymentId)
	REFERENCES EventPayment (EventPaymentId);
ALTER TABLE DiscountHistory ADD CONSTRAINT FK_DiscountHistory_UserInfo FOREIGN KEY (CreatedBy)
	REFERENCES UserInfo (UserId);

--===
ALTER TABLE EventPayment ADD DiscountAmount NUMERIC (18,4);
	