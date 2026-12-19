

/* This procedure is used to List all Users who requires reminder
Created by:     Manoj Kumar Shrestha 
Created Date:    08/10/2016

TEST:
Exec [dbo].[sp.EventReminder.UserList]
@EventMetaId = 3006
,@ModuleCode  = 'CAL0018'

*/

/*
Updated By: 
Change Log Date: 
Desc: 
*/
ALTER Procedure [dbo].[sp.EventReminder.UserList]
(
	@EventMetaId INT
	,@ModuleCode VARCHAR(20) = 'CAL0018'
)
AS
BEGIN
	--SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @IsTeamEvent BIT, @SeasonTeamId INT, @EventTypeId INT, @OrganizationId INT;
	
	SELECT @IsTeamEvent = IsTeamEvent, @SeasonTeamId = SeasonTeamId, @EventTypeId = EventTypeId, @OrganizationId = OwnerOrganizationId
	FROM
		EventMeta 
	WHERE
		EventMetaId =  @EventMetaId;
	
	CREATE TABLE #Tmp_UserList
	(
		UserId 		INT
		,FullName 	VARCHAR(300)
		,UserEmail	VARCHAR(400)
		,UserType varchar(5)
	);
	
	INSERT INTO #Tmp_UserList(UserId, FullName, UserEmail, UserType)
	SELECT UI.UserId, UI.FullName, UI.UserEmail, UI.EditionCategoryShortName
	FROM
		[dbo].[InviteesAttendance] IA WITH (NOLOCK)
	INNER JOIN
		VW_UserProfile UI WITH (NOLOCK)
		ON UI.UserId = IA.UserId
	WHERE
		IA.EventMetaId = @EventMetaId
		AND (IA.IsSignUped = 1 OR IA.AcceptEvent = 1)
	UNION -- from event coach
	SELECT UI.UserId, UI.FullName, UI.UserEmail, UI.EditionCategoryShortName
	FROM
		[dbo].[EventCoach] EC WITH (NOLOCK)
	INNER JOIN
		[dbo].[OrganizationCoach] OC WITH (NOLOCK)
		ON OC.CoachId = EC.CoachId
	INNER JOIN
		VW_UserProfile UI WITH (NOLOCK)
		ON UI.UserId = OC.UserId
	WHERE
		EC.EventMetaId = @EventMetaId
		AND EC.DeletedDate IS NULL
		AND OC.DeletedDate IS NULL
	UNION -- from event Owner
	SELECT UI.UserId, UI.FullName, UI.UserEmail, UI.EditionCategoryShortName
	FROM
		[dbo].[EventMeta] EM WITH (NOLOCK)
	INNER JOIN
		VW_UserProfile UI WITH (NOLOCK)
		ON UI.UserId = EM.OwnerUserId
	WHERE
		EM.EventMetaId = @EventMetaId
	
	IF @IsTeamEvent = 1
	BEGIN


	/* Include Season Team Roster Coach game tournament other type case*/
		IF EXISTS (SELECT 1 FROM OrgSeasonTeam
						WHERE SeasonTeamId  = @SeasonTeamId
						AND RosterStatus = 'A'
						AND DeletedDate IS NULL)
		BEGIN
				-- Season Team Roster Coach
			INSERT INTO #Tmp_UserList(UserId, FullName, UserEmail, UserType)
			SELECT UI.UserId, UI.FullName, UI.UserEmail, UI.EditionCategoryShortName
			FROM
				[dbo].[SeasonTeamCoach] SC WITH (NOLOCK)
			INNER JOIN
				[dbo].[OrganizationCoach] OC WITH (NOLOCK)
				ON OC.CoachId = SC.CoachId
			INNER JOIN
				VW_UserProfile UI WITH (NOLOCK)
				ON UI.UserId = OC.UserId
			WHERE
				SC.SeasonTeamId = @SeasonTeamId
				AND SC.DeletedDate IS NULL
				AND OC.DeletedDate IS NULL
				AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_UserList);
		END
		
		IF EXISTS (SELECT 1 FROM [dbo].[EventType] 
					WHERE EventTypeId = @EventTypeId
					AND LookUpName IN ('game','tournament'))
			
		BEGIN

			IF EXISTS (SELECT 1 FROM GameRoster
						WHERE GameRosterId = @EventMetaId
						AND GameRosterStatus = 'A'
						AND DeletedDate IS NULL)
			BEGIN
				-- from game Roster
				INSERT INTO #Tmp_UserList(UserId, FullName, UserEmail, UserType)
				SELECT UI.UserId, UI.FullName, UI.UserEmail, UI.EditionCategoryShortName
				FROM
					[dbo].[GameRosterPlayer] GP WITH (NOLOCK)
				INNER JOIN
					[dbo].[OrgPlayer] OP WITH (NOLOCK)
					ON OP.PlayerId = GP.PlayerId
				INNER JOIN
					VW_UserProfile UI WITH (NOLOCK)
					ON UI.UserId = OP.UserId
				WHERE
					GP.GameRosterId = @EventMetaId
					AND GP.DeletedDate IS NULL
					AND OP.DeletedDate IS NULL
					AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_UserList);
				
				-- Game Roster Coach
				INSERT INTO #Tmp_UserList(UserId, FullName, UserEmail, UserType)
				SELECT UI.UserId, UI.FullName, UI.UserEmail, UI.EditionCategoryShortName
				FROM
					[dbo].[GameRosterCoach] GC WITH (NOLOCK)
				INNER JOIN
					[dbo].[OrganizationCoach] OC WITH (NOLOCK)
					ON OC.CoachId = GC.CoachId
				INNER JOIN
					VW_UserProfile UI WITH (NOLOCK)
					ON UI.UserId = OC.UserId
				WHERE
					GC.GameRosterId = @EventMetaId
					AND GC.DeletedDate IS NULL
					AND OC.DeletedDate IS NULL
					AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_UserList);	
			END;
		END;
		ELSE IF EXISTS (SELECT 1 FROM OrgSeasonTeam
						WHERE SeasonTeamId  = @SeasonTeamId
						AND RosterStatus = 'A'
						AND DeletedDate IS NULL)
		BEGIN
			-- from Season team Roster
			INSERT INTO #Tmp_UserList(UserId, FullName, UserEmail, UserType)
			SELECT UI.UserId, UI.FullName, UI.UserEmail, UI.EditionCategoryShortName
			FROM
				[dbo].[OrgSeasonTeamRoster] STR WITH (NOLOCK)
			INNER JOIN
				[dbo].[OrgPlayer] OP WITH (NOLOCK)
				ON OP.PlayerId = STR.PlayerId
			INNER JOIN
				VW_UserProfile UI WITH (NOLOCK)
				ON UI.UserId = OP.UserId
			WHERE
				STR.SeasonTeamId = @SeasonTeamId
				AND STR.DeletedDate IS NULL
				AND OP.DeletedDate IS NULL
				AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_UserList);
			
			-- Season Team Roster Coach
		/*	INSERT INTO #Tmp_UserList(UserId, FullName, UserEmail)
			SELECT UI.UserId, UI.FullName, UI.UserEmail
			FROM
				[dbo].[SeasonTeamCoach] SC WITH (NOLOCK)
			INNER JOIN
				[dbo].[OrganizationCoach] OC WITH (NOLOCK)
				ON OC.CoachId = SC.CoachId
			INNER JOIN
				VW_UserProfile UI WITH (NOLOCK)
				ON UI.UserId = OC.UserId
			WHERE
				SC.SeasonTeamId = @SeasonTeamId
				AND SC.DeletedDate IS NULL
				AND OC.DeletedDate IS NULL
				AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_UserList);*/
		END;
	END;
	
	SELECT T.UserId, T.FullName, T.UserEmail, T.UserType
		,CAST((CASE WHEN U.[BlockPushNotification] = 1 THEN 1 
			ELSE (CASE WHEN  (SELECT COUNT(1) FROM  NotificationTemplate N 
				WHERE N.Code = @ModuleCode
				AND (N.NotificationFor Like '%'+T.UserType+'%' 
				OR N.NotificationFor IS NULL)) > 0 THEN 0 ELSE 1 END) END ) AS BIT) AS BlockPushNotification
				
		,CAST((CASE WHEN U.[BlockEmail] = 1 THEN 1 
			ELSE (CASE WHEN (SELECT COUNT(1) FROM  MessageTemplate M 
				WHERE M.Code = @ModuleCode
				AND (M.NotificationFor Like '%'+T.UserType+'%' 
				OR M.NotificationFor IS NULL)) > 0 THEN 0 ELSE 1 END) END ) AS BIT) AS BlockEmail
	FROM 
		#Tmp_UserList T
	LEFT JOIN
		dbo.UserNotificationUnsubscribe U
		ON T.UserId = U.UserId
		AND U.OrganizationId = @OrganizationId
		AND U.ModuleCode= @ModuleCode
	ORDER BY
		T.FullName;
	
	
	--SELECT * FROM #Tmp_UserList ORDER BY FullName;
	
	DROP TABLE #Tmp_UserList;
	
	
END;