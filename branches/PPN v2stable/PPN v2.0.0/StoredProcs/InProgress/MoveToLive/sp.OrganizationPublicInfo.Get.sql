/*
Created by: Vivek Shrestha
Created Date: 19 Jul 2016
Desc: To Get data from Organization Info

Test: 
EXEC [dbo].[sp.OrganizationPublicInfo.Get]
	@PPNDomain = 'xyzz'

*/

/*
Updated By:
Change Log Date:
Desc: 
*/


ALTER PROCEDURE [dbo].[sp.OrganizationPublicInfo.Get]
(
	@PPNDomain			VARCHAR(200) = NULL
	,@OrganizationId	INT = NULL
	,@EventMetaId		BIGINT = NULL
	,@RootURL VARCHAR(100) = 'https://api.ppnsports.com'
)AS
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	IF (@OrganizationId IS NULL AND @PPNDomain IS NOT NULL AND @PPNDomain != '')
	BEGIN
		SELECT @OrganizationId = OrganizationId FROM OrganizationInfo WHere PPNDomain = @PPNDomain AND DeletedDate IS NULL
	END;
	IF (@OrganizationId IS NULL AND @EventMetaId IS NOT NULL)
	BEGIN
		SELECT @OrganizationId = OwnerOrganizationId from EventMeta EM Where EventMetaId = @EventMetaId AND DeletedDate IS NULL
	END;
	
	SELECT E.EventTitle, E.Description, (CASE WHEN E.EventImage = '' THEN '' ELSE @RootURL + E.EventImage END) EventImage
		,VL.LocationName1 AS Location
		,VL.LocationForMap AS LocationForMap
		,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (E.EventTimeZone,E.[StartDate]) AS StartDateWithTimeZone
		,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (E.EventTimeZone,E.[EndDate] ) AS EndDateWithTimeZone
		,OS.SeasonName As SeasonName
		,ISNULL(E.[AllDayFlag],1) AS AllDayFlag
		,(SELECT DisplayName FROM  [TSqlToolbox].[DateTimeUtil].[Timezone] a
			WHERE a.Identifier = E.EventTimeZone ) AS TimeZoneDisplayName
		,(SELECT ShortName FROM  [TSqlToolbox].[DateTimeUtil].[Timezone] a
			WHERE a.Identifier = E.EventTimeZone ) AS TimeZoneShortName
		, E.EventTimeZone As EventTimeZone
		,E.OwnerOrganizationId AS OrganizationId
	INTO #Tmp_EventMeta 
	FROM
		dbo.EventMeta E
	LEFT JOIN
		[dbo].[OrgSeason] OS WITH (NOLOCK)
		ON E.SeasonId = OS.SeasonId
	LEFT JOIN
		[dbo].[VWEventLocation] VL
		ON E.EventMetaId = VL.EventMetaId
	WHERE
		E.EventMetaId = @EventMetaId;

	WITH TMP_TBL AS
	(
		SELECT
			(ROW_NUMBER() OVER(ORDER BY O.[OrganizationId]))  AS RowNumber
			,O.OrganizationId
		FROM 
			[dbo].[OrganizationInfo] O WITH(NOLOCK)
		WHERE 
			(O.OrganizationId = @OrganizationId)
	)

	SELECT TOP 1
		RowNumber
		,T.OrganizationId
		,ISNULL(O.[OrganizationCode],'') AS OrganizationCode
		,ISNULL(O.[OrganizationName],'') AS OrganizationName
		,ISNULL(O.[EmailAddress],'') AS EmailAddress
		,ISNULL(O.[GoverningId],0) AS GoverningId
		,ISNULL(O.[DefaultSportsId],0) AS SportsId
		,ISNULL(O.[IsActive],0) AS IsActive
		,ISNULL(O.[CreatedBy],0) AS CreatedBy
		,ISNULL(CONVERT(VARCHAR(10),O.[CreatedDate],1),'') AS CreatedDate
		,ISNULL(O.[UpdatedBy],0) AS UpdatedBy
		,ISNULL(CONVERT(VARCHAR(10),O.[UpdatedDate],1),'') AS UpdatedDate
		,ISNULL(O.[DeletedBy],0) AS DeletedBy
		,ISNULL(CONVERT(VARCHAR(10),O.[DeletedDate],1),'') AS DeletedDate
		,(CASE WHEN ISNULL(O.[ProfilePhoto],'') <> '' THEN @RootURL + O.[ProfilePhoto] ELSE '' END) AS ProfilePhoto
		,(CASE WHEN ISNULL(O.BrandImage,'') <> '' THEN @RootURL + O.BrandImage ELSE '' END) AS BrandImage
		,ISNULL(O.OrgIntroduction,'') AS OrgIntroduction
		,ISNULL(O.[TaxID],'') AS TaxID
		,ISNULL(O.[UserId],0) AS UserID
		,ISNULL(O.[PrimaryColor],'') AS PrimaryColor
		,ISNULL(O.[SecondaryColor],'') AS SecondaryColor
		,ISNULL(A.[AddressId],0) AS AddressId
		,ISNULL(A.[AddressOf],'') AS AddressOf
		,A.[AddressType] AS AddressType
		,ISNULL(A.[Address1],'') AS StreetAdderss
		,ISNULL(A.[Address2],'') AS StreetNumber
		,ISNULL(A.[City],'') AS City
		,ISNULL(A.[StateId],0) AS StateId
		,ISNULL(A.[CountryId],0) AS CountryId
		,ISNULL(A.[ZipCode],'') AS Zip
		,ISNULL(O.PhoneNumber,'') AS PhoneNumber
		,ISNULL(O.OrganizationTypeId,0) AS OrganizationTypeId
		,ISNULL(O.Website,'') AS Website
		,ISNULL(O.OrgFooter,'') AS OrgFooter
		,ISNULL(O.GoverningOrganization,'') AS GoverningOrganization
		,ISNULL(O.League,'') AS League
		,O.TimeZone AS TimeZone
		--,ISNULL(A.[PhoneNumber],'') AS PhoneNumber
		,ISNULL(A.[IsActive],0) AS Address_IsActive
		,ISNULL(CONVERT(VARCHAR(10),A.[CreatedDate],1),'') AS CreatedDate_Address
		,ISNULL(CONVERT(VARCHAR(10),A.[UpdatedDate],1),'') AS UpdatedDate_Address
		,ISNULL(CONVERT(VARCHAR(10),A.[DeletedDate],1),'') AS DeletedDate_Address
		,ISNULL(A.[ApartmentSuite],'') AS ApartmentSuite
		,ISNULL(ST.[SportsName],'') AS SportsName
		,ISNULL(SP.[StateName],'') AS StateName
		,ISNULL(C.[CountryName],'') AS CountryName
		,ISNULL(OT.[OrgTypeName],'') AS OrganizationTypeName
		,(SELECT TOP 1 DisplayName FROM [TSqlToolbox].[DateTimeUtil].[Timezone] WITH(NOLOCK)
			WHERE Identifier = O.TimeZone) AS TimeZoneName
		, TE.EventTitle AS EventTitle
		, TE.Description AS EventDescription
		, TE.EventImage AS EventImage
		,TE.Location AS Location
		,TE.LocationForMap As LocationForMap
		,TE.StartDateWithTimeZone AS StartDateWithTimeZone
		,TE.EndDateWithTimeZone AS EndDateWithTimeZone
		,TE.SeasonName AS SeasonName
		,TE.AllDayFlag AS AllDayFlag
		,TE.TimeZoneShortName AS TimeZoneShortName
		,TE.TimeZoneDisplayName AS TimeZoneDisplayName
		,TE.EventTimeZone AS EventTimeZone
		,OS.[Value] AS UserMustPay
		,ISNULL(OS.ShowFacilityInPulbicProfile,0) AS ShowFacilityInPulbicProfile
	FROM 
		TMP_TBL T
	INNER JOIN 
		[dbo].[OrganizationInfo] O  WITH(NOLOCK) ON O.OrganizationId = T.OrganizationId
	LEFT JOIN
		#Tmp_EventMeta TE
		ON O.OrganizationId = TE.OrganizationId
	LEFT JOIN 
		[dbo].[Address] A WITH(NOLOCK) 
		ON A.OrganizationId = T.OrganizationId 
		AND A.AddressType IS NULL
		AND A.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[Country] C WITH(NOLOCK) ON A.CountryId = C.CountryId AND C.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[StateProvince] SP WITH(NOLOCK) ON A.StateId = SP.StateId AND SP.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[OrganizationType] OT WITH(NOLOCK) ON O.OrganizationTypeId = OT.OrganizationTypeId AND OT.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[SportsType] ST WITH(NOLOCK) ON ST.SportsId = O.DefaultSportsId AND ST.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[OrgSettings] OS
		ON OS.OrganizationId = O.OrganizationId
		AND OS.DeletedDate IS NULL
	WHERE A.DeletedDate IS NULL
END;



