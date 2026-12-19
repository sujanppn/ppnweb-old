

/* This procedure is Use For change License bill in middle of regular period (if payment is successful update number of players and packages as per bill generated other wise delete the payment record and its related bill)
Created by:      Manoj Kumar Shrestha
Created Date:   28-Aug-2017
Desc:            get data from [dbo].[OrgLicense] , OrgLicenseDtl
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)
EXEC [dbo].[sp.OrgLicenseUpdateOnPaymentFailure]
	@OrgLicenseBillId		= 0
	,@OrgLicensePaymentId = 0
	,@IsPaymentsuccess = 1
	,@MsgType	=	@MsgType OUTPUT
	,@MsgText	=	@MsgText OUTPUT	

SELECT @MsgType AS MsgType, @MsgText AS MsgText

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.OrgLicenseUpdateOnPaymentFailure]
(
	@OrgLicenseBillId			INT = 0
	,@OrgLicensePaymentId		INT = 0
	,@IsPaymentsuccess			BIT = 0
	,@MsgType					VARCHAR(10) =	NULL OUTPUT
	,@MsgText					VARCHAR(100) =	NULL OUTPUT	
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @OrgLicenseId INT,@CurDate DATE = GETUTCDATE(), @BillToDate DATETIME;
	
	-- If bill is not regular bill (ie. change bill)
	IF EXISTS (SELECT 1 FROM OrgLicenseBill 
				WHERE
					OrgLicenseBillId = @OrgLicenseBillId
					AND ISNULL(IsRegularBill,0) = 0 )
	BEGIN
	
		-- GET THE OrgLicenseId
		SELECT @OrgLicenseId = OrgLicenseId
		FROM
			OrgLicenseBill WITH (NOLOCK)
		WHERE
			OrgLicenseBillId = @OrgLicenseBillId;
			
		-- find the current date bill and its starting and end date
		SELECT  @BillToDate = BillToDate
		FROM
			OrgLicenseBill
		WHERE
			OrgLicenseId = @OrgLicenseId
			AND IsRegularBill = 1
			AND @CurDate BETWEEN BillFromDate AND BillToDate;
			
		-- Payment is successful, update the License
		IF @IsPaymentsuccess = 1
		BEGIN
		
			-- UPDATE THE Number of Players for Premium License after payment is successful
			UPDATE 
				OL 
			SET 
				OL.NumberOfPlayers=PCP.NumberOfPlayers 
			FROM
				OrgLicense OL
			INNER JOIN
				PackageChangePreserve PCP
				ON OL.OrgLicenseId = PCP.OrgLicenseId
			WHERE 
				PCP.OrgLicenseBillId = @OrgLicenseBillId
				AND ChangeType = 'NumberOfPlayers';
			
			-- Inactivate the Package which is not in Package change list
			UPDATE
				OLP
			SET
				OLP.UpdatedDate = @CurDate
				,OLP.IsActive = 0
				,OLP.EffectiveDate = @BillToDate
			FROM
				OrgLicensePackage OLP
			LEFT JOIN
				PackageChangePreserve PCP
				ON OLP.OrgLicenseId = PCP.OrgLicenseId
				AND OLP.PPNPackageId = PCP.PPNPackageId
			WHERE 
				OLP.OrgLicenseId = @OrgLicenseId
				AND OLP.IsActive = 1
				AND PCP.OrgLicenseId IS NULL;
				
			-- Activate the Package which is already exists but inactive
			UPDATE
				OLP
			SET
				OLP.UpdatedDate = @CurDate
				,OLP.IsActive = 1
				,OLP.EffectiveDate = @BillToDate
			FROM
				OrgLicensePackage OLP
			INNER JOIN
				PackageChangePreserve PCP
				ON OLP.OrgLicenseId = PCP.OrgLicenseId
				AND OLP.PPNPackageId = PCP.PPNPackageId
			WHERE 
				OLP.OrgLicenseId = @OrgLicenseId
				AND OLP.IsActive = 0;
				
			-- insert New Package into OrgLicensePackage
			INSERT INTO OrgLicensePackage
			(OrgLicenseId, PPNPackageId, CreatedDate, IsActive)
			SELECT T.OrgLicenseId, T.PPNPackageId, @CurDate, 1				
			FROM
				PackageChangePreserve T
			LEFT JOIN
				OrgLicensePackage OLP
				ON OLP.OrgLicenseId = T.OrgLicenseId
				AND OLP.PPNPackageId = T.PPNPackageId
			WHERE
				T.OrgLicenseId = @OrgLicenseId
				AND OLP.OrgLicensePackageId IS NULL	
				AND T.PPNPackageId IS NOT NULL	
			
		END;
		ELSE -- License Payment is fail
		BEGIN
			-- DELETE THE FAILURE PAYMENT AND RELATED BILL
			DELETE FROM OrgLicensePaymentDtl WHERE OrgLicensePaymentId = @OrgLicensePaymentId;
			
			DELETE FROM OrgLicensePayment WHERE OrgLicensePaymentId = @OrgLicensePaymentId;
			
			DELETE FROM OrgLicenseBillDtl WHERE OrgLicenseBillId = @OrgLicenseBillId;
			
			DELETE FROM OrgLicenseBill WHERE OrgLicenseBillId = @OrgLicenseBillId;
			
		END;
		-- clear the Preserved package
		DELETE FROM PackageChangePreserve WHERE OrgLicenseId = @OrgLicenseId;
	END;
	
	

	SET @MsgType = 'OK'
	SET @MsgText = 'OK'

END;