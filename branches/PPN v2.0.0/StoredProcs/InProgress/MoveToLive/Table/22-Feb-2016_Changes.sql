 --====================23-Feb-2016================================
Insert into NotificationTemplate(Code, TriggerCondition, Title, Text, TextMobile, SendIN, Sender)
Values
	 ('UP0009','Player changes availability flag', 'Availablity Changed', '%USERNAME%  has changed their status to Unavailable from %FROMDATE% to %TODATE%','%USERNAME%  has changed their status to Unavailable from %FROMDATE% to %TODATE%', 'web','Player')

	 --====== 24-Feb-2016 ============
ALTER TABLE OrgPlayer Drop column JerseyNumber ;

ALTER TABLE SeasonPlayer DROP COLUMN JerseyNumber ;

update Uniforms
set LookupName = 'baseball'+LookupName
WHERE
	SportsId = 1
	
INSERT INTO Uniforms
(SportsId, UniformName, UniformDesc, SizeType, LookupName, IsActive, CreatedDate)
VALUES
((select SportsId FROM sportsType where DefSportsId = 'soccer'), 'Jersey', 'SoccerJersey', 'size', 'soccerjersey',1, GetUtcDate()),
((select SportsId FROM sportsType where DefSportsId = 'soccer'), 'Shoe', 'SoccerShoe', 'number', 'soccershoe',1, GetUtcDate()),
((select SportsId FROM sportsType where DefSportsId = 'soccer'), 'Sock', 'SoccerSock', 'size', 'soccersock',1, GetUtcDate())



--========= 25-Feb-2016 =========
-- selecting current season only ======
CREATE VIEW VWCurrentSeason
AS
SELECT * FROM [dbo].[OrgSeason] WITH (NOLOCK)
WHERE 
	CAST(GETUTCDATE() AS DATE) BETWEEN SeasonStartDate AND SeasonEndDate
	AND DeletedDate IS NULL
	
--======== SELECTING USER/PLAYER CURRENT SEASON WITH SEASONTEAM AND SeasonTeamName
CREATE VIEW VWUserCurrentSeason AS
SELECT OP.UserId, OP.PlayerId, OS.SeasonId, OST.SeasonTeamId, OST.SeasonTeamName
FROM
	[dbo].[OrgSeason] OS WITH (NOLOCK)
INNER JOIN
	[dbo].[OrgSeasonTeam] OST WITH (NOLOCK)
	ON OS.SeasonId = OST.SeasonId
INNER JOIN
	[dbo].[OrgSeasonTeamRoster] OSTR WITH (NOLOCK)
	ON OST.SeasonTeamId = OSTR.SeasonTeamId
INNER JOIN
	[dbo].[OrgPlayer] OP WITH (NOLOCK)
	ON OSTR.PlayerId = OP.PlayerId
INNER JOIN
	VWOrgUserLatestStatus VUL
	ON OP.OrganizationId = VUL.OrganizationId
	AND OP.UserId = VUL.UserId
WHERE VUL.UserStatusId NOT IN (Select StatusId FROM [dbo].[ContractStatus]
								WHERE UseFor ='userstatus' 
								AND LookupName IN ('inactiveUserstatus','releasedUserstatus'))
	AND CAST(GETUTCDATE() AS DATE) BETWEEN OS.SeasonStartDate AND OS.SeasonEndDate
	AND OS.DeletedDate IS NULL
	AND OST.DeletedDate IS NULL
	AND OSTR.DeletedDate IS NULL
	AND OP.DeletedDate IS NULL
	
--=== SELECT ORGANIZATION IN WHICH USER IS ACTIVE ======
CREATE VIEW VWUserActiveOrg
AS
SELECT OP.OrganizationId, OP.UserId, OP.PlayerId
FROM 
	[dbo].[OrgPlayer] OP WITH (NOLOCK)
INNER JOIN
	VWOrgUserLatestStatus VUL
	ON OP.OrganizationId = VUL.OrganizationId
	AND OP.UserId = VUL.UserId
WHERE VUL.UserStatusId NOT IN (Select StatusId FROM
ContractStatus WHERE UseFor ='userstatus' AND LookupName IN ('inactiveUserstatus','releasedUserstatus'))
AND OP.DeletedDate IS NULL
	
	
--=============== 29-Feb-2016 ==========

