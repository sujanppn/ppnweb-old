
/*  UPDATE XXX
@Created By: Prashant Chalise
Created Date: 3/2/2015

Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)
EXEC [dbo].[sp.OrgInvitation.UpdateUserInfo]
@InvitationGuid = 'b5875d50-279b-473b-94d1-e3112e784cbf'
,@InviteeEmail = ''
,@MsgType =	@MsgType OUTPUT
,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText

@Updated By :
Updated Date :
Changed Remarks :
*/

ALTER PROCEDURE [dbo].[sp.OrgInvitation.UpdateUserInfo]
(
	@InvitationGuid			UNIQUEIDENTIFIER = NULL
	,@InviteeEmail			VARCHAR(300) = NULL OUTPUT
	,@MsgType				VARCHAR(10) =	NULL OUTPUT
	,@MsgText				VARCHAR(100) =	NULL OUTPUT
	,@MsgStatus				VARCHAR(20)  =	NULL OUTPUT
	,@InviteStatus			VARCHAR(2)  =	NULL OUTPUT
	,@JoinType				VARCHAR(2)  =	NULL OUTPUT
	,@MemberTypeId			INT  =	NULL OUTPUT


)
AS 

BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	-- INITIALIZATION OF RETURN TYPE VARIABLES
	SET @MsgStatus ='OK'
	SET @InviteStatus=''
	SET @JoinType=''
	SET @MemberTypeId=0
	SET @InviteeEmail=''
	
	
	

	CREATE TABLE #TMP_InviteeList(ID INT IDENTITY(1,1), InvitationGuid UNIQUEIDENTIFIER, InviteeEmail VARCHAR(300))

	-- CHECK IF INVITATION GUID IS NULL OR NOT
	-- IF NULL, CHECK FOR EMAIL WITH STATUS SET TO A.
	-- IF NO ROW EXISTS : DISPLAY AS ERROR

		IF EXISTS(SELECT 1 FROM [dbo].[OrgInvitation] WITH (NOLOCK) WHERE InvitationGuid = @InvitationGuid AND DeletedDate IS NULL)
		BEGIN
			IF EXISTS(SELECT 1 FROM [dbo].[OrgInvitation] WITH (NOLOCK) WHERE InvitationGuid = @InvitationGuid AND InviteStatus = 'J' )
				BEGIN
					SET @MsgType = 'ERROR'
					SET @MsgText = 'You have already joined the organization. Please sign in.'
					SET @MsgStatus = 'OP_REPEAT'
				END
			IF NOT EXISTS(
				SELECT 1
				FROM [dbo].[OrgInvitation] WITH (NOLOCK) 
				WHERE 
					InvitationGuid = @InvitationGuid 
					AND GETUTCDATE() BETWEEN [InviteDate] AND [ValidTill] )
				BEGIN
					SET @MsgType = 'ERROR'
					SET @MsgText = 'Invalid date. date expired !'
					SET @MsgStatus = 'DATE_EXPIRED'
				END
			ELSE
				BEGIN
					-- FILL TABLE
					INSERT INTO #TMP_InviteeList(InvitationGuid,InviteeEmail)
					SELECT 
						@InvitationGuid,InviteeEmail
					FROM [dbo].[OrgInvitation] WITH (NOLOCK) 
					WHERE InvitationGuid = @InvitationGuid AND DeletedDate IS NULL 
				END
		END
	ELSE IF EXISTS(SELECT 1 FROM [dbo].[OrgInvitation] WITH (NOLOCK) WHERE InviteeEmail = @InviteeEmail AND InviteStatus = 'A' AND DeletedDate IS NULL)
		BEGIN
			-- FILL TABLE
			INSERT INTO #TMP_InviteeList(InvitationGuid,InviteeEmail)
					SELECT 
						@InvitationGuid,InviteeEmail
					FROM [dbo].[OrgInvitation] WITH (NOLOCK) 
					WHERE InviteeEmail = @InviteeEmail AND InviteStatus = 'A' AND DeletedDate IS NULL

		END
	ELSE
		BEGIN
			SET @MsgType = 'ERROR'
			SET @MsgText = 'No record exist!'
			SET @MsgStatus = @MsgType
		END

	
	IF (ISNULL(@MsgType,'') <> 'ERROR')
		BEGIN

			-- TEMPORARY DECLARATION FOR THE LOOP
			DECLARE @Row_UserId INT 
			DECLARE @Row_Id INT = 0
			DEClARE @Row_InviteeEmail VARCHAR(300)
			DECLARE @Row_InvitationGUID UNIQUEIDENTIFIER
			DECLARE @Row_JoinType VARCHAR(2)
			DECLARE @Row_OrganizationId INT = 0
			DECLARE @Row_DefaultSportsId INT  = 0
			DECLARE @Row_EditionCategoryId INT = 0
			DECLARE @Row_SeasonTeamId INT = 0
			DECLARE @Row_CurrentUserEditionCategoryName VARCHAR(40) = '' -- FOR EXISTING USER ONLY
			DECLARE @Row_MemberTypeId INT = 0

			DECLARE @CurrentDate DATETIME  = GETUTCDATE()
			
			WHILE EXISTS (SELECT  1 FROM #TMP_InviteeList WHERE ID >@Row_Id)
				BEGIN
					SELECT 
						TOP 1
						@Row_Id = ID
						,@Row_UserId = 0
						,@Row_CurrentUserEditionCategoryName = ''
						,@Row_InvitationGUID = IL.InvitationGuid
						,@Row_InviteeEmail = IL.InviteeEmail
						,@Row_JoinType = OI.JoinType
						,@Row_OrganizationId = OI.OrganizationId
						,@Row_DefaultSportsId = OIF.DefaultSportsId
						,@Row_EditionCategoryId = MT.EditionCategoryId
						,@Row_MemberTypeId = MT.MemberTypeId -- MembertypeId is for OrganizationMember Type
						,@JoinType = OI.JoinType
						,@InviteStatus = OI.InviteStatus
						,@InviteeEmail=OI.InviteeEmail
						,@Row_SeasonTeamId = ISNULL(OI.SeasonTeamId,0)
					FROM 
						#TMP_InviteeList IL
					INNER JOIN 
						[dbo].[OrgInvitation] OI WITH(NOLOCK) ON OI.InvitationGuid = IL.InvitationGuid
					INNER JOIN 
						[dbo].[OrganizationInfo] OIF WITH(NOLOCK) ON OIF.OrganizationId = OI.OrganizationId
					INNER JOIN 
						[dbo].[MemberType] MT WITH(NOLOCK)	ON MT.ShortName = OI.JoinType
					WHERE ID > @Row_Id
					AND MT.DeletedDate IS NULL
					ORDER BY ID

					SELECT 
						@Row_UserId = UI.UserId
						,@Row_CurrentUserEditionCategoryName = EC.EditionCategoryName
					FROM  [dbo].[UserInfo] UI WITH(NOLOCK)
					
					LEFT JOIN 
						[dbo].[EditionCategory] EC WITH(NOLOCK) ON EC.EditionCategoryId = UI.EditionCategoryId
					WHERE UserEmail = @Row_InviteeEmail
					
					AND UI.DeletedDate IS NULL
					AND EC.DeletedDate IS NULL

					SET @Row_UserId  = ISNULL(@Row_UserId,0)

					-- Coach entered as player or Player entered as coach should be restricted.
					IF (ISNULL(@Row_CurrentUserEditionCategoryName,'') <> '')
						BEGIN
							IF ((@Row_JoinType = 'PL') AND (@Row_CurrentUserEditionCategoryName = 'Coach'))
								BEGIN
									SET @MsgType = 'ERROR'
									SET @MsgText = 'Already joined as Coach.'
									SET @MsgStatus = 'INVALID_PLAYER_ENTRY'
									RETURN;
								END
							ELSE IF ((@Row_JoinType <> 'PL') AND (@Row_CurrentUserEditionCategoryName = 'Player'))
								BEGIN
									SET @MsgType = 'ERROR'
									SET @MsgText = 'Already joined as Player.'
									SET @MsgStatus = 'INVALID_COACH_ENTRY'
									RETURN;
								END
						END

					-- IF USER ROW DOESN'T EXIST 
					-- UPDATE [dbo].[OrgInvitation] SET INVITE STATUS TO ACCEPTED 'A'
					IF(ISNULL(@Row_UserId,0) = 0 )
						BEGIN
							UPDATE [dbo].[OrgInvitation]
							SET InviteStatus = 'A' -- ACCEPTED
							WHERE InvitationGuid =  @Row_InvitationGUID 

							SET @MsgStatus = 'ACCEPTED'
						END
					ELSE
						BEGIN
							IF(@Row_JoinType = 'PL')
								BEGIN
									
									DECLARE @TmpPlayerId_STR VARCHAR(10) = NULL
									DECLARE @TmpPlayerId INT = 0
									
									SELECT @TmpPlayerId = PlayerId FROM [dbo].[OrgPlayer] WHERE DeletedDate IS NULL AND UserId = @Row_UserId AnD OrganizationId = @Row_OrganizationId

									IF (ISNULL(@TmpPlayerId,0)  = 0)
									BEGIN
	
										EXEC [dbo].[sp.OrgPlayer.Update]
											@ActionType = 'ADD'
											,@PlayerId = 0
											,@UserId = @Row_UserId
											,@OrganizationId = @Row_OrganizationId
											,@SportsId = @Row_DefaultSportsId
											,@JoinDate = @CurrentDate
											,@JoinStatus = NULL
											,@LastStatus = NULL
											,@MemberTypeId = @Row_MemberTypeId
											,@IsActive = 1
											,@CreatedDate = @CurrentDate
											,@ReturnPrimaryID = @TmpPlayerId_STR OUTPUT
											,@MsgType = @MsgType OUTPUT
											,@MsgText = @MsgText OUTPUT

										SET @TmpPlayerId = CAST ( ISNULL(@TmpPlayerId_STR,'0') AS INT)
										
										IF NOT EXISTS (SELECT 1 FROM [dbo].[PlayerDraft] WITH (NOLOCK)
													WHERE UserId = @Row_UserId
													AND SportsId = @Row_DefaultSportsId
													AND DeletedDate IS NULL)
										BEGIN
											INSERT INTO [dbo].[PlayerDraft]
											(UserId, SportsId, IsActive, CreatedBy, CreatedDate)
											VALUES
											(@Row_UserId, @Row_DefaultSportsId, 1, NULL,  @CurrentDate)
										END;
										

									END
									/*IF(ISNULL(@Row_SeasonTeamId,0) <> 0)
										BEGIN

											DECLARE @TmpSeasonTeamPlayerId_STR VARCHAR(10) = NULL

											IF NOT EXISTS (SELECT 1 FROM [dbo].[OrgSeasonTeamRoster] WITh(NOLOCk) WHERE SeasonTeamId = @Row_SeasonTeamId AND PlayerId = @TmpPlayerId AND DeletedDate IS NULL)
												BEGIN
													EXEC [dbo].[sp.SeasonTeamRoster.Update]
														@ActionType = 'ADD'
														,@SeasonTeamId = @Row_SeasonTeamId
														,@TeamRosterId	= 0
														,@PlayerId  = @TmpPlayerId
														,@JerseyNumber = NULL
														,@PlayerStatus = 1
														,@AccountStatus = 'BL'
														,@AvailableNextSeason = 1
														,@AvailableId = 1
														,@UnavailableNote = NULL
														,@IsActive = 1
														,@CreatedDate = @CurrentDate
														,@ReturnPrimaryID = @TmpSeasonTeamPlayerId_STR OUTPUT
														,@MsgType = @MsgType OUTPUT
														,@MsgText  = @MsgText OUtPUT


												END
										END	*/
								END
							ELSE-- IF(@Row_JoinType = 'CO')
								BEGIN
									IF NOT EXISTS (SELECT 1 FROM [dbo].[OrganizationCoach] WITh(NOLOCK) WHERE UserId= @Row_UserId AND OrganizationId=@Row_OrganizationId AND DeletedDate IS NULL)
										BEGIN
										
											EXEC [dbo].[sp.OrganizationCoach.Update]
												@ActionType = 'ADD'
												,@UserId = @Row_UserId
												,@OrganizationId = @Row_OrganizationId
												,@SportsId = @Row_DefaultSportsId
												,@AvailableId = NULL
												--,@CoachRoleId = NULL
												,@ReportTo = NULL
												--,@CoachType = @Row_JoinType
												,@ContractStatusId = NULL
												,@MemberStatusId = NULL
												,@MemberTypeId = @Row_MemberTypeId
												--,@CoachTitleId = NULL
												,@JoinDate = @CurrentDate
												,@JoinStatus = NULL
												,@LastStatus = NULL
												,@IsActive = 1
												,@CreatedDate = @CurrentDate
												,@ReturnPrimaryID = ''
												,@MsgType = @MsgType OUTPUT
												,@MsgText = @MsgText OUTPUT

										/*-- INSERT COACH USER STATUS	WHEN JOINED															
										INSERT INTO [dbo].[OrgUserStatus]
										(OrganizationId, UserId, UserStatusId, EffectiveDate, CreatedBy , CreatedDate)
										VALUES
										(@Row_OrganizationId, @Row_UserId, (select StatusId from ContractStatus WHERE LookupName =  'activeuserstatus'), @CurrentDate, NULL, @CurrentDate);
											*/
											
											
										END
								END
							UPDATE [dbo].[OrgInvitation]
							SET InviteStatus = 'J'
							,JoinDate = @CurrentDate
							WHERE InvitationGuid = @Row_InvitationGUID

							SET @MsgStatus = 'JOINED'

						END

						SET @MsgType = 'OK'
						IF EXISTS ( SELECT 1 FROM UserInfo WHERE UserEmail = @InviteeEmail AND DeletedDate IS NULL)
						BEGIN
							SET @MsgText = 'You have joined the organization successfully. Please sign in.'
						END
						ELSE
						BEGIN
							SET @MsgText = 'You will be auto-joined in the organization. Please sign up.'
						END
				END
		END

END;




