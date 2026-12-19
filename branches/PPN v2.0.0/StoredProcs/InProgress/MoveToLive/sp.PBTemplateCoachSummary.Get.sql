
/*
Created by:      Abin
Created Date:    3/15/2018
Desc:            Get Data from [dbo].[PlayerActivityGroupNote] 
Test: 

EXEC [dbo].[sp.PBTemplateCoachSummary.Get]
@TryoutId = 0,
@RequestingUserId = 3

*/


ALTER PROCEDURE [dbo].[sp.PBTemplateCoachSummary.Get]
(
	@TryoutId	INT = 0,
	@ActionPlan	VARCHAR(MAX) = '',
	@Summary	VARCHAR(MAX) = '',
	@RequestingUserId	INT = NULL,
	@MsgType	VARCHAR(10) =	NULL OUTPUT,
	@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	SELECT 
		TryoutId,  
		ActionPlan,
		Summary
	FROM 
		PlayerActivityGroupNote
	WHERE 
		TryoutId = @TryoutId
	
END;
