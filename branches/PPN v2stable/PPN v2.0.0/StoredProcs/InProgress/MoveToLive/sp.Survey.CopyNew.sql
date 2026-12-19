
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		Deepshikha Khadgi
-- Create date: 16th May, 2016
-- Description: Copy Survey for orgnization
-- =============================================
/*
Exec  [dbo].[sp.Survey.CopyNew]
@OrganizationId = 2,
@SurveyId = 2

*/

ALTER PROCEDURE [dbo].[sp.Survey.CopyNew]
@OrganizationId int,
@SurveyId int,
@MsgType VARCHAR(10) = NULL OUTPUT
		,@MsgText VARCHAR(100) = NULL OUTPUT
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	Declare @SurveyId_New int
	DECLARE @CurrentDate DATETIME = GETUTCDATE()

	IF NOT EXISTS (SELECT 1  From Survey where SurveyId = @SurveyId AND DeletedDate IS NULL)
		BEGIN
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Survey does not exists.'
			
			
			RETURN;
		END

	Insert Into Survey
	(
		SurveyName, 
		SurveyDescription, 
		OrganizationId, 
		CreatedDate, 
		SurveyCode, 
		IsActive
	)
	Select 
		SurveyName,
		SurveyDescription,
		@OrganizationId,
		@CurrentDate,
		SurveyCode,
		IsActive
	 From Survey where SurveyId = @SurveyId
 
	SELECT @SurveyId_New = Scope_Identity();


	--SurveyQuestion
	Insert Into SurveyQuestion
	(
		SurveyId,
		Question,
		QuestionTypeId,
		QuestionNumber,
		CreatedDate,
		PageNumber
	)
	Select 
		@SurveyId_New,
		Question, 
		QuestionTypeId,
		QuestionNumber,
		@CurrentDate,
		PageNumber
	From SurveyQuestion Where SurveyId = @SurveyId


	--QuestionOption
	Insert into QuestionOption
	(
		QuestionId,
		OptionText,
		DisplayOrder,
		CanWrite,
		CreatedDate,
		HasBodyParts
	)
	Select 
		sqn.QuestionId, 
		qo.OptionText, 
		qo.DisplayOrder,
		qo.CanWrite,
		@CurrentDate,
		qo.HasBodyParts 
	From QuestionOption qo
	INNER JOIN SurveyQuestion sq on qo.QuestionId = sq.QuestionId 
	LEFT JOIN SurveyQuestion sqn on sq.question = sqn.Question 
			and sq.QuestionNumber = sqn.QuestionNumber 
			and sq.QuestionTypeId = sqn.QuestionTypeId 
			and sqn.SurveyId = @SurveyId_New
	Where sq.SurveyId = @SurveyId

	IF (ISNULL(@MsgType,'') <> 'ERROR')
		BEGIN
			SET @MsgType = 'OK'
			SET @MsgText = 'Record Copied Successfully.'

			
		END


END
GO
