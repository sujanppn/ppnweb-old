
/*
Created by:      Sunil
Created Date:    2/8/2016
Desc:            Update Data to [dbo].[OrgContractType] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[sp.OrgContractType.Update]
@ActionType  = 'UPDATE'
,@ContractTypeId = 0
,@OrgId = 0
,@ContractName = ''
,@Cost = 0.0
,@IsActive = 1
,@RequestingUserId =3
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

ALTER PROCEDURE [dbo].[sp.OrgContractType.Update]
(
	@ActionType VARCHAR(10)
	,@ContractTypeId INT = 0
	,@OrgId INT = 0
	,@ContractName VARCHAR(512) = ''
	,@Cost MONEY = 0.0
	,@IsActive BIT = 1
	,@RequestingUserId INT
	,@ContractFile VARCHAR(512)=''
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN

IF (
	(@ActionType <> 'ADD')
	AND NOT EXISTS (SELECT 1 FROM [dbo].[OrgContractType] WHERE [ContractTypeId] = @ContractTypeId)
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
				INSERT INTO [dbo].[OrgContractType]
				(
					
					[OrgId]
					,[ContractName]
					,[Cost]
					,[IsActive]
					,[CreatedBy]
					,[CreatedOnUtc]
					,[ContractFile]					
				)
				VALUES
				(
					@OrgId
					,@ContractName
					,@Cost
					,@IsActive
					,@RequestingUserId
					,GETUTCDATE()
					,@ContractFile
					
				)

				SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@@IDENTITY)
				SET @MsgType='OK'
				SET @MsgText='Data added successfully.'
			END
		ELSE IF (@ActionType = 'UPDATE')
			BEGIN
				UPDATE [dbo].[OrgContractType]
				SET
					[OrgId] = CASE WHEN ISNULL(@OrgId,0) = 0 THEN [OrgId] ELSE @OrgId END
					,[ContractName] = CASE WHEN ISNULL(@ContractName,'') = '' THEN [ContractName] ELSE @ContractName END
					,[Cost] = CASE WHEN ISNULL(@Cost,0.0) = 0.0 THEN [Cost] ELSE @Cost END
					,[IsActive] = CASE WHEN ISNULL(@IsActive,1) = 1 THEN [IsActive] ELSE @IsActive END						
					,[ContractFile] = CASE WHEN ISNULL(@ContractFile,'') = '' THEN [ContractFile] ELSE @ContractFile END								
					,[UpdatedOnUtc] = GETUTCDATE()
					,[UpdatedBy] = @RequestingUserId
				WHERE ContractTypeId = @ContractTypeId


				SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@ContractTypeId)
				SET @MsgType='OK'
				SET @MsgText='Data edited successfully.'
			END
	END
ELSE
	BEGIN
		UPDATE [dbo].[OrgContractType]
		SET 
			[IsActive] = 0
			,[DeletedOnUtc] =  GETUTCDATE()
			,[DeletedBy] = @RequestingUserId
		WHERE ContractTypeId = @ContractTypeId
		SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@ContractTypeId)
		SET @MsgType='OK'
		SET @MsgText='Data deleted successfully.'
	END
END
