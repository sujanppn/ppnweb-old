--====================16-Feb-2016================================

 Alter Table SeasonPlayer
 Add MaxAgeGroupId INT 
 
 Alter Table SeasonPlayer
 Add Constraint Fk_SeasonPlayer_AgeGroup_MaxAgeGroupId Foreign Key (MaxAgeGroupId) References AgeGroup(GroupId)
 
--============ 
UPDATE AgeGroup 
SET GroupName = CAST(uptoage as  varchar(2))+ ' and Under'
WHERE 
	GroupName Like '%Under%'
	
ALTER TABLE SeasonPlayer ADD IsActive BIT;

UPDATE SeasonPlayer 
set IsActive = 1

--========= 18-Feb-2018
ALTER TABLE OrgPlayerContractDoc ADD ContractDocCode UNIQUEIDENTIFIER DEFAULT NEWID();


-- to get latest contract doc for each Player contract status
CREATE VIEW VWPlayerLatestContractDoc
AS
WITH PD AS (
SELECT Row_Number() OVER (partition by OrgPlayerContractStatusId order by CreatedOnUtc Desc) AS RowNumber,
OrgPlayerContractDocId, OrgPlayerContractStatusId, ContractFile, Notes, ContractDocCode
,CreatedBy, CreatedOnUtc, UpdatedBy, UpdateOnUtc, DeletedBy, DeletedOnUtc, IsSent
FROM OrgPlayerContractDoc
WHERE DeletedOnUtc IS NULL)
SELECT RowNumber,
OrgPlayerContractDocId, OrgPlayerContractStatusId, ContractFile, Notes, ContractDocCode
,CreatedBy, CreatedOnUtc, UpdatedBy, UpdateOnUtc, DeletedBy, DeletedOnUtc, IsSent
FROM PD
WHERE RowNumber = 1;
GO

--================== 23-Feb-2016 ==========
ALTER TABLE OrgPlayer ADD JerseyNumber SMALLINT;

ALTER TABLE SeasonPlayer ADD JerseyNumber SMALLINT;

ALTER TABLE PlayerDraft ADD JerseyNumber SMALLINT;

INSERT INTO SportsDominantPlace
(SportsId, DominantPlaceName, ShortName, IsActive, CreatedDate)
Values
((select SportsId FROM SportsType where defSportsId = 'soccer'), 'Foot','foot', 1, getutcdate());
