/*THIS PROCEDURE IS USED TO GET THE TRYOUTID OF PLAYER IN AN EVENT
@Created By: Vivek Shrestha
Created Date: 2-DEC-2015
Test: 
	Declare @TryoutId INT = 0
	EXEC [dbo].[sp.EventMeta.GetTryoutId]
	@EventMetaId = 2135
	,@UserId =318
	,@RequestingUserId = 3
	,@TryoutId = @TryoutId OUTPUT
	Select @TryoutId
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.EventMeta.GetTryoutId]
(
	@EventMetaId INT
	,@UserId INT
	,@RequestingUserId INT
	,@TryoutId INT = NULL OUTPUT
)
AS
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @CurrentDate DATETIME = GETUTCDATE();

	-- check program type
	IF EXISTS (SELECT 1 FROM [dbo].[EventMeta] E WITH (NOLOCK)
				INNER JOIN [dbo].[EventType] ET WITH (NOLOCK)
				ON E.EventTypeId = ET.EventTypeId
				WHERE 
					ET.LookUpName = 'program' 
					AND E.DeletedDate IS NULL)
	BEGIN
		-- CHECK user signuped or not
		if EXISTS (SELECT 1 FROM [dbo].[InviteesAttendance] WITH (NOLOCK)
					WHERE
						EventMetaId = @EventMetaId
						AND UserId = @UserId
						AND DeletedDate IS NULL)
		BEGIN
			-- INSERT INTO TRYOUTS TABLE
			IF NOT EXISTS(SELECT 1 FROM Tryouts WHERE EventMetaId = @EventMetaId AND UserId = @UserId AND DeletedDate IS NULL)
			BEGIN
				INSERT INTO Tryouts (EventMetaId, UserId, TryoutNumber, InviteStatus, CreateDate, CreatedBy , IsInWaitingList)
				SELECT @eventMetaId, @userId,[dbo].[Fn.GenerateTryoutNumber]( 0, @EventMetaId),'J', @CurrentDate, @userId, 0
			END
			ELSE
			BEGIN
				UPDATE Tryouts
				SET
					InviteStatus = 'J'
					, IsInWaitingList = 0
					, TryoutNumber = (CASE WHEN ISNULL(TryoutNumber,0) = 0 THEN [dbo].[Fn.GenerateTryoutNumber]( 0, @EventMetaId) ELSE TryoutNumber END)
					, UpdatedDate = @CurrentDate
					, UpdatedBy	= @UserId
				WHERE
					EventMetaId = @EventMetaId
					AND UserId = @UserId
					AND DeletedDate IS NULL;
			END;
		END;
	END;


	Select @TryoutId = TryoutId from Tryouts WHERE EventMetaId = @EventMetaId AND UserId = @UserId AND DeletedDate IS NULL
END;

