Create Table EmailUnsubscribed
(
	EmailUnsubscribedId INT IDENTITY,
	UserId INT NOT NULL,
	OrganizationId INT,
	CreatedDate DATETIME,
	CreatedBy INT,
	UpdatedDate DATETIME,
	UpdatedBy INT,
	DeletedDate DATETIME,
	DeletedBy INT
)

Alter Table EmailUnsubscribed Add Constraint Pk_EmailUnsubscribedId Primary Key (EmailUnsubscribedId)
Alter Table EmailUnsubscribed Add Constraint Fk_EmailUnsubscribed_UserInfo_UserId Foreign Key (UserId) References UserInfo (UserId)
Alter Table EmailUnsubscribed Add Constraint Fk_EmailUnsubscribed_CreatedBy Foreign Key (CreatedBy) References UserInfo (UserId)
Alter Table EmailUnsubscribed Add Constraint Fk_EmailUnsubscribed_UpdatedBy Foreign Key (UpdatedBy) References UserInfo (UserId)
Alter Table EmailUnsubscribed Add Constraint Fk_EmailUnsubscribed_DeletedBy Foreign Key (DeletedBy) References UserInfo (UserId)

Alter Table EmailUnsubscribed Add Email VARCHAR(255)
Alter Table EmailUnsubscribed Alter Column UserId INT NULL

