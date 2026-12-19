/****** Object:  StoredProcedure [dbo].[sp.ReservationPayment.Check]    Script Date: 6/22/2017 4:55:56 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
ALTER PROCEDURE [dbo].[sp.ReservationPayment.Check]
(
@ReservationId int = NULL,
@IsPaid bit = 0 output,
@MsgType varchar(10) = NULL output,
@MsgText varchar(200) = NULLL output
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	IF Exists(Select ReservationId from ReservationPayment where ReservationId = @ReservationId)
	BEGIN
	   SET @IsPaid = cast(1 as bit)
	   SET @MsgType = 'ERROR'
	   SET @MsgText = 'Already paid.'
	END
	ELSE
	BEGIN
	   SET @IsPaid = cast(0 as bit)
	   SET @MsgType = 'OK'
	   SET @MsgText = ''
	END
END