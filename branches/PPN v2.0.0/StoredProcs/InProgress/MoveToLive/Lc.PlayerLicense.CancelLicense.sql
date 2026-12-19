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
ALTER PROCEDURE [dbo].[Lc.PlayerLicense.CancelLicense]
(@PlayerLicenseId           INT,
 @RequestingUserId          INT,
 @MsgType           VARCHAR(10)='' OUTPUT,
 @MsgText          VARCHAR(200)='' OUTPUT
)
AS
	    BEGIN

		   SET NOCOUNT ON;
		   BEGIN TRY
		   UPDATE PL
		   SET IsActive = 0, InActivatedDate = PLB.BillToDate
		   FROM PlayerLicense as PL
		   INNER JOIN PlayerLicenseBill as PLB ON PL.PlayerLicenseId = PLB.PlayerlicenseId
		   WHERE PL.PlayerLicenseId = @PlayerLicenseId AND PL.UserId = @RequestingUserId

		   SET @MsgType = 'OK'
		   SET @MsgText = 'Subscription cancelled successfully.'
		   END TRY
		   BEGIN CATCH
		   SET @MsgType = 'OK'
		   SET @MsgText = 'Unable to cancel subscription.'
		   END CATCH
	    END
GO
