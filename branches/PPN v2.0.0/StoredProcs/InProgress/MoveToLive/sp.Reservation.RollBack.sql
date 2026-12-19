-- ================================================
-- Template generated from Template Explorer using:
-- Create Procedure (New Menu).SQL
--
-- Use the Specify Values for Template Parameters 
-- command (Ctrl-Shift-M) to fill in the parameter 
-- values below.
--
-- This block of comments will not be included in
-- the definition of the procedure.
-- ================================================
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
ALTER PROCEDURE [dbo].[sp.Reservation.RollBack]
(
    @ReservationId bigint
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	Declare @GroupId varchar(100), @CurrentUtcDate datetime = GETUTCDate()
	Select @GroupId = GroupId from Reservation where ReservationId = @ReservationId and DeletedDate is null

	--Update Reservation 
	--SET DeletedDate = @CurrentUtcDate
	--WHERE ReservationId = @ReservationId OR GroupId = @GroupId

	DELETE FROM Reservation 
	WHERE ReservationId = @ReservationId OR GroupId = @GroupId
END
GO
