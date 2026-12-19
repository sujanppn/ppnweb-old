
/*THIS PROCEDURE IS USED TO Get THE Locations according to EventMetaId
@Created By: Deepshikha Khadgi
Created Date: 23rd May, 2016
Test: 

	EXEC [dbo].[sp.Location.GetByEventMetaId]
		@EventMetaId = 3066
	,@RequestingUserId	= null



*/

/*
Updated By: 
Change Log Date:
Desc: 
*/


ALTER PROCEDURE [dbo].[sp.Location.GetByEventMetaId]
(
	@EventMetaId BIGINT
	,@RequestingUserId	INT = NULL
)
AS

BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	Declare @LocationId BIGINT
	
	Select @LocationId = LocationId
	FROM [dbo].[EventMetaLocation]
	WHERE EventMetaId = @EventMetaId
	AND DeletedDate is null

	Select @LocationId

	Select 
		*
	From [dbo].[Location] 
	where LocationId = @LocationId
		and DeletedDate is null
	

END;


