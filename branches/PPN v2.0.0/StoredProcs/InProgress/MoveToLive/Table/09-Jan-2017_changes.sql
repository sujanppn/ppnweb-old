--===== 09-Jan-2017 ========
alter table EventType drop constraint FK_EventType_SportsType;
alter table EventType drop column SportsId;

--=======13-Jan-2017 =========
ALTER TABLE OrganizationInfo DROP COLUMN EnableCashnCheque;

ALTER TABLE OrgPaymentSetting ADD EnableCashnCheque BIT;

--======== 16-Jan-2017 ================
ALTER TABLE UserLibrary ADD DisplayOrder INT;
--======== 17-Jan-2017 ================
ALTER TABLE UserLibrary ADD IsPrimary BIT;

---========= 18-Jan-2017 ============
-- interval type 1hr, 1/2 hr
CREATE TABLE DurationIntervalType
(
	DurationIntervalTypeId	INT IDENTITY
	,IntervalType			VARCHAR(50)
	,LookUpName				VARCHAR(40)
	,CreatedDate			DATETIME
	,CreatedBy				INT
);
ALTER TABLE DurationIntervalType ADD CONSTRAINT PK_DurationIntervalType PRIMARY KEY (DurationIntervalTypeId);
ALTER TABLE DurationIntervalType ADD CONSTRAINT FK_DurationIntervalType_UserInfo Foreign KEY (CreatedBy)
	REFERENCES UserInfo (UserId);

-- lookup table for timeinterval of booking
CREATE TABLE DurationInterval
(
	DurationIntervalId		INT IDENTITY
	,DurationIntervalTypeId INT
	,StartTime				TIME
	,EndTime				TIME
	,CreatedDate			DATETIME
	,CreatedBy				INT
);
ALTER TABLE DurationInterval ADD CONSTRAINT PK_DurationInterval PRIMARY KEY (DurationIntervalId);
ALTER TABLE DurationInterval ADD CONSTRAINT FK_DurationInterval_DurationIntervalType Foreign KEY (DurationIntervalTypeId)
	REFERENCES DurationIntervalType (DurationIntervalTypeId);
ALTER TABLE DurationInterval ADD CONSTRAINT FK_DurationInterval_UserInfo Foreign KEY (CreatedBy)
	REFERENCES UserInfo (UserId);

--======== Lookup table of station
CREATE TABLE OrgGroundStation
(
	OrgGroundStationId		INT IDENTITY
	,OrganizationId			INT
	,StationName			VARCHAR(500)
	,LocationId				BIGINT
	,StationType			VARCHAR(30)
	,DurationIntervalTypeId	INT
	,CreatedDate			DATETIME
	,CreatedBy				INT
);
ALTER TABLE OrgGroundStation ADD CONSTRAINT PK_OrgGroundStation PRIMARY KEY (OrgGroundStationId);
ALTER TABLE OrgGroundStation ADD CONSTRAINT FK_OrgGroundStation_OrganizationInfo Foreign KEY (OrganizationId)
	REFERENCES OrganizationInfo (OrganizationId);
ALTER TABLE OrgGroundStation ADD CONSTRAINT FK_OrgGroundStation_Location Foreign KEY (LocationId)
	REFERENCES Location (LocationId);
ALTER TABLE OrgGroundStation ADD CONSTRAINT FK_OrgGroundStation_DurationIntervalType Foreign KEY (DurationIntervalTypeId)
	REFERENCES DurationIntervalType (DurationIntervalTypeId);
ALTER TABLE OrgGroundStation ADD CONSTRAINT FK_OrgGroundStation_UserInfo Foreign KEY (CreatedBy)
	REFERENCES UserInfo (UserId);

--======== Defining rate of ground base on used time
CREATE TABLE GroundStationRate
(
	GroundStationRateId	INT IDENTITY
	,OrgGroundStationId INT
	,DurationIntervalId INT
	,StationRate		NUMERIC(12,2)
);
ALTER TABLE GroundStationRate ADD CONSTRAINT PK_GroundStationRate PRIMARY KEY (GroundStationRateId);
ALTER TABLE GroundStationRate ADD CONSTRAINT FK_GroundStationRate_OrgGroundStation Foreign KEY (OrgGroundStationId)
	REFERENCES OrgGroundStation (OrgGroundStationId);
ALTER TABLE GroundStationRate ADD CONSTRAINT FK_GroundStationRate_DurationInterval Foreign KEY (DurationIntervalId)
	REFERENCES DurationInterval (DurationIntervalId);
	
--============ 19-Jan-2017 =============
ALTER TABLE UserLibrary ADD [Description] VARCHAR(MAX);

CREATE TABLE GroundStationBooking
(
	GroundStationBookingId 		INT IDENTITY
	,CoachId					INT
	,OrgGroundStationId INT
	,DurationIntervalId INT
	,BookedOnDate			DATETIME
	,BookedForDate			DATETIME
);
ALTER TABLE GroundStationBooking ADD CONSTRAINT PK_GroundStationBooking PRIMARY KEY (GroundStationBookingId);
ALTER TABLE GroundStationBooking ADD CONSTRAINT FK_GroundStationBooking_OrgGroundStation Foreign KEY (OrgGroundStationId)
	REFERENCES OrgGroundStation (OrgGroundStationId);
ALTER TABLE GroundStationBooking ADD CONSTRAINT FK_GroundStationBooking_DurationInterval Foreign KEY (DurationIntervalId)
	REFERENCES DurationInterval (DurationIntervalId);
	
