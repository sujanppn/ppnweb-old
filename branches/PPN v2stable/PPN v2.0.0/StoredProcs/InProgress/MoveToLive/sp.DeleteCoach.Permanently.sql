

/*
Created by:      Manoj Kumar Shrestha
Created Date:    2-Aug-2017
Desc:           to delete data from User table (only for Player edition)
Test:
DECLARE @MsgType varchar(60), @MsgText varchar(100)
EXEC [dbo].[sp.DeleteCoach.Permanently]
@UserId = 60
,@MsgType = @MsgType OUTPUT
,@MsgText = @MsgText OUTPUT
select @MsgType, @MsgText

*/

/*
Updated By:
Change Log Date: 
Desc: 

*/


ALTER PROCEDURE [dbo].[sp.DeleteCoach.Permanently]
(
	@UserId		INT = 0
	,@MsgType		VARCHAR(20) = NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) 
AS
BEGIN

	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	IF NOT EXISTS (SELECT 1 FROM UserInfo UI 
					INNER JOIN EditionCategory E
						ON E.EditionCategoryId = UI.EditionCategoryId
					WHERE
						UI.UserId = @UserId
						AND E.ShortName = 'CO')
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'User edition is not a Coach'
		RETURN;
	END;
	
	--BEGIN TRANSACTION PlayerDelete;
	
	BEGIN TRY 
		delete from dbo.UserDoc where userid=@USERID
		
		delete from UserUnavailableNote where userid=@USERID
		delete from dbo.InviteesAttendance where userid=@USERID
		delete from NoticeReceiver where userid=@USERID

		DELETE  EC
		FROM EventCoach EC
		INNER JOIN
			OrganizationCoach OC
			ON OC.CoachId =EC.CoachId
		WHERE
			userid=@USERID;
			
		DELETE  EC
		FROM SeasonTeamCoach EC
		INNER JOIN
			OrganizationCoach OC
			ON OC.CoachId =EC.CoachId
		WHERE
			userid=@USERID;
			
		DELETE  CT
		FROM OrgCoachTitle CT
		INNER JOIN
			OrganizationCoach OC
			ON OC.CoachId =CT.CoachId
		WHERE
			userid=@USERID;
			
		delete from EventSubscribe where userid=@USERID
		
		delete from Organizationcoach where userid=@USERID
		delete from AuthRefreshToken where userid=@USERID
		delete from OrgUserStatus where userid=@USERID
		delete from userprofile where userid=@USERID
		delete from EventEmailInvitation where userid=@USERID
		
		
		delete from FamilyInfo where userid=@USERID
		delete from OrgInvitation where UpdatedBy=@USERID
		delete from dbo.Address where userid=@USERID
		delete from dbo.QueuedEmail where CreatedBy=@USERID
		delete from dbo.EventMeta where OwnerUserID=@USERID
		delete from dbo.OrgGroupMember where userid=@USERID




		
		delete from UserAgent where userid=@USERID
		delete from dbo.EventUnSubscribe where userid=@USERID
		delete from dbo.EmailUnsubscribed where userid=@USERID

		delete from  dbo.UserSurveyAnsBodyparts where  UserSurveyAnsId in ( 
			select UserSurveyAnsId from dbo.UserSurveyAns where  UserSurveyId in ( select UserSurveyId from dbo.UserSurvey where userid=@USERID))
		
		delete from dbo.PBTemplate where CreatedBy =@USERID
		delete from dbo.PBTemplateActivityGroup where CreatedBy =@USERID
		delete from dbo.PBTemplateAgeGroup where CreatedBy =@USERID
		delete from OrgMembershipRegistration where userid=@USERID
		
		

		delete from dbo.MobileDevice where userid=@USERID
		delete from userinfo where userid=@USERID
		
	END TRY
	BEGIN CATCH
		--ROLLBACK TRANSACTION PlayerDelete;
		SET @MsgType = 'ERROR'
		SET @MsgText = Error_Message();
		RETURN;
	END CATCH
	--COMMIT TRANSACTION PlayerDelete;
	return;
	
	Err:
	BEGIN
		SET @MsgType = 'Error1'
		--ROLLBACK TRANSACTION PlayerDelete;
		RETURN;
	END
	
	
END;