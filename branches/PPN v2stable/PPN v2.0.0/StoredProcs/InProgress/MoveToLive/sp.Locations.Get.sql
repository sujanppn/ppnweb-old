/****** Object:  StoredProcedure [dbo].[sp.Locations.Get]    Script Date: 6/22/2017 5:14:31 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

/*THIS PROCEDURE IS USED TO LIST THE Locations according to Organization
@Created By: Deepshikha Khadgi
Created Date: 23th May, 2016
Test: 
DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

	EXEC [dbo].[sp.Locations.Get]
		@OrganizationId = 2
		,@RequestingUserId	= 3
		,@SearchText = ''
		,@ShowAllLocation = 0

*/
/*
Updated By: Deepshikha Khadgi
Change Log Date:05/30/2016
Desc: Latitude, Longitude Removed, and other fields added in Location table
Test: 
    EXEC [dbo].[sp.Locations.Get] 98, NULL
*/
ALTER PROCEDURE [dbo].[sp.Locations.Get] 
(
  @OrganizationId    BIGINT
  ,@RequestingUserId INT = NULL
  ,@SearchText       VARCHAR(200) = ''
  ,@ShowAllLocation BIT = 1
)
AS
  BEGIN
      -- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
      SET NOCOUNT ON;

      SELECT l.LocationId,
             count(s.StationId) AS StationCount
      INTO   #TmpLocations
      FROM   Location AS l
             LEFT JOIN Station AS s
                    ON l.LocationId = s.LocationId
				AND l.OrganizationId = s.OrganizationId
      WHERE  l.OrganizationId = @OrganizationId
             AND l.DeletedDate IS NULL
		   AND s.DeletedDate IS NULL
      GROUP  BY l.LocationId
      ORDER  BY l.LocationId

      SELECT L.LocationId,
             L.OrganizationId,
             L.LocationName,
             L.TimeZone,
             CONVERT(VARCHAR(10), TSqlToolbox.DateTimeUtil.UDF_ConvertUtcToLocalByTimezoneIdentifier(L.TimeZone, L.OpeningHour), 108) AS OpeningHour,
             CONVERT(VARCHAR(10), TSqlToolbox.DateTimeUtil.UDF_ConvertUtcToLocalByTimezoneIdentifier(L.TimeZone, L.ClosingHour), 108) AS ClosingHour,
             --Latitude,
             --Longitude,
             ISNULL(L.Street1, '')                                                                                                    AS Street1,
             ISNUll(L.Street2, '')                                                                                                    AS Street2,
             ISNULL(L.City, '')                                                                                                       AS City,
             SP.StateId                                                                                                               AS StateId,
             ISNULL(SP.StateName, '')                                                                                                 AS StateName,
             C.CountryId                                                                                                              AS CountryId,
             ISNULL(C.COuntryName, '')                                                                                                AS CountryName,
             ISNULL(Notes, '')                                                                                                        AS Notes,
             ISNULL(L.Url, '')                                                                                                        AS Url,
             L.LocationName + ' '
             + ISNULL('( '+Stuff( COALESCE(',' + L.City, '') + COALESCE(', ' + SP.StateName, ''), 1, 1, '')+' )', '')                 AS DisplayLocationName,
             ISNULL(L.AllowStation, 0)                                                                                                AS AllowStation,
             CASE
               WHEN tl.StationCount > 0 THEN cast(1 AS BIT)
               ELSE cast(0 AS BIT)
             END                                                                                                                      AS HasStation,
		   StationCount
      FROM   [dbo].[Location] L
             LEFT JOIN #TmpLocations AS tl
                     ON l.LocationId = tl.LocationId
             LEFT JOIN [dbo].[Country] C
                    ON L.CountryId = C.CountryId
             LEFT JOIN [dbo].[StateProvince] SP
                    ON L.StateId = SP.StateId
                       AND L.CountryId = SP.CountryId
                       AND C.CountryId = SP.CountryId
      WHERE  ( L.OrganizationId = @OrganizationId OR L.OrganizationId IS NULL )
			 AND ((@ShowAllLocation = 0 AND L.AllowStation = 1) OR (@ShowAllLocation = 1))
             AND L.LocationName LIKE '%' + ISNULL(@SearchText, '') + '%'
             AND L.DeletedDate IS NULL
      ORDER  BY L.LocationName
  END; 