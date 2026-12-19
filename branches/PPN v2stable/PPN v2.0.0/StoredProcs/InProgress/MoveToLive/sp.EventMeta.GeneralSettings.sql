/*THIS PROCEDURE IS USED TO CHECK IF THE EVENT HAS PROGRAM TEMPLATE OR NOT
@Created By: Vivek Shrestha
Created Date: 1-8-2016
Test:

EXEC [dbo].[sp.EventMeta.GeneralSettings]
	@EventMetaId	= 3613
	,@RequestingUserId 	=  3

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.EventMeta.GeneralSettings]
(
	@TryoutId	INT = NULL
	,@EventMetaId INT = NULL
	,@RequestingUserId 	INT
)
AS

BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @ProgramTemplateId INT
	IF @EventMetaId IS NULL
	BEGIN
		SELECT @EventMetaId = EventMetaId FROM Tryouts WHERE TryoutId = @TryoutId AND DeletedDate IS NULL
	END
	-- FIND OUT PROGRAM TEMPLATE HAS VALUE OR NOT
	IF @EventMetaId IS NOT NULL
	BEGIN
		SELECT CASE WHEN EM.ProgramTemplateId IS NULL THEN CAST(0 AS BIT) ELSE CAST(1 AS BIT) END AS HasTemplate,
			ISNULL (EM.CheckAttendance,0) AS CheckAttendance
		FROM 
			[dbo].[EventMeta] EM WITH (NOLOCK)
		WHERE 
			EM.EventMetaId = @EventMetaId
			AND EM.DeletedDate IS NULL
	END
END;
