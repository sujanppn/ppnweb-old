
ALTER VIEW [dbo].[VWEventLocation]
AS
SELECT 
	E.EventMetaId, L.OrganizationId, L.LocationName, L.Notes, L.Url, L.Street1, L.Street2, L.City, L.StateId, L.CountryId, L.ZipCode
	, C.CountryName, S.StateName
	,STUFF(((CASE WHEN ISNULL(L.Street1,'') = '' THEN '' ELSE ',' + L.Street1  END)
			+ (CASE WHEN ISNULL(L.Street2,'') = '' THEN '' ELSE ',' + L.Street2   END)
			+ (CASE WHEN ISNULL(L.City,'') = '' THEN '' ELSE ',' + L.City END)
			+ (CASE WHEN ISNULL(S.StateName,'') = '' THEN '' ELSE ',' + S.StateName END)
			),1,1,'') AS LocationForMap
	,(CASE WHEN L.LocationId IS NULL THEN E.Location 
						ELSE ISNULL(L.LocationName,'') + 
							CASE WHEN L.City IS NULL AND S.StateName IS NULL THEN '' 
								ELSE ' (' + ISNULL(L.City,'') + 
									CASE WHEN L.City IS NULL OR S.StateName IS NULL THEN '' ELSE ', ' 
									END 
									+ ISNULL(S.StateName,'') +')' 
							END
						END) AS LocationName1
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
	AND L.DeletedDate IS NULL;