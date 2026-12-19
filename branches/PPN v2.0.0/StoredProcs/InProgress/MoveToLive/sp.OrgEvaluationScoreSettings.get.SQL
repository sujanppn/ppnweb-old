
/*THIS PROCEDURE IS USED TO Get Evaluation Score Settings
@Created By: Manoj Kumar Shrestha
Created Date: 09-Jul-2015
Test: 
	EXEC [dbo].[sp.OrgEvaluationScoreSettings.get] 
		@OrganizationId  = 2
		,@RequestingUserId = 3


*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.OrgEvaluationScoreSettings.get]
(
	@OrganizationId	 INT
	,@RequestingUserId		INT
)
AS
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	IF ISNULL(@OrganizationId,0) <> 0 
	BEGIN
		SELECT EvaluationScoreSettingsId,BestScore,WorstScore, UseColorCode
		FROM
			[dbo].[EvaluationScoreSettings]
		WHERE
			OrganizationId = @OrganizationId
			AND DeletedDate IS NULL;
			
		SELECT EvaluationScoreColorId, EvaluationScoreSettingsId, EvaluationPoint, EvaluationColor,EvaluationDescription
		FROM 
			[dbo].[EvaluationScoreColor]
		WHERE
			EvaluationScoreSettingsId = (SELECT EvaluationScoreSettingsId FROM [dbo].[EvaluationScoreSettings]
											WHERE OrganizationId = @OrganizationId AND DeletedDate IS NULL)
		AND DeletedDate IS NULL
		ORDER BY EvaluationPoint;
	END;
	ELSE
	BEGIN
		SELECT 0 AS EvaluationScoreSettingsId ,  1 AS EvaluationPoint, 8	AS EvaluationColor	, null AS EvaluationDescription
	END;
END;

