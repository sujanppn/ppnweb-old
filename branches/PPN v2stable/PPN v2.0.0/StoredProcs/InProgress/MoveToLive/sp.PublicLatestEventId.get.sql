/*THIS Procedure is used to GET LATEST event ID for User who registered from public link
@Created By: Manoj Kumar Shrestha
Created Date: 09-JUL-2015
Test:
	DECLARE @EventId BIGINT
	
	EXEC [dbo].[sp.PublicLatestEventId.get]
	@UserEmail =	'dallas@gmail.com'
	,@EventId = @EventId OUTPUT
	
	SELECT @EventId EventId

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.PublicLatestEventId.get]
(
	@UserEmail 	VARCHAR(300)
	,@EventId 	BIGINT OUTPUT
)
AS
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @CurrentDate DATETIME = GETUTCDATE();
	DECLARE @UserId INT;
	
	SET @EventId = (SELECT TOP 1 EM.EventMetaId
					FROM 
						[dbo].[EventEmailInvitation] EI WITH (NOLOCK)
						JOIN
						EventMeta EM ON EI.EventMetaId = EM.EventMetaId
					WHERE 
						EI.InviteeEmail = @UserEmail
						AND EI.InviteeStatus = 'A'
						AND EM.EndDate > @CurrentDate - 7 -- Event should not be past event (more than 1 week earlier). If past event, don't include it
						AND EI.DeletedDate IS NULL
						AND EM.DeletedDate IS NULL
					ORDER BY EventEmailInvitationId DESC)
					
	SET @EventId = ISNULL(@EventId,0);
					
	--======== SELECTING UserId 
	
	SELECT @UserId = UserId 
	FROM
		[dbo].[UserInfo] WITH (NOLOCK)
	WHERE 
		UserEmail = @UserEmail
		AND DeletedDate IS NULL;
	
	
	IF ISNULL(@UserId,0) <> 0 AND ISNULL(@EventId,0)<> 0
	BEGIN
		IF NOT EXISTS (SELECT 1 FROM [dbo].[EventSubscribe] WITH (NOLOCK)
						WHERE UserId = @UserId
						AND EventMetaId = @EventId
						AND DeletedDate IS NULL) 
		BEGIN
			INSERT INTO [dbo].[EventSubscribe]
			(UserId, EventMetaId, CreatedDate)
			Values 
			(@UserId, @EventId, @CurrentDate);
			
		END;				
	END;
	
					

	

END;
