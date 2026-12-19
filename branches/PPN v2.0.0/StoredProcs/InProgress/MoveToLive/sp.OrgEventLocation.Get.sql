/****** Object:  StoredProcedure [dbo].[sp.OrgEventLocation.Get]    Script Date: 6/28/2017 2:32:55 AM ******/

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO


/*
    Test:
    EXEC [dbo].[sp.OrgEventLocation.Get] 56, 1378
*/

ALTER PROCEDURE [dbo].[sp.OrgEventLocation.Get]
(@OrganizationId   INT,
 @RequestingUserId INT
)
AS
     BEGIN
         SET NOCOUNT ON;
         DECLARE @OrganizationName VARCHAR(50)= '';
         SELECT @OrganizationName = oi.OrganizationName
         FROM OrganizationInfo oi
         WHERE OrganizationId = @OrganizationId
               AND DeletedDate IS NULL;
         SELECT LocationId,
                LocationName,
                City,
                StateName,
                DisplayName,
                OrganizationName,
                HasStation
         FROM
         (
             SELECT DISTINCT
                    l.LocationId,
                    LocationName,
                    City,
                    sp.StateName,
                    CASE
                        WHEN L.LocationId IS NULL
                        THEN ''
                        ELSE Isnull(L.LocationName, '')+CASE
                                                            WHEN L.City IS NULL
                                                                 AND SP.StateName IS NULL
                                                            THEN ''
                                                            ELSE ' ('+Isnull(L.City, '')+CASE
                                                                                             WHEN L.City IS NULL
                                                                                                  OR SP.StateName IS NULL
                                                                                             THEN ''
                                                                                             ELSE ', '
                                                                                         END+Isnull(SP.StateName, '')+')'
                                                        END
                    END AS DisplayName,
                    @OrganizationName AS OrganizationName,
                    CASE
                        WHEN COUNT(s.StationId) OVER(ORDER BY s.LocationId) > 0
                        THEN CAST(1 AS BIT)
                        ELSE CAST(0 AS BIT)
                    END AS HasStation
             FROM Location AS l
                  LEFT JOIN StateProvince AS sp ON l.StateId = sp.StateId
                  LEFT JOIN Station AS s ON l.LocationId = s.LocationId
                                            AND s.DeletedDate IS NULL
             WHERE l.OrganizationId = @OrganizationId
                   AND l.DeletedDate IS NULL
             UNION ALL
             SELECT DISTINCT
                    l.LocationId,
                    l.LocationName,
                    l.City,
                    sp.StateName,
                    CASE
                        WHEN L.LocationId IS NULL
                        THEN ''
                        ELSE Isnull(L.LocationName, '')+CASE
                                                            WHEN L.City IS NULL
                                                                 AND SP.StateName IS NULL
                                                            THEN ''
                                                            ELSE ' ('+Isnull(L.City, '')+CASE
                                                                                             WHEN L.City IS NULL
                                                                                                  OR SP.StateName IS NULL
                                                                                             THEN ''
                                                                                             ELSE ', '
                                                                                         END+Isnull(SP.StateName, '')+')'
                                                        END
                    END AS DisplayName,
                    oi.OrganizationName,
                    CASE
                        WHEN COUNT(s.StationId) OVER(ORDER BY l.LocationId) > 0
                        THEN CAST(1 AS BIT)
                        ELSE CAST(0 AS BIT)
                    END AS HasStation
             FROM Reservation AS r
                  INNER JOIN Station AS s ON r.StationId = s.StationId
                  LEFT JOIN Location AS l ON s.LocationId = l.LocationId
                  LEFT JOIN StateProvince AS sp ON l.StateId = sp.StateId
                  LEFT JOIN OrganizationInfo AS oi ON s.OrganizationId = oi.OrganizationId
             WHERE ReservedBy = @RequestingUserId
                   AND oi.OrganizationId <> @OrganizationId
                   AND r.DeletedDate IS NULL
                   AND TSqlToolbox.DateTimeUtil.UDF_ConvertUtcToLocalByTimezoneIdentifier(s.StationTimeZone, r.StartDate) > TSqlToolbox.DateTimeUtil.UDF_ConvertUtcToLocalByTimezoneIdentifier(s.StationTimeZone, GETUTCDATE())
             AND l.LocationId IS NOT NULL
             AND l.LocationName IS NOT NULL
         ) A
         ORDER BY LocationName;
     END; 
