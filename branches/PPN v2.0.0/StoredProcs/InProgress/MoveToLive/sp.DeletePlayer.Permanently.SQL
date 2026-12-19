

/*
Created by:      Manoj Kumar Shrestha
Created Date:    2-Aug-2017
Desc:           to delete data from User table (only for Player edition)
Test:
DECLARE @MsgType varchar(60), @MsgText varchar(100)
EXEC [dbo].[sp.DeletePlayer.Permanently]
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


ALTER PROCEDURE [dbo].[sp.DeletePlayer.Permanently]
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
						AND E.ShortName = 'PL')
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'User edition is not a player'
		RETURN;
	END;
	
	BEGIN TRANSACTION PlayerDelete;
	
	BEGIN TRY 
		delete from dbo.UserDoc where userid=@USERID
		delete from dbo.PlayerDraft where userid=@USERID
		delete from PlayerDominantSide where userid=@USERID
		delete from UserUnavailableNote where userid=@USERID
		delete from dbo.InviteesAttendance where userid=@USERID
		delete from NoticeReceiver where userid=@USERID
		delete from EventSubscribe where userid=@USERID

		delete from LineUpCard where playerid in (select playerId from  orgplayer where userid=@USERID)
		delete from OrgSeasonTeamRosterPlayerPosition where playerid in (select playerId from  orgplayer where userid=@USERID)

		delete from dbo.GameLineUpCard where GameRosterPlayerId in
			(
			select GameRosterPlayerId from dbo.GameRosterPlayer where playerid in (select playerId from  orgplayer where userid=@USERID)
			)
			
		delete from dbo.GameRosterplayerPosition where GameRosterPlayerId in
			(
			select GameRosterPlayerId from dbo.GameRosterPlayer where playerid in (select playerId from  orgplayer where userid=@USERID)
			)
			
		delete from dbo.PlayerSeasonalEligibleTeam where playerid in (select playerId from  orgplayer where userid=@USERID)
		
		delete from dbo.GMBaseballPlayerStat where playerid in (select playerId from  orgplayer where userid=@USERID)
		
		delete from dbo.GameRosterPlayer where playerid in (select playerId from  orgplayer where userid=@USERID)
		
		delete from OrgSeasonTeamRoster where playerid in (select playerId from  orgplayer where userid=@USERID)
		
		delete from SeasonPlayer where playerid in (select playerId from  orgplayer where userid=@USERID)
		
		delete from orgplayer where userid=@USERID
		delete from AuthRefreshToken where userid=@USERID
		delete from OrgUserStatus where userid=@USERID
		delete from userprofile where userid=@USERID
		delete from EventEmailInvitation where userid=@USERID
		delete from PreviousPosition where CreatedBy=@USERID
		delete from PreviousTeam where userid=@USERID
		delete from dbo.PlayerActivityAccuracy where CreatedBy=@USERID
		
		delete from dbo.PlayerActivityMeasurement where TryoutId in (select TryoutId from Tryouts where userid=@USERID)
		delete from dbo.PlayerActivityGroupNote where TryoutId in (select TryoutId from Tryouts where userid=@USERID)
		delete from PlayerActivityAccuracy where TryoutId in (select TryoutId from Tryouts where userid=@USERID)
		delete from dbo.PlayerActivitySet where TryoutId in (select TryoutId from Tryouts where userid=@USERID)
		delete from dbo.TryoutPosition where TryoutContractId in (

		select TryoutContractId from TryoutContract where TryoutId in (select TryoutId from Tryouts where userid=@USERID)
		)
		delete from TryoutContract where TryoutId in (select TryoutId from Tryouts where userid=@USERID)
		delete from Tryouts where userid=@USERID
		delete from FamilyInfo where userid=@USERID
		delete from OrgInvitation where UpdatedBy=@USERID
		delete from AcademicInfo where userid=@USERID
		delete from dbo.Address where userid=@USERID
		delete from dbo.PlayerHitterType where userid=@USERID
		delete from dbo.PlayerPosition where userid=@USERID
		delete from dbo.QueuedEmail where CreatedBy=@USERID
		delete from dbo.EventMeta where OwnerUserID=@USERID
		delete from dbo.OrgGroupMember where userid=@USERID




		delete from dbo.OrgPlayerHitter where playerid in (select playerId from  orgplayer where userid=@USERID)
		delete from dbo.OrgPlayerPosition where playerid in (select playerId from  orgplayer where userid=@USERID)

		delete from dbo.OrgPlayerContractDoc where OrgPlayerContractStatusId in (
		select OrgPlayerContractStatusId from dbo.OrgPlayerContractStatus where userid=@USERID
		)
		delete from dbo.OrgPlayerContractStatus where userid=@USERID
		delete from OrgPlayer where userid=@USERID
		delete from dbo.PlayerCollegeChoice where userid=@USERID
		delete from UserAgent where userid=@USERID
		delete from dbo.EventUnSubscribe where userid=@USERID
		delete from dbo.EmailUnsubscribed where userid=@USERID

		delete from  dbo.UserSurveyAnsBodyparts where  UserSurveyAnsId in ( 
			select UserSurveyAnsId from dbo.UserSurveyAns where  UserSurveyId in ( select UserSurveyId from dbo.UserSurvey where userid=@USERID))
		
		IF EXISTS (SELECT 1 FROM OrgMembershipPaymentDtl OMP
					INNER JOIN OrgMembershipBill OMB
						ON OMB.OrgMembershipBillId = OMP.OrgMembershipBillId
					INNER JOIN OrgMembershipRegistration OMR
						ON OMR.OrgMembershipRegistrationId = OMB.OrgMembershipRegistrationId
					WHERE
						OMR.UserId = @UserId)
		BEGIN
			SET @MsgText = 'Membership payment is done. Not allowed to delete'; print 'man1'
			GOTO Err;
		END;
		
		IF EXISTS (SELECT 1 FROM OrgMembershipPayment OMP
					INNER JOIN OrgMembershipBill OMB
						ON OMB.OrgMembershipBillId = OMP.OrgMembershipBillId
					INNER JOIN OrgMembershipRegistration OMR
						ON OMR.OrgMembershipRegistrationId = OMB.OrgMembershipRegistrationId
					WHERE
						OMR.UserId = @UserId)
		BEGIN
			SET @MsgText = 'Membership payment is done. Not allowed to delete'; print 'man2'
			GOTO Err;
		END;
		
		delete from dbo.OrgMembershipBill where OrgMembershipRegistrationId in (
					select OrgMembershipRegistrationId from OrgMembershipRegistration where userid=@UserId 
					)

		delete from OrgMembershipRegistration where userid = @UserId

		delete from  dbo.UserSurveyAns where  UserSurveyId in ( select UserSurveyId from dbo.UserSurvey where userid=@USERID)
		delete from dbo.UserSurvey where userid=@USERID
		delete from dbo.PBTemplate where CreatedBy =@USERID
		delete from dbo.PBTemplateActivityGroup where CreatedBy =@USERID
		delete from dbo.PBTemplateAgeGroup where CreatedBy =@USERID
		delete from OrgMembershipRegistration where userid=@USERID

		delete from dbo.MobileDevice where userid=@USERID
		delete from userinfo where userid=@USERID
		
	END TRY
	BEGIN CATCH
		ROLLBACK TRANSACTION PlayerDelete;
		SET @MsgType = 'ERROR'
		SET @MsgText = Error_Message();
		RETURN;
	END CATCH
	COMMIT TRANSACTION PlayerDelete;
	return;
	
	Err:
	BEGIN
		SET @MsgType = 'Error1'
		ROLLBACK TRANSACTION PlayerDelete;
		RETURN;
	END
	
	
END;