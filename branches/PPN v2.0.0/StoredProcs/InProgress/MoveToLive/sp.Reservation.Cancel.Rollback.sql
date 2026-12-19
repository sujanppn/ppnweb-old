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
CREATE PROCEDURE [dbo].[sp.ReservationCancel.Rollback]
(@ReservationId BIGINT,
 @SeriesCancel     BIT
)
AS
	    BEGIN
		   SET NOCOUNT ON;
		   DECLARE @GroupId VARCHAR(50)

		   IF @SeriesCancel = 1
			  BEGIN
				 SELECT @GroupId=[GroupId]
				 FROM [Reservation]
				 WHERE [ReservationId] = @ReservationId

				 UPDATE [Reservation]
				 SET
					[DeletedBy]=NULL,
					[DeletedDate]=NULL
				 WHERE([ReservationId] = @ReservationId
					  OR [GroupId] = @GroupId)
					 AND [DeletedDate] IS NOT NULL
			  END
			  ELSE
			  BEGIN
				 UPDATE [Reservation]
				 SET
					[DeletedBy]=NULL,
					[DeletedDate]=NULL
				 WHERE [ReservationId] = @ReservationId
					  AND [DeletedDate] IS NOT NULL
			  END

	    END
GO
