
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================

ALTER FUNCTION [dbo].[udf.GetStationStatus] ()
RETURNS TABLE
AS
    RETURN
      (
      -- Add the SELECT statement with parameter references here
      SELECT 1        AS StatusId,
             'Booked' AS StatusName,
             1        AS IsActive
      UNION ALL
      SELECT 2          AS StatusId,
             'Reserved' AS StatusName,
             1          AS IsActive
      UNION ALL
      SELECT 3           AS StatusId,
             'Cancelled' AS StatusName,
             1           AS IsActive
      UNION ALL
      SELECT 4           AS StatusId,
             'Available' AS StatusName,
             1           AS IsActive
       UNION ALL
       SELECT 5            AS StatusId,
              'Restricted' AS StatusName,
              1            AS IsActive)


		