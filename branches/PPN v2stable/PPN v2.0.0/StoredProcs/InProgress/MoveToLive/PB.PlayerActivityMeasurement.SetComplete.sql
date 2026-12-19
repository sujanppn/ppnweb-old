/*THIS PROCEDURE IS USED TO SET THE TRYOUT EVALUATION COMPLETE OF PLAYER IN AN EVENT
@Created By: Vivek Shrestha
Created Date: 9-DEC-2015
Test: 
	DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)
	EXEC [dbo].[PB.PlayerActivityMeasurement.SetComplete]
	@TryoutId = 1533
	,@RequestingUserId = 318
	,@MsgType =	@MsgType OUTPUT
	,@MsgText =	@MsgText OUTPUT
	SELECT @MsgType, @MsgText
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[PB.PlayerActivityMeasurement.SetComplete]
(
	@TryoutId			INT
	,@IsComplete		BIT
	,@UserId			INT
	,@RequestingUserId	INT
	,@CompletedDate		DATETIME = NULL OUTPUT
	,@MsgType			VARCHAR(10) =	NULL OUTPUT
	,@MsgText			VARCHAR(100) =	NULL OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	

	SET @MsgType='ERROR'
	SET @MsgText='An error occurred.'
	Set @CompletedDate = NULL

	DECLARE @EventMetaId INT, @IsParent BIT = 0;
	DECLARE @userOrganization INT
	DECLARE @HasAccess BIT = NULL
	DECLARE @programTemplateId INT
	DECLARE @programTypeCode VARCHAR(50) = ''
	DECLARE @completeFlag BIT = NULL
	DECLARE @eventOwnerId INT = NULL

	Select @EventMetaId = T.EventMetaId, @programTypeCode = ISNULL(EM.ProgramTypeCode,'')
			,@userOrganization = EM.OwnerOrganizationId, @programTemplateId = EM.ProgramTemplateId
			,@completeFlag = CASE WHEN T.CompletedDate IS NULL THEN CAST(0 AS BIT) ELSE CAST(1 AS BIT) END
			,@eventOwnerId = EM.OwnerUserID
			 from Tryouts T 
			JOIN 
		EventMeta EM 
		ON EM.EventMetaId = T.EventMetaId 
		where T.TryoutId = @TryoutId AND T.DeletedDate IS NULL AND EM.DeletedDate IS NULL
		
	-- check requesting User is parent of given user or not
	EXEC [dbo].[sp.IsParent.check]
	 @UserId  = @UserId
	,@RequestingUserId = @RequestingUserId
	,@IsParent = @IsParent OUTPUT

	EXEC [dbo].[sp.EventMeta.CheckPermission]
	@EventMetaId = @EventMetaId
	,@UserID = @RequestingUserId
	,@OwnerOrganizationId = @userOrganization
	,@HasPermission  = @HasAccess OUTPUT

	/*IF(@HasAccess != 1 OR @HasAccess IS NULL) -- GIVE ACCESS TO REQUESTING PLAYER'S OWN EVALUATION
	BEGIN
		-- for program other than tryout, to do incomplete the program, If user is event owner allow him other wise not
		-- but to do complete the program, user is allowed.
		IF (@programTypeCode NOT IN ('','TRYOUT'))
		BEGIN
			IF EXISTS (SELECT 1 FROM Tryouts 
						WHERE 
							TryoutId = @TryoutId 
							AND UserId = @UserId
							AND DeletedDate IS NULL)
			BEGIN
				-- ONLY ALLOW EVENT OWNER TO SET PROGRAM AS INCOMPLETE
				IF (@IsComplete = 0)
				BEGIN
					IF (@eventOwnerId = @UserId AND @UserId = @RequestingUserId) OR (@eventOwnerId = @UserId AND @IsParent = 1)
					BEGIN
						SET @HasAccess = 1
					END
					ELSE
					BEGIN
						SET @HasAccess = 0
					END
				END
				ELSE
				BEGIN
					Set @HasAccess = 1
				END
			END
		END
	END*/
	
	IF(@HasAccess != 1 OR @HasAccess IS NULL)
	BEGIN
		IF EXISTS (SELECT 1 FROM Tryouts 
					WHERE 
						TryoutId = @TryoutId 
						AND UserId = @UserId
						AND DeletedDate IS NULL)
		BEGIN
			IF @UserId = @RequestingUserId OR @IsParent = 1
			BEGIN
				SET @HasAccess = 1
			END;
		END;
	END;

	IF (@HasAccess = 1) 
	BEGIN
		Set @CompletedDate = CASE WHEN @IsComplete = 1 THEN GETUTCDATE() ELSE NULL END
		IF (@completeFlag = @IsComplete )
		BEGIN
			SET @MsgText = 'Already set as ' + CASE WHEN @IsComplete = 1 THEN 'complete.' ELSE 'incomplete.' END	
		END
		ELSE
		BEGIN
			Update Tryouts Set 
				IsComplete = @IsComplete
				,CompletedDate = @CompletedDate
				,UpdatedBy = @RequestingUserId
				,UpdatedDate = GETUTCDATE() 
				Where TryoutId = @TryoutId
			SET @MsgType = 'OK'
			SET @MsgText = 'Data updated successfully.'	
		END
	END
	ELSE
	BEGIN
		SET @MsgText = 'You do not have sufficient permission to do this action.'	
	END	
END;

