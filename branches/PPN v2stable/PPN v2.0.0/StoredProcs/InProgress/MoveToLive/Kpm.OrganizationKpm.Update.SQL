--drop procedure [dbo].[Kpm.KpmCategory.Update]
/*
Created by:      Manoj Kumar Shrestha
Created Date:    24-Dec-2015
Desc:            Update Data to [dbo].[Kpm] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[Kpm.Kpm.Update]
@ActionType  = 'UPDATE'
,@KpmId = 0
,@KpmName = ''
,@OwnerOrganizationId = 0
,@SportsId = 0
,@KpmTypeId = 0
,@KpmSubTypeId = 0
,@KpmOf = 0
,@KpmInvitees XML = '<KpmInviteesArray><KpmInvitees><InviteeType> </InviteeType> <InviteeCode></InviteeCode></KpmInvitees></KpmInviteesArray> '
,@IsActive = 1
,@RequestingUserId = 374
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

ALTER PROCEDURE [dbo].[Kpm.OrganizationKpm.Update]
(
	@ActionType VARCHAR(10)
	,@KpmId INT = 0
	,@KpmName VARCHAR(60) = ''
	,@OwnerOrganizationId INT = 0
	,@SportsId INT = 0
	,@KpmTypeId INT = 0
	,@KpmSubTypeId INT = 0
	,@KpmOf INT = 0
	,@KpmInvitees XML
	,@IsActive BIT = 1
	,@RequestingUserId INT = 0
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurrentDate DATETIME = GETUTCDATE();
	DECLARE @KpmIdOutput TABLE (Id INT);
	
	IF @SportsId = 0
		SET @SportsId = NULL;
	IF @OwnerOrganizationId  = 0
		SET @OwnerOrganizationId  = NULL;
	
	-- SELECTING commission in tabular form
	SELECT DISTINCT
		T.C.value('InviteeType[1]', 'CHAR(1)') InviteeType
		,T.C.value('InviteeCode[1]', 'INT') InviteeCode 
	INTO 
		#Tmp_KpmInvitees
	FROM @KpmInvitees.nodes('/KpmInviteesArray/KpmInvitees') T(C);	 

	-- UPDATE/DELETE CASE
	IF (
		(@ActionType <> 'ADD')
		AND NOT EXISTS (SELECT 1 FROM [dbo].[Kpm] WHERE [KpmId] = @KpmId)
	)
	BEGIN
		SET @ReturnPrimaryID = ''
		SET @MsgType='ERROR'
		SET @MsgText='Record does not exist.'
		RETURN;
	END
	
	-- ADD/UPDATE CASE
	IF (@ActionType <> 'DELETE')
	BEGIN
		IF (@ActionType = 'ADD')
		BEGIN
			INSERT INTO [dbo].[Kpm]
			(
				[KpmName]
				,[OwnerOrganizationId]
				,[SportsId]
				,[KpmTypeId]
				,[KpmSubTypeId]
				,[KpmOf]
				,[IsActive]
				,[CreatedBy]
				,[CreatedDate]
			)
			OUTPUT inserted.KpmId INTO @KpmIdOutPut
			VALUES
			(
				@KpmName
				,@OwnerOrganizationId
				,@SportsId
				,@KpmTypeId
				,@KpmSubTypeId
				,@KpmOf
				,@IsActive
				,@RequestingUserId
				,@CurrentDate
			)

			SET @ReturnPrimaryID = (SELECT Id FROM @KpmIdOutPut);
			
			INSERT INTO KpmDtl
			(KpmId, InviteeType, InviteeCode)
			SELECT @ReturnPrimaryID, InviteeType, InviteeCode
			FROM
				#Tmp_KpmInvitees;
			
			SET @MsgType='OK'
			SET @MsgText='Data added successfully.'
		END
		ELSE IF (@ActionType = 'UPDATE')
			BEGIN
				UPDATE [dbo].[Kpm]
				SET
					[KpmName] = CASE WHEN ISNULL(@KpmName,'') = '' THEN [KpmName] ELSE @KpmName END
					,[SportsId] =  @SportsId 
					,[KpmTypeId] = CASE WHEN ISNULL(@KpmTypeId,0) = 0 THEN [KpmTypeId] ELSE @KpmTypeId END
					,[KpmSubTypeId] = @KpmSubTypeId
					,[KpmOf] = @KpmOf 
					,[IsActive] = @IsActive 
					,[UpdatedBy] = @RequestingUserId
					,[UpdatedDate] = @CurrentDate
				WHERE KpmId = @KpmId
				
				INSERT INTO dbo.KpmDtl (KpmId, InviteeType, InviteeCode)
				SELECT @KpmId, T.InviteeType, T.InviteeCode
				FROM
					#Tmp_KpmInvitees T
				LEFT JOIN
					dbo.KpmDtl K
					ON k.InviteeType = T.InviteeType
					AND K.InviteeCode = T.InviteeCode
					AND K.KpmId = @KpmId
				WHERE
					K.KpmDtlId IS NULL;
					
				DELETE K
				FROM
					dbo.KpmDtl K
				LEFT JOIN 
					#Tmp_KpmInvitees T
					ON k.InviteeType = T.InviteeType
					AND K.InviteeCode = T.InviteeCode
				WHERE
					K.KpmId = @KpmId
					AND T.InviteeType IS NULL;
					


				SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@KpmId)
				SET @MsgType='OK'
				SET @MsgText='Data edited successfully.'
			END
	END
ELSE
	BEGIN
	
		UPDATE [dbo].[Kpm]
		SET 
			DeletedBy = @RequestingUserId
			,[DeletedDate] = @CurrentDate
		WHERE KpmId = @KpmId
		SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@KpmId)
		SET @MsgType='OK'
		SET @MsgText='Data deleted successfully.'
	END
END
