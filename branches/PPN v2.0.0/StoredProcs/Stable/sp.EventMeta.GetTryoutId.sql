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

	Select @TryoutId = TryoutId from Tryouts WHERE EventMetaId = @EventMetaId AND UserId = @UserId AND DeletedDate IS NULL
END;

