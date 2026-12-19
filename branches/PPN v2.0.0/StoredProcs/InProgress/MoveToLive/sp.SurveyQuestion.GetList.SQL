/* This Procedure is used to get Survey list of organization
Created by:      Manoj Kumar Shrestha
Created Date:    29-Mar-2016
Desc:            To Get Data From [dbo].[Survey]
Test: 
	EXEC [dbo].[sp.SurveyQuestion.GetList]
	@SurveyId = 1
	,@OrganizationId = 10
	,@RequestionUserId = 0

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/


CREATE PROCEDURE [dbo].[sp.SurveyQuestion.GetList]
(
	@SurveyId		INT 
	,@OrganizationId INT
	,@RequestingUserId INT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	SELECT 
		S.SurveyId
		,S.SurveyCode
		,S.SurveyName
		,S.SurveyDescription
	FROM
		[dbo].[Survey] S WITH (NOLOCK)
	WHERE
		(S.SurveyId = @SurveyId OR ISNULL(@SurveyId,0) = 0)
		AND (S.OrganizationId = @OrganizationId Or ISNULL(@OrganizationId,0) = 0)
		AND S.DeletedDate IS NULL

END;