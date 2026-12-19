Create Table BHAG
(
	BHAGId INT IDENTITY,
	BHAGName VARCHAR(255),
	CompletionYearTarget SMALLINT,
	Status VARCHAR(30),
	CreatedDate DATETIME,
	CreatedBy INT,
	UpdatedDate DATETIME,
	DeletedDate DATETIME
)

Alter Table BHAG Add Constraint Pk_BHAGId Primary Key (BHAGId)
Alter Table BHAG Add Constraint Fk_BHAG_UserInfo_CreatedBy Foreign Key (CreatedBy) References UserInfo (UserId)

Alter Table BHAG Add UserId INT
Alter Table BHAG Add Constraint Fk_BHAG_UserInfo_UserId Foreign Key (UserId) References UserInfo (UserId)

Drop Table BhagMilestones
Create Table BhagMilestone
(
	BhagMilestoneId INT IDENTITY,
	BhagMilestoneName VARCHAR(255),
	BhagId INT,
	CompletionYearTarget SMALLINT,
	Status VARCHAR(30),
	CreatedDate DATETIME,
	CreatedBy INT,
	UpdatedDate DATETIME,
	DeletedDate DATETIME
)

Alter Table BhagMilestone Add Constraint Pk_BhagMilestoneId Primary Key (BhagMilestoneId)
Alter Table BhagMilestone Add Constraint Fk_BhagMilestone_UserInfo_CreatedBy Foreign Key (CreatedBy) References UserInfo (UserId)

Alter Table BhagMilestone Add Constraint Fk_BhagMilestone_BhagId Foreign Key (BhagId) References Bhag (BhagId)

ALTER TABLE BhagMilestone ADD DisplayOrder int;