--=== addition of column in table cause change in view
ALTER VIEW [dbo].[VWOrgPlayerlatestcontractStatus]
AS
WITH PS AS (
SELECT Row_Number() OVER (partition by OrganizationId, UserId order by EffectiveDate Desc) AS RowNumber,
OrgPlayerContractStatusId, OrganizationId, UserId, ContractStatusId, EffectiveDate, EffectiveToDate
,CreatedBy, CreatedDate, UpdatedBy, UpdatedDate, DeletedBy, DeletedDate, Note, ContractPrice,
OrgContractTypeId, RenewalDate, IsMonthlyPayment, PaidAmount, ContractSignedDate
FROM OrgPlayerContractStatus
WHERE DeletedDate IS NULL)
SELECT RowNumber,
OrgPlayerContractStatusId, OrganizationId, UserId, ContractStatusId, EffectiveDate, EffectiveToDate
,CreatedBy, CreatedDate, UpdatedBy, UpdatedDate, DeletedBy, DeletedDate, Note, ContractPrice,
OrgContractTypeId, RenewalDate, IsMonthlyPayment, PaidAmount, ContractSignedDate
FROM PS
WHERE RowNumber = 1;
GO

--=== coach user status insert into this table
INSERT INTO OrgUserStatus
(OrganizationId, UserId, UserStatusId,EffectiveDate,CreatedDate)
SELECT OrganizationId, UserId, ContractStatusId, getutcdate(), getutcdate()
from OrganizationCoach OC
inner join
	ContractStatus C
	on oc.ContractStatusId = c.StatusId
where
	oc.DeletedDate IS NULL
	AND C.UseFor = 'userstatus'

-- MAKE ALL COACH TO ACTIVE USER STATUS
INSERT INTO OrgUserStatus
(OrganizationId, UserId, UserStatusId,EffectiveDate,CreatedDate)
SELECT OC.OrganizationId, OC.UserId,(select statusId FROM ContractStatus WHERE LookupName = 'activeuserstatus') , getutcdate(), getutcdate()
from OrganizationCoach OC
left join
	OrgUserStatus OU
	on oc.OrganizationId = ou.OrganizationId
	and oc.UserId = ou.UserId
where
	oc.DeletedDate IS NULL
	and ou.OrgUserStatusId IS NULL;
	
--========== 01-Mar-2016 ==============
insert INTO TeamSkillLevel
(SportsId, TeamSkillName, DisplayOrder, ShortName, IsActive, CreatedBy, CreatedDate)
VALUES
((SELECT SportsId FROM SportsType WHERE DefSportsId = 'soccer'), 'A', 1, 'A', 1, null, getutcdate()),
((SELECT SportsId FROM SportsType WHERE DefSportsId = 'soccer'), 'AA', 1, 'AA', 1, null, getutcdate()),
((SELECT SportsId FROM SportsType WHERE DefSportsId = 'soccer'), 'AAA', 1, 'AAA', 1, null, getutcdate()),
((SELECT SportsId FROM SportsType WHERE DefSportsId = 'soccer'), 'Major', 1, 'major', 1, null, getutcdate());


--=============== 02-Mar-2016 =============
CREATE VIEW VWUserRolesOrganizationWise
AS
SELECT OUR.ORganizationRoleId, OUR.OrganizationId, OUR.UserId, OUR.UserRoleId, UR.RoleName,UR.DisplayName, UR.ShortName, UR.CategoryType
FROM 
	[dbo].[OrganizationUserRoles] OUR WITH (NOLOCK)
INNER JOIN
	[dbo].[UserRole] UR WITH (NOLOCK)
	ON OUR.UserRoleId = UR.UserRoleId
	

UPDATE Position 
SET ShortName = 'DF' ,DisplayOrder = 2
WHERE ShortName = 'DEF'

UPDATE Position 
SET ShortName = 'FW', PositionName = 'Forward', DisplayOrder = 4
WHERE ShortName = 'STK'

UPDATE Position	
SET DisplayOrder = 3
WHERE ShortName = 'MF'

---==============

INSERT INTO AgeGroup
(GroupName, ShortName, DisplayOrder, IsActive,CreatedDate, SportsId, UptoAge)
VALUES
('10 and Under', 'U10', 1, 1, GETUTCDATE(), (Select SportsId FROM SportsType where DefSportsId = 'soccer'), 10),
('13 and Under', 'U13', 1, 1, GETUTCDATE(), (Select SportsId FROM SportsType where DefSportsId = 'soccer'), 13),
('16 and Under', 'U10', 1, 1, GETUTCDATE(), (Select SportsId FROM SportsType where DefSportsId = 'soccer'), 16),
('19 and Under', 'U19', 1, 1, GETUTCDATE(), (Select SportsId FROM SportsType where DefSportsId = 'soccer'), 19),
('23 and Under', 'U23', 1, 1, GETUTCDATE(), (Select SportsId FROM SportsType where DefSportsId = 'soccer'), 23),
('All Ages', 'All', 1, 1, GETUTCDATE(), (Select SportsId FROM SportsType where DefSportsId = 'soccer'), 100)
