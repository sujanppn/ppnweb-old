/****** Object:  StoredProcedure [dbo].[sp.Location.GetByLocationId]    Script Date: 6/22/2017 7:34:50 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

/*THIS PROCEDURE IS USED TO LIST THE Locations according to Organization
@Created By: Deepshikha Khadgi
Created Date: 23th May, 2016
Test: 
DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

	EXEC [dbo].[sp.Location.GetByLocationId]
		
	@RequestingUserId	= null
	,@Lid=93
	,@ReplaceFee = 1

	 

*/
/*
Updated By: Deepshikha Khadgi
Change Log Date:05/30/2016
Desc: Latitude, Longitude Removed, and other fields added in Location table
*/
ALTER PROCEDURE [dbo].[sp.Location.GetByLocationId] (
  @RequestingUserId INT = NULL
  ,@Lid             INT
  ,@ReplaceFee      BIT = 0)
AS
  BEGIN
      -- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
      SET NOCOUNT ON;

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
             ISNULL(L.ZipCode, '')                                                                                                    AS ZipCode,
             L.LocationName + ' '
             + ISNULL('( '+Stuff( COALESCE(',' + L.City, '') + COALESCE(', ' + SP.StateName, ''), 1, 1, '')+' )', '')                 AS DisplayLocationName,
             ISNULL(L.AllowStation, 0)                                                                                                AS AllowStation,
             CASE
               WHEN @ReplaceFee = 1 THEN ISNULL(L.FeePerThirtyMinutes, (SELECT SUM(ST.FeePerThirtyMinutes)
                                                                        FROM   Station ST
                                                                        WHERE  ST.LocationId = @Lid
															 AND ST.IsActive = 1 
															 AND ST.DeletedDate IS NULL))
               ELSE L.FeePerThirtyMinutes
             END                                                                                                                      AS FeePerThirtyMinutes,
             CASE
               WHEN @ReplaceFee = 1 THEN ISNULL(L.FeePerDay, (SELECT SUM(ST.FeePerThirtyMinutes)
                                                              FROM   Station ST
                                                              WHERE  ST.LocationId = @Lid
                                                                     AND ST.IsActive = 1
                                                                     AND ST.DeletedDate IS NULL) * ( DateDiff(Minute, CAST(TSqlToolbox.DateTimeUtil.UDF_ConvertUtcToLocalByTimezoneIdentifier(L.TimeZone, L.OpeningHour) AS TIME), CAST(TSqlToolbox.DateTimeUtil.UDF_ConvertUtcToLocalByTimezoneIdentifier(L.TimeZone, L.ClosingHour) AS TIME)) / 30 ))
               ELSE L.FeePerDay
             END                                                                                                                      AS FeePerDay
      FROM   [dbo].[Location] L
             LEFT JOIN [dbo].[Country] C
                    ON L.CountryId = C.CountryId
             LEFT JOIN [dbo].[StateProvince] SP
                    ON L.StateId = SP.StateId
                       AND L.CountryId = SP.CountryId
                       AND C.CountryId = SP.CountryId
      WHERE  ( L.LocationId = @Lid )
             AND L.DeletedDate IS NULL
  END;