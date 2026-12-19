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
CREATE PROCEDURE [dbo].[Lc.OrgLicense.PaidBill_Admin.Update]
(
    @LicensePaymentId int = 0,
    @PaymentMethod varchar(20) = '',
    @ChequeNumber varchar(35) = '',
    @ChequeAmount decimal(17, 2) = 0.0,
    @CreditCardNumber varchar(25) = '',
    @CreditCardAmount decimal(17, 2) = 0.0,
    @PaymentGUID varchar(50) = NULL,
    @MsgType varchar(10) = '' output,
    @MsgText varchar(200) = '' output
)
AS
BEGIN
	SET NOCOUNT ON;
	IF NOT EXISTS(Select 1 from OrgLicensePayment OLP Where OLP.OrgLicensePaymentId = @LicensePaymentId)
	OR @LicensePaymentId IS NULL OR @LicensePaymentId = 0
	BEGIN
	   SET @MsgType = 'ERROR'
	   SET @MsgText = 'Payment not found.'
	   RETURN
	END

	IF @PaymentMethod IS NULL OR @PaymentMethod = ''
	BEGIN
	   SET @MsgType = 'ERROR'
	   SET @MsgText = 'Please select a Payment method.'
	   RETURN
	END

    IF @PaymentMethod = 'CashCheck' AND (@ChequeNumber IS NULL OR @ChequeNumber = '')
    BEGIN
	   SET @MsgType = 'ERROR'
	   SET @MsgText = 'Please enter check number.'
	   RETURN
    END
    ELSE IF @PaymentMethod = 'CreditCard' AND (@ChequeNumber IS NULL OR @ChequeNumber = '')
    BEGIN
	   SET @MsgType = 'ERROR'
	   SET @MsgText = 'Please enter Creditcard number.'
	   RETURN
    END

    Update OrgLicensePayment
    Set PaymentMethodSystemName = @PaymentMethod,
	    BillTotal = CASE WHEN @PaymentMethod = 'CashCheck' 
				    THEN @ChequeAmount 
				    ELSE @CreditCardAmount 
				  END,
	   CaptureTransactionId = CASE WHEN @PaymentMethod = 'CashCheck' 
						  THEN @ChequeNumber 
						  ELSE @CreditCardNumber 
						 END,
	   Remarks = 'Updated by Admin on ' + Convert(Varchar(10), GETUTCDATE(), 120)
    WHERE OrgLicensePaymentId = @LicensePaymentId
END
GO
