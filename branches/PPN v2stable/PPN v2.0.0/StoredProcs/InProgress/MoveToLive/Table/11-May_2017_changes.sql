--==========11-May-2017 ==========
CREATE TABLE ActivityAssign
(
	ActivityAssignId	INT IDENTITY
	,ActivityAssignTitle	VARCHAR(120)
	,ShortName			VARCHAR(50)
	,PBActivityId		INT
	,AssignedType		VARCHAR(2)		-- 'G' FOR GROUP, 'T' FOR TEAM AND 'P' FOR PLAYER
	,AssignedTo			INT				-- groupId, teamid and playerid
	,FromDate			DATETIME
	,ToDate				DATETIME
	,Duration			INT
	,MeasurementUnitId	INT
	,MeasurementTypeId	INT
	,MeasurementUnitId2	INT
	,MeasurementTypeId2	INT
	,MeasurementUnitId3	INT
	,MeasurementTypeId3	INT
	,TotalReps			INT
	,TotalSets			INT
	,Tempo				VARCHAR(10)
	,IsAccuracyRequired	BIT
	,IsEvaluationRequired BIT
	,UseSet				BIT
	,AccuracyMeasureTypeId	INT
	,CreatedBy			INT
	,CreatedDate		DATETIME
);
ALTER TABLE ActivityAssign ADD CONSTRAINT PK_ActivityAssign PRIMARY KEY (ActivityAssignId);
ALTER TABLE ActivityAssign ADD CONSTRAINT FK_ActivityAssign_PBActivity FOREIGN KEY (PBActivityId)
	REFERENCES PBActivity(PBActivityId);
ALTER TABLE ActivityAssign ADD CONSTRAINT FK_ActivityAssign_MeasurementUnit FOREIGN KEY (MeasurementUnitId)
	REFERENCES MeasurementUnit(MeasurementId);
ALTER TABLE ActivityAssign ADD CONSTRAINT FK_ActivityAssign_MeasurementUnit2 FOREIGN KEY (MeasurementUnitId2)
	REFERENCES MeasurementUnit(MeasurementId);
ALTER TABLE ActivityAssign ADD CONSTRAINT FK_ActivityAssign_MeasurementUnit3 FOREIGN KEY (MeasurementUnitId3)
	REFERENCES MeasurementUnit(MeasurementId);
ALTER TABLE ActivityAssign ADD CONSTRAINT FK_ActivityAssign_MeasurementType FOREIGN KEY (MeasurementTypeId)
	REFERENCES MeasurementType(TypeId);
ALTER TABLE ActivityAssign ADD CONSTRAINT FK_ActivityAssign_MeasurementType2 FOREIGN KEY (MeasurementTypeId2)
	REFERENCES MeasurementType(TypeId);
ALTER TABLE ActivityAssign ADD CONSTRAINT FK_ActivityAssign_MeasurementType3 FOREIGN KEY (MeasurementTypeId3)
	REFERENCES MeasurementType(TypeId);
ALTER TABLE ActivityAssign ADD CONSTRAINT FK_ActivityAssign_AccuracyMeasureType FOREIGN KEY (AccuracyMeasureTypeId)
	REFERENCES AccuracyMeasureType(AccuracyMeasureTypeId);
	
--==================
-- unique key of table (userid, ActivityAssignid, CreatedDate)
CREATE TABLE ActivityTracker
(
	ActivityTrackerId		INT IDENTITY
	,UserId					INT
	,ActivityAssignId		INT
	,MeasuredValue			NUMERIC(12,2)
	,MeasuredValue2			NUMERIC(12,2)
	,MeasuredValue3			NUMERIC(12,2)
	,IsComplete				BIT
	,EvaluationPoint		INT
	,CreatedBy				INT
	,CreatedDate			DATETIME
);
ALTER TABLE ActivityTracker ADD CONSTRAINT PK_ActivityTracker PRIMARY KEY (ActivityTrackerId);
ALTER TABLE ActivityTracker ADD CONSTRAINT FK_ActivityTracker_UserInfo FOREIGN KEY (UserId)
	REFERENCES UserInfo (UserId);
