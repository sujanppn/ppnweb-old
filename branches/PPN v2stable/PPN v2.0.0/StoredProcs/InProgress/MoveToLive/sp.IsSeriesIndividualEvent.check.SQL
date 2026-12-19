
/* Check requesting user is parent of not
@Created By: Manoj Kumar Shrestha
Created Date: 11-Dec-2017
Test: 

DECLARE @IsSeriesIndividual BIT
EXEC [dbo].[sp.IsSeriesIndividualEvent.check]
	 @EventMetaId  = 335
	,@IsSeriesIndividual = @IsSeriesIndividual OUTPUT
	
SELECT @IsSeriesIndividual IsSeriesIndividual

*/

/*
Updated By: 	
Change Log Date: 
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.IsSeriesIndividualEvent.check]
(
	@EventMetaId				INT = NULL
	,@IsSeriesIndividual BIT = NULL OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	SET @IsSeriesIndividual = CAST(0 AS BIT);
	
	IF EXISTS (SELECT 1 FROM dbo.EventMeta
				WHERE
					ParentEventId = @EventMetaId
					AND DeletedDate IS NULL)
	OR EXISTS (SELECT 1 FROM dbo.EventMeta
				WHERE
					EventMetaId = @EventMetaId
					AND ParentEventId IS NOT NULL
					AND DeletedDate IS NULL)
	BEGIN
		SET @IsSeriesIndividual = CAST(1 AS BIT);
	END;

END;