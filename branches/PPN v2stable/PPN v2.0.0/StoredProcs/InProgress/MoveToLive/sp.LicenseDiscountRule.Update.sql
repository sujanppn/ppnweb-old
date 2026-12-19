
/*
Created by:      Raj siwal
Created Date:    7/8/2016
Desc:            Update Data to [dbo].[LicenseDiscountRule] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[sp.LicenseDiscountRule.Update]
@ActionType  = 'DELETE'
,@LicenseDiscountRuleId = 2
,@LicenseTypeId = 6
,@LicenseSubTypeId = 1
,@NoOfPlayerFrom = 2
,@NoOfPlayerTo = 3
,@NoOfTeamFrom =2
,@NoOfTeamTo =1
,@DiscountPercent = 10
,@DiscountAmount = 1500
,@IsActive = 1
,@CreatedDate = NULL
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

ALTER PROCEDURE [dbo].[sp.LicenseDiscountRule.Update]
(
	@ActionType VARCHAR(10)
	,@LicenseDiscountRuleId INT = 0
	,@LicenseTypeId INT = NULL
	,@LicenseSubTypeId INT = NULL
	,@NoOfPlayerFrom INT = NULL
	,@NoOfPlayerTo INT = NULL
	,@NoOfTeamFrom INT = NULL
	,@NoOfTeamTo INT = NULL
	,@DiscountPercent NUMERIC = NULL
	,@DiscountAmount MONEY = NULL
	,@IsActive BIT = 1
	,@CreatedDate DATETIME = NULL
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN

IF (
	(@ActionType <> 'ADD')
	AND NOT EXISTS (SELECT 1 FROM [dbo].[LicenseDiscountRule] WHERE [LicenseDiscountRuleId] = @LicenseDiscountRuleId)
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
				INSERT INTO [dbo].[LicenseDiscountRule]
				(
					
					[LicenseTypeId]
					,[LicenseSubTypeId]
					,[NoOfPlayerFrom]
					,[NoOfPlayerTo]
					,[NoOfTeamFrom]
					,[NoOfTeamTo]
					,[DiscountPercent]
					,[DiscountAmount]
					,[IsActive]
					,[CreatedDate]
				)
				VALUES
				(
					
					@LicenseTypeId
					,@LicenseSubTypeId
					,@NoOfPlayerFrom
					,@NoOfPlayerTo
					,@NoOfTeamFrom
					,@NoOfTeamTo
					,@DiscountPercent
					,@DiscountAmount
					,@IsActive
					,@CreatedDate
				)

				SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@@IDENTITY)
				SET @MsgType='OK'
				SET @MsgText='Data added successfully.'
			END
		ELSE IF (@ActionType = 'UPDATE')
			BEGIN
				UPDATE [dbo].[LicenseDiscountRule]
				SET
					 [LicenseTypeId] = CASE WHEN ISNULL(@LicenseTypeId,0) = 0 THEN [LicenseTypeId] ELSE @LicenseTypeId END
					,[LicenseSubTypeId] = CASE WHEN ISNULL(@LicenseSubTypeId,0) = 0 THEN [LicenseSubTypeId] ELSE @LicenseSubTypeId END
					,[NoOfPlayerFrom] = CASE WHEN ISNULL(@NoOfPlayerFrom,0) = 0 THEN [NoOfPlayerFrom] ELSE @NoOfPlayerFrom END
					,[NoOfPlayerTo] = CASE WHEN ISNULL(@NoOfPlayerTo,0) = 0 THEN [NoOfPlayerTo] ELSE @NoOfPlayerTo END
					,[NoOfTeamFrom] = CASE WHEN ISNULL(@NoOfTeamFrom,0) = 0 THEN [NoOfTeamFrom] ELSE @NoOfTeamFrom END
					,[NoOfTeamTo] = CASE WHEN ISNULL(@NoOfTeamTo,0) = 0 THEN [NoOfTeamTo] ELSE @NoOfTeamTo END
					,[DiscountPercent] = CASE WHEN ISNULL(@DiscountPercent,0) = 0 THEN [DiscountPercent] ELSE @DiscountPercent END
					,[DiscountAmount] = CASE WHEN ISNULL(@DiscountAmount,0.0) = 0.0 THEN [DiscountAmount] ELSE @DiscountAmount END
					,[IsActive] = CASE WHEN ISNULL(@IsActive,1) = 1 THEN [IsActive] ELSE @IsActive END
				WHERE LicenseDiscountRuleId = @LicenseDiscountRuleId


				SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@LicenseDiscountRuleId)
				SET @MsgType='OK'
				SET @MsgText='Data edited successfully.'
			END
	END
ELSE
	BEGIN
		UPDATE [dbo].[LicenseDiscountRule]
		SET 
			[IsActive] = 0
			--,[DeletedDate] = @DeletedDate
		WHERE LicenseDiscountRuleId = @LicenseDiscountRuleId
		SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@LicenseDiscountRuleId)
		SET @MsgType='OK'
		SET @MsgText='Data deleted successfully.'
	END
END
