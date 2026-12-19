/****** Object:  StoredProcedure [dbo].[sp.LocationHavingStation.Get]    Script Date: 6/28/2017 3:51:08 AM ******/

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO


-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
/*
Test 
    Exec [dbo].[sp.LocationHavingStation.Get] 
	@OrganizationId    = 1271
	,@RequestingUserId = 3
	,@ShowAll          = 1


	select * from Location where OrganizationId = 1271
	select * from Location where LocationId = 111
	select * from Station Where LocationId = 354
*/

-- =============================================
ALTER PROCEDURE [dbo].[sp.LocationHavingStation.Get] @OrganizationId   INT,
                                                     @RequestingUserId INT = NULL,
                                                     @ShowAll          BIT = 0
AS
     BEGIN
         SET NOCOUNT ON;
         SELECT DISTINCT
                l.LocationId,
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
                END AS LocationName,
                l.AllowStation,
                l.TimeZone,
                IsNULL(tz.BaseUtcOffsetSec, -300 * 60) / 60 AS OFFSET,
                CONVERT(VARCHAR(10), TSqlToolbox.DateTimeUtil.UDF_ConvertUtcToLocalByTimezoneIdentifier(l.TimeZone, l.OpeningHour), 108) AS OpeningHour,
                CONVERT(VARCHAR(10), TSqlToolbox.DateTimeUtil.UDF_ConvertUtcToLocalByTimezoneIdentifier(l.TimeZone, l.ClosingHour), 108) AS ClosingHour,
                '['+ISNULL(STUFF(
                                (
                                    SELECT DISTINCT
                                           ',{'+'"StationTypeId":'+CAST(s.StationTypeId AS VARCHAR)+','+'"StationTypeName":"'+st.StationTypeName+'"}'
                                    FROM station AS s
                                         LEFT JOIN StationType AS st ON s.StationTypeId = st.StationTypeId
                                    WHERE L.LocationId = s.LocationId
                                          AND s.DeletedDate IS NULL
                                          AND s.StationTypeId IS NOT NULL FOR XML PATH('')
                                ), 1, 1, ''), '')+']' AS StationType,
                ISNULL(l.FeePerThirtyMinutes,
                      (
                          SELECT SUM(FeePerThirtyMinutes)
                          FROM Station
                          WHERE LocationId = l.LocationId
                                AND OrganizationId = @OrganizationId
                                AND DeletedDate IS NULL
                      )) AS FeePerThirtyMinutes,
                ISNULL(l.FeePerDay,
                      (
                          SELECT SUM(FeePerThirtyMinutes)
                          FROM Station
                          WHERE LocationId = l.LocationId
                                AND OrganizationId = @OrganizationId
                                AND DeletedDate IS NULL
                      ) * (DATEDIFF(Minute, CAST(TSqlToolbox.DateTimeUtil.UDF_ConvertUtcToLocalByTimezoneIdentifier(l.TimeZone, l.OpeningHour) AS TIME), CAST(TSqlToolbox.DateTimeUtil.UDF_ConvertUtcToLocalByTimezoneIdentifier(l.TimeZone, l.ClosingHour) AS TIME)) / 30)) AS FeePerDay,
                SUBSTRING(
                         (
                             SELECT ','+CAST(s.StationId AS VARCHAR)
                             FROM Station AS s
                             WHERE L.LocationId = s.LocationId
                                   AND s.DeletedDate IS NULL FOR XML PATH('')
                         ), 2, 200000) AS StationIds
         FROM Location l
              INNER JOIN Station s ON l.LocationId = s.LocationId
                                      AND l.OrganizationId = s.OrganizationId
                                      AND s.DeletedDate IS NULL
              LEFT JOIN StateProvince AS sp ON l.StateId = sp.StateId
              LEFT JOIN TSqlToolbox.DateTimeUtil.Timezone AS tz ON l.TimeZone = tz.Identifier
         WHERE l.OrganizationId = @OrganizationId
               AND l.DeletedDate IS NULL
               AND ((@ShowAll = 1
                     AND
                    (
                        SELECT COUNT(stationId)
                        FROM Station s1
                        WHERE s1.LocationId = l.LocationId
                              AND s1.DeletedDate IS NULL
                    ) > 0)
                    OR (@ShowAll = 0
                        AND l.AllowStation = 1
                        AND
                       (
                           SELECT COUNT(stationId)
                           FROM Station s1
                           WHERE s1.LocationId = l.LocationId
                                 AND s1.IsActive = 1
                                 AND s1.DeletedDate IS NULL
                       ) > 0))
         ORDER BY CASE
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
                  END;
     END; 
