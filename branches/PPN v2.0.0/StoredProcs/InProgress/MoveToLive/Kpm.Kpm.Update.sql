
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

ALTER PROCEDURE [dbo].[Kpm.Kpm.Update]
(
	@ActionType VARCHAR(10)
	,@KpmId INT = 0
	,@KpmName VARCHAR(60) = ''
	,@OwnerOrganizationId INT = 0
	,@UserId		INT = 0
	,@SportsId INT = 0
	,@KpmTypeId INT = 0
	,@KpmSubTypeId INT = 0
	,@KpmOf INT = 0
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
	DECLARE @IsParent BIT = 0
	
	-- check requesting User is parent of given user or not
	EXEC [dbo].[sp.IsParent.check]
	 @UserId  = @UserId
	,@RequestingUserId = @RequestingUserId
	,@IsParent = @IsParent OUTPUT
	
	IF @SportsId = 0
		SET @SportsId = NULL;
	IF @OwnerOrganizationId  = 0
		SET @OwnerOrganizationId  = NULL;
		
	IF @OwnerOrganizationId IS NULL AND @RequestingUserId <> @UserId AND @IsParent <> 1
	BEGIN
		SET @ReturnPrimaryID = ''
		SET @MsgType='ERROR'
		SET @MsgText='You don''t have permission to perform this action.'
		RETURN;
	END;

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
		IF ISNULL(@OwnerOrganizationId,0) = 0
		BEGIN
			SELECT @OwnerOrganizationId = P.OrganizationId
			FROM
				PBActivity P
			WHERE
				P.PBActivityId = @KpmOf
				AND @KpmTypeId IN (SELECT KpmTypeId FROM KpmType WHERE LookupName in ('exercise', 'drill'))
		END;
	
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
				VALUES
				(
					@KpmName
					,@OwnerOrganizationId
					,@UserId
					,@SportsId
					,@KpmTypeId
					,@KpmSubTypeId
					,@KpmOf
					,@IsActive
					,@RequestingUserId
					,@CurrentDate
				)

				SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@@IDENTITY)
				SET @MsgType='OK'
				SET @MsgText='Data added successfully.'
			END
		ELSE IF (@ActionType = 'UPDATE')
			BEGIN
				UPDATE [dbo].[Kpm]
				SET
					[KpmName] = CASE WHEN ISNULL(@KpmName,'') = '' THEN [KpmName] ELSE @KpmName END
					,[OwnerOrganizationId] = @OwnerOrganizationId
					,[OwnerUserId] = CASE WHEN ISNULL(@UserId,0) = 0 THEN [OwnerUserId] ELSE @UserId END
					,[SportsId] =  @SportsId 
					,[KpmTypeId] = CASE WHEN ISNULL(@KpmTypeId,0) = 0 THEN [KpmTypeId] ELSE @KpmTypeId END
					,[KpmSubTypeId] = @KpmSubTypeId
					,[KpmOf] = @KpmOf 
					,[IsActive] = @IsActive 
					,[UpdatedBy] = @RequestingUserId
					,[UpdatedDate] = @CurrentDate
				WHERE KpmId = @KpmId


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
