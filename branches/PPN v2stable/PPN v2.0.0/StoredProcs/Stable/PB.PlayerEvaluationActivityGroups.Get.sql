
/*THIS PROCEDURE IS USED GET THE PLAYER Activity List and associate marks
@Created By: Vivek Shrestha
Created Date: 4-Nov-2015
Test:

DECLARE @EvaluationOutput VARCHAR(MAX)
EXEC [dbo].[PB.PlayerEvaluationActivityGroups.Get]
	@TryoutId = 1131
	,@RequestingUserId 	=  318
	,@EvaluationOutput = @EvaluationOutput OUTPUT
SELECT @EvaluationOutput EvaluationOut

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[PB.PlayerEvaluationActivityGroups.Get]
(
	@TryoutId	INT
	,@RequestingUserId 	INT
)
AS

BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	SELECT DISTINCT PAG.ActivityGroupId AS Id
	FROM
		[dbo].[Tryouts] T WITH (NOLOCK)
	INNER JOIN
		[dbo].[EventMeta] EM WITH(NOLOCK) ON T.EventMetaId = EM.EventMetaId
	INNER JOIN 
		[dbo].[PBTemplate] PT WITH(NOLOCK) ON PT.PBTemplateId = EM.ProgramTemplateId
	INNER JOIN
		[dbo].[PBTemplateActivityGroup] PAG WITH (NOLOCK)
		ON PAG.PBTemplateId = PT.PBTemplateId
	WHERE 
		T.TryoutId = @TryoutId
		AND EM.DeletedDate Is NULL
		AND EM.DeletedDate IS NULL
		AND PT.DeletedDate IS NULL
		AND PAG.DeletedDate IS NULL
END;
