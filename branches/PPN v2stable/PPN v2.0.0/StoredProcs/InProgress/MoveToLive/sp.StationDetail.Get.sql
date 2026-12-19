/****** Object:  StoredProcedure [dbo].[sp.StationDetail.Get]    Script Date: 6/22/2017 5:06:42 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- =============================================
-- Author:		Suraj Raj Shrestha
-- Create date: <Create Date,,>
-- Description:	Get detail of station for parameter provided
--				If parameter not provided returns detail of all station.
-- =============================================
ALTER PROCEDURE [dbo].[sp.StationDetail.Get] (
  @StationId INT)
AS
  BEGIN
      -- SET NOCOUNT ON added to prevent extra result sets from
      -- interfering with SELECT statements.
      SET NOCOUNT ON;

      SELECT s.StationId,
             StationName,
             st.StationTypeId,
             st.StationTypeName                                                                                                              AS StationType,
             oi.OrganizationName,
             l.LocationId,
             CASE
               WHEN L.LocationId IS NULL THEN ''
               ELSE Isnull(L.LocationName, '')
                    + CASE
                        WHEN L.City IS NULL
                             AND SP.StateName IS NULL THEN ''
                        ELSE ' (' + Isnull(L.City, '')
                             + CASE
                                 WHEN L.City IS NULL
                                       OR SP.StateName IS NULL THEN ''
                                 ELSE ', '
                               END
                             + Isnull(SP.StateName, '') + ')'
                      END
             END                                                                                                                             AS Location,
             -- Convert datetime to timezone provided.
             CONVERT(VARCHAR(10), TSqlToolbox.DateTimeUtil.UDF_ConvertUtcToLocalByTimezoneIdentifier(s.StationTimeZone, s.OpeningHour), 108) AS OpeningHour,
             CONVERT(VARCHAR(10), TSqlToolbox.DateTimeUtil.UDF_ConvertUtcToLocalByTimezoneIdentifier(s.StationTimeZone, s.ClosingHour), 108) AS ClosingHour,
             st.StationTypeName                                                                                                              AS StationType,
             s.FeePerThirtyMinutes,
             [ImagePath]                                                                                                                     AS ImagePath,
             ThumbnailPath,
             s.[Description],
             s.StationTimeZone,
             s.IsActive,
		   s.IsPublic
      FROM   Station AS s
             INNER JOIN OrganizationInfo AS oi
                     ON s.OrganizationId = oi.OrganizationId
             LEFT JOIN StationType AS st
                    ON s.StationTypeId = st.StationTypeId
             LEFT JOIN Location AS l
                    ON s.LocationId = l.LocationId
             LEFT JOIN StateProvince AS SP
                    ON l.StateId = SP.StateId
      WHERE  ( StationId = @StationId
                OR Isnull(@StationId, 0) = 0 )
             AND s.DeletedDate IS NULL
  END;