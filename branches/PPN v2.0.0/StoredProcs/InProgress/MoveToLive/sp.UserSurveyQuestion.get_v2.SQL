
/* THIS PROCEDURE IS USED TO INSERT UserSurvey (USER IS GOING TO TAKE SURVEY)
@Created By: Manoj Kumar Shrestha
Created Date: 01-Apr-2016

Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)

Exec  [dbo].[sp.UserSurveyQuestion.get_V2]
	@SurveyId	 = 1 
	,@EventMetaId  = 2651
	,@RequestingUserId = 335
	,@MsgType = @MsgType OUTPUT
	,@MsgText = @MsgText OUTPUT
	
SELECT @MsgType, @MsgText
	

*/
/*	
@Updated By : 
Updated Date : 
Changed Remarks : 
*/
ALTER PROCEDURE [dbo].[sp.UserSurveyQuestion.get_V2]
(
	@EventMetaId 	BIGINT
	,@SurveyId		INT
	,@RequestingUserId	INT
	,@MsgType		VARCHAR(10) =	NULL OUTPUT
	,@MsgText		VARCHAR(200) =	NULL OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurrentDate DATETIME = GETUTCDATE();
	DECLARE @SurveyQuestionAnsJson VARCHAR(MAX), @OwnerUserId INT, @OwnerOrganizationId INT;
	

	IF ISNULL(@EventMetaId,0) = 0 OR ISNULL(@SurveyId,0) = 0 OR ISNULL(@RequestingUserId,0) = 0
	BEGIN
		SET @MsgType = 'ERROR';
		SET @MsgText = 'Not eligible to take a survey';
		RETURN(1);
	END;
	
	-- if user already submitted the survey 
	/*IF EXISTS (SELECT 1 FROM [dbo].[UserSurvey] WITH (NOLOCK)
					WHERE 
						UserId = @RequestingUserId
						AND SurveyId = @SurveyId
						AND EventMetaId = @EventMetaId
						AND IsSubmitted = 1
						AND DeletedDate IS NULL)
	BEGIN
		SET @MsgType = 'ERROR';
		SET @MsgText = 'Survey submitted';
		RETURN(1)	
	END;*/
	
	-- get the answer of survey questions
	EXEC [dbo].[sp.UserSurveyAns.get_v2]
	@UserSurveyId		 = 0
	,@SurveyId		 = @SurveyId
	,@UserId		 = @RequestingUserId
	,@EventMetaId 	 = @EventMetaId 
	,@RequestingUserId  = @RequestingUserId
	,@SurveyQuestionAnsJson = @SurveyQuestionAnsJson OUTPUT
	
	
	-- for first time clicking on the link
	IF NOT EXISTS (SELECT 1 FROM [dbo].[UserSurvey] WITH (NOLOCK)
					WHERE 
						UserId = @RequestingUserId
						AND SurveyId = @SurveyId
						AND EventMetaId = @EventMetaId
						AND DeletedDate IS NULL)
	BEGIN	
	-- insert for player only
		IF EXISTS (SELECT 1 FROM UserInfo UI WITH (NOLOCK)
					INNER JOIN
						EditionCategory E WITH (NOLOCK)
						ON E.EditionCategoryId = UI.EditionCategoryId
					WHERE
						UI.UserId = @RequestingUserId
						AND ShortName = 'PL'
						AND UI.DeletedDate IS NULL)
		BEGIN
			INSERT INTO [dbo].[UserSurvey]
			(UserId, SurveyId, EventMetaId, IsSubmitted, CreatedBy, CreatedDate)
			Values
			(@RequestingUserId, @SurveyId, @EventMetaId, 0, @RequestingUserId, @CurrentDate);
		END;
	END;
	
	
	/*EXEC [dbo].[sp.SurveyQuestion.get]
	@SurveyId = @SurveyId
	,@RequestingUserId = @RequestingUserId
	,@SurveyQuestionJson = @SurveyQuestionJson OUTPUT*/

	
	IF EXISTS (SELECT 1 FROM UserInfo UI WITH (NOLOCK)
				INNER JOIN
					EditionCategory E WITH (NOLOCK)
					ON E.EditionCategoryId = UI.EditionCategoryId
				WHERE
					UI.UserId = @RequestingUserId
					AND ShortName = 'PL'
					AND UI.DeletedDate IS NULL)
	BEGIN
		--== primary key of user survey
		SELECT  UserSurveyId AS UserSurveyId, @SurveyQuestionAnsJson AS SurveyQuestionJson
		FROM
			[dbo].[UserSurvey] WITH (NOLOCK)
		WHERE 
			UserId = @RequestingUserId
			AND SurveyId = @SurveyId
			AND EventMetaId = @EventMetaId
			AND DeletedDate IS NULL;	
	END;
	ELSE -- FOR COACH
	BEGIN
		SELECT @OwnerUserId = OwnerUserId, @OwnerOrganizationId = OwnerOrganizationId
		FROM EventMeta WITH (NOLOCK)
		WHERE EventMetaId = @EventMetaId;
		
		--===ONLY OWNER AND Org Admin is allowed to see the survey question
		IF @RequestingUserId = @OwnerUserId
		OR EXISTS (SELECT 1 FROM [dbo].[OrganizationUserRoles] WITH (NOLOCK)
					WHERE OrganizationId = @OwnerOrganizationId
					AND UserId = @RequestingUserId
					AND UserRoleId IN (SELECT UserRoleId FROM [dbo].[UserRole] WITH (NOLOCK)
										WHERE CategoryType = 'ORGANIZATION'
										AND ShortName IN ('OA','RC')
										AND DeletedDate IS NULL)
					AND DeletedDate IS NULL)
		BEGIN
			SELECT 0 AS UserSurveyId, @SurveyQuestionAnsJson AS SurveyQuestionJson;
		END;
	END;
		
	SET @MsgType = 'OK'
	SET @MsgText = 'Transaction Successfully completed'
	
END;
	