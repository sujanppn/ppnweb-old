-- 14-Jan-2016 =======
--====== creating view to select latest contract status of User ==========
CREATE VIEW VWOrgPlayerlatestcontractStatus
AS
WITH PS AS (
SELECT Row_Number() OVER (partition by OrganizationId, UserId order by EffectiveDate Desc) AS RowNumber,
OrgPlayerContractStatusId, OrganizationId, UserId, ContractStatusId, EffectiveDate
,CreatedBy, CreatedDate, UpdatedBy, UpdatedDate, DeletedBy, DeletedDate
FROM OrgPlayerContractStatus
WHERE DeletedDate IS NULL)
SELECT RowNumber,
OrgPlayerContractStatusId, OrganizationId, UserId, ContractStatusId, EffectiveDate
,CreatedBy, CreatedDate, UpdatedBy, UpdatedDate, DeletedBy, DeletedDate
FROM PS
WHERE RowNumber = 1;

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


--============ to select Player's latest team in Organization=======
CREATE VIEW VWPlayerLatestTeam
AS
WITH Team AS
(SELECT ROW_NUMBER() OVER (PARTITION BY OSTR.PlayerId ORDER BY OST.SeasonYear DESC, OS.SeasonStartMonth DESC,OS.SeasonStartDay DESC) AS RowNumber
, OST.SeasonYear, OS.SeasonStartMonth, OS.SeasonStartDay, OSTR.TeamRosterId, OSTR.SeasonTeamId, OSTR.PlayerId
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
	OSTR.DeletedDate IS NULL
	AND OST.DeletedDate IS NULL
	AND OS.DeletedDate IS NULL
)
SELECT RowNumber
, SeasonYear, SeasonStartMonth, SeasonStartDay, TeamRosterId,SeasonTeamId, PlayerId
,JerseyNumber, PlayerStatus, AccountStatus, AvailableId, UnavailableNote, IsActive
,CreatedBy, CreatedDate, UpdatedBy, UpdatedDate, DeletedBy, DeletedDate
FROM Team
WHERE RowNumber = 1