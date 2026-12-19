/*
Created by:      Vivek Shrestha
Created Date:    2/5/2016
Desc:            Update Data to [dbo].[OrgPlayerContractStatus] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[sp.OrgPlayerContractStatus.Update]
@ActionType  = 'ADD'
,@OrgPlayerContractStatusId = 0
,@OrganizationId = 2
,@RequestingUserId = 3
,@UserId = 3
,@ContractStatusId = 8
,@EffectiveDate = '2016-02-04'
,@EffectiveToDate = '2016-03-06'
,@ContractSignedDate = NULL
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

ALTER PROCEDURE [dbo].[sp.OrgPlayerContractStatus.Update]
(
	@ActionType VARCHAR(10)
	,@OrgPlayerContractStatusId INT = 0
	,@OrganizationId INT = 0
	,@UserId INT
	,@ContractStatusId INT = 0
	,@EffectiveDate DATETIME = ''
	,@EffectiveToDate DATETIME = ''
	,@ContractSignedDate DATETIME = ''
	,@RequestingUserId INT
	,@Note varchar(2048)=''
	,@ContractPrice money=0
	,@PaidAmount money=null
	,@OrgContractTypeId int
	,@RenewalDate DATETIME = ''	
	,@IsMonthlyPayment bit =0
	,@IsMembershipContract BIT = 0
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN

IF (
	(@ActionType <> 'ADD')
	AND NOT EXISTS (SELECT 1 FROM [dbo].[OrgPlayerContractStatus] WHERE [OrgPlayerContractStatusId] = @OrgPlayerContractStatusId)
)
BEGIN
	SET @ReturnPrimaryID = ''
	SET @MsgType='ERROR'
	SET @MsgText='Record does not exist.'
	RETURN;
END
DECLARE @CurrentDate DATETIME = GetutcDate()
IF (@ActionType <> 'DELETE')
	BEGIN
		IF (@ActionType = 'ADD')
			BEGIN
				BEGIN TRY
					BEGIN TRANSACTION Contract_Insert
				
					Update OrgPlayerContractStatus Set IsHistory = 1 
					Where 
						OrgContractTypeId = @OrgContractTypeId 
						AND OrganizationId = @OrganizationId
						AND UserId = @UserId
						AND OrgPlayerContractStatusId <> @OrgPlayerContractStatusId
						AND ISNULL(IsHistory, 0) = 0
					
					INSERT INTO [dbo].[OrgPlayerContractStatus]
					(
						[OrganizationId]
						,[UserId]
						,[ContractStatusId]
						,[EffectiveDate]
						,[EffectiveToDate]
						,[ContractSignedDate]
						,[CreatedBy]
						,[CreatedDate]
						,[Note]
						,[ContractPrice]
						,[OrgContractTypeId]
						,[RenewalDate]
						,[IsMonthlyPayment]
						,[PaidAmount]
						,[IsMembershipContract]
				
					)
					VALUES
					(
						@OrganizationId
						,@UserId
						,@ContractStatusId
						,@EffectiveDate
						,@EffectiveToDate
						,@ContractSignedDate
						,@RequestingUserId
						,@CurrentDate
						,@Note
						,@ContractPrice
						,@OrgContractTypeId
						,@RenewalDate
						,@IsMonthlyPayment
						,@PaidAmount
						,@IsMembershipContract
					)

					COMMIT TRANSACTION Contract_Insert

					SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@@IDENTITY)
					SET @MsgType='OK'
					SET @MsgText='Data added successfully.'
				END TRY
				BEGIN CATCH
					ROLLBACK TRANSACTION Contract_Insert
					SET @ReturnPrimaryID = 0
					SET @MsgType='ERROR'
					SET @MsgText='An error occurred while saving.'
				END CATCH
			END
		ELSE IF (@ActionType = 'UPDATE')
			BEGIN
				BEGIN TRY
					BEGIN TRANSACTION Contract_Update
				
					Update OrgPlayerContractStatus Set IsHistory = 1 
					Where 
						OrgContractTypeId = @OrgContractTypeId 
						AND OrganizationId = @OrganizationId
						AND OrgPlayerContractStatusId <> @OrgPlayerContractStatusId
						AND UserId = @UserId
						AND ISNULL(IsHistory, 0) = 0

					UPDATE [dbo].[OrgPlayerContractStatus]
					SET
						[OrganizationId] = CASE WHEN ISNULL(@OrganizationId,0) = 0 THEN [OrganizationId] ELSE @OrganizationId END
						,[UserId] = CASE WHEN ISNULL(@UserId,0) = 0 THEN [UserId] ELSE @UserId END
						,[ContractStatusId] = CASE WHEN ISNULL(@ContractStatusId,0) = 0 THEN [ContractStatusId] ELSE @ContractStatusId END
						,[EffectiveDate] = CASE WHEN ISNULL(@EffectiveDate,'') = '' THEN [EffectiveDate] ELSE @EffectiveDate END
						,[EffectiveToDate] = CASE WHEN ISNULL(@EffectiveToDate,'') = '' THEN [EffectiveToDate] ELSE @EffectiveToDate END
						,[RenewalDate] = CASE WHEN ISNULL(@RenewalDate,'') = '' THEN [RenewalDate] ELSE @RenewalDate END
						,[ContractSignedDate] = CASE WHEN ISNULL(@ContractSignedDate,'') = '' THEN [ContractSignedDate] ELSE @ContractSignedDate END
						,[Note] = @Note
						,[ContractPrice] = @ContractPrice
						,[PaidAmount] = @PaidAmount
						,[OrgContractTypeId] = @OrgContractTypeId
						,[IsMonthlyPayment] = @IsMonthlyPayment
						,[IsMembershipContract] = @IsMembershipContract
						,[UpdatedBy] = CASE WHEN ISNULL(@RequestingUserId,0) = 0 THEN [UpdatedBy] ELSE @RequestingUserId END
						,[UpdatedDate] = @CurrentDate
					WHERE OrgPlayerContractStatusId = @OrgPlayerContractStatusId

					SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@OrgPlayerContractStatusId)
					SET @MsgType='OK'
					SET @MsgText='Data edited successfully.'
					COMMIT TRANSACTION Contract_Update
				END TRY
				BEGIN CATCH
					ROLLBACK TRANSACTION Contract_Update
					SET @ReturnPrimaryID = 0
					SET @MsgType='ERROR'
					SET @MsgText='An error occurred while saving.'
				END CATCH
			END
	END
ELSE
	BEGIN
		BEGIN TRY
			IF EXISTS(SELECT 1 FROM [OrgPlayerContractStatus] WHERE OrgPlayerContractStatusId = @OrgPlayerContractStatusId AND DeletedDate IS NULL )
			BEGIN
				BEGIN TRANSACTION DelContract
				UPDATE [dbo].[OrgPlayerContractDoc]
				SET 
					[DeletedOnUtc] = @CurrentDate
					,[DeletedBy] = @RequestingUserId
				WHERE OrgPlayerContractStatusId = @OrgPlayerContractStatusId

				UPDATE [dbo].[OrgPlayerContractStatus]
				SET 
					[DeletedDate] = @CurrentDate
					,[DeletedBy] = @RequestingUserId
				WHERE OrgPlayerContractStatusId = @OrgPlayerContractStatusId

				COMMIT TRANSACTION DelContract
				SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@OrgPlayerContractStatusId)
				SET @MsgType='OK'
				SET @MsgText='Data deleted successfully.'
			END
			ELSE
			BEGIN
				SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@OrgPlayerContractStatusId)
				SET @MsgType='ERROR'
				SET @MsgText='Data could not be found.'
			END
		END TRY
		BEGIN CATCH
			ROLLBACK TRANSACTION DelContract
			SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@OrgPlayerContractStatusId)
			SET @MsgType='ERROR'
			SET @MsgText='Data could not be deleted.'
		END CATCH
	END
END
