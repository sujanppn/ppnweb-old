
/* 
Created by:     Sunil
Created Date:    08/10/2016

TEST:
Exec [dbo].[sp.EventCoach.GetListByNotificationCode]
@EventMetaId = 17130
,@NotificationCode  = 'ORGINV',
,@IncludeTeamCoach=1
,@IncludeGameCoach=0

*/

/*
Updated By: 
Change Log Date: 
Desc: 
*/
ALTER Procedure [dbo].[sp.EventCoach.GetListByNotificationCode]
(
	@EventMetaId BIGINT,
	@NotificationCode VARCHAR(50) = '',
	@IncludeTeamCoach BIT=0,
	@IncludeGameCoach BIT=0
)
AS
BEGIN
	--SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @IsTeamEvent BIT, @SeasonTeamId INT, @EventTypeId INT,@OrganizationId INT;
	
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
	);
	
	
	INSERT INTO #Tmp_UserList(UserId, FullName, UserEmail)
	 -- from event coach
	SELECT UI.UserId, UI.FullName, UI.UserEmail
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
	
	SELECT UI.UserId, UI.FullName, UI.UserEmail
	FROM
		[dbo].[EventMeta] EM WITH (NOLOCK)
	INNER JOIN
		VW_UserProfile UI WITH (NOLOCK)
		ON UI.UserId = EM.OwnerUserId
	WHERE
		EM.EventMetaId = @EventMetaId
	
	IF @IsTeamEvent = 1
	BEGIN
			IF  EXISTS (SELECT 1 FROM [dbo].[EventType] 
					WHERE EventTypeId = @EventTypeId
					AND LookUpName IN ('game','tournament'))
								
			BEGIN
			IF @IncludeGameCoach=1 AND EXISTS (SELECT 1 FROM GameRoster
						WHERE GameRosterId = @EventMetaId
						AND GameRosterStatus = 'A'
						AND DeletedDate IS NULL)
				BEGIN
					-- Game Roster Coach
					INSERT INTO #Tmp_UserList(UserId, FullName, UserEmail)
					SELECT UI.UserId, UI.FullName, UI.UserEmail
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
				END
		END;
		ELSE IF @IncludeTeamCoach=1 AND EXISTS (SELECT 1 FROM OrgSeasonTeam
						WHERE SeasonTeamId  = @SeasonTeamId
						AND RosterStatus = 'A'
						AND DeletedDate IS NULL)
		BEGIN
			-- Season Team Roster Coach
			INSERT INTO #Tmp_UserList(UserId, FullName, UserEmail)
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
				AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_UserList);
		END;
	END;
	
	SELECT T.* , ISNULL(U.BlockPushNotification,0) AS  BlockPushNotification, ISNULL(U.BlockEmail,0) AS BlockEmail
	FROM 
		#Tmp_UserList T
	LEFT JOIN
		UserNotificationUnsubscribe U
		ON T.UserId = U.UserId
		AND U.OrganizationId = @OrganizationId
		AND U.ModuleCode = @NotificationCode
	WHERE
		ISNULL(U.BlockPushNotification,0) <> 1
		OR  iSNULL(U.BlockEmail,0) <> 1
	ORDER BY T.FullName;
	
	DROP TABLE #Tmp_UserList;
	
	
END;