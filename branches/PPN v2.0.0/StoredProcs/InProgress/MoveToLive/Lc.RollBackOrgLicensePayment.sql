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
-- Author:		Suraj R. Shrestha
-- Create date: 
-- Description:	Rollback transaction if payment is failed.
-- =============================================
CREATE PROCEDURE [dbo].[Lc.RollBackOrgLicensePayment] @OrgLicenseBillId INT
AS
	    BEGIN
		   SET NOCOUNT ON;
		   DECLARE @tblOutput TABLE([PaymentId] INT)
		   DELETE FROM [OrgLicensePaymentDtl]
		   OUTPUT [deleted].[OrgLicensePaymentId]
				INTO @tblOutput([PaymentId])
		   WHERE [OrgLicenseBillId] = @OrgLicenseBillId
		   DELETE FROM [OrgLicensePayment]
		   WHERE [OrgLicensePaymentId] =
		   (
			  SELECT TOP 1 [PaymentId]
			  FROM @tblOutput
		   )
	    END
GO