ALTER TABLE ActivityTracker ADD CONSTRAINT FK_ActivityTracker_ActivityAssign FOREIGN KEY (ActivityAssignId)
	REFERENCES ActivityAssign (ActivityAssignId);


--============== 12-May-2017 =========
ALTER TABLE CardNumber ADD BillingAddressId INT;

ALTER TABLE CardNumber ADD CONSTRAINT FK_CardNumber_Address FOREIGN KEY (BillingAddressId)
	REFERENCES Address (AddressId);
	
ALTER TABLE PlayerActivityMeasurement ADD IsSkipped BIT;


CREATE TABLE OrgPlayerNote
(
	OrgPlayerNoteId		INT IDENTITY
	,PlayerId		INT
	,Note			VARCHAR(500)
	,CreatedBy		INT
	,CreatedDate	DATETIME
)
ALTER TABLE OrgPlayerNote ADD CONSTRAINT PK_OrgPlayerNote PRIMARY KEY (OrgPlayerNoteId);
ALTER TABLE OrgPlayerNote ADD CONSTRAINT FK_OrgPlayerNote_OrgPlayer FOREIGN KEY (PlayerId)
	REFERENCES OrgPlayer (PlayerId);
	
--============ 15-May-2017 ==========
MERGE	PlayerActivityMeasurement PAM
USING
	PlayerSkippedActivity PSA
	ON PSA.TryoutId = PAM.TryoutId
	AND PSA.pbTemplateActivityId = PAM.pbTemplateActivityId
WHEN MATCHED THEN
	UPDATE SET PAM.IsSkipped = 1
WHEN NOT MATCHED THEN
	INSERT (TryoutId, PbTemplateActivityId,  CreatedDate, IsSkipped)
	values
	(psa.TryoutId, psa.PbTemplateActivityId,  psa.CreatedDate, 1);
	
--======== To skip assigned Activity
CREATE TABLE ActivityAssignSkip
(
	ActivityAssignSkipId 	INT IDENTITY
	,UserId					INT
	,ActivityAssignId		INT
	,CreatedDate			DATETIME
	,CreatedBy				INT
);
ALTER TABLE ActivityAssignSkip ADD CONSTRAINT PK_ActivityAssignSkip PRIMARY KEY (ActivityAssignSkipId);
ALTER TABLE ActivityAssignSkip ADD CONSTRAINT FK_ActivityAssignSkip_UserInfo FOREIGN KEY (UserId)
	REFERENCES UserInfo (UserId);
ALTER TABLE ActivityAssignSkip ADD CONSTRAINT FK_ActivityAssignSkip_ActivityAssign FOREIGN KEY (ActivityAssignId)
	REFERENCES ActivityAssign (ActivityAssignId);
	
--=========== 16-May-20174 =============

CREATE VIEW  VWCurOrgMembershipRegistration AS
WITH Tmp_OMR AS
(SELECT ROW_NUMBER() OVER (PARTITION BY OrganizationId, UserId ORDER BY EffectiveDate) AS RowNumber
	,OrgMembershipRegistrationId, OrganizationId, UserId, OrgMembershipFeeCategoryId, MembershipTypeId
, EffectiveDate, EffectiveToDate, MembershipFee, DiscountAmt,TaxAmt, TotalAmt, CreatedBy, CreatedDate
, SubscriptionTransactionId, EnableRecurring, AutoCancelMembership, CancelBy, CancelledDate, CancelFrom	 
FROM
	OrgMembershipRegistration  WITH (NOLOCK)
WHERE
	CAST(GETUTCDATE() AS DATE) BETWEEN EffectiveDate AND 
				(CASE WHEN AutoCancelMembership = 1 THEN EffectiveToDate
				WHEN CancelFrom IS NOT NULL THEN CancelFrom ELSE GETUTCDATE() END)
)
SELECT * FROM Tmp_OMR
WHERE
	RowNumber = 1

--==========
ALTER TABLE UserLibrary ADD CreatedBy INT;
UPDATE UserLibrary
SET CreatedBy = UserId;	


