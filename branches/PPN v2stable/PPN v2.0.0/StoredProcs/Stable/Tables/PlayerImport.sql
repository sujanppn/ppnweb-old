-- base table to import player 
CREATE TABLE PlayerImport
(
	SerialNumber	INT NOT NULL
	,ImportNumber	INT NOT NULL
	,ImportDate		DATETIME
	,FirstName	VARCHAR(50)
	,LastName  	VARCHAR(50)
	,PlayerEmail 	VARCHAR(300)
	,DateOfBirth	DATETIME
	,Gender			VARCHAR(10)
	,PhoneNumber	VARCHAR(20)
	,JoinDate		DATE
	,JerseyNumber	INT
	,ParentEmail	VARCHAR(300)
	,OrganizationId	INT
	,SeasonTeamId 	INT
	,HitDominantSide VARCHAR(6)   -- 'L' LEFT 'R' RIGHT 'B' BOTH
	,ThrowDominantSide VARCHAR(6)
	,ImportedFlag	BIT
);
ALTER TABLE PlayerImport ADD PlayerPositionId INT, PlayerPositionName VARCHAR(60);
ALTER TABLE PlayerImport ADD CONSTRAINT PK_PlayerImport PRIMARY KEY (SerialNumber, ImportNumber);

-- to catch error
CREATE TABLE ImportErrorLog
(
	ErrorLogId		INT IDENTITY
	,SerialNumber	INT
	,ImportNumber	INT
	,ErrorNumber	INT
	,ErrorMessage	VARCHAR(MAX)
	,TableName		VARCHAR(40)
	,ErrorDate		DATETIME
	,ImportBy		INT
);
ALTER TABLE ImportErrorLog ADD UserId INT;
ALTER TABLE ImportErrorLog ADD CONSTRAINT Pk_ImportErrorLog PRIMARY KEY (ErrorLogId);
ALTER TABLE ImportErrorLog ADD CONSTRAINT Fk_ImportErrorLog FOREIGN KEY (SerialNumber, ImportNumber) 
	REFERENCES PlayerImport (SerialNumber, ImportNumber);
	


