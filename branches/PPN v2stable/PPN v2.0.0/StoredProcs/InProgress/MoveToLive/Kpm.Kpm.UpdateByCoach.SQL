
/*
Created by:      Manoj Kumar Shrestha
Created Date:    01-Dec-2017
Desc:            Update Data to [dbo].[Kpm] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[Kpm.Kpm.UpdateByCoach]
@ActionType  = 'UPDATE'
,@KpmId = 0
,@KpmName = ''
,@OwnerOrganizationId = 0
,@SportsId = 0
,@KpmTypeId = 0
,@KpmSubTypeId = 0
,@KpmOf = 0
,@KpmInvitees = '<KpmInviteesArray> <KpmInvitees> 
						<InviteeType>T</InviteeType>
						<InviteeCode>123</InviteeCode>
					</KpmInvitees> </KpmInviteesArray>'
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

ALTER PROCEDURE [dbo].[Kpm.Kpm.UpdateByCoach]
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
	
	
	SELECT 
		doc.col.value('InviteeType[1]', 'char(1)') InviteeType
		,doc.col.value('InviteeCode[1]', 'int') InviteeCode 
	INTO #Tmp_KpmInvitees
	FROM @KpmInvitees.nodes('/KpmInviteesArray/KpmInvitees') doc(col)
	
	-- ADD/UPDATE CASE
	IF (@ActionType <> 'DELETE')
	BEGIN
		IF (@ActionType = 'ADD')
		BEGIN
			INSERT INTO [dbo].[Kpm]
			(
				[KpmName]
				,[OwnerOrganizationId]
				,[OwnerUserId]
				,[SportsId]
				,[KpmTypeId]
				,[KpmSubTypeId]
				,[KpmOf]
				,[IsActive]
				,[CreatedBy]
				,[CreatedDate]
			)
			OUTPUT inserted.KpmId KpmId INTO @KpmIdOutput
			VALUES
			(
				@KpmName
				,@OwnerOrganizationId
				,@RequestingUserId
				,@SportsId
				,@KpmTypeId
				,@KpmSubTypeId
				,@KpmOf
				,@IsActive
				,@RequestingUserId
				,@CurrentDate
			)

			SET @ReturnPrimaryID = (SELECT Id FROM @KpmIdOutput)
			
			INSERT INTO dbo.KpmDtl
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
					,[OwnerOrganizationId] = @OwnerOrganizationId
					,[OwnerUserId] = CASE WHEN ISNULL(@RequestingUserId,0) = 0 THEN [OwnerUserId] ELSE @RequestingUserId END
					,[SportsId] =  @SportsId 
					,[KpmTypeId] = CASE WHEN ISNULL(@KpmTypeId,0) = 0 THEN [KpmTypeId] ELSE @KpmTypeId END
					,[KpmSubTypeId] = @KpmSubTypeId
					,[KpmOf] = @KpmOf 
					,[IsActive] = @IsActive 
					,[UpdatedBy] = @RequestingUserId
					,[UpdatedDate] = @CurrentDate
				WHERE KpmId = @KpmId
				
				-- New Invitees are inserted
				INSERT INTO dbo.KpmDtl
				(KpmId, InviteeType, InviteeCode)
				SELECT @KpmId, T.InviteeType, T.InviteeCode
				FROM
					#Tmp_KpmInvitees T
				LEFT JOIN
					KpmDtl KD
					ON T.InviteeType = KD.InviteeType
					AND T.InviteeCode = KD.InviteeType
					AND KD.KpmId = @KpmId
				WHERE
					KD.KpmDtlId IS NULL;
				
				-- invitees not in list are deleted
				DELETE
					KD
				FROM
					KpmDtl KD
				LEFT JOIN
					#Tmp_KpmInvitees T
					ON T.InviteeType = KD.InviteeType
					AND T.InviteeCode = KD.InviteeType
				WHERE
					KD.KpmId = @KpmId
					AND T.InviteeType IS NULL
					
					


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
