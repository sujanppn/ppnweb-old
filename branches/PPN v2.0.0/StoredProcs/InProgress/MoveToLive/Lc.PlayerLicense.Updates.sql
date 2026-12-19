/* This procedure is used to tie First Time license for Player AND RENEW
Created by:      Manoj Kumar Shrestha
Created Date:    07-Jul-2016
Desc:            get data from [dbo].[PlayerLicense] , PlayerLicenseDtl
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)
EXEC [dbo].[Lc.PlayerLicense.Update]
	@ActionType 		= 'ADD'
	,@PlayerLicenseId		= 0
	,@LicenseTypeId			 = 6
	,@UserId		 = 2
	,@PaymentFrequency		= 'monthly'
	,@IsTrial				 = 1 
	,@LicenseAmount		= 0
	,@RequestingUserId		 = 0
	,@ReturnPrimaryID	 = @ReturnPrimaryID OUTPUT
	,@MsgType	=	@MsgType OUTPUT
	,@MsgText	=	@MsgText OUTPUT	

SELECT @MsgType, @MsgText, @ReturnPrimaryID

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

CREATE PROCEDURE [dbo].[Lc.PlayerLicense.Update]
(
	@ActionType 			VARCHAR(10)  
	,@PlayerLicenseId		INT = 0
	,@LicenseTypeId			INT = 0
	,@UserId				INT = 0
	,@PaymentFrequency		VARCHAR(20) = 'monthly'
	,@UseForOrganizationId	INT = 0
	,@IsTrial				BIT = 1 
	,@LicenseAmount			NUMERIC(12,2)= 0
	,@RequestingUserId		INT = 0
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT	
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @PlayerLicenseIdOUTPUT TABLE (Id INT);
	DECLARE @PlayerLicenseBillOUTPUT TABLE (Id INT);
	DECLARE @CurDate DATETIME = GETUTCDATE(), @BillFromDate DATETIME, @BillToDate DATETIME
		,@BillTrialFromDate DATETIME, @BillTrailToDate DATETIME, @PlayerPrice NUMERIC(12,2), @TotalLicensePrice NUMERIC(12,2)
		,@PlayerMonthlyFee	NUMERIC(12,2), @PlayerYearlyFee NUMERIC(12,2)
		, @IntroductoryMonthlyFee NUMERIC(12,2)
		,@IntroductoryYearlyFee NUMERIC(12,2),@IsIntroductory BIT,@IntroductoryPrice NUMERIC(12,2)		;

	DECLARE @PlayerLicenseBillId INT
	
	
	SET @ReturnPrimaryId =  ''
	
	IF @ActionType <> 'ADD'
		AND NOT EXISTS (SELECT 1 FROM [dbo].[PlayerLicense] WHERE [PlayerLicenseId] = @PlayerLicenseId)
	BEGIN
		SET @MsgType='ERROR'
		SET @MsgText='Record does not exist.'
		RETURN;
	END;
	
	IF @ActionType <> 'DELETE'
	BEGIN	
		--==== HAS INTRODUCTORY OPTION
		SELECT @IsIntroductory = IsIntroductory
		FROM
			LicenseType WITH (NOLOCK)
		WHERE
			LicenseTypeId = @LicenseTypeId;
		
		-- SELECT Licese fees
		SELECT @IntroductoryMonthlyFee = IntroductoryMonthlyFee , @IntroductoryYearlyFee = IntroductoryYearlyFee
			,@PlayerMonthlyFee = PlayerMonthlyFee, @PlayerYearlyFee = PlayerYearlyFee
		FROM
			VWLicenseType 
		WHERE
			LicenseTypeId = @LicenseTypeId;		
		
		--SET @TotalPrice = ISNULL(@PlayerPrice,0) * ISNULL(@NumberOfPlayers,0);
								
				
		-- CALCULATE ACCORDING TO INTRODUCTORY PRICE 
		IF @IsIntroductory = 1
		BEGIN
			IF @PaymentFrequency = 'Monthly'
			BEGIN
				SET @IntroductoryPrice = @IntroductoryMonthlyFee
				SET @TotalLicensePrice = @IntroductoryPrice ;
			END;
			ELSE
			BEGIN
				SET @IntroductoryPrice = @IntroductoryYearlyFee;
				SET @TotalLicensePrice = @IntroductoryPrice ;
			END;
		END;
		ELSE
		BEGIN
			IF @PaymentFrequency = 'Monthly'
			BEGIN
				SET @TotalLicensePrice = @PlayerMonthlyFee
			END;
			ELSE
			BEGIN
				SET @TotalLicensePrice = @PlayerYearlyFee;
			END;
		END;
			
		--SET @TotalPrice = @TotalPrice + (SELECT SUM(CASE WHEN @PaymentFrequency = 'Monthly' THEN MonthlyFee ELSE YearlyFee END)
		--								FROM #Tmp_PPNPackage);
										
		/*IF @TotalPrice  <> @LicenseAmount
		BEGIN
			SET @MsgType = 'ERROR'
			SET @MsgText = 'License Amount is incorrect.'
			RETURN;
		END;*/
		
		SET @LicenseAmount = @TotalLicensePrice
		
		SET @BillFromDate = @CurDate;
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
		
		IF @ActionType = 'ADD'
		BEGIN
			BEGIN TRANSACTION LicenseAdd
			
			BEGIN TRY
				INSERT INTO [dbo].[PlayerLicense]
				(
					LicenseTypeId
					,UserId
					,PaymentFrequency
					,CreatedDate
					,IsActive
					,HasIntroductoryPlan
					,IsTrialUsed
				)
				OUTPUT inserted.PlayerLicenseId INTO @PlayerLicenseIdOUTPUT
				VALUES
				(
					@LicenseTypeId
					,@UserId
					,@PaymentFrequency
					,@CurDate
					,1
					,(CASE WHEN @IsIntroductory = 1 THEN 1 ELSE 0 END)
					,(CASE WHEN @IsTrial = 1 THEN 1 ELSE 0 END)
				);
				
				-- get the Id of OrgLicense table
				SELECT @PlayerLicenseId = Id FROM @PlayerLicenseIdOUTPUT;
			END TRY
			BEGIN CATCH
				ROLLBACK TRANSACTION LicenseAdd
				SET @MsgType = 'ERROR'
				SET @MsgText = 'Error in inserting PlayerLicense table.'
				INSERT INTO ErrorLog
				(errorNumber, errorMessage, ErrorProc,ErrorLine, ErrorManual, ErrorDate, ErrorwhenusedBy)
				values (Error_number(), Error_Message(), 'sp.PlayerLicense.update', Error_line(), 'PlayerLicense Insert error'
				, getutcdate(), @RequestingUserId)
				RETURN;
			END CATCH
			
			
			BEGIN TRY
				--====== GENERATE BILL OF LICENSE 			
				
				--INSERTING INTO BILL TABLE
				--PRINT 'MAN1'
				INSERT INTO PlayerLicenseBill
				(PlayerLicenseId, BillFromDate, BillToDate, TotalAmount, IsTrial, CreatedDate)
				OUTPUT inserted.PlayerLicenseBillId INTO @PlayerLicenseBillOUTPUT
				VALUES
				(@PlayerLicenseId, @BillFromDate, @BillToDate, (CASE WHEN @IsTrial = 1 THEN 0 ELSE @LicenseAmount END), @IsTrial, @CurDate);
				
				SELECT @PlayerLicenseBillId = Id FROM  @PlayerLicenseBillOUTPUT;
			END TRY
			BEGIN CATCH
				ROLLBACK TRANSACTION LicenseAdd
				SET @MsgType = 'ERROR'
				SET @MsgText = 'Error in License add.'
				RETURN;
			END CATCH
						
			-- inserting the bill Detail
			IF ISNULL(@IsTrial,0) = 0
			BEGIN				
				IF @IsIntroductory = 1 
				BEGIN 
					BEGIN TRY
						--SELECT @OrgLicenseBillId AS OrgLicenseBillId, @IntroductoryPrice AS IntroductoryPrice
						INSERT INTO [dbo].[PlayerLicenseBillDtl]
						(PlayerLicenseBillId, BillFor, Amount)
						VALUES
						(@PlayerLicenseBillId, 'Introductory Price', @IntroductoryPrice);  
					END TRY
					BEGIN CATCH
						PRINT 'M3'
						ROLLBACK TRANSACTION LicenseAdd
						SET @MsgType = 'ERROR'
						SET @MsgText = 'Error in inserting PlayerLicenseBillDtl table.'
						INSERT INTO ErrorLog
						(errorNumber, errorMessage, ErrorProc,ErrorLine, ErrorManual, ErrorDate, ErrorwhenusedBy)
						values (Error_number(), Error_Message(), 'sp.PlayerLicense.update', Error_line(), 'PlayerLicenseBillDtl Insert error'
						, getutcdate(), @RequestingUserId)
						RETURN;
					END CATCH
				END;
				ELSE IF @IsIntroductory <> 1
				BEGIN 
					-- License price
					INSERT INTO PlayerLicenseBillDtl
					(PlayerLicenseBillId, BillFor,Amount)
					VALUES
					(@PlayerLicenseBillId,'LicenseFee', @LicenseAmount );
				END;
								
			END;	
					
			
			COMMIT TRANSACTION LicenseAdd
			SET @ReturnPrimaryID = CAST( @PlayerLicenseId AS VARCHAR(25))
			SET @MsgType='OK'
			SET @MsgText='Data added successfully.'
		END;
		ELSE IF @ActionType = 'UPDATE'
		BEGIN
			BEGIN TRANSACTION LicenseUpdate
			
			BEGIN TRY
				-- IF Payment Is Done
				IF EXISTS (SELECT 1 FROM PlayerLicensePaymentDtl PLPD
							INNER JOIN	PlayerLicenseBill PLB
							ON PLB.PlayerLicenseBillId = PLPD.PlayerLicenseBillId
							WHERE 
								PLB.PlayerLicenseId = @PlayerLicenseId)
				BEGIN
									
					
					-- update Orglicense
					UPDATE
						PlayerLicense
					SET
						PaymentFrequency = @PaymentFrequency
						,UpdatedDate = @CurDate
					WHERE
						PlayerLicenseId = @PlayerLicenseId;					
				
				END;
				ELSE -- NO Payment Case
				BEGIN
					-- delete all detail info
					-- delete bill detail
					DELETE PLB 
					FROM 
						PlayerLicenseBillDtl PLB
					INNER JOIN 
						PlayerLicenseBill PB
						ON PB.PlayerLicenseBillId = PLB.PlayerLicenseBillId
					WHERE
						PB.PlayerLicenseId = @PlayerLicenseId;
					
					-- delete License bill
					DELETE FROM PlayerLicenseBill
					WHERE
						PlayerLicenseId = @PlayerLicenseId;
					
					
					-- udpate OrgLicense
					UPDATE
						PlayerLicense
					SET
						PaymentFrequency = @PaymentFrequency
						,UpdatedDate = @CurDate
						,HasIntroductoryPlan = (CASE WHEN @IsIntroductory = 1 THEN 1 ELSE 0 END)
						,IsTrialUsed = (CASE WHEN @IsTrial = 1 THEN 1 ELSE 0 END)
					WHERE
						PlayerLicenseId = @PlayerLicenseId;
						
						
					--====== GENERATE BILL OF LICENSE 			
					
					--INSERTING INTO BILL TABLE
					INSERT INTO PlayerLicenseBill
					(PlayerLicenseId, BillFromDate, BillToDate, TotalAmount, IsTrial, CreatedDate)
					OUTPUT inserted.PlayerLicenseBillId INTO @PlayerLicenseBillOUTPUT
					VALUES
					(@PlayerLicenseId, @BillFromDate, @BillToDate, (CASE WHEN @IsTrial = 1 THEN 0 ELSE @LicenseAmount END), @IsTrial, @CurDate);
					
					SELECT @PlayerLicenseBillId = Id FROM  @PlayerLicenseBillOUTPUT;
					
					-- inserting the bill Detail
					IF ISNULL(@IsTrial,0) = 0
					BEGIN
					
						IF @IsIntroductory = 1
						BEGIN
							INSERT INTO [dob].[PlayerLicenseBillDtl]
							(PlayerLicenseBillId, BillFor, Amount)
							VALUES
							(@PlayerLicenseBillId, 'Introductory Price', @IntroductoryPrice);
						END;
						ELSE
						BEGIN
							-- Number of Players Price
							INSERT INTO PlayerLicenseBillDtl
							(PlayerLicenseBillId, BillFor, Amount)
							VALUES
							(@PlayerLicenseBillId,'LicenseFee', @LicenseAmount );
						END;
						
					END;
				END;
			END TRY
			BEGIN CATCH
				ROLLBACK TRANSACTION LicenseUpdate
				SET @MsgType = 'ERROR'
				SET @MsgText = 'Error in License Update.'
				RETURN;
			END CATCH
			
			COMMIT TRANSACTION LicenseUpdate
			SET @ReturnPrimaryID = CAST( @PlayerLicenseId AS VARCHAR(25))
			SET @MsgType='OK'
			SET @MsgText='Data edited successfully.'
		END;
	END;
	ELSE -- DELETE CASE
	BEGIN
		
		IF EXISTS (SELECT 1 FROM PlayerLicensePaymentDtl OLPD
					INNER JOIN	PlayerLicenseBill OLB
					ON OLB.PlayerLicenseBillId = OLPD.PlayerLicenseBillId
					WHERE 
						OLB.PlayerLicenseId = @PlayerLicenseId)
		BEGIN
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Payment for the PlayerLicense found, not allowed to delete.'
			RETURN;
		END;
		ELSE
		BEGIN
			BEGIN TRANSACTION LicenseDelete;		
			BEGIN TRY
				-- delete all detail info
				-- delete bill detail
				DELETE OLB 
				FROM 
					PlayerLicenseBillDtl OLB
				INNER JOIN 
					PlayerLicenseBill OB
					ON OB.PlayerLicenseBillId = OLB.PlayerLicenseBillId
				WHERE
					OB.PlayerLicenseId = @PlayerLicenseId;
				
				-- delete License bill
				DELETE FROM PlayerLicenseBill
				WHERE
					PlayerLicenseId = @PlayerLicenseId;
				
				
				-- DELETE THE Orglicense
				DELETE FROM PlayerLicense
				WHERE
					PlayerLicenseId = @PlayerLicenseId;
					
			END TRY
			BEGIN CATCH
				ROLLBACK TRANSACTION LicenseDelete
				SET @MsgType = 'ERROR'
				SET @MsgText = 'Error in License Delete.'
				RETURN;
			END CATCH
				
			COMMIT TRANSACTION LicenseDelete
			SET @ReturnPrimaryID = CAST( @PlayerLicenseId AS VARCHAR(25))
			SET @MsgType='OK'
			SET @MsgText='Data Deleted successfully.'
		END;
	
	END;
	
	
	
	
END;