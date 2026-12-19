
/*
Created by:      Sunil
Created Date:    5/5/2017
Desc:            Update Data to [dbo].[CardNumber] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[sp.CardNumber.Update]
@ActionType  = 'UPDATE'
,@Id = 0
,@CardType = ''
,@CardName = ''
,@CardNumber = ''
,@MaskedCreditCardNumber = ''
,@CardCvv2 = ''
,@CardExpirationMonth = ''
,@CardExpirationYear = ''
,@UserId = 0
,@CreatedOnUtc = ''
,@UpdateOnUtc = ''
,@CardExpireDate  = ''
,@OrganizationId = 0
,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
,@MsgType =	@MsgType OUTPUT
,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText, @ReturnPrimaryID 

*/

/*
Updated By: Manoj Kumar Shrestha
Change Log Date: 12-May-2017 
Desc: BillingAddressId Added and check to have only one card for a user
*/

ALTER PROCEDURE [dbo].[sp.CardNumber.Update]
(
	@ActionType VARCHAR(10)
	,@Id INT = 0
	,@CardType VARCHAR(50) = ''
	,@CardName NVARCHAR(512) = ''
	,@CardNumber VARCHAR(512) = ''
	,@MaskedCreditCardNumber VARCHAR(50) = ''
	,@CardCvv2 VARCHAR(512) = ''
	,@CardExpirationMonth VARCHAR(512) = ''
	,@CardExpirationYear VARCHAR(512) = ''
	,@UserId INT = 0
	,@CreatedOnUtc DATETIME = NULL
	,@UpdateOnUtc DATETIME = NULL
	,@BillingAddressId	INT = 0
	,@OrganizationId INT = 0
	,@CardExpireDate DATETIME = ''
	,@IsPrimary BIT = NULL
	,@RequestingUserId INT = NULL				--
	,@RequestingUserOrganizationId INT = NULL	--
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CardNumberOutput TABLE (Id INT);
	DECLARE @AllowEditPlayerProfile BIT;
	
	IF @UserId <> @RequestingUserId
	BEGIN
		SELECT @AllowEditPlayerProfile = ISNULL(OP.AllowEditPlayerProfile,1)
		FROM
			OrgPlayer OP
		WHERE 
			OP.UserId = @UserId
			AND OP.OrganizationId = @RequestingUserOrganizationId
			AND OP.DeletedDate IS NULL;
			
		IF @AllowEditPlayerProfile = 0 OR @AllowEditPlayerProfile IS NULL
		BEGIN
			SET @MsgType = 'ERROR';
			SET @MsgText = 'You do not have permission';
			RETURN;
		END;
		
		IF NOT EXISTS (SELECT 1 FROM OrganizationCoach 
						WHERE
							OrganizationId = @RequestingUserOrganizationId
							AND UserId = @RequestingUserId
							AND DeletedDate IS NULL)
		BEGIN
			SET @MsgType = 'ERROR';
			SET @MsgText = 'You do not have permission';
			RETURN;
		END;
	END;
	
	
		
	
	IF (
		(@ActionType = 'DELETE')
		AND NOT EXISTS (SELECT 1 FROM [dbo].[CardNumber] WHERE [Id] = @Id)
	)
	BEGIN
		SET @ReturnPrimaryID = ''
		SET @MsgType='ERROR'
		SET @MsgText='Record does not exist.'
		RETURN;
	END
	ELSE
	BEGIN
		DELETE FROM [dbo].[CardNumber] WHERE [Id] = @Id
	END
	
	IF (ISNULL(@ActionType,'') <> 'DELETE')
	BEGIN
		-- ONE USER CAN HAVE ONLY ONE CARD
		IF EXISTS (SELECT 1 FROM CardNumber WHERE UserId = @UserId AND OrganizationId IS NULL)
		BEGIN
			UPDATE [dbo].[CardNumber]
			SET
				
				[CardType] = CASE WHEN ISNULL(@CardType,'') = '' THEN [CardType] ELSE @CardType END
				,[CardName] = CASE WHEN ISNULL(@CardName,'') = '' THEN [CardName] ELSE @CardName END
				,[CardNumber] = CASE WHEN ISNULL(@CardNumber,'') = '' THEN [CardNumber] ELSE @CardNumber END
				,[MaskedCreditCardNumber] = CASE WHEN ISNULL(@MaskedCreditCardNumber,'') = '' THEN [MaskedCreditCardNumber] ELSE @MaskedCreditCardNumber END
				,[CardCvv2] = CASE WHEN ISNULL(@CardCvv2,'') = '' THEN [CardCvv2] ELSE @CardCvv2 END
				,[CardExpirationMonth] = CASE WHEN ISNULL(@CardExpirationMonth,'') = '' THEN [CardExpirationMonth] ELSE @CardExpirationMonth END
				,[CardExpirationYear] = CASE WHEN ISNULL(@CardExpirationYear,'') = '' THEN [CardExpirationYear] ELSE @CardExpirationYear END
				,[UpdateOnUtc] = GETUTCDATE()
				--,[OrganizationId] =  @OrganizationId 
				,BillingAddressId = @BillingAddressId
				,CardExpireDate = @CardExpireDate
				,CardExpireNotificationCnt = 0
			WHERE 
				UserId = @UserId
				AND OrganizationId IS NULL
			
			SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@Id)
			SET @MsgType='OK'
			SET @MsgText='Data edited successfully.'
		
		END;
		ELSE
		BEGIN
		
			INSERT INTO [dbo].[CardNumber]
			(				
				[CardType]
				,[CardName]
				,[CardNumber]
				,[MaskedCreditCardNumber]
				,[CardCvv2]
				,[CardExpirationMonth]
				,[CardExpirationYear]
				,[UserId]
				,[CreatedOnUtc]
				--,[OrganizationId]
				,BillingAddressId
			)
			OUTPUT inserted.Id INTO @CardNumberOutput
			VALUES
			(				
				@CardType
				,@CardName
				,@CardNumber
				,@MaskedCreditCardNumber
				,@CardCvv2
				,@CardExpirationMonth
				,@CardExpirationYear
				,@UserId
				,GETUTCDATE()
				--,@OrganizationId
				,@BillingAddressId
			);
			
			SET @ReturnPrimaryID = (SELECT Id FROM @CardNumberOutput);
			SET @MsgType='OK'
			SET @MsgText='Data added successfully.'
		END;
		
	END
	ELSE
	BEGIN
		DELETE FROM [dbo].[CardNumber]		
		WHERE Id = @Id;
		
		SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@Id)
		SET @MsgType='OK'
		SET @MsgText='Data deleted successfully.'
	END
END
