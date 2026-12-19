/****** Object:  UserDefinedFunction [dbo].[fn.CheckReservationOverlap]    Script Date: 6/22/2017 5:29:14 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		Suraj Raj Shrestha
-- Create date: <Create Date, ,>
-- Description:	Check if the reservation can be done..
-- =============================================


ALTER FUNCTION [dbo].[fn.CheckReservationOverlap]
(
	@StationId bigInt,
	@StartDate datetime,
	@EndDate datetime,
	@TimeZone varchar(100)
)
RETURNS bit
AS
BEGIN
	Declare @IsOverlapped bit
	IF EXISTS (Select r.ReservationId from Reservation as r
		where r.StationId = @StationId AND (r.StartDate < @EndDate AND r.EndDate > @StartDate) 
		)
	BEGIN
		SET @IsOverlapped = 1
	END
	ELSE
	BEGIN
		SET @IsOverlapped = 0
	END
	return @IsOverlapped
END