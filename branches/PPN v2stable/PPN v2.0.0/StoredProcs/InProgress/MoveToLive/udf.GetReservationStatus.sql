/****** Object:  UserDefinedFunction [dbo].[udf.GetReservationStatus]    Script Date: 6/22/2017 5:26:04 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
ALTER FUNCTION [dbo].[udf.GetReservationStatus] (
  --@ReservedBy INT = NULL
  )
RETURNS TABLE
AS
    RETURN
      (SELECT ReservationId,
              CASE
                WHEN IsNull(IsPaid, 0) = 1 THEN '#3E94C9'
                WHEN IsNull(IsPaid, 0) = 0
                     AND DeletedDate IS NULL THEN '#EE9D31'
                WHEN IsNull(IsPaid, 0) = 0
                     AND DeletedDate IS NOT NULL THEN '#000000'
              END AS [ColorCode],
              CASE
                WHEN IsNull(IsPaid, 0) = 1 THEN 'Reserved'
                WHEN IsNull(IsPaid, 0) = 0
                     AND DeletedDate IS NULL THEN 'Booked'
                WHEN IsNULL(IsPaid, 0) = 0
                     AND DeletedDate IS NOT NULL THEN 'Cancelled'
              END AS [Status]
       FROM   Reservation
       --WHERE  ( ReservedBy = @ReservedBy
       --          OR IsNull(@ReservedBy, 0) = 0 )
			  ) 

			  
			  /****** Object:  UserDefinedFunction [dbo].[udf.GetStationStatus]    Script Date: 6/22/2017 5:26:55 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
