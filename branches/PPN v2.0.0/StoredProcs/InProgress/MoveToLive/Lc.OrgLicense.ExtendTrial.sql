-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
/*
Updated By: Manoj Kumar Shrestha
Change Log Date: 11-Apr-2019
Desc: Trial extend even if next paid bill is generated but not paid state
*/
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

	DECLARE @IsTrial BIT, @PrevBillTrial INT, @PaymentStatusLookupName	VARCHAR(20),
			@BillId            INT,@OrgLicensePaymentId INT,
			@CurDate          DATE=GETUTCDATE()

	SELECT @BillId=[OrgLicenseBillId],
		@IsTrial = IsTrial,
		@PrevBillTrial = PrevBillTrial,
		@PaymentStatusLookupName = PaymentStatusLookupName
	FROM [VWOrgLicenseWithLastBill]
	WHERE [OrgLicenseId] = @LicenseId;
	
	IF(@ExtendedTill IS NULL)
	BEGIN
		SET @MsgType='ERROR'
		SET @MsgText='Please provide valid date.'
		RETURN
	END

	IF(cast(@ExtendedTill as date) < @CurDate)
	BEGIN
		SET @MsgType='ERROR'
		SET @MsgText='Extension date must be greater than or equal to today''s date.'
		RETURN
	END
	IF(DATEDIFF(DAY, @CurDate, CAST(@ExtendedTill AS DATE)) > 30)
	BEGIN
		SET @MsgType='ERROR'
		SET @MsgText='You can not set trial for more than 30 days. You can set max date of ' + Convert(varchar(10), DateAdd(Day, 30, @CurDate), 101) + '.'
		RETURN
	END

	IF (@BillId IS NULL)
	BEGIN
		SET @MsgType='ERROR'
		SET @MsgText='No record found for the given criteria.'
		RETURN;
	END

	IF @IsTrial = 1 
	BEGIN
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
	END;
	ELSE IF @PrevBillTrial = 1 AND (@PaymentStatusLookupName IS NULL OR @PaymentStatusLookupName IN ('pending', 'cancel'))
	BEGIN
		-- FIRST DELETE THE Bill Payment if exists
		--GET THE paymentId first
		SELECT @OrgLicensePaymentId = OrgLicensePaymentId
		FROM
			OrgLicensePaymentDtl
		WHERE 
			OrgLicenseBillId = @BillId;
		
		-- delete from PAYMENTDTL
		DELETE 
		FROM
			OrgLicensePaymentDtl
		WHERE	
			OrgLicensePaymentId = @OrgLicensePaymentId;
			
		-- delete from PAYMENT
		DELETE 
		FROM
			OrgLicensePayment
		WHERE	
			OrgLicensePaymentId = @OrgLicensePaymentId;
			
		-- delete THE BILLDtl
		DELETE 
		FROM
			OrgLicenseBillDtl
		WHERE	
			OrgLicenseBillId = @BillId;
			
		-- delete THE BILL
		DELETE 
		FROM
			OrgLicenseBill
		WHERE	
			OrgLicenseBillId = @BillId;
			
		-- NOW GET THE BILL in which trial period to be extend
		SELECT 
			@BillId=[OrgLicenseBillId]
		FROM 
			[VWOrgLicenseWithLastBill]
		WHERE 
			[OrgLicenseId] = @LicenseId;
			
		UPDATE [OrgLicenseBill]
		SET
			[BillToDate]=@ExtendedTill
			,IsNextBillGenerated = 0
		WHERE [OrgLicenseBillId] = @BillId

		SET @MsgType='OK'
		SET @MsgText='Trial extended successfully.'
			
	END;
	ELSE
	BEGIN
		SET @MsgType='ERROR'
		SET @MsgText='Trial extension failed.'
	END;
END
