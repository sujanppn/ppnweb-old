/*
Created by:      Manoj Kumar shrestha
Created Date:    14-Nov-2016
Desc:            Update Data to [dbo].[Discount] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

	EXEC [dbo].[sp.Discount.Update]
	@ActionType  = 'UPDATE'
	,@DiscountId = 0
	,@DiscountName = ''
	,@OrganizationId = 0
	,@DiscountTypeId = 0
	,@UsePercentage = 1
	,@DiscountPercentage = 0
	,@DiscountAmount = 0
	,@MaximumDiscountAmount = 0
	,@EffectiveDate = ''
	,@EffectiveToDate = ''
	,@RequiresCouponCode = 1
	,@CouponCode = ''
	,@LimitationTimes = 0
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

ALTER PROCEDURE [dbo].[sp.Discount.Update]
(
	@ActionType VARCHAR(10)
	,@DiscountId INT = 0
	,@DiscountName VARCHAR(200) = ''
	,@OrganizationId INT = 0
	,@DiscountTypeId INT = 0
	,@UsePercentage BIT = 1
	,@DiscountPercentage NUMERIC = 0
	,@DiscountAmount NUMERIC = 0
	,@MaximumDiscountAmount NUMERIC = 0
	,@EffectiveDate DATETIME = ''
	,@EffectiveToDate DATETIME = ''
	,@RequiresCouponCode BIT = 1
	,@CouponCode VARCHAR(100) = ''
	,@LimitationTimes INT = 0
	,@RequestingUserId 	INT = 0
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurDate DATETIME = GETUTCDATE();
	DECLARE @Tmp_Discount TABLE (Id INT);
	
	IF (
		(@ActionType <> 'ADD')
		AND NOT EXISTS (SELECT 1 FROM [dbo].[Discount] WHERE [DiscountId] = @DiscountId)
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
			INSERT INTO [dbo].[Discount]
			(
				[DiscountName]
				,[OrganizationId]
				,[DiscountTypeId]
				,[UsePercentage]
				,[DiscountPercentage]
				,[DiscountAmount]
				,[MaximumDiscountAmount]
				,[EffectiveDate]
				,[EffectiveToDate]
				,[RequiresCouponCode]
				,[CouponCode]
				,[LimitationTimes]
				,[CreatedBy]
				,[CreatedDate]
			)
			OUTPUT inserted.DiscountId INTO @Tmp_Discount
			VALUES
			(
				@DiscountName
				,@OrganizationId
				,@DiscountTypeId
				,@UsePercentage
				,@DiscountPercentage
				,@DiscountAmount
				,@MaximumDiscountAmount
				,@EffectiveDate
				,@EffectiveToDate
				,@RequiresCouponCode
				,@CouponCode
				,@LimitationTimes
				,@RequestingUserId
				,@CurDate
			);
			
			SELECT @ReturnPrimaryID = Id FROM @Tmp_Discount
			SET @MsgType='OK'
			SET @MsgText='Data added successfully.'
		END
		ELSE IF (@ActionType = 'UPDATE')
		BEGIN
			UPDATE [dbo].[Discount]
			SET
				[DiscountName] = CASE WHEN ISNULL(@DiscountName,'') = '' THEN [DiscountName] ELSE @DiscountName END
				,[OrganizationId] = @OrganizationId 
				,[DiscountTypeId] =  @DiscountTypeId 
				,[UsePercentage] =  @UsePercentage
				,[DiscountPercentage] =  @DiscountPercentage 
				,[DiscountAmount] = @DiscountAmount 
				,[MaximumDiscountAmount] =  @MaximumDiscountAmount 
				,[EffectiveDate] =  @EffectiveDate 
				,[EffectiveToDate] =  @EffectiveToDate 
				,[RequiresCouponCode] =  @RequiresCouponCode 
				,[CouponCode] = @CouponCode 
				,[LimitationTimes] =  @LimitationTimes 
			WHERE DiscountId = @DiscountId


			SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@DiscountId)
			SET @MsgType='OK'
			SET @MsgText='Data edited successfully.'
		END
	END
	ELSE
	BEGIN
	
		DELETE FROM [dbo].[Discount]
		WHERE DiscountId = @DiscountId;
		
		SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@DiscountId)
		SET @MsgType='OK'
		SET @MsgText='Data deleted successfully.'
	END
END
