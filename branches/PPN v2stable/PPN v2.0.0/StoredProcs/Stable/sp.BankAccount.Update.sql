
GO
/****** Object:  StoredProcedure [dbo].[sp.BankAccount.Update]    Script Date: 2/23/2017 10:08:10 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


/*
Created by:      Abin
Created Date:    2/16/2017
Desc:            Update Data to [dbo].[BankAccount] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[sp.BankAccount.Update]
@ActionType  = 'UPDATE'
,@BankAccountId = 0
,@AccountName = ''
,@AccountNumber = ''
,@RoutingNumber = ''
,@BankName = ''
,@AddressId = 0
,@PhoneNumber = ''
,@OrganizationId = 0
,@RequestingUserId = 0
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

CREATE PROCEDURE [dbo].[sp.BankAccount.Update]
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
			END
		ELSE IF (@ActionType = 'UPDATE')
			BEGIN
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
