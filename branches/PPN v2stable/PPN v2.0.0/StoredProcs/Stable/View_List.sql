-- 14-Jan-2016 =======
--====== creating view to select latest contract status of User ==========
CREATE VIEW VWOrgPlayerlatestcontractStatus
AS
WITH PS AS (
SELECT Row_Number() OVER (partition by OrganizationId, UserId order by EffectiveDate Desc) AS RowNumber,
OrgPlayerContractStatusId, OrganizationId, UserId, ContractStatusId, EffectiveDate, EffectiveToDate
,CreatedBy, CreatedDate, UpdatedBy, UpdatedDate, DeletedBy, DeletedDate
FROM OrgPlayerContractStatus
WHERE DeletedDate IS NULL)
SELECT RowNumber,
OrgPlayerContractStatusId, OrganizationId, UserId, ContractStatusId, EffectiveDate, EffectiveToDate
,CreatedBy, CreatedDate, UpdatedBy, UpdatedDate, DeletedBy, DeletedDate
FROM PS
WHERE RowNumber = 1;
GO

--======== to select user's latest graduation detail ===
CREATE VIEW VWUserLatestAcademicInfo
AS
WITH AI AS
(SELECT ROW_NUMBER() OVER (PARTITION BY UserId ORDER BY GraduationYear DESC) AS RowNumber
,AcademicInfoId, UserId, GraduationYear, SchoolType, SchoolName, Address1, Address2, City, StateId, CountryId, ZipCode, PhoneNumber, Counselor
,CounselorPhoneNumber, CounselorEmail, GPA, SATScore, ACTScore, Starr, ClassRank, Acheivement, ExtraActivity, Volunteer, VisibilityMode, IsActive 
,CreatedBy, CreatedDate, UpdatedBy, UpdatedDate, DeletedBy, DeletedDate
FROM AcademicInfo
WHERE DeletedDate IS NULL)
SELECT AcademicInfoId, UserId, GraduationYear, SchoolType, SchoolName, Address1, Address2, City, StateId, CountryId, ZipCode, PhoneNumber, Counselor
,CounselorPhoneNumber, CounselorEmail, GPA, SATScore, ACTScore, Starr, ClassRank, Acheivement, ExtraActivity, Volunteer, VisibilityMode, IsActive 
,CreatedBy, CreatedDate, UpdatedBy, UpdatedDate, DeletedBy, DeletedDate
FROM AI
WHERE RowNumber = 1	
GO

--============ to select Player's latest team in Organization=======

CREATE VIEW VWPlayerLatestTeam
AS
WITH Team AS
(SELECT ROW_NUMBER() OVER (PARTITION BY OSTR.PlayerId ORDER BY OS.SeasonStartDate DESC) AS RowNumber
,OS.SeasonStartDate, OSTR.TeamRosterId, OSTR.SeasonTeamId, OSTR.PlayerId
,OSTR.JerseyNumber, OSTR.PlayerStatus, OSTR.AccountStatus, OSTR.AvailableId, OSTR.UnavailableNote, OSTR.IsActive
,OSTR.CreatedBy, OSTR.CreatedDate, OSTR.UpdatedBy, OSTR.UpdatedDate, OSTR.DeletedBy, OSTR.DeletedDate
FROM 
	[dbo].[OrgSeasonTeamRoster] OSTR WITH (NOLOCK)
INNER JOIN
	[dbo].[OrgSeasonTeam] OST WITH (NOLOCK)
	ON OSTR.SeasonTeamId = OST.SeasonTeamId
INNER JOIN 
	[dbo].[OrgSeason] OS WITH (NOLOCK)
	ON OST.SeasonId = OS.SeasonId
WHERE
	OS.SeasonState = 'CURRENT'
	AND OSTR.DeletedDate IS NULL
	AND OST.DeletedDate IS NULL
	AND OS.DeletedDate IS NULL
)
SELECT RowNumber
,  SeasonStartDate, TeamRosterId,SeasonTeamId, PlayerId
,JerseyNumber, PlayerStatus, AccountStatus, AvailableId, UnavailableNote, IsActive
,CreatedBy, CreatedDate, UpdatedBy, UpdatedDate, DeletedBy, DeletedDate
FROM Team
WHERE RowNumber = 1
GO

--====== creating view to select latest User status In Organization ==========
CREATE VIEW VWOrgUserLatestStatus
AS
WITH PS AS (
SELECT Row_Number() OVER (partition by OrganizationId, UserId order by EffectiveDate Desc) AS RowNumber,
OrgUserStatusId, OrganizationId, UserId, UserStatusId, EffectiveDate
,CreatedBy, CreatedDate, UpdatedBy, UpdatedDate, DeletedBy, DeletedDate
FROM OrgUserStatus
WHERE DeletedDate IS NULL)
SELECT RowNumber,
OrgUserStatusId, OrganizationId, UserId, UserStatusId, EffectiveDate
,CreatedBy, CreatedDate, UpdatedBy, UpdatedDate, DeletedBy, DeletedDate
FROM PS
WHERE RowNumber = 1;