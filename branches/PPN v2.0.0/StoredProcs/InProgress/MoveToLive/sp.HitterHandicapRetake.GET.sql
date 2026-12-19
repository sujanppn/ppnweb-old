/*Hitter Handicap retake list
@Created By: Manoj Kumar Shrestha
Created Date: 23-Jan-2019
Test: 


EXEC [dbo].[sp.HitterHandicapRetake.GET]
	@EventMetaId		 = 1009
	, @RetakeDate  = '22-jan-2019'
	,@RequestingUserId = null

*/

/*
Updated By:
Change Log Date: 
Desc: 
*/
ALTER PROCEDURE [dbo].[sp.HitterHandicapRetake.GET]
(
	@EventMetaId			BIGINT = NULL
	,@RetakeDate			DATETIME = NULL
	,@RequestingUserId		INT = NULL
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	SELECT RetakeId, EventMetaId, RetakeNo, RetakeDate
	FROM
		HitterHandicapRetake
	WHERE
		EventMetaId = @EventMetaId;
		
END;
