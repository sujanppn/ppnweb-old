

CREATE TABLE Uniforms
(
	UniformId	INT IDENTITY
	,SportsId	INT
	,UniformName	VARCHAR(100)
	,UniformDesc	VARCHAR(500)
	,SizeType		VARCHAR(10)
	,LookupName		VARCHAR(100)
	,IsActive		BIT
	,CreatedDate	DATETIME
	,UpdatedDate	DATETIME
	,DeletedDate	DATETIME
);
ALTER TABLE Uniforms ADD CONSTRAINT Pk_Uniforms PRIMARY KEY(UniformId);
ALTER TABLE Uniforms ADD CONSTRAINT Fk_Uniforms_SportsType FOREIGN KEY (SportsId)
	REFERENCES SportsType (SportsId);
ALTER TABLE Uniforms ADD CONSTRAINT Chk_Uniforms_SizeType CHECK (SizeType IN('number','size'));

/*
,SizeMeasurement	VARCHAR(6)
ALTER TABLE Uniforms ADD CONSTRAINT Chk_Uniforms_SizeMeasurement CHECK 
	((SizeMeasurement BETWEEN 1 AND 20 AND SizeType = 'number') OR 
	(SizeMeasurement IN ('S','M','L','XL','XXL','XXXL') AND SizeType = 'size'));*/
	

CREATE TABLE PlayerUniformMeasurement
(
	PlayerUniformsId	INT IDENTITY
	,PlayerId			INT
	,UniformId			INT
	,SizeMeasurement 	VARCHAR(6)		-- IF sizeType is Number then 1-20, if SizeType is Size then 'S','M','L','XL', 'XXL' ,'XXXL'
	,CreatedBy			INT
	,CreatedDate		DATETIME
	,UpdatedBy			INT
	,UpdatedDate		DATETIME
	,DeletedBy		INT
	,DeletedDate		DATETIME
);
ALTER TABLE PlayerUniformMeasurement ADD CONSTRAINT Pk_PlayerUniformMeasurement PRIMARY KEY (PlayerUniformsId);
ALTER TABLE PlayerUniformMeasurement ADD CONSTRAINT Fk_PlayerUniformMeasurement_Uniforms	FOREIGN KEY (UniformId)
	REFERENCES Uniforms(UniformId);
ALTER TABLE PlayerUniformMeasurement ADD CONSTRAINT Fk_PlayerUniformMeasurement_OrgPlayer	FOREIGN KEY (PlayerId)
	REFERENCES OrgPlayer(PlayerId);


INSERT INTO Uniforms
(SportsId, UniformName, UniformDesc, SizeType,LookupName, IsActive,CreatedDate)
Values
(1, 'Jersey', 'Baseball Jersey', 'size','jersey', 1, GETUTCDATE()),
(1, 'Shoe', 'Baseball Shoe', 'number','shoe', 1, GETUTCDATE()),
(1, 'Hat', 'Baseball Hat', 'size','hat', 1, GETUTCDATE()),
(1, 'Short', 'Baseball Short', 'size','short', 1, GETUTCDATE()),
(1, 'Shirt', 'Baseball Shirt', 'size','shirt', 1, GETUTCDATE());