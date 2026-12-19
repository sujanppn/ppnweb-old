
/* This procedure is used to add Recruiting Email with attachement
Created by:      Manoj Kumar Shrestha
Created Date:   28-Oct-2016
Desc:            Update Data to [dbo].[RecruitingEmail] 
Test:
DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)
EXEC	[dbo].[Sp.RecruitingEmail.Update]
	@EmailSubject	= 'TEST'
	,@EmailText		= 'EMAIL CHECK'
	,@OrganizationId	= 2
	,@EmailAttachment	=  '<Members> 
								<Member> <MemberId> 110 </MemberId> <MemberType>G</MemberType>  
								</Member>				
							</Members>'
	,@ToCoachIds	= '19,22,24,25'
	,@RequestingUserId	= 3
	,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
	,@MsgType =	@MsgType OUTPUT
	,@MsgText =	@MsgText OUTPUT
	
SELECT @MsgType, @MsgText, @ReturnPrimaryID 

*/
/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[Sp.RecruitingEmail.Update]
(
	@EmailSubject		VARCHAR(200)
	,@EmailText			VARCHAR(MAX) = ''
	,@OrganizationId	INT 
	,@EmailAttachment	VARCHAR(MAX) = ''
	,@ToCoachIds			VARCHAR(MAX) =''
	,@RequestingUserId		INT = 0
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurDate DATETIME = GETUTCDATE();
	DECLARE @RecruitingEmailIdOUTPUT TABLE (Id INT);
	
	INSERT INTO RecruitingEmail
	(
		EmailSubject
		,EmailText
		,OrganizationId
		,SendBy
		,SendDate
		,EmailAttachment
		,ToCoachIds
	)
	OUTPUT Inserted.RecruitingEmailId INTO @RecruitingEmailIdOUTPUT
	VALUES
	(
		@EmailSubject
		,@EmailText
		,@OrganizationId
		,@RequestingUserId
		,@CurDate
		,@EmailAttachment
		,@ToCoachIds
	);
	
	-- assigning newly inserted activityId into PBActivityId
	SELECT @ReturnPrimaryID = Id FROM @RecruitingEmailIdOUTPUT;
	
	SET @MsgType='OK'
	SET @MsgText='Data added successfully.'
		
END;