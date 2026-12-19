
/*
Created by:      Vivek
Created Date:    5/15/2015
Desc:            To Get Data From [dbo].[OrgNoticeReceivers] 
Test: 

EXEC [dbo].[sp.OrgNoticeReceivers.Get]
@OrganizationId = 5
,@SenderUserId = 312
,@Receivers = 'AC,HC,RC,OA'

Select * from OrgS

EXEC [dbo].[sp.OrgNoticeReceivers.Get]
@CoachId = 18
,@SenderUserId = 321
,@Receivers = 'OA,RC'


*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.OrgNoticeReceivers.Get]
(
	@OrganizationId INT = 0
	,@CoachId INT = 0
	,@PlayerId INT = 0
	,@TeamId INT = 0
	,@SenderUserId INT
	,@Receivers VARCHAR(100)
	,@ForOrg BIT = 1
	,@ForTeam BIT = 0
) AS 
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	IF (ISNULL(@OrganizationId,0) = 0)
	BEGIN
		IF(ISNULL(@CoachId,0) != 0)
		BEGIN
			Select @OrganizationId = OrganizationId from OrganizationCoach where CoachId = @CoachId AND DeletedDate IS NULL
		END
		ELSE IF(ISNULL(@PlayerId,0) != 0)
		BEGIN
			Select @OrganizationId = OP.OrganizationId 
			from 
				OrgPlayer OP 
			INNER JOIN
				VWOrgUserLatestStatus VUL
				ON OP.OrganizationId = VUL.OrganizationId
				AND OP.UserId = VUL.UserId
			where OP.PlayerId = @PlayerId AND OP.DeletedDate IS NULL 
				AND VUL.UserStatusId NOT IN (Select StatusId from
			ContractStatus where UseFor ='userstatus' AND LookupName in('inactiveUserstatus','releasedUserstatus'))
		END
		ELSE IF(ISNULL(@PlayerId,0) != 0)
		BEGIN
			Select @OrganizationId = OrganizationId from OrgSeasonTeam where SeasonTeamId = @TeamId 
			AND RosterStatus ='A'
			 AND DeletedDate IS NULL
		END
	END
	
	Declare @CurrentDate DATETIME = GETUTCDATE()
	Select ROW_NUMBER() OVER (Order by items) AS RowNum, items into #Tmp_Receivers from dbo.SplitBy(@Receivers,',')

	--Select * from #Tmp_Receivers

	Declare @count INT = 1
	Declare @receiverCode VARCHAR(30) = ''
	Create Table #ReceiverUserIds
	(
		UserId INT
	)
	
	IF (@ForOrg = 1)	
	BEGIN
		Insert into #ReceiverUserIds
		Select OUR.UserId from 
		OrganizationUserRoles OUR
			JOIN
		UserRole UR ON UR.UserRoleId = OUR.UserRoleId
		Where OUR.OrganizationId = @OrganizationId
			AND UR.CategoryType = 'ORGANIZATION'
			AND OUR.DeletedDate IS NULL
			AND UR.ShortName in (Select items from #Tmp_Receivers)
			AND OUR.UserId != @SenderUserId

		DECLARE @SportsId INT = (Select DefaultSportsId from OrganizationInfo where OrganizationId = @OrganizationId)
		
		IF @TeamId IS NULL
		BEGIN
			Exec [dbo].[sp.UserCurrentSeason.Get]
				@OrganizationId = @OrganizationId
				,@UserId = @SenderUserId
				,@CurDateTime = @CurrentDate
				,@SportsId = @SportsId
				,@RequestingUserId = NULL
				,@SeasonTeamId = @TeamId OUTPUT
		END

		Insert into #ReceiverUserIds
		Select STUR.UserId from 
		SeasonTeamUserRoles STUR 
			JOIN
		UserRole UR ON UR.UserRoleId = STUR.UserRoleId
		Where 
			UR.CategoryType = 'SEASON'
			AND STUR.SeasonTeamId = @TeamId
			AND STUR.DeletedDate IS NULL
			AND UR.ShortName in (Select items from #Tmp_Receivers)
			AND STUR.UserId != @SenderUserId

		IF EXISTS (Select 1 from #Tmp_Receivers where items = 'TP')
		BEGIN
			Insert Into #ReceiverUserIds
			Select OP.UserId from OrgPlayer OP 
				JOIN
			OrgSeasonTeamRoster OSTR ON OSTR.PlayerId = OP.PlayerId
			INNER JOIN
				VWOrgUserLatestStatus VUL
				ON OP.OrganizationId = VUL.OrganizationId
				AND OP.UserId = VUL.UserId
			where OP.OrganizationId = @OrganizationId AND OP.UserId != @SenderUserId AND OP.DeletedDate IS NULL
			AND OSTR.SeasonTeamId = @TeamId AND OSTR.DeletedDate IS NULL
			AND  VUL.UserStatusId NOT IN (Select StatusId from
			ContractStatus where UseFor ='userstatus' AND LookupName in('inactiveUserstatus','releasedUserstatus'))
		END
	END
	IF (@ForTeam = 1)	-- Get team coaches according to @Receivers Array
	BEGIN
		DECLARE @SeasonTeams VARCHAR(700);
		--Exec  [dbo].[sp.CurrentSeasonTeams.Get]
		--	@OrganizationId = @OrganizationId
		--	,@CurDateTime = @CurrentDate
		--	,@SportsId = null
		--	,@RootUrl = 'http://localhost'
		--	,@RequestingUserId = 321
		--Insert into #ReceiverUserIds
		--Select OC.UserId from OrganizationCoach OC 
		--	JOIN
		--OrgSeasonTeam [OUT] ON OC.CoachId = OUT.CoachId
		--	JOIN
		--OrgSeason OS ON OS.SeasonId = OUT.SeasonId
		--	JOIN
		--SeasonTeamUserRoles STUR ON STUR.SeasonTeamId = OUT.SeasonTeamId
		--	JOIN
		--UserRole UR ON UR.UserRoleId = STUR.UserRoleId
		--Where OC.OrganizationId = @OrganizationId AND OC.DeletedDate IS NULL
		--	AND STUR.DeletedDate IS NULL
		--	AND [OUT].DeletedDate IS NULL
		--	AND OS.DeletedDate IS NULL
		--	AND UR.ShortName in (Select items from #Tmp_Receivers)
		--	AND OC.UserId != @SenderUserId
		--	--SeasonTeam QUERY on Progress
			
	END
	

	Select Distinct R.UserId AS Id, UI.UserEmail AS Email
	from #ReceiverUserIds R JOIN UserInfo UI ON R.UserId  = UI.UserId AND UI.DeletedDate IS NULL
	--While @count <= (Select COUNT(*) from #Tmp_Receivers)
	--BEGIN
	--	Set @receiverCode = (Select items from #Tmp_Receivers where RowNum = @count)
		
	--	Set @count = @count + 1
	--END
END



