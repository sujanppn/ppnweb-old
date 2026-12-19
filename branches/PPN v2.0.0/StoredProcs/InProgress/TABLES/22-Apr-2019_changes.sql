--========= 22-Apr-2019 ==========
-- user defined table for bulk user import 
CREATE TYPE UT_UnverifiedPlayer AS TABLE
(
	FirstName				VARCHAR(200)
	,UserName				VARCHAR(300)
);

-- to keep the unverified player info
CREATE TABLE UnverifiedPlayer
(
	UnvferifiedplayerId		INT IDENTITY
	,FirstName				VARCHAR(200)
	,UserName				VARCHAR(300)
	,OrganizationId			INT
	,CreatedDate			DATETIME
	,IsVerified				BIT DEFAULT 0
);
ALTER TABLE UnverifiedPlayer ADD CONSTRAINT PK_Unvferifiedplayer PRIMARY KEY (UnvferifiedplayerId);
ALTER TABLE UnverifiedPlayer ADD CONSTRAINT FK_Unvferifiedplayer_OrganizationInfo FOREIGN KEY (OrganizationId)
	REFERENCES OrganizationInfo (OrganizationId);


alter table UnverifiedPlayer add SeasonId INT;
ALTER TABLE UnverifiedPlayer ADD CONSTRAINT FK_Unvferifiedplayer_OrgSeason FOREIGN KEY (SeasonId)
	REFERENCES OrgSeason (SeasonId);
