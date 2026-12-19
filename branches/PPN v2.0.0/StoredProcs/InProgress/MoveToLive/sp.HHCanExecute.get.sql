
/* This procedure is used to know can User Enter the data for HH or Not
Created by:      Manoj Kumar Shrestha
Created Date:    06-Mar-2019

Test:

declare @CanExecute BIT
EXEC [dbo].[sp.HHCanExecute.get]
@EventMetaId = 5000
,@RequestingUserId = 335
,@CanExecute = @CanExecute OUTPUT

SELECT @CanExecute AS CanExecute

*/

/*
Updated By:
Change Log Date: 
Desc: 

*/

ALTER PROCEDURE [dbo].[sp.HHCanExecute.get]
(
	@EventMetaId	BIGINT
	,@RequestingUserId	INT	
	,@CanExecute BIT = NULL OUTPUT
)
AS
BEGIN

	DECLARE @OrganizationId INT,  @UserId INT, @RecurrenceRule VARCHAR(MAX), @ProgramTypeName VARCHAR(60);
	DECLARE @HasAccess BIT, @HasReadAccess BIT, @IsSignUpRequired BIT, @PlayercanExecute BIT
	DECLARE @Signuped INT = 0,@Accepted INT = 0,@EventTypeId INT
		,@EditionCategoryType VARCHAR(20) ;
		
	SET @CanExecute = 0;
		
	IF NOT EXISTS (SELECT 1 FROM EventMeta E
				INNER JOIN
					EventType ET
					ON ET.EventTypeId = E.EventTypeId
				WHERE
					E.EventMetaId = @EventMetaId
					AND  ET.LookupName = 'hitterhandicap')
	BEGIN
		RETURN;
	END;
	
	SELECT @OrganizationId = E.OwnerOrganizationId, @UserId = E.OwnerUserId, @IsSignUpRequired = E.IsSignUpRequired
		,@RecurrenceRule = E.RecurrenceRule, @PlayercanExecute = E.PlayercanExecute
		,@EventTypeId = E.EventTypeId 
	FROM 
		[dbo].[EventMeta] E WITH (NOLOCK)
	WHERE
		E.EventMetaId = @EventMetaId
		AND E.DeletedDate IS NULL
		
	-- find out requesting user is coach or player
	SELECT @EditionCategoryType = EC.ShortName
	FROM	
		UserInfo UI WITH (NOLOCK)
	INNER JOIN
		EditionCategory EC WITH (NOLOCK)
		ON EC.EditionCategoryId = UI.EditionCategoryId
	WHERE 
		UI.UserId = @RequestingUserId
		
	IF @EditionCategoryType = 'CO'
	BEGIN
		SET @PlayercanExecute = 0 ;
	END;
		
	-- IF signup is not required
	IF @IsSignupRequired = 0
	BEGIN
		IF @PlayercanExecute = 1 
		BEGIN
			SET @CanExecute = 1
			RETURN;
		END;
	END;
	ELSE -- if signup is required
	BEGIN
		-- Player Case for Signup Required 'Yes'
		-- check if player is signuped for event or not
		SELECT 
			@Signuped = 1
		FROM 
			[dbo].[InviteesAttendance] IA WITH (NOLOCK)
		WHERE
			IA.EventMetaId = @EventMetaId
			AND IA.UserId = @RequestingUserId
			AND IA.IsSignUped = 1
			AND IA.DeletedDate IS NULL;
		
			
		-- If invitees had signuped and Player Execute flag is on
		IF @PlayercanExecute = 1 AND @Signuped = 1 
		BEGIN
			SET @CanExecute = 1
			RETURN;
		END;
		
	END;
	
	
	
	
	-- checking for the access for the event Edit
	EXEC [dbo].[sp.EventMeta.CheckPermission]
	@EventMetaId = @EventMetaId
	,@UserID = @RequestingUserID
	,@OwnerOrganizationId = @OrganizationId
	,@HasPermission  = @HasAccess OUTPUT
	,@HasReadPermission = @HasReadAccess OUTPUT
	
	
	IF @HasAccess = 1
	BEGIN
		SET @CanExecute = 1
		RETURN;
	END
		

END;