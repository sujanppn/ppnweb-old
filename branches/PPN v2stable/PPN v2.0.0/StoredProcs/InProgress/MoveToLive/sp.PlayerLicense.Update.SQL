



/* This procedure is for Admin, if any changes have to do on Player License
Created by:      Manoj Kumar Shrestha
Created Date:    29-Jun-2016
Desc:            get data from [dbo].[PlayerLicense] , PlayerLicenseDtl
Test: 
DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100), @ReturnPrimaryID VARCHAR(25)
EXEC [dbo].[sp.PlayerLicense.Update]
	@ActionType 		= 'ADD'
	,@PlayerLicenseId		= 0
	,@PlayerLicenseDtlId			= 0
	,@LicenseTypeId			 = 3
	,@LicenseSubTypeId		 = 1
	,@UserId		 = 2
	,@PlayerLicenseName			 = ''
	,@LicensePrice			 = 560
	,@EffectiveFromDate		 = '07/07/2016'
	,@EffectiveToDate		 = NULL
	,@TotalPeriodInMonth = 1
	,@Remarks				(500) = ''
	,@PaidDate				 = NULL 
	,@IsUsedAsTrial			 = 0
	,@RequestingUserId		 = 0
	,@ReturnPrimaryID	 = @ReturnPrimaryID OUTPUT
	,@MsgType	=	@MsgType OUTPUT
	,@MsgText	=	@MsgText OUTPUT	

	SELECT @MsgType, @MsgText, @ReturnPrimaryID;

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.PlayerLicense.Update]
(
	@ActionType VARCHAR(10)
	,@PlayerLicenseId		INT = 0
	,@PlayerLicenseDtlId	INT	= 0
	,@LicenseTypeId			INT = 0
	,@LicenseSubTypeId		INT = 0
	,@UserId				INT = 0
	,@PlayerLicenseName		VARCHAR(200) = ''
	,@LicensePrice			MONEY = 0
	,@EffectiveFromDate		DATETIME = NULL
	,@EffectiveToDate		DATETIME = NULL
	,@TotalPeriodInMonth	INT = 1
	,@Remarks				VARCHAR(500) = ''
	,@PaidDate				DATETIME = NULL 
	,@IsUsedAsTrial			BIT = 0
	,@RequestingUserId		INT = 0
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT	
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @PlayerLicenseOUTPUT TABLE (Id INT);
	DECLARE @CurDate DATETIME = GETUTCDATE(), @Cnt INT, @CutOffDays INT;
	
	IF ISNULL(@TotalPeriodInMonth,0) > 0
	BEGIN
		SET @EffectiveToDate = DATEADD(MONTH,@TotalPeriodInMonth,@EffectiveFromDate) - 1;
	END;
	
	IF (@ActionType <> 'DELETE')
	BEGIN
		IF @ActionType = 'INSERT'
		BEGIN
			IF ISNULL(@PlayerLicenseName,'') = ''
			BEGIN
				SELECT @PlayerLicenseName = LicenseTypeName
				FROM 
					[dbo].[LicenseType] WITH (NOLOCK)
				WHERE
					LicensetypeId = @LicenseTypeId;

				SELECT @Cnt = COUNT(*) FROM [dbo].[PlayerLicense] WITH (NOLOCK)
				WHERE
					UserId = @UserId;

			
				SET @PlayerLicenseName =  @PlayerLicenseName + CAST(@Cnt + 1 AS VARCHAR(4));
			END;
			
			--===== SELECTING LicenseCutOffDays ==========
			SELECT @CutOffDays = CutOffDays
			FROM
				[dbo].[VWLicense] 
			WHERE
				LicenseTypeId = @LicenseTypeId
				AND ISNULL(LicenseSubTypeId,0) = ISNULL(@LicenseSubTypeId,0) ;
			
			INSERT INTO [dbo].[PlayerLicense]
			(
				LicenseTypeId
				,LicenseSubTypeId
				,UserId
				,PlayerLicenseName
				,CreatedDate
			)
			OUTPUT inserted.PlayerLicenseId INTO @PlayerLicenseOUTPUT
			VALUES
			(
				@LicenseTypeId
				,@LicenseSubTypeId
				,@UserId
				,@PlayerLicenseName
				,@CurDate
			);
			
			SELECT @PlayerLicenseId = Id FROM @PlayerLicenseOUTPUT;
			
			INSERT INTO [dbo].[PlayerLicenseDtl]
			(
				PlayerLicenseId
				,LicensePrice
				,EffectiveFromDate
				,EffectiveToDate
				,TotalPeriodInMonth
				,Remarks
				,IsUsedAsTrial
				,PaidDate
				,CreatedDate
				,CutOffDays
			)
			VALUES
			(
				@PlayerLicenseId
				,@LicensePrice
				,@EffectiveFromDate
				,@EffectiveToDate
				,@TotalPeriodInMonth
				,@Remarks
				,@IsUsedAsTrial
				,@PaidDate
				,@CurDate
				,@CutOffDays
			);
		END;
		ELSE IF (@ActionType = 'UPDATE')
		BEGIN
			UPDATE
				[dbo].[PlayerLicense]
			SET
				LicenseTypeId = @LicenseTypeId
				,LicenseSubTypeId = @LicenseSubTypeId
				,UserId	= @UserId
				,PlayerLicenseName = @PlayerLicenseName
				,UpdatedDate =  @CurDate
			WHERE
				PlayerLicenseId = @PlayerLicenseId;
				
			UPDATE
				[dbo].[PlayerLicenseDtl]
			SET
				LicensePrice = @LicensePrice
				,EffectiveFromDate = @EffectiveFromDate
				,EffectiveToDate = @EffectiveToDate
				,TotalPeriodInMonth = @TotalPeriodInMonth
				,Remarks = @Remarks
				,PaidDate = @PaidDate
				,CutOffDays = @CutOffDays
				,IsUsedAsTrial = @IsUsedAsTrial
				,UpdatedDate = @CurDate
			WHERE
				PlayerLicenseDtlId = @PlayerLicenseDtlId;	
			
				
		
		END;
	END;
	
END;
	