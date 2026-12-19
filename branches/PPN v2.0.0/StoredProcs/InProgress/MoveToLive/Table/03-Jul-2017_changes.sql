--== 03-Jul-2017 =============
ALTER TABLE PBTemplateActivity ADD AllowMultiRepsMeasurement BIT;

ALTER TABLE PBActivity ADD AllowNegativeMeasurement1 BIT, AllowNegativeMeasurement2 BIT,AllowNegativeMeasurement3 BIT;

--====04-Jul-2017 ============
ALTER TABLE OrgMembershipBill ADD BillDueDate DATETIME;

--======== 05-Jul-2017 ============

ALTER VIEW [dbo].[VW_UserProfile]
AS
SELECT UI.UserId , firstname , LastName
    ,  (UPPER(UI.LastName) + ', ' + CASE WHEN ISNULL(UI.FirstName,'') = ''  THEN '' ELSE UPPER(LEFT(UI.FirstName, 1)) + RIGHT(UI.FirstName,  LEN(UI.FirstName) - 1)END)  AS fullName
    ,  (ISNULL(UI.FirstName,'') + ' ' + ISNULL(UI.LastName,'') )  AS fullName1
    , UI.UserEmail, UI.EditionCategoryId, UP.BirthDate, UP.UserProfileImage, UP.SportsId, UP.Height, UP.Weight, UP.WeightUnitId
    ,UP.PhoneNumber, UP.CellNumber, UP.HighSchoolGraduation, UI.CreatedDate
FROM	   
    [dbo].[UserInfo] UI WITH (NOLOCK)
LEFT JOIN
    [dbo].[UserProfile] UP WITH (NOLOCK)
    ON UP.UserId = UI.UserId
	AND UP.DeletedDate IS NULL
WHERE
	UI.DeletedDate IS NULL
	
	
--======= 10-Jul-2017 ================
-- to get all users (deleted users also)	

ALTER  VIEW [dbo].[VW_AllUserProfile]
AS
SELECT UI.UserId , firstname , LastName
    ,  (UPPER(UI.LastName) + ', ' + CASE WHEN ISNULL(UI.FirstName,'') = ''  THEN '' ELSE UPPER(LEFT(UI.FirstName, 1)) + RIGHT(UI.FirstName,  LEN(UI.FirstName) - 1)END)  AS fullName
    ,  (ISNULL(UI.FirstName,'') + ' ' + ISNULL(UI.LastName,'') )  AS fullName1
    , UI.UserEmail, UI.EditionCategoryId, UP.BirthDate, UP.UserProfileImage, UP.SportsId, UP.Height, UP.Weight, UP.WeightUnitId
    ,UP.PhoneNumber, UP.CellNumber, UP.HighSchoolGraduation, UI.CreatedDate, UI.DeletedDate
FROM	   
    [dbo].[UserInfo] UI WITH (NOLOCK)
LEFT JOIN
    [dbo].[UserProfile] UP WITH (NOLOCK)
    ON UP.UserId = UI.UserId
	AND UP.DeletedDate IS NULL
	
	