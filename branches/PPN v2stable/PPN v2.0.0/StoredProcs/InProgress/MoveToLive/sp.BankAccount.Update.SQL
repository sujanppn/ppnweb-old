

/*
Created by:      Abin
Created Date:    2/16/2017
Desc:            Update Data to [dbo].[BankAccount] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[sp.BankAccount.Update]
@ActionType  = 'ADD'
,@BankAccountId = 0
,@AccountName = 'Sunil Paudel'
,@AccountNumber = '98989898989'
,@RoutingNumber = '98989898989'
,@BankName = 'KTM BANK'

,@OrganizationId = 104
,@RequestingUserId = NULL
,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
,@MsgType =	@MsgType OUTPUT
,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText, @ReturnPrimaryID 

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.BankAccount.Update]
(
	@ActionType VARCHAR(10)
	,@BankAccountId INT = 0
	,@AccountName VARCHAR(200) = ''
	,@AccountNumber VARCHAR(20) = ''
	,@RoutingNumber VARCHAR(10) = ''
	,@BankName VARCHAR(200) = ''
	,@Address VARCHAR(200) = ''
	,@CountryId INT = 0
	,@StateId INT = 0
	,@City VARCHAR(200) = ''
	,@ZipCode VARCHAR(10) = ''
	,@PhoneNumber VARCHAR(20) = ''
	,@OrganizationId INT = 0
	,@RequestingUserId INT = 0
	,@ReturnPrimaryID	VARCHAR(20) = NULL OUTPUT
	,@MsgType	VARCHAR(20) =	NULL OUTPUT
	,@MsgText	VARCHAR(200) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	SET @ReturnPrimaryID = ''
	
	IF @CountryId = 0 
		SET @CountryId =NULL
	IF @StateId = 0 
		SET @StateId =NULL
	IF @RequestingUserId = 0 
		SET @RequestingUserId =NULL
	

	IF (
		(@ActionType <> 'ADD')
		AND NOT EXISTS (SELECT 1 FROM [dbo].[BankAccount] WHERE [BankAccountId] = @BankAccountId)
	)
	BEGIN
		SET @ReturnPrimaryID = ''
		SET @MsgType='ERROR'
		SET @MsgText='Record does not exist.'
		RETURN;
	END
	IF (@ActionType <> 'DELETE')
	BEGIN
		IF (@ActionType = 'ADD')
		BEGIN
			BEGIN TRY
				INSERT INTO [dbo].[BankAccount]
				(
					[AccountName]
					,[AccountNumber]
					,[RoutingNumber]
					,[BankName]
					,[Address]
					,[CountryId]
					,[StateId]
					,[City]
					,[ZipCode]
					,[PhoneNumber]
					,[CreatedDate]
					,[OrganizationId]
					,[CreatedBy]
				)
				VALUES
				(
					@AccountName
					,@AccountNumber
					,@RoutingNumber
					,@BankName
					,@Address
					,@CountryId
					,@StateId
					,@City
					,@ZipCode
					,@PhoneNumber
					,GETDATE()
					,@OrganizationId
					,@RequestingUserId
				)

				SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@@IDENTITY)
				SET @MsgType='OK'
				SET @MsgText='Data added successfully.'
			END TRY
			BEGIN CATCH
				SET @MsgType='ERROR'
				SET @MsgText='Error in inserting bank account'
			END CATCH
		END
		ELSE IF (@ActionType = 'UPDATE')
		BEGIN
			BEGIN TRY
				UPDATE [dbo].[BankAccount]
				SET
					[AccountName] = CASE WHEN ISNULL(@AccountName,'') = '' THEN [AccountName] ELSE @AccountName END
					,[AccountNumber] = CASE WHEN ISNULL(@AccountNumber,'') = '' THEN [AccountNumber] ELSE @AccountNumber END
					,[RoutingNumber] = @RoutingNumber
					,[BankName] = @BankName
					,[Address] = @Address
					,[CountryId] = @CountryId
					,[StateId] = @StateId
					,[City] = @City
					,[ZipCode] = @ZipCode
					,[PhoneNumber] = @PhoneNumber
					,[UpdatedDate] = GETDATE()
				WHERE BankAccountId = @BankAccountId


				SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@BankAccountId)
				SET @MsgType='OK'
				SET @MsgText='Data edited successfully.'
			END TRY
			BEGIN CATCH
				SET @MsgType='ERROR'
				SET @MsgText='Error in updating bank account'
			END CATCH;
		END
	END
	ELSE
	BEGIN
		UPDATE [dbo].[BankAccount]
		SET 
			[DeletedDate] = GETDATE()
		WHERE BankAccountId = @BankAccountId
		SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@BankAccountId)
		SET @MsgType='OK'
		SET @MsgText='Data deleted successfully.'
	END
END
