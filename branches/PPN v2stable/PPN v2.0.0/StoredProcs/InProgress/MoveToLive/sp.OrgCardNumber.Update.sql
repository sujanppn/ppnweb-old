
GO
/****** Object:  StoredProcedure [dbo].[sp.OrgCardNumber.Update]    Script Date: 10/27/2017 4:45:01 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
/*
Created by:      Abin
Created Date:    10/26/2017
Desc:            Update Data to [dbo].[CardNumber] for org case
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[sp.OrgCardNumber.Update]
@ActionType  = 'UPDATE'
,@Id = 126
,@CardType = ''
,@CardName = ''
,@CardNumber = ''
,@MaskedCreditCardNumber = ''
,@CardCvv2 = ''
,@CardExpirationMonth = ''
,@CardExpirationYear = ''
,@UserId = 3
,@IsPrimary = 1
,@CreatedOnUtc = ''
,@UpdateOnUtc = ''
,@OrganizationId = 2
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

ALTER PROCEDURE [dbo].[sp.OrgCardNumber.Update]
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
	,@IsPrimary BIT = 0
	,@CreatedOnUtc DATETIME = NULL
	,@UpdateOnUtc DATETIME = NULL
	,@BillingAddressId	INT = 0
	,@OrganizationId INT = 0
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) 
AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	IF (ISNULL(@Id, 0) > 0 AND ISNULL(@OrganizationId, 0) = 0)
	BEGIN
		SELECT @OrganizationId = OrganizationId FROM CardNumber WHERE Id = @Id
	END


	-- check if org admin
	IF (([dbo].[Fn.IsOrgExecutive] (@UserId,@OrganizationId)) <> 1 AND ([dbo].[Fn.AdminUserRole.check] (@UserId,@OrganizationId,'NAME')) <> 'Org_Admin')
	BEGIN
		SET @ReturnPrimaryID = '';
		SET @MsgType='ERROR'
		SET @MsgText='You do not have permission.'
		RETURN;
	END;
	
	DECLARE @CardNumberOutput TABLE (Id INT);
	
	IF @ActionType = 'ADD' OR @ActionType = 'INSERT'
	BEGIN

	-- set all org cards to non-primary 
	IF @IsPrimary = 1
		UPDATE CardNumber SET IsPrimary = 0 WHERE OrganizationId = @OrganizationId AND IsPrimary = 1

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
			,[OrganizationId]
			,[BillingAddressId]
			,[IsPrimary]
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
			,@OrganizationId
			,@BillingAddressId
			,ISNULL(@IsPrimary, 0)
		);
			
		SET @ReturnPrimaryID = (SELECT Id FROM @CardNumberOutput);
		SET @MsgType='OK'
		SET @MsgText='Data added successfully.'

	END
	ELSE IF @ActionType = 'UPDATE' AND @IsPrimary = 1
	BEGIN

		UPDATE CardNumber SET IsPrimary = 0 WHERE OrganizationId = @OrganizationId AND IsPrimary = 1

		UPDATE CardNumber SET  IsPrimary = 1 WHERE Id = @Id

		SET @ReturnPrimaryID = '';
		SET @MsgType='OK'
		SET @MsgText='Data updated successfully.'
	END;

END
