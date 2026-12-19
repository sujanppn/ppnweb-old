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
-- Description:	Payment entry from admin section.
/*
Test:
Declare @MsgType varchar(10), @MsgText varchar(500)

EXEC [dbo].[Lc.OrgLicensePendingBill_Admin.Pay]
@BillId = 549,
@OrganizationId= 419,
@PaymentGuid = 'd80d6fff-1d83-41a7-ab32-d0a08afdd8c5',
@ChequeNumber = '123456789',
@BillTotal = 149,
@Remarks = 'Test',
@RequestingUserId = 1,
@IsASystemRequest = 1,
@PaymentStatusId = 1,
@MsgType = @MsgType output,
@MsgText = @MsgText output

select @MsgType as MsgType, @MsgText as MsgText

*/

-- =============================================
ALTER PROCEDURE [dbo].[Lc.OrgLicensePendingBill_Admin.Pay]
(@BillId                      INT,
 @OrganizationId              INT,
 @PaymentGuid         VARCHAR(50)=NULL,
 @PaymentMethod       VARCHAR(30)='',
 @ChequeNumber        VARCHAR(30)='',
 @BillTotal        DECIMAL(17, 2)=0.0,
 @Remarks            VARCHAR(300)='',
 @RequestingUserId            INT=NULL,
 @IsSystemRequest            BIT=0,
 @PaymentStatusId             INT=NULL,
 @MsgType             VARCHAR(10)='' OUTPUT,
 @MsgText            VARCHAR(200)='' OUTPUT
)
AS
	    BEGIN
		   SET NOCOUNT ON;

		   IF @IsSystemRequest IS NULL
			 OR @IsSystemRequest = 0
			  BEGIN
				 IF @RequestingUserId IS NULL
				    OR @RequestingUserId = 0
				    OR [dbo].[Fn.IsOrgAdmin](@RequestingUserId, @OrganizationId) = 0
					BEGIN
					    SET @MsgType='ERROR'
					    SET @MsgText='Authorization failed for payment.'
					    RETURN
					END
			  END

		   IF
		   (
			  SELECT [TotalAmount]
			  FROM [OrgLicenseBill]
			  WHERE [OrgLicenseBillId] = @BillId
		   ) <> @BillTotal
			  BEGIN
				 SET @MsgType='ERROR'
				 SET @MsgText='Bill Amount Mismatch.'
				 RETURN
			  END

		   DECLARE @OrgOwnerName        VARCHAR(50),
				 @OrgOwnerId                  INT,
				 @CurDate                DATETIME=GETUTCDATE(),
				 @OrgLicensePaymentId         INT

		   SELECT @OrgOwnerName=CONCAT([UI].[FirstName], ' ', [UI].[LastName]),
				@OrgOwnerId=[UI].[UserId]
		   FROM [OrganizationInfo] AS [OI]
		   INNER JOIN [UserInfo] AS [UI] ON [OI].[UserId] = [UI].[UserId]
		   WHERE [OrganizationId] = @OrganizationId
		   DECLARE @tblOutput TABLE([PaymentId] INT)

		   SELECT TOP 1 @OrgLicensePaymentId=[OrgLicensePaymentId]
		   FROM [OrgLicensePaymentDtl]
		   WHERE [OrgLicenseBillId] = @BillId

		   BEGIN TRY
			  BEGIN TRANSACTION [OrgLicensePay_Admin]
			  BEGIN
				 IF @OrgLicensePaymentId IS NOT NULL
					BEGIN
					    Update OrgLicensePayment
						  SET 
						  OrganizationId = @OrganizationId,
						  BillTotal = @BillTotal,
						  PaymentStatusId = @PaymentStatusId,
						  PaymentMethodSystemName = @PaymentMethod,
						  CaptureTransactionId = @ChequeNumber,
						  PaymentGUID = @PaymentGuid,
						  PaidBy = @OrgOwnerId,
						  CardName = @OrgOwnerName,
						  Remarks  = @Remarks,
						  PaidDate = @CurDate
					    WHERE PaymentStatusId = @OrgLicensePaymentId
					END
					ELSE
					BEGIN
					    INSERT INTO [OrgLicensePayment]
					    ([OrganizationId],
						[BillTotal],
						[PaymentStatusId],
						[PaymentMethodSystemName],
						[CaptureTransactionId],
						[PaymentGUID],
						[PaidBy],
						[CardName],
						[Remarks],
						[PaidDate])
					    OUTPUT [inserted].[OrgLicensePaymentId]
							 INTO @tblOutput([PaymentId])
					    VALUES
					    (@OrganizationId,
						@BillTotal,
						@PaymentStatusId,
						@PaymentMethod,
						@ChequeNumber,
						@PaymentGuid,
						@OrgOwnerId,
						@OrgOwnerName,
						@Remarks,
						@CurDate
					    )

					    SET @OrgLicensePaymentId=
					    (
						   SELECT [PaymentId]
						   FROM @tblOutput
					    )

					    INSERT INTO [OrgLicensePaymentDtl]
					    ([OrgLicensePaymentId],
						[OrgLicenseBillId],
						[BillAmount])
					    VALUES
					    (@OrgLicensePaymentId,
						@BillId,
						@BillTotal
					    )
					END
				 COMMIT TRANSACTION [OrgLicensePay_Admin]
				 SET @MsgType='OK'
				 SET @MsgText='Transaction completed successfully.'
			  END
		   END TRY
		   BEGIN CATCH
			  ROLLBACK TRANSACTION [OrgLicensePay_Admin]
			  SET @MsgType='ERROR'
			  SET @MsgText= 'Transaction failed.'
		   END CATCH
	    END

GO
