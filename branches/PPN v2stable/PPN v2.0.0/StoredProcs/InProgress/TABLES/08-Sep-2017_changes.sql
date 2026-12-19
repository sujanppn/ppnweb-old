---============ 08-Sep-2017 ===========
INSERT INTO AvailableState
(AvailState, IsActive, CreatedDate, DisplayToUser, LookupName, Color)
VALUES
('On Loan', 1, GETUTCDATE(), 1, 'onloan', '#c2c2a3')

--========

CREATE VIEW [dbo].[VWOrgAddress] AS
WITH CTE AS
(SELECT 
    ROW_NUMBER() OVER (PARTITION BY OrganizationId, AddressType ORDER BY CreatedDate DESC) AS RowNumber
    ,AddressId
FROM 
    [Address] 
WHERE
    DeletedDate IS NULL
)
SELECT A.AddressId, A.UserId, A.OrganizationId, A.AddressType, A.Address1, A.Address2, A.City, A.StateId, A.CountryId, A.ZipCode, A.IsActive
	,A.ApartmentSuite, A.FirstName, A.LastName, A.PhoneNumber, A.Email
	,C.CountryName 
	,C.TwoLetterIsoCode
	,S.StateName 
FROM
    CTE
INNER JOIN
    [Address] A
	ON A.AddressId = CTE.AddressId
LEFT JOIN
	[dbo].[Country] C WITH (NOLOCK)
	ON A.CountryId = C.CountryId
	AND C.DeletedDate IS NULL
LEFT JOIN
	[dbo].[StateProvince] S WITH (NOLOCK)
	ON A.StateId = S.StateId
	AND S.DeletedDate IS NULL
WHERE
    RowNumber = 1
	
--=======11-Sep-2017 ========
CREATE TYPE UT_EventDate AS TABLE
(
	StartDate DATETIME
	,EndDate DATETIME
);

CREATE TYPE UT_EventMetaId AS TABLE
(
	EventMetaId BIGINT
);

--====== 19-Sep-2017 ====

ALTER VIEW [dbo].[VWEventLocation]
AS
SELECT 
	E.EventMetaId, L.OrganizationId, L.LocationName, L.Notes, L.Url, L.Street1, L.Street2, L.City, L.StateId, L.CountryId, L.ZipCode
	, C.CountryName, S.StateName
FROM 
	[dbo].[EventMeta] E WITH (NOLOCK)
INNER JOIN
	[dbo].[EventMetaLocation] EL WITH (NOLOCK)
	ON E.EventMetaId = EL.EventMetaId
INNER JOIN 
	[dbo].[Location] L WITH (NOLOCK)
	ON EL.LocationId = L.LocationId
LEFT JOIN
    [dbo].[Country] C WITH (NOLOCK)
    ON C.CountryId = L.CountryId
LEFT JOIN
    [dbo].[StateProvince] S WITH (NOLOCK)
    ON S.StateId = L.StateId
WHERE
	E.DeletedDate IS NULL
	AND EL.DeletedDate IS NULL
	AND L.DeletedDate IS NULL