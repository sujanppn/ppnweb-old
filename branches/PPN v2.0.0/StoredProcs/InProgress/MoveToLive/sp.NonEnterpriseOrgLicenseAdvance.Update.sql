	/* This procedure is used to tie First Time license for organization AND RENEW
Created by:      Manoj Kumar Shrestha
Created Date:    07-Jul-2016
Desc:            get data from [dbo].[OrgLicense] , OrgLicenseDtl
IsAdvanceBill flag is 'TRUE' while creating Advance License but when Advance License changed to the Current License
then IsAdvanceBill flag will be 'FALSE'

Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25), @BillId VARCHAR(25)
EXEC [dbo].[sp.NonEnterpriseOrgLicense.Update]
	@ActionType 		= 'ADD'
	,@OrgLicenseId		= 0
	,@LicenseTypeId			 = 7
	,@OrgLicenseAdvanceId		 = 477
	,@NumberOfPlayers 		= 5
	,@IsPaymentusingPPN		 = null
	,@IsDirectDeposit		 = 1
	,@PaymentFrequency		= 'monthly'
	,@PPNPackageIds			= '2'
	,@LicenseAmount		= 0
	,@EffectiveDate = null
	,@RequestingUserId		 = 3
	,@ReturnPrimaryID	 = @ReturnPrimaryID OUTPUT
	,@BillId = @BillId OUTPUT
	,@MsgType	=	@MsgType OUTPUT
	,@MsgText	=	@MsgText OUTPUT	

SELECT @MsgType, @MsgText, @ReturnPrimaryID, @BillId 

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.NonEnterpriseOrgLicenseAdvance.Update]
(
	@ActionType           VARCHAR(10) ,  --- ADD, UPDATE
	@OrgLicenseAdvanceId			INT = 0,
	@OrgLicenseId                 INT=0,
	@LicenseTypeId                INT=0,
	@NumberOfPlayers              INT=1,
	@IsPaymentusingPPN            BIT=1,
	@IsDirectDeposit              BIT=1,
	@PaymentFrequency     VARCHAR(20)='monthly',
	@PPNPackageIds       VARCHAR(200)='',
	@LicenseAmount     NUMERIC(12, 2)=0,
	@EffectiveDate 		DATE,
	@ChargePerPlayer				BIT = 0,
	@WithUnlimitedStorage			BIT = 0,
	@RequestingUserId             INT=0,
	@IsSystemUser                 BIT=0,
	@ReturnPrimaryID      VARCHAR(25)=NULL OUTPUT,
	@BillId			VARCHAR(25) = NULL OUTPUT,
	@MsgType              VARCHAR(10)=NULL OUTPUT,
	@MsgText             VARCHAR(100)=NULL OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @OrgLicenseAdvanceIdOUTPUT TABLE (Id INT);
	DECLARE @OrgLicenseBillOUTPUT TABLE([Id] INT);
	DECLARE @CurDateTime                  DATETIME=GETUTCDATE(),
			@BillFromDate                 DATETIME,
			@BillToDate                   DATETIME,
			@PlayerPrice            NUMERIC(12, 2),
			@TotalLicensePrice      NUMERIC(12, 2),
			@MonthlyFeePerPlayer    NUMERIC(12, 2),
			@YearlyFeePerPlayer     NUMERIC(12, 2),
			@IntroductoryMonthlyFee NUMERIC(12, 2),
			@IntroductoryYearlyFee  NUMERIC(12, 2),
			@IsIntroductory                    BIT,
			@IntroductoryPrice      NUMERIC(12, 2),
			@CurDate                          DATE=GETUTCDATE(),
			@LicenseRefNo                      INT;

	DECLARE @OrgLicenseBillId INT,@CurOrgLicenseBillId INT
	DECLARE @LastBillToDate DATE,@LastBillFromDate DATE,@PrevEffectiveDate DATE, @OrganizationId INT;

	SET @ReturnPrimaryId = ''
	SET @BillId = ''
	
	--***********************
	-- 
	IF @OrgLicenseId  IS NULL
	BEGIN
		SET @MsgType='ERROR'
		SET @MsgText='OrgLicenseId should not be null.'
		RETURN;
	END;
	
	IF @EffectiveDate IS NULL
	BEGIN
		SET @MsgType='ERROR'
		SET @MsgText='EffectiveDate should not be null.'
		RETURN;
	END;
	
	IF @EffectiveDate < @CurDate
	BEGIN
		SET @MsgType='ERROR'
		SET @MsgText='EffectiveDate should not be earlier than current date.'
		RETURN;
	END;
	
	-- License Ref No to know the latest License bill
	SELECT @LicenseRefNo  = LicenseRefNo
	FROM
		OrgLicense 
	WHERE
		OrgLicenseId = @OrgLicenseId;
		
	-- GET the last bill's BillFromdate and BillTodate
	SELECT @LastBillToDate = MAX(BillToDate), @LastBillFromDate = MAX(BillFromDate)
	FROM
		OrgLicenseBill
	WHERE	
		OrgLicenseId = @OrgLicenseId
		AND LicenseRefNo = @LicenseRefNo
		AND ISNULL(IsAdvanceBill,0) = 0;
	
	-- GET THE LAST CURRENT BILL
	SELECT @CurOrgLicenseBillId = OrgLicenseBillId
	FROM
		OrgLicenseBill
	WHERE	
		OrgLicenseId = @OrgLicenseId
		AND LicenseRefNo = @LicenseRefNo
		AND ISNULL(IsAdvanceBill,0) = 0
	ORDER BY BillFromDate DESC;
	
	IF @EffectiveDate <= @LastBillFromDate
	BEGIN
		SET @MsgType='ERROR'
		SET @MsgText='EffectiveDate should not be earlier than last bill from date.'
		RETURN;
	END;
	
	IF @EffectiveDate > DATEADD(DAY,20,@LastBillToDate)
	BEGIN
		SET @MsgType='ERROR'
		SET @MsgText='EffectiveDate should not be later than last bill to date + 20 days.'
		RETURN;
	END;
	--***********************

	IF @ActionType <> 'ADD'
		AND NOT EXISTS (SELECT 1 FROM [dbo].[OrgLicenseAdvance] WHERE [OrgLicenseAdvanceId] = @OrgLicenseAdvanceId)
	BEGIN
		SET @MsgType='ERROR'
		SET @MsgText='Record does not exist.'
		RETURN;
	END;
	
	
	SELECT @OrganizationId=[OrganizationId]
	FROM [OrgLicense]
	WHERE [OrgLicenseId] = @OrgLicenseId;
		
	--======  FOR Organization Admin and Regional Coach ========
	-- Checked Organization admin in parent organization also
	IF(([dbo].[Fn.IsOrgExecutive](@RequestingUserId, @OrganizationId)) = 1
		OR ([dbo].[Fn.AdminUserRole.check](@RequestingUserId, @OrganizationId, 'NAME')) = 'Org_Admin')
		OR @IsSystemUser = 1
	BEGIN

		--== Find out the Bill of Advance License and check whether it is paid or not
		IF @ActionType IN ('UPDATE','DELETE')
		BEGIN
			-- IF already implemented not allowed to update
			IF EXISTS (SELECT 1 FROM OrgLicenseAdvance
						WHERE OrgLicenseAdvanceId = @OrgLicenseAdvanceId
						AND  IsImplemented = 1)
			BEGIN
				SET @MsgType='ERROR'
				SET @MsgText='Advance License is already implemented as a current license.'
				RETURN;
			END;
		
			SELECT @PrevEffectiveDate = EffectiveDate
			FROM	
				OrgLicenseAdvance
			WHERE OrgLicenseAdvanceId = @OrgLicenseAdvanceId;
			
			SELECT @OrgLicenseBillId = OrgLicenseBillId
			FROM
				OrgLicenseBill
			WHERE
				OrgLicenseId = @OrgLicenseId
				AND LicenseRefNo = @LicenseRefNo
				AND IsAdvanceBill = 1
				AND CAST(BillFromDate AS DATE) = @PrevEffectiveDate
				
			IF EXISTS (SELECT 1 FROM OrgLicensePaymentDtl OLPD
						INNER JOIN	OrgLicenseBill OLB
						ON OLB.OrgLicenseBillId = OLPD.OrgLicenseBillId
						WHERE 
							OLB.OrgLicenseBillId = @OrgLicenseBillId)
			BEGIN
				SET @MsgType = 'ERROR'
				SET @MsgText = 'Payment for the license bill is already done, not allowed to update/delete advance license.'
				RETURN;
			END;
		END;
		
		--********************

		SELECT [PPNPackageId]=[items],
			[LookUpName]=[P].[LookUpName],
			[MonthlyFee]=[P].[MonthlyFee],
			[YearlyFee]=[P].[YearlyFee]
		INTO [#Tmp_PPNPackage]
		FROM 
			[dbo].[SplitBy](@PPNPackageIds, ',') AS [T]
		INNER JOIN 
			[PPNPackage] AS [P] 
			ON [P].[PPNPackageId] = [T].[items];
			
		-- SELECT Licese fees
		SELECT @MonthlyFeePerPlayer=[MonthlyFeePerPlayer],
				@YearlyFeePerPlayer=[YearlyFeePerPlayer],
				@IntroductoryMonthlyFee=[IntroductoryMonthlyFee],
				@IntroductoryYearlyFee=[IntroductoryYearlyFee]
		FROM 
			[VWLicenseType]
		WHERE 
			[LicenseTypeId] = @LicenseTypeId;
			
	
		IF @ActionType <> 'DELETE'
		BEGIN
		
			--****************=======+++++++++++++++
			--==== HAS INTRODUCTORY OPTION
			SELECT @IsIntroductory = [IsIntroductory]
			FROM 
				[LicenseType] WITH (NOLOCK)
			WHERE 
				[LicenseTypeId] = @LicenseTypeId;
				
			-- CALCULATE ACCORDING TO INTRODUCTORY PRICE 
			IF @IsIntroductory = 1
			BEGIN
				-- IF LICENSE IS INTRODUCTORY AND Number of player is zero just charge the amount for the package
				IF ISNULL(@NumberOfPlayers, 0) = 0
				BEGIN
					SET @IntroductoryMonthlyFee=0
					SET @IntroductoryYearlyFee=0
				END;
				IF @PaymentFrequency = 'Monthly'
				BEGIN
					SET @IntroductoryPrice=@IntroductoryMonthlyFee
					SET @TotalLicensePrice=@IntroductoryPrice + ISNULL(
															(
																SELECT SUM([MonthlyFee])
																FROM [#Tmp_PPNPackage]
															), 0);
					END;
					ELSE
					BEGIN
					SET @IntroductoryPrice=@IntroductoryYearlyFee;
					SET @TotalLicensePrice=@IntroductoryPrice + ISNULL(
															(
																SELECT SUM([YearlyFee])
																FROM [#Tmp_PPNPackage]
															), 0);
					END;
			END;
			ELSE
			BEGIN
				
				IF @PaymentFrequency = 'Monthly'
					BEGIN
					
					SET @PlayerPrice = @MonthlyFeePerPlayer * @NumberOfPlayers
					SET @TotalLicensePrice=@PlayerPrice + ISNULL(
														(
															SELECT SUM([MonthlyFee])
															FROM [#Tmp_PPNPackage]
														), 0);
						
						END;
					ELSE
					BEGIN
					SET @PlayerPrice=@YearlyFeePerPlayer * @NumberOfPlayers;
					SET @TotalLicensePrice=@PlayerPrice + ISNULL(
														(
															SELECT SUM([YearlyFee])
															FROM [#Tmp_PPNPackage]
														), 0);
					END;
			END;

	

			SET @LicenseAmount=@TotalLicensePrice
			
			

			SET @BillFromDate=@EffectiveDate;

			IF @PaymentFrequency = 'Monthly'
			BEGIN
				SET @BillToDate=DATEADD([DD], -1, DATEADD([MM], 1, @BillFromDate));
			END;

			IF @PaymentFrequency = 'Yearly'
			BEGIN
				SET @BillToDate=DATEADD([DD], -1, DATEADD([YY], 1, @BillFromDate));
			END;
				
			--*******************==++++++++++++
		
			IF @ActionType = 'ADD'
			BEGIN
				
				
				

				BEGIN TRANSACTION [LicenseAdd]

				BEGIN TRY
					INSERT INTO [dbo].[OrgLicenseAdvance]
					(
						LicenseTypeId
						,OrgLicenseId
						,NumberOfPlayers
						,IsDirectDeposit
						,PaymentFrequency
						,[HasIntroductoryPlan]
						,CreatedDate
						,IsEnterprise
						,EnterpriseLicensePrice
						,IsPaymentusingPPN
						,WithUnlimitedStorage
						,ChargePerPlayer
						,EffectiveDate 
						,Createdby
					)
					OUTPUT inserted.OrgLicenseAdvanceId INTO @OrgLicenseAdvanceIdOUTPUT
					VALUES
					(
						@LicenseTypeId
						,@OrgLicenseId
						,@NumberOfPlayers
						,@IsDirectDeposit
						,@PaymentFrequency
						,(CASE WHEN @IsIntroductory = 1
							THEN 1 ELSE 0 END)
						,@CurDate
						,NULL
						, @LicenseAmount 
						,@IsPaymentusingPPN
						,@WithUnlimitedStorage
						,@ChargePerPlayer
						,@EffectiveDate
						,@RequestingUserId
					);
					
					-- get the Id of OrgLicense table
					SELECT @OrgLicenseAdvanceId = Id FROM @OrgLicenseAdvanceIdOUTPUT;
				END TRY
				BEGIN CATCH
					ROLLBACK TRANSACTION LicenseAdd
					SET @MsgType = 'ERROR'
					SET @MsgText = 'Error in adding advance License.'
					INSERT INTO ErrorLog
					(errorNumber, errorMessage, ErrorProc,ErrorLine, ErrorManual, ErrorDate, ErrorwhenusedBy)
					values (Error_number(), Error_Message(), 'sp.NonEnterpriseOrgLicenseAdvance.update', Error_line(), 'Enterprise license Insert error'
					, getutcdate(), @RequestingUserId)
					RETURN;
				END CATCH
				
				BEGIN TRY
					INSERT INTO OrgLicenseAdvancePackage
					(OrgLicenseAdvanceId, PPNPackageId, CreatedDate)
					SELECT @OrgLicenseAdvanceId, PPNPackageId, @CurDate
					FROM
						#Tmp_PPNPackage;
				
					INSERT INTO OrgLicenseBill
					(OrgLicenseId, BillFromDate, BillToDate, TotalAmount
					, IsTrial, CreatedDate,LicenseRefNo,IsRegularBill, IsAdvanceBill)
					OUTPUT inserted.OrgLicenseBillId INTO @OrgLicenseBillOUTPUT
					VALUES
					(@OrgLicenseId, @BillFromDate, @BillToDate, @LicenseAmount 
					, 0, @CurDateTime, @LicenseRefNo, 0,1);
					
					SELECT @OrgLicenseBillId = Id FROM  @OrgLicenseBillOUTPUT;
					
					-- Number of Players Price
					IF @IsIntroductory = 1 AND ISNULL(@NumberOfPlayers, 0) > 0
					BEGIN
						INSERT INTO OrgLicenseBillDtl
						(OrgLicenseBillId, BillFor, Quantity,TotalAmount)
						VALUES
						(@OrgLicenseBillId
						,( SELECT [LicenseTypeName]
								FROM [LicenseType]
								WHERE [LicenseTypeId] = @LicenseTypeId
							)+' (Introductory)', NULL,@IntroductoryPrice)
					END;
					ELSE IF @IsIntroductory <> 1
					BEGIN
						INSERT INTO OrgLicenseBillDtl
						(OrgLicenseBillId, BillFor, Quantity,TotalAmount)
						VALUES
						(@OrgLicenseBillId,'NumberOfPlayers',@NumberOfPlayers,@PlayerPrice)
					END
					
					
				
					-- inserting package price
					INSERT INTO OrgLicenseBillDtl
					(OrgLicenseBillId, BillFor, Quantity, TotalAmount)
					SELECT @OrgLicenseBillId, LookUpName, NULL
					,(CASE WHEN @PaymentFrequency = 'Monthly' THEN [MonthlyFee] ELSE [YearlyFee]  END)
					FROM #Tmp_PPNPackage
					
					-- Next bill generation flag true for current bill to not to generate bill after last one
					UPDATE 
						OrgLicenseBill
					SET 
						IsNextBillGenerated = 1
					WHERE 
						OrgLicenseBillId = @CurOrgLicenseBillId;
					
				END TRY
				BEGIN CATCH
					ROLLBACK TRANSACTION LicenseAdd
					SET @MsgType = 'ERROR'
					SET @MsgText = 'Error in generating Advance License Bill.'
					RETURN;
				END CATCH
				
				COMMIT TRANSACTION LicenseAdd
				SET @ReturnPrimaryID = CAST( @OrgLicenseAdvanceId AS VARCHAR(25))
				SET @BillId = CAST( @OrgLicenseBillId AS VARCHAR(25))
				SET @MsgType='OK'
				SET @MsgText='Data added successfully.'
			END;
			ELSE IF @ActionType = 'UPDATE' 
			BEGIN			
				
				BEGIN TRANSACTION LicenseUpdate
				
				BEGIN TRY	
					UPDATE
						OrgLicenseAdvance
					SET
						NumberOfPlayers = @NumberOfPlayers
						,NumberOfPlayerLicense = NULL
						,IsDirectDeposit = @IsDirectDeposit
						,PaymentFrequency = (CASE WHEN ISNULL(@PaymentFrequency,'') = '' THEN PaymentFrequency ELSE @PaymentFrequency END)
						,IsPaymentusingPPN = @IsPaymentusingPPN
						,LicenseTypeId = @LicenseTypeId
						,IsEnterprise = NULL
						,HasIntroductoryPlan = (CASE WHEN @IsIntroductory = 1 THEN 1 ELSE 0 END)
						,WithUnlimitedStorage = @WithUnlimitedStorage
						,ChargePerPlayer = @ChargePerPlayer
						,EffectiveDate = @EffectiveDate
						,UpdatedDate = @CurDate
						,UpdatedBy = @RequestingUserId
					WHERE
						OrgLicenseAdvanceId = @OrgLicenseAdvanceId;
						
						
					DELETE OLP
					FROM
						OrgLicenseAdvancePackage OLP
					LEFT JOIN
						#Tmp_PPNPackage T
						ON OLP.PPNPackageId = T.PPNPackageId
					WHERE 
						OLP.OrgLicenseAdvanceId = @OrgLicenseAdvanceId
						AND T.PPNPackageId IS NULL;
						
					-- insert into OrgLicensePackage
					INSERT INTO OrgLicenseAdvancePackage
					(OrgLicenseAdvanceId, PPNPackageId, CreatedDate)
					SELECT @OrgLicenseAdvanceId, T.PPNPackageId, @CurDate			
					FROM
						#Tmp_PPNPackage T
					LEFT JOIN
						OrgLicenseAdvancePackage OLP
						ON OLP.PPNPackageId = T.PPNPackageId
						AND OLP.OrgLicenseAdvanceId = @OrgLicenseAdvanceId
					WHERE
						OLP.OrgLicenseAdvancePackageId IS NULL;
					
					UPDATE 
						OrgLicenseBill
					SET
						BillFromDate = @BillFromDate
						,BillToDate = @BillToDate
						,TotalAmount = @LicenseAmount
					WHERE 
						OrgLicenseBillId = @OrgLicenseBillId;
						
					DELETE FROM OrgLicenseBillDtl 
					WHERE 
						OrgLicenseBillId = @OrgLicenseBillId;
						
					-- Number of Players Price
					IF @IsIntroductory = 1 AND ISNULL(@NumberOfPlayers, 0) > 0
					BEGIN
						INSERT INTO OrgLicenseBillDtl
						(OrgLicenseBillId, BillFor, Quantity,TotalAmount)
						VALUES
						(@OrgLicenseBillId
						,( SELECT [LicenseTypeName]
								FROM [LicenseType]
								WHERE [LicenseTypeId] = @LicenseTypeId
							)+' (Introductory)', NULL,@IntroductoryPrice)
					END
					ELSE IF @IsIntroductory <> 1
					BEGIN
						INSERT INTO OrgLicenseBillDtl
						(OrgLicenseBillId, BillFor, Quantity,TotalAmount)
						VALUES
						(@OrgLicenseBillId,'NumberOfPlayers',@NumberOfPlayers,@PlayerPrice)
					END
					
					
				
					-- inserting package price
					INSERT INTO OrgLicenseBillDtl
					(OrgLicenseBillId, BillFor, Quantity, TotalAmount)
					SELECT @OrgLicenseBillId, LookUpName, NULL
					,(CASE WHEN @PaymentFrequency = 'Monthly' THEN [MonthlyFee] ELSE [YearlyFee]  END)
					FROM #Tmp_PPNPackage
				
				END TRY
				BEGIN CATCH
					ROLLBACK TRANSACTION LicenseUpdate
					SET @MsgType = 'ERROR'
					SET @MsgText = 'Error in advance License Update.'
					RETURN;
				END CATCH
				
				COMMIT TRANSACTION LicenseUpdate
				SET @ReturnPrimaryID = CAST( @OrgLicenseAdvanceId AS VARCHAR(25))
				SET @BillId = CAST( @OrgLicenseBillId AS VARCHAR(25))
				SET @MsgType='OK'
				SET @MsgText='Data edited successfully.'
				
				
			END;
			ELSE -- DELETE CASE
			BEGIN
				
				IF EXISTS (SELECT 1 FROM OrgLicensePaymentDtl OLPD
							INNER JOIN	OrgLicenseBill OLB
							ON OLB.OrgLicenseBillId = OLPD.OrgLicenseBillId
							WHERE 
								OLB.OrgLicenseId = @OrgLicenseId
								AND OLB.IsAdvanceBill = 1)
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
						DELETE FROM OrgLicenseBillDtl
						WHERE
							OrgLicenseBillId = @OrgLicenseBillId;
										
						-- delete License bill
						DELETE FROM OrgLicenseBill
						WHERE
							OrgLicenseBillId = @OrgLicenseBillId;
						
						--delete the package
						DELETE FROM OrgLicenseAdvancePackage
						WHERE
							OrgLicenseAdvanceId = @OrgLicenseAdvanceId;
							
						-- DELETE THE Orglicense
						DELETE FROM OrgLicenseAdvance
						WHERE
							OrgLicenseAdvanceId = @OrgLicenseAdvanceId;
							
						-- Next bill generation flag 'FALSE' AFTER deleting Advance bill
						UPDATE 
							OrgLicenseBill
						SET 
							IsNextBillGenerated = 0
						WHERE 
							OrgLicenseBillId = @CurOrgLicenseBillId;
							
					END TRY
					BEGIN CATCH
						ROLLBACK TRANSACTION LicenseDelete
						SET @MsgType = 'ERROR'
						SET @MsgText = 'Error in advance License Delete.'
						RETURN;
					END CATCH
						
					COMMIT TRANSACTION LicenseDelete
					SET @ReturnPrimaryID = CAST( @OrgLicenseAdvanceId AS VARCHAR(25))
					SET @BillId = CAST( @OrgLicenseBillId AS VARCHAR(25))
					SET @MsgType='OK'
					SET @MsgText='Data Deleted successfully.'
				END;
			
			END;
		END; 
		-- END OF ADMIN ROLE
		ELSE
		BEGIN
			SET @ReturnPrimaryID=''
			SET @MsgType='ERROR'
			SET @MsgText='Unauthorized action.'
		END;
	END;

END;
		