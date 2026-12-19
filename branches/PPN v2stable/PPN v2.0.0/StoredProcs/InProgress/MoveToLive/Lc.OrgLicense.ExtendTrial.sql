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
ALTER PROCEDURE [dbo].[Lc.OrgLicense.ExtendTrial]
(@LicenseId             INT,
 @ExtendedTill     DATETIME=NULL,
 @MsgType       VARCHAR(10)='' OUTPUT,
 @MsgText      VARCHAR(200)='' OUTPUT
)
AS
	    BEGIN
		   SET NOCOUNT ON;

		   DECLARE @BillFromDate DATETIME,
				 @BillToDate   DATETIME,
				 @BillId            INT

		   SELECT @BillId=[OrgLicenseBillId],
				@BillFromDate=[BillFromDate],
				@BillToDate=[BillToDate]
		   FROM [VWOrgLicenseWithLastBill]
		   WHERE [OrgLicenseId] = @LicenseId
			    AND [IsTrial] = 1

		   IF(@ExtendedTill IS NULL)
			  BEGIN
				 SET @MsgType='ERROR'
				 SET @MsgText='Please provide valid date.'
				 RETURN
			  END

		   IF(@BillFromDate IS NULL
			 OR @BillToDate IS NULL)
			  BEGIN
				 SET @MsgType='ERROR'
				 SET @MsgText='No record found for the given criteria.'
				 RETURN
			  END

		   IF(CAST(@BillToDate AS DATE) >= CAST(GETUTCDATE() AS DATE)
			 AND CAST(@ExtendedTill AS DATE) < CAST(@BillToDate AS DATE))
			  BEGIN
				 SET @MsgType='ERROR'
				 SET @MsgText='The current trial is valid until '+CONVERT(VARCHAR(10), @BillToDate, 101)+'. Please select date later than '+CONVERT(VARCHAR(10),
				 @BillToDate, 101)+'.'
				 RETURN
			  END

		   BEGIN TRY
			  UPDATE [OrgLicenseBill]
			  SET
				 [BillToDate]=@ExtendedTill
			  WHERE [OrgLicenseBillId] = @BillId

			  SET @MsgType='OK'
			  SET @MsgText='Trial extended successfully.'
		   END TRY
		   BEGIN CATCH
			  SET @MsgType='ERROR'
			  SET @MsgText='Trial extension failed.'
		   END CATCH
	    END
GO
