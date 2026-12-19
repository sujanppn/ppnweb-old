
/* This procedure is used to GET Enterprise License
Created by:      Manoj Kumar Shrestha
Created Date:    23-Jul-2016
Desc:            get data from [dbo].[OrgLicense] , OrgLicenseBill, OrgLicensePackage
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)
EXEC [dbo].[sp.EnterPriseLicense.Update]
	@ActionType 		= 'ADD'
	,@OrgLicenseId		= 0
	,@LicenseTypeId			 = 6
	,@OrganizationId		 = 2
	,@NumberOfPlayers 		= 100
	,@NumberOfPlayerLicense	 = 22
	,@IsPaymentusingPPN		 = 1
	,@IsDirectDeposit		 = 1
	,@PaymentFrequency		= 'monthly'
	,@PPNPackageIds			= '1,2,3'
	,@IsTrial				 = 1 
	,@LicenseAmount		= 0
	,@RequestingUserId		 = 3
	,@IsSystemUser = 0
	,@ReturnPrimaryID	 = @ReturnPrimaryID OUTPUT
	,@MsgType	=	@MsgType OUTPUT
	,@MsgText	=	@MsgText OUTPUT	

SELECT @MsgType, @MsgText, @ReturnPrimaryID

*/

/*
Updated By: 
Change Log Date: 02-Nov-2017
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.EnterPriseLicense.Update]
(
	@ActionType 			VARCHAR(10)  --- ADD, RENEW
	,@OrgLicenseId			INT = 0
	,@LicenseTypeId			INT = 0
	,@OrganizationId		INT = 0
	,@NumberOfPlayers		INT = 1
	,@NumberOfPlayerLicense	INT = 0
	,@IsPaymentusingPPN		BIT = 1
	,@IsDirectDeposit		BIT = 1
	,@PaymentFrequency		VARCHAR(20) = 'monthly'
	,@PPNPackageIds			VARCHAR(200) = ''
	,@IsTrial				BIT = 1 
	,@LicenseAmount			NUMERIC(12,2)= 0
	,@RequestingUserId		INT = 0
	,@IsSystemUser			BIT = 0
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT	
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @OrgLicenseIdOUTPUT TABLE (Id INT);
	DECLARE @OrgLicenseBillOUTPUT TABLE (Id INT);
	DECLARE @CurDate DATETIME = GETUTCDATE(), @BillFromDate DATETIME, @BillToDate DATETIME
		,@BillTrialFromDate DATETIME, @BillTrailToDate DATETIME, @NewLicenseRefNo INT,@LicenseRefNo INT,@CurDateTime DATETIME = GETUTCDATE() ;

	DECLARE @OrgLicenseBillId INT, @PrevTotalAmount NUMERIC(12,2),@NewBillAmount NUMERIC(12,2),@PrevNumberOfPlayers INT, @PrevNumberOfPlayerLicense INT
		,@NextNumberOfPlayers INT, @NextNumberOfPlayerLicense INT;
		
	SET @ReturnPrimaryID =  ''
	
	IF @ActionType <> 'ADD'
		AND NOT EXISTS (SELECT 1 FROM [dbo].[OrgLicense] WHERE [OrgLicenseId] = @OrgLicenseId)
	BEGIN
		SET @MsgType='ERROR'
		SET @MsgText='Record does not exist.'
		RETURN;
	END;
	
	--=== CHECK License is Enterprise or Not
	IF NOT EXISTS ( SELECT 1 FROM [dbo].[LicenseType] WITH (NOLOCK)
				WHERE
					LicenseTypeId = @LicenseTypeId
					AND LookUpName = 'enterprise')
	BEGIN
		SET @MsgType='ERROR'
		SET @MsgText='Not a Enterprise License.'
		RETURN;
	END;
	
	IF ISNULL(@OrganizationId,0) = 0 AND ISNULL(@OrgLicenseId,0) <> 0
	BEGIN
		SELECT @OrganizationId = OrganizationId
		FROM
			OrgLicense
		WHERE 
			OrgLicenseId = @OrgLicenseId;
	END;
	
	--=== convert comma seperated package into tabular form =========
		  SELECT [items] AS [PPNPackageId],
				[PP].[LookUpName]
		   INTO [#Tmp_PPNPackage]
		   FROM [dbo].[SplitBy](@PPNPackageIds, ',') AS [TP]
		   INNER JOIN [PPNPackage] AS [PP] ON [TP].[items] = [PP].[PPNPackageId]

		IF @ActionType <> 'DELETE'
		BEGIN
		
			IF @ActionType = 'ADD'
			BEGIN
				SET @NewLicenseRefNo = ISNULL((SELECT MAX(LicenseRefNo)+ 1 FROM OrgLicense
										WHERE
											OrganizationId = @OrganizationId),1);

				SET @BillFromDate = @CurDate;
				
				---========== Event Payment setting in OrgPaymentSettingByPPN ============
				IF EXISTS (SELECT 1 FROM OrgPaymentSettingByPPN
							WHERE
								OrganizationId = @OrganizationId)
				BEGIN
					UPDATE
						OrgPaymentSettingByPPN
					SET
						EnableEventFee = @IsPaymentUsingPPN
					WHERE 
						OrganizationId = @OrganizationId;
				END;
				ELSE
				BEGIN
					INSERT INTO OrgPaymentSettingByPPN
					(OrganizationId, EnableEventFee, CreatedDate)
					VALUES
					(@OrganizationId, @IsPaymentUsingPPN, @CurDateTime)
				END;
				
				-- IF USER CHOOSE TO USE TRAIL VERSION FIRST
				IF @IsTrial = 1 
				BEGIN
					SET @BillToDate = DATEADD(dd,29,@BillFromDate);
				END;
				ELSE -- License is activated
				BEGIN
					IF @PaymentFrequency = 'Monthly'
					BEGIN			
						SET @BillToDate = DATEADD(DD,-1,DATEADD(MM,1,@BillFromDate));
					END;
					
					IF @PaymentFrequency = 'Yearly'
					BEGIN
						SET @BillToDate = DATEADD(DD,-1,DATEADD(YY,1,@BillFromDate));
					END;	
				END;
				
				BEGIN TRANSACTION LicenseAdd
				
				BEGIN TRY
					-- check if License is already exists
					IF EXISTS (SELECT 1 FROM [dbo].[OrgLicense] O 
								WHERE
									O.organizationId = @OrganizationId
									AND O.LicenseTypeId <> @LicenseTypeId)
					BEGIN
					-- if exists keep log of the old organization License
						INSERT INTO [dbo].[OrgLicenseLog]
						(
							OrgLicenseId
							,OrganizationId
							,LicenseTypeId
							,CreatedDate
							,UpdatedDate
							,NumberOfPlayers
							--,IsPaymentUsingPPN
							,IsDirectDeposit
							,PaymentFrequency
							,IsActive
							,InactivatedDate
							,HasIntroductoryPlan
							,HasLifeTimeIntroductoryPlan
							,IsTrialUsed
							,NumberOfPlayerLicense
							,IsEnterprise
							,EnterpriseLicensePrice
							,LicenseRefNo
							,CancelledDate
							,CreatedBy
							,UpdatedBy
							,CancelledBy
						)
						SELECT OrgLicenseId
							,OrganizationId
							,LicenseTypeId
							,CreatedDate
							,UpdatedDate
							,NumberOfPlayers
							--,IsPaymentUsingPPN
							,IsDirectDeposit
							,PaymentFrequency
							,IsActive
							,@CurDate
							,HasIntroductoryPlan
							,HasLifeTimeIntroductoryPlan
							,IsTrialUsed
							,NumberOfPlayerLicense
							,IsEnterprise
							,EnterpriseLicensePrice
							,LicenseRefNo
							,CancelledDate
							,CreatedBy
							,UpdatedBy
							,CancelledBy
						FROM 
							[dbo].[OrgLicense] O 
						WHERE
							O.OrganizationId = @OrganizationId
						
						-- UPDATE THE LICENSE FROM INFORMATION PROVIDED
						UPDATE
							OrgLicense
						SET
							LicenseTypeId = @LicenseTypeId							
							,NumberOfPlayers = @NumberOfPlayers
							,NumberOfPlayerLicense = @NumberOfPlayerLicense
							--,IsPaymentUsingPPN = @IsPaymentUsingPPN
							,IsDirectDeposit = @IsDirectDeposit
							,PaymentFrequency = (CASE WHEN ISNULL(@PaymentFrequency,'') = '' THEN PaymentFrequency ELSE @PaymentFrequency END)
							,IsTrialUsed = (CASE WHEN @IsTrial = 1 THEN 1 ELSE 0 END)
							,UpdatedDate = @CurDate
							,IsEnterprise = 1
							,EnterpriseLicensePrice = @LicenseAmount
							,LicenseRefNo = @NewLicenseRefNo
							,IsActive = 1
							,InActivatedDate = NULL
							,CancelledDate = NULL
							,UpdatedBy = @RequestingUserId
							,CancelledBy = NULL
						WHERE
							OrganizationId = @OrganizationId;
							
						SELECT @OrgLicenseId = OrgLicenseId 
						FROM 
							OrgLicense
						WHERE
							OrganizationId = @OrganizationId;
					END;
					ELSE IF EXISTS (SELECT 1 FROM [dbo].[OrgLicense] O 
								WHERE
									O.organizationId = @OrganizationId
									AND O.LicenseTypeId = @LicenseTypeId)
					BEGIN
						ROLLBACK TRANSACTION LicenseAdd
						SET @MsgType='ERROR'
						SET @MsgText='License already exists.'
						RETURN;
					END;
					ELSE
					BEGIN
						INSERT INTO [dbo].[OrgLicense]
						(
							LicenseTypeId
							,OrganizationId
							,NumberOfPlayers
							,NumberOfPlayerLicense
							--,IsPaymentUsingPPN
							,IsDirectDeposit
							,PaymentFrequency
							,CreatedDate
							,IsActive
							,IsTrialUsed
							,IsEnterprise
							,EnterpriseLicensePrice
							,LicenseRefNo
							,Createdby
						)
						OUTPUT inserted.OrgLicenseId INTO @OrgLicenseIdOUTPUT
						VALUES
						(
							@LicenseTypeId
							,@OrganizationId
							,@NumberOfPlayers
							,@NumberOfPlayerLicense
							--,@IsPaymentUsingPPN
							,@IsDirectDeposit
							,@PaymentFrequency
							,@CurDate
							,1
							,(CASE WHEN @IsTrial = 1 THEN 1 ELSE 0 END)
							,1
							,(CASE WHEN @IsTrial = 1 THEN 0 ELSE @LicenseAmount END)
							,@NewLicenseRefNo
							,@RequestingUserId
						);
						
						-- get the Id of OrgLicense table
						SELECT @OrgLicenseId = Id FROM @OrgLicenseIdOUTPUT;
					END;
				END TRY
				BEGIN CATCH
					ROLLBACK TRANSACTION LicenseAdd
					SET @MsgType = 'ERROR'
					SET @MsgText = 'Error in inserting enterprise License.'
					INSERT INTO ErrorLog
					(errorNumber, errorMessage, ErrorProc,ErrorLine, ErrorManual, ErrorDate, ErrorwhenusedBy)
					values (Error_number(), Error_Message(), 'sp.OrgLicense.update', Error_line(), 'Enterprise license Insert error'
					, getutcdate(), @RequestingUserId)
					RETURN;
				END CATCH
				
				
				-- If license is not Basic
				IF NOT EXISTS (SELECT 1 FROM [dbo].[LicenseType] WITH (NOLOCK)
							WHERE LicenseTypeId = @LicenseTypeId
							AND LookupName = 'coachbasic')
				BEGIN
				
					BEGIN TRY
						-- DELETE IF ANY PREVIOUS RECORD EXISTS
						DELETE OLP
						FROM 
							OrgLicensePackage OLP
						INNER JOIN 
							OrgLicense OL 
							ON OL.OrgLicenseId = OLP.OrgLicenseId
						WHERE
							OL.OrganizationId = @OrganizationId;
						
						--=== IF ADDITIONAL PACKAGE SELECTED					
						INSERT INTO OrgLicensePackage
						(OrgLicenseId, PPNPackageId, CreatedDate,IsActive)
						SELECT @OrgLicenseId, PPNPackageId, @CurDate, 1
						FROM
							#Tmp_PPNPackage;
							
						--====== GENERATE BILL OF LICENSE 			
						
						--INSERTING INTO BILL TABLE
						--PRINT 'MAN1'
						INSERT INTO OrgLicenseBill
						(OrgLicenseId, BillFromDate, BillToDate, TotalAmount
						, IsTrial, CreatedDate,LicenseRefNo,IsRegularBill)
						OUTPUT inserted.OrgLicenseBillId INTO @OrgLicenseBillOUTPUT
						VALUES
						(@OrgLicenseId, @BillFromDate, @BillToDate, (CASE WHEN @IsTrial = 1 THEN 0 ELSE @LicenseAmount END)
						, @IsTrial, @CurDate, @NewLicenseRefNo, 1);
						
						SELECT @OrgLicenseBillId = Id FROM  @OrgLicenseBillOUTPUT;
					END TRY
					BEGIN CATCH
						ROLLBACK TRANSACTION LicenseAdd
						SET @MsgType = 'ERROR'
						SET @MsgText = 'Error in generating Enterprise License Bill.'
						RETURN;
					END CATCH
						
					
					-- Number of Players Price
					INSERT INTO OrgLicenseBillDtl
					(OrgLicenseBillId, BillFor, Quantity)
					VALUES
					(@OrgLicenseBillId,'Number Of Players',@NumberOfPlayers)
					,(@OrgLicenseBillId,'Number Of Player License',@NumberOfPlayerLicense);
				
					-- inserting package price
					INSERT INTO OrgLicenseBillDtl
					(OrgLicenseBillId, BillFor, Quantity)
					SELECT @OrgLicenseBillId, LookUpName, NULL
					FROM #Tmp_PPNPackage
				END;
					
				--================= LicenseRefno change for advance license bill
				UPDATE 
					OrgLicenseBill
				SET
					LicenseRefNo = @NewLicenseRefNo
				WHERE 
					OrgLicenseId = @OrgLicenseId
					AND IsAdvanceBill = 1
					AND CAST(BillFromDate AS DATE) > @CurDate
				--=================
				
				COMMIT TRANSACTION LicenseAdd
				SET @ReturnPrimaryID = CAST( @OrgLicenseBillId AS VARCHAR(25))
				SET @MsgType='OK'
				SET @MsgText='Data added successfully.'
			END;
			ELSE IF @ActionType = 'UPDATE' AND -- If license is not Basic
				NOT EXISTS (SELECT 1 FROM [dbo].[LicenseType] WITH (NOLOCK)
							WHERE LicenseTypeId = @LicenseTypeId
							AND LookupName = 'coachbasic')
			BEGIN
				
				-- find the current date bill and its starting and end date
				-- SINCE WE GENERATE BILL IN PRIOR 7 DAYS, SO IF WE ADD FEATURE PRIOR TO 8 DAYS OF PERIOD END DATE, BILL IS GENERATED FOR NEXT PERIOD 
				SELECT @OrgLicenseBillId = OrgLicenseBillId, @BillFromDate = BillFromDate,@BillToDate = BillToDate, @IsTrial = IsTrial
					
				FROM
					OrgLicenseBill
				WHERE
					OrgLicenseId = @OrgLicenseId
					AND IsRegularBill = 1
					AND @CurDate BETWEEN DATEADD(DD,-8,BillFromDate) AND DATEADD(DD,-8,BillToDate)
					
				SELECT @PrevTotalAmount  = EnterpriseLicensePrice, @LicenseRefNo = LicenseRefNo
				FROM
					OrgLicense
				WHERE
					OrgLicenseId = @OrgLicenseId
					
					
				IF ISNULL(@PrevTotalAmount,0) < ISNULL(@LicenseAmount,0)
					SET @NewBillAmount = ISNULL(@LicenseAmount,0) - ISNULL(@PrevTotalAmount,0);
					
				-- FIND OUT PREVIOUS NumberOfPlayers
				SELECT @PrevNumberOfPlayers = NumberOfPlayers, @PrevNumberOfPlayerLicense = NumberOfPlayerLicense
				FROM
					OrgLicense
				WHERE
					OrgLicenseId = @OrgLicenseId;
					
				-- MIDDLE OF THE PERIOD IF NUMBER OF PLAYER IS INCREASED, THEN CHARGE TO BE TAKEN FOR THE ADDED NUMBERS
				IF @NumberOfPlayers > @PrevNumberOfPlayers
				BEGIN
					SET @NextNumberOfPlayers = ISNULL(@NumberOfPlayers,0) - ISNULL(@PrevNumberOfPlayers,0)
				END;
				ELSE
					SET @NextNumberOfPlayers =  0
				
				-- check the player license increased
				IF @NumberOfPlayerLicense > @PrevNumberOfPlayerLicense
				BEGIN
					SET @NextNumberOfPlayerLicense = ISNULL(@NumberOfPlayerLicense,0) - ISNULL(@PrevNumberOfPlayerLicense,0)
				END;
				ELSE
					SET @NextNumberOfPlayerLicense =  0
					
				-- check the number of teams increased
				
				
				-- GET THE ADDITIONAL FEATURE
				SELECT  T.PPNPackageId, T.LookUpName
				INTO #Tmp_NewPackage
				FROM
					#Tmp_PPNPackage T
				LEFT JOIN
					OrgLicensePackage OLP
					ON OLP.PPNPackageId = T.PPNPackageId
					AND OLP.OrgLicenseId = @OrgLicenseId
				WHERE
					OLP.OrgLicensePackageId IS NULL;
					
				BEGIN TRANSACTION LicenseUpdate
				
				BEGIN TRY	
					-- update Orglicense
					UPDATE
						OrgLicense
					SET
						NumberOfPlayers = @NumberOfPlayers
						,NumberOfPlayerLicense = @NumberOfPlayerLicense
						--,IsPaymentUsingPPN = @IsPaymentUsingPPN
						,IsDirectDeposit = @IsDirectDeposit
						,PaymentFrequency = (CASE WHEN ISNULL(@PaymentFrequency,'') = '' THEN PaymentFrequency ELSE @PaymentFrequency END)
						,UpdatedDate = @CurDate
						,EnterpriseLicensePrice = @LicenseAmount
						,UpdatedBy = @RequestingUserId
					WHERE
						OrgLicenseId = @OrgLicenseId;
						
					-- Inactivate THE UNCHECKED PACKAGE
					UPDATE
						OLP
					SET
						OLP.UpdatedDate = @CurDate
						,OLP.IsActive = 0
						,OLP.EffectiveDate = @BillToDate
					FROM
						OrgLicensePackage OLP
					LEFT JOIN
						#Tmp_PPNPackage T
						ON OLP.PPNPackageId = T.PPNPackageId
					WHERE 
						OLP.OrgLicenseId = @OrgLicenseId
						AND OLP.IsActive = 1
						AND T.PPNPackageId IS NULL;
						
					-- insert into OrgLicensePackage
					INSERT INTO OrgLicensePackage
					(OrgLicenseId, PPNPackageId, CreatedDate, IsActive)
					SELECT @OrgLicenseId, T.PPNPackageId, @CurDate, 1				
					FROM
						#Tmp_PPNPackage T
					LEFT JOIN
						OrgLicensePackage OLP
						ON OLP.PPNPackageId = T.PPNPackageId
						AND OLP.OrgLicenseId = @OrgLicenseId
						AND OLP.IsActive = 1
					WHERE
						OLP.OrgLicensePackageId IS NULL
					
										
					IF ISNULL(@OrgLicenseBillId,0) <> 0 OR @NewBillAmount <> 0
					BEGIN
						--INSERTING INTO BILL TABLE
						INSERT INTO OrgLicenseBill
						(OrgLicenseId, BillFromDate, BillToDate, TotalAmount, IsTrial, CreatedDate,RefOrgLicenseBillId,LicenseRefNo,IsRegularBill)
						OUTPUT inserted.OrgLicenseBillId INTO @OrgLicenseBillOUTPUT
						VALUES
						(@OrgLicenseId, @BillFromDate, @BillToDate, (CASE WHEN @IsTrial = 1 THEN 0 ELSE @NewBillAmount END), @IsTrial
						, @CurDate, @OrgLicenseBillId, @LicenseRefNo,1);
						
						SELECT @OrgLicenseBillId = Id FROM  @OrgLicenseBillOUTPUT;
						
						--=======
						INSERT INTO OrgLicenseBillDtl
						(OrgLicenseBillId, BillFor, Quantity)
						VALUES
						(@OrgLicenseBillId,'Number Of Players',@NextNumberOfPlayers )
						,(@OrgLicenseBillId,'Number Of Player License',@NextNumberOfPlayerLicense );
						
						
						-- inserging package price
						INSERT INTO OrgLicenseBillDtl
						(OrgLicenseBillId, BillFor, Quantity)
						SELECT @OrgLicenseBillId, LookUpName, NULL
						FROM #Tmp_NewPackage
					
					END;
				
				END TRY
				BEGIN CATCH
					ROLLBACK TRANSACTION LicenseUpdate
					SET @MsgType = 'ERROR'
					SET @MsgText = 'Error in License Update.'
					RETURN;
				END CATCH
				
				COMMIT TRANSACTION LicenseUpdate
				SET @ReturnPrimaryID = CAST( @OrgLicenseBillId AS VARCHAR(25))
				SET @MsgType='OK'
				SET @MsgText='Data edited successfully.'
			END;
		END;
		ELSE -- DELETE CASE
		BEGIN
			
			IF EXISTS (SELECT 1 FROM OrgLicensePaymentDtl OLPD
						INNER JOIN	OrgLicenseBill OLB
						ON OLB.OrgLicenseBillId = OLPD.OrgLicenseBillId
						WHERE 
							OLB.OrgLicenseId = @OrgLicenseId)
			BEGIN
				SET @MsgType = 'ERROR'
				SET @MsgText = 'Payment for the OrgLicense found, not allowed to delete.'
				RETURN;
			END;
			ELSE
			BEGIN
				BEGIN TRANSACTION LicenseDelete;		
				BEGIN TRY
					-- delete all detail info
									
					-- delete License bill
					DELETE FROM OrgLicenseBill
					WHERE
						OrgLicenseId = @OrgLicenseId;
					
					--delete the package
					DELETE FROM OrgLicensePackage
					WHERE
						OrgLicenseId = @OrgLicenseId;
						
					-- DELETE THE Orglicense
					DELETE FROM OrgLicense
					WHERE
						OrgLicenseId = @OrgLicenseId;
						
				END TRY
				BEGIN CATCH
					ROLLBACK TRANSACTION LicenseDelete
					SET @MsgType = 'ERROR'
					SET @MsgText = 'Error in License Delete.'
					RETURN;
				END CATCH
					
				COMMIT TRANSACTION LicenseDelete
				SET @ReturnPrimaryID = CAST( @OrgLicenseId AS VARCHAR(25))
				SET @MsgType='OK'
				SET @MsgText='Data Deleted successfully.'
			END;
		
		END;
	
	
	
END;