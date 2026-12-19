
--============08-Nov-2016 =============
ALTER TABLE OrganizationInfo ADD EnableCashNCheque BIT;


CREATE TABLE SystemUser
(
	SystemUserId	INT IDENTITY
	,UserId			INT
	,EffectiveDate	DATETIME
	,EffectiveToDate	DATETIME
);
ALTER TABLE SystemUser ADD CONSTRAINT PK_SystemUser PRIMARY KEY (SystemUserId);
ALTER TABLE SystemUser ADD CONSTRAINT FK_SystemUser_UserInfo FOREIGN KEY (UserId)
	REFERENCES UserInfo(UserId);
	

INSERT INTO SystemUser (UserId, EffectiveDate)
VALUES ((SELECT UserId FROM UserInfo WHERE UserName = 'gnoesen'), GETUTCDATE())


--========= 09-Nov-2016 ===================
ALTER TABLE OrgPlayer ADD AllowEditPlayerProfile BIT;

ALTER TABLE EventPayment ADD ChequeNumber VARCHAR(50);