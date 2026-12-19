

/*THIS PROCEDURE IS USED TO DELETE THE TRYOUT PLAYER FROM EVENT (PROGRAM)
@Created By: Abin Karmacharya
Created Date: 20-JUL-2015
Test: 

EXEC [dbo].[sp.TryoutPlayer.Delete]
@TryoutId	= 7,
@RequestingUserId = 3,
@MsgType = @MsgType OUTPUT,
@MsgText = @MsgText OUTPUT

Select @MsgType, @MsgText

*/

/*
Updated By: Manoj Kumar Shrestha
Change Log Date: 17-Jul-2017
Desc: while deleting player from tryouts table delete the user also from inviteesAttendance
*/

ALTER PROCEDURE [dbo].[sp.TryoutPlayer.Delete]
(
	@TryoutId INT
	,@RequestingUserId INT
	,@MsgType VARCHAR(20) OUTPUT
	,@MsgText VARCHAR(300) OUTPUT
)
AS
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	Set @MsgType = 'ERROR'
	Set @MsgText = ''
	DECLARE @OwnerOrganizationId INT
	
	DECLARE 
		@EventMetaId INT,
		@TryoutUserId INT
		
	SELECT @EventMetaId = EventMetaId, @TryoutUserId = UserId FROM Tryouts WHERE TryoutId = @TryoutId AND DeletedDate IS NULL

	IF @EventMetaId IS NULL
	BEGIN
		Set @MsgText = 'Tryout or Event not found.'
		RETURN;
	END;
	
	-- CHECKING FOR Requesting User Permission
	-- SELECTING OWNER USER OF EVENT
	SELECT OwnerUserId AS UserId
	INTO #TmpUser
	FROM 
		[dbo].[EventMeta] WITH (NOLOCK)
	WHERE EventMetaId = @EventMetaId
	AND DeletedDate IS NULL;
	
	-- SELECTING ASSIGNED COACH OF EVENT
	INSERT INTO #TmpUser (UserId)
	SELECT OC.UserId
	FROM
		[dbo].[EventCoach] EC WITH (NOLOCK)
	INNER JOIN
		[dbo].[OrganizationCoach] OC WITH (NOLOCK)
		ON EC.CoachId = OC.CoachId
	WHERE 
		EC.EventMetaId = @EventMetaId
		AND EC.DeletedDate IS NULL
		AND OC.DeletedDate IS NULL;
		
	-- SELECTING OwnerOrganization
	SELECT @OwnerOrganizationId = OwnerOrganizationId
	FROM 
		[dbo].[EventMeta] WITH (NOLOCK)
	WHERE EventMetaId = @EventMetaId
	AND DeletedDate IS NULL;
		
	-- SELECTING ADMIN AND REGIONAL COACH OF THE EVENT CREATED ORGANIZATION
	IF @OwnerOrganizationId IS NOT NULL
	BEGIN
		INSERT INTO #TmpUser (UserId)
		SELECT OUR.UserId
		FROM 
			[dbo].[OrganizationUserRoles] OUR WITH (NOLOCK)
		INNER JOIN
			[dbo].[UserRole] UR WITH (NOLOCK)
			ON OUR.UserRoleId = UR.UserRoleId
		WHERE 
			OUR.OrganizationId = @OwnerOrganizationId
			AND UR.RoleName IN ('Org_Admin','Org_Executive')
			AND OUR.DeletedDate IS NULL
			AND UR.DeletedDate IS NULL;
	END;
		
	-- Requesting User Permission check END
	
	IF @RequestingUserId IN (SELECT UserId FROM #TmpUser)
	BEGIN
		DECLARE 
			@CurrentDate DATETIME = GETUTCDATE(),
			@TryoutContractId INT
		
		SELECT TOP 1 @TryoutContractId = TryoutContractId FROM TryoutContract WHERE TryoutId = @TryoutId

		Begin Transaction DeleteTryoutContract
		BEGIN TRY
			
			UPDATE TryoutPosition
			SET 
				DeletedBy =  @RequestingUserId,
				DeletedDate = @CurrentDate
			WHERE TryoutContractId = @TryoutContractId

			UPDATE EventSubscribe
			SET 
				DeletedDate = @CurrentDate
			WHERE 
				UserId = @TryoutUserId AND
				EventMetaId = @EventMetaId
			
			UPDATE TryoutContract 
			SET
				DeletedBy = @RequestingUserId,
				DeletedDate = @CurrentDate
			WHERE TryoutId = @TryoutId
			
			UPDATE InviteesAttendance
			SET
				DeletedBy = @RequestingUserId,
				DeletedDate = @CurrentDate
			WHERE EventMetaId = @EventMetaId
				AND UserId = @TryoutUserId;

			UPDATE Tryouts
			SET
				DeletedDate = @CurrentDate, 
				DeletedBy = @RequestingUserId 
			WHERE TryoutId = @TryoutId

			Commit Transaction DeleteTryoutContract

			Set @MsgType = 'OK'
			Set @MsgText = 'Data deleted successfully.'

		END TRY
		BEGIN CATCH
			Rollback Transaction DeleteTryoutContract
			Set @MsgType = 'ERROR'
			Set @MsgText = 'Data could not be deleted.'
		END CATCH
	END
	ELSE
	BEGIN
		Set @MsgText = 'You do not have sufficient permission for this action.'
		RETURN;
	END
END;

