/*
Created by:      Vivek Shrestha
Created Date:    1-Mar-2016
Desc:            Add or update Contract document of player 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[sp.OrgPlayerContractDoc.Update]
@ActionType  = 'UPDATE'
,@OrgPlayerContractDocId = 0
,@OrgPlayerContractStatusId = 0
,@ContractFile = ''
,@Notes = ''
,@@RequestingUserId = 0
,@IsSent = 1
,@ContractDocCode = ''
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

ALTER PROCEDURE [dbo].[sp.OrgPlayerContractDoc.Update]
(
	@ActionType VARCHAR(10)
	,@OrgPlayerContractDocId INT = 0
	,@OrgPlayerContractStatusId INT = 0
	,@ContractFile VARCHAR(512) = ''
	,@Notes VARCHAR(2048) = ''
	,@SignedNotes VARCHAR(2048) = ''
	,@RequestingUserId INT = 0
	,@ContractDocCode UNIQUEIDENTIFIER = ''
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	Declare @CurrentDate DATETIME = GETUTCDATE()
	IF (
		(@ActionType <> 'ADD')
		AND NOT EXISTS (SELECT 1 FROM [dbo].[OrgPlayerContractDoc] WHERE [OrgPlayerContractStatusId] = @OrgPlayerContractStatusId)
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
					INSERT INTO [dbo].[OrgPlayerContractDoc]
					(
						[OrgPlayerContractStatusId]
						,[ContractFile]
						,[Notes]
						,[SignedNotes]
						,[CreatedBy]
						,[CreatedOnUtc]
						,[ContractDocCode]
					)
					VALUES
					(
						@OrgPlayerContractStatusId
						,@ContractFile
						,@Notes
						,@SignedNotes
						,@RequestingUserId
						,@CurrentDate
						,@ContractDocCode
					)

					SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@@IDENTITY)
					SET @MsgType='OK'
					SET @MsgText='Data added successfully.'
				END
			ELSE IF (@ActionType = 'UPDATE')
				BEGIN
					SELECT TOP 1 @OrgPlayerContractDocId = OrgPlayerContractDocId FROM OrgPlayerContractDoc WHERE OrgPlayerContractStatusId = @OrgPlayerContractStatusId ORDER BY CreatedOnUtc DESC
					UPDATE [dbo].[OrgPlayerContractDoc]
					SET
						[SignedContractFile] = CASE WHEN ISNULL(@ContractFile,'') = '' THEN [SignedContractFile] ELSE @ContractFile END
						,[Notes] = CASE WHEN @Notes IS NULL THEN [Notes] ELSE @Notes END
						,[SignedNotes] = CASE WHEN @SignedNotes IS NULL THEN [SignedNotes] ELSE @SignedNotes END
						,[SignedOn] = CASE WHEN ISNULL(@CurrentDate,'') = '' THEN [SignedOn] ELSE @CurrentDate END
						,[UpdatedBy] = @RequestingUserId
						,[UpdateOnUtc] = CASE WHEN ISNULL(@CurrentDate,'') = '' THEN [UpdateOnUtc] ELSE @CurrentDate END
						,[SignedContractDocCode] = CASE WHEN @ContractDocCode IS NULL THEN [SignedContractDocCode] ELSE @ContractDocCode END
					WHERE OrgPlayerContractDocId = @OrgPlayerContractDocId

					SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@OrgPlayerContractDocId)
					SET @MsgType='OK'
					SET @MsgText='Data edited successfully.'
				END
		END
	ELSE
		BEGIN
			UPDATE [dbo].[OrgPlayerContractDoc]
			SET 
				[DeletedBy] = @RequestingUserId
				,[DeletedOnUtc] = @CurrentDate
			WHERE OrgPlayerContractDocId = @OrgPlayerContractDocId
			SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@OrgPlayerContractDocId)
			SET @MsgType='OK'
			SET @MsgText='Data deleted successfully.'
		END
END