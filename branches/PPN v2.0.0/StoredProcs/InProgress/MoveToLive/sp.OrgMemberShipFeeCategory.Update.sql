/*
Created by:      Manoj Kumar Shrestha
Created Date:    28-Feb-2017
Desc:            Update Data to [dbo].[OrgMembershipFeeCategory] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[sp.OrgMemberShipFeeCategory.Update]
@ActionType  = 'DELETE'
,@OrgMembershipFeeCategoryId = 240
,@OrganizationId = 0
,@FeeCategory = ''
,@ShortName = ''
,@RequestingUserId = 3
,@IsActive = 1
,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
,@MsgType =	@MsgType OUTPUT
,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText, @ReturnPrimaryID 

*/

/*
Updated By: MANOJ Kumar Shrestha
Change Log Date:27-Nov-2018
Desc: HasFixedBillingDate BIT ,MonthDayToBill SMALLINT field is added on OrgMembershipFeeCategory table
*/

ALTER PROCEDURE [dbo].[sp.OrgMemberShipFeeCategory.Update]
(
	@ActionType VARCHAR(10)
	,@OrgMembershipFeeCategoryId INT = 0
	,@OrganizationId INT = 0
	,@FeeCategory VARCHAR(300) = ''
	,@ShortName VARCHAR(100) = ''
	,@MonthlyFeeAmount NUMERIC(12,2) = 0
	,@YearlyFeeAmount NUMERIC(12,2) = 0
	,@MonthlyBaseAmount	NUMERIC(12,2) = 0
	,@YearlyBaseAmount	NUMERIC(12,2) = 0
	,@TCandCCPaidByPlayer BIT = 0
	,@RequestingUserId INT = 0
	,@HasFixedBillingDay BIT = 0
	,@MonthDayToBill SMALLINT = NULL
	,@IsActive BIT = 1
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN

	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @CurDate DATE = GETUTCDATE() ;
	DECLARE @FeeCategoryOUTPUT TABLE (Id INT);
	SET @ReturnPrimaryID = ''
	SET @MsgType= 'OK'
	SET @MsgText = 'OK'

	IF (
		(@ActionType <> 'ADD')
		AND NOT EXISTS (SELECT 1 FROM [dbo].[OrgMembershipFeeCategory] WHERE [OrgMembershipFeeCategoryId] = @OrgMembershipFeeCategoryId)
	)
	BEGIN
		SET @ReturnPrimaryID = ''
		SET @MsgType='ERROR'
		SET @MsgText='Record does not exist.'
		RETURN;
	END;
	
	IF (@ActionType <> 'DELETE')
	BEGIN
		--======
		IF @HasFixedBillingDay =1 
		BEGIN
			IF @MonthDayToBill < 1 OR @MonthDayToBill > 31
			BEGIN
				SET @ReturnPrimaryID = ''
				SET @MsgType='ERROR'
				SET @MsgText='Day of Month must be between 1 to 31.'
				RETURN;
			END;
		END;
		ELSE
		BEGIN
			SET @MonthDayToBill = NULL;
		END;
		
		IF (@ActionType = 'ADD')
		BEGIN
			INSERT INTO [dbo].[OrgMembershipFeeCategory]
			(
				[OrganizationId]
				,[FeeCategory]
				,[ShortName]
				,MonthlyFeeAmount
				,YearlyFeeAmount
				,MonthlyBaseAmount
				,YearlyBaseAmount
				,TCandCCPaidByPlayer
				,[CreatedBy]
				,[CreatedDate]
				,[IsActive]
				,HasFixedBillingDay
				,MonthDayToBill
			)
			OUTPUT inserted.OrgMembershipFeeCategoryId INTO @FeeCategoryOUTPUT
			VALUES
			(
				@OrganizationId
				,@FeeCategory
				,@ShortName
				,@MonthlyFeeAmount
				,@YearlyFeeAmount
				,@MonthlyBaseAmount
				,@YearlyBaseAmount
				,@TCandCCPaidByPlayer
				,@RequestingUserId
				,@CurDate
				,@IsActive
				,@HasFixedBillingDay
				,@MonthDayToBill
			)
			
			-- assigning newly inserted activityId into PBActivityId
			SELECT @ReturnPrimaryID = Id FROM @FeeCategoryOUTPUT;
			
			SET @MsgType='OK'
			SET @MsgText='Data added successfully.'
		END;
		ELSE IF (@ActionType = 'UPDATE')
		BEGIN
			UPDATE [dbo].[OrgMembershipFeeCategory]
			SET
				[OrganizationId] = CASE WHEN ISNULL(@OrganizationId,0) = 0 THEN [OrganizationId] ELSE @OrganizationId END
				,[FeeCategory] = CASE WHEN ISNULL(@FeeCategory,'') = '' THEN [FeeCategory] ELSE @FeeCategory END
				,[ShortName] = CASE WHEN ISNULL(@ShortName,'') = '' THEN [ShortName] ELSE @ShortName END
				,MonthlyFeeAmount = @MonthlyFeeAmount
				,YearlyFeeAmount = @YearlyFeeAmount
				,MonthlyBaseAmount = @MonthlyBaseAmount
				,YearlyBaseAmount = @YearlyBaseAmount
				,TCandCCPaidByPlayer = @TCandCCPaidByPlayer
				,[IsActive] = @IsActive 
				,HasFixedBillingDay = @HasFixedBillingDay
				,MonthDayToBill = @MonthDayToBill
				,[UpdatedBy] = @RequestingUserId
				,[UpdatedDate] = @CurDate
			WHERE OrgMembershipFeeCategoryId = @OrgMembershipFeeCategoryId


			SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@OrgMembershipFeeCategoryId)
			SET @MsgType='OK'
			SET @MsgText='Data edited successfully.'
		END;
	END;
	ELSE
	BEGIN
		IF NOT EXISTS (SELECT 1 FROM OrgMembershipRegistration WITH (NOLOCK)
						WHERE OrgMembershipFeeCategoryId = @OrgMembershipFeeCategoryId)
		BEGIN
			BEGIN TRY							
				DELETE FROM [dbo].[OrgMembershipFeeCategory]
				WHERE 
					OrgMembershipFeeCategoryId = @OrgMembershipFeeCategoryId;
			END TRY
			BEGIN CATCH
				SET @ReturnPrimaryID = ''
				SET @MsgType='ERROR'
				SET @MsgText='Unable to delete.'
				RETURN;
			END CATCH
				
			SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@OrgMembershipFeeCategoryId)
			SET @MsgType='OK'
			SET @MsgText='Data deleted successfully.'
		END;
		ELSE
		BEGIN
			SET @ReturnPrimaryID = ''
			SET @MsgType='ERROR'
			SET @MsgText='MembershipFeeCategory may be used by some other Membership Registration. Not allowed to delete.'
		END;
		
		
	END
END;
