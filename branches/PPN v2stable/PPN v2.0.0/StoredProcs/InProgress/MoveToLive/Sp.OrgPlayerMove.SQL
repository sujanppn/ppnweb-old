
/* This procedure is used to Move player from one organization to another
Created by:      Manoj Kumar Shrestha
Created Date:   23-Nov-2016
Desc:            To Get Data From [dbo].[OrgPlayer], dbo].[OrgUserStatus]
Test: 
DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)
EXEC [dbo].[Sp.OrgPlayerMove]
	@FromOrgId	 = 45
	,@ToOrgId  = 55
	,@UserIds	 = '908'
	,@RequestingUserId  = 0
	,@MsgType	= @MsgType	 OUTPUT
	,@MsgText	= @MsgText	 OUTPUT

SELECT  @MsgType AS MsgType,@MsgText AS MsgText
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER Procedure [dbo].[Sp.OrgPlayerMove]
(
	@FromOrgId	INT = 0
	,@ToOrgId INT = 0
	,@UserIds	VARCHAR(MAX) = ''
	,@RequestingUserId INT = 0
	,@MsgType		VARCHAR(10) =	NULL OUTPUT
	,@MsgText		VARCHAR(200) =	NULL OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurDate DATETIME = GETUTCDATE(), @DefaultSportsId INT;
	
	IF ISNULL(@FromOrgId,0) = 0 
	BEGIN
		SET @MsgType= 'ERROR';
		SET @MsgText = 'Source Organization is not selected';
		RETURN;
	END;
	IF ISNULL(@ToOrgId,0) = 0 
	BEGIN
		SET @MsgType= 'ERROR';
		SET @MsgText = 'Destiny Organization is not selected';
		RETURN;
	END;
	
	IF ISNULL(@UserIds,'') = '' 
	BEGIN
		SET @MsgType= 'ERROR';
		SET @MsgText = 'Users are not selected to move';
		RETURN;
	END;
	
	IF ([dbo].[Fn.AdminUserRole.check] (@RequestingUserId,@FromOrgId,'NAME')) <> 'Org_Admin' 
		AND ([dbo].[Fn.IsOrgExecutive] (@RequestingUserId,@FromOrgId)) <> 1 
	BEGIN
		SET @MsgType= 'ERROR';
		SET @MsgText = 'Player copy is not allowed. you are not a source organization''s ''ADMIN''';
	END;
	
	IF ([dbo].[Fn.AdminUserRole.check] (@RequestingUserId,@ToOrgId,'NAME')) <> 'Org_Admin' 
		AND ([dbo].[Fn.IsOrgExecutive] (@RequestingUserId,@ToOrgId)) <> 1 
	BEGIN
		SET @MsgType= 'ERROR';
		SET @MsgText = 'Player copy is not allowed. you are not a destination organization''s ''ADMIN''';
	END;	
	
	-- Destiny Organization Default SportsId
	SELECT  @DefaultSportsId =  DefaultSportsId
	FROM 
		OrganizationInfo 
	WHERE 
		OrganizationId = @ToOrgId;
	
	IF ISNULL(@RequestingUserId,0) = 0
		SET @RequestingUserId = NULL;
	
	SELECT 
		items AS UserId
	INTO #Tmp_Users
	FROM [dbo].[SplitBy](@UserIds,',');
	
	
	DELETE  T FROM #Tmp_Users T
	INNER JOIN
		[dbo].[OrgPlayer] OP WITH (NOLOCK)
		ON T.UserId = OP.UserId
	WHERE 
		OP.OrganizationId = @ToOrgId;
	
	
	
	IF EXISTS (SELECT 1 FROM
					#Tmp_Users T
				LEFT JOIN
					[dbo].[OrgPlayer] OP WITH (NOLOCK)
					ON T.UserId = OP.UserId
					AND OP.DeletedDate IS NULL
				WHERE
					OP.OrganizationId = @FromOrgId
					AND OP.PlayerId IS NULL
					)
	BEGIN
		SET @MsgType= 'ERROR';
		SET @MsgText = 'Some of users are not in given Organization';
		RETURN;
	END;
	
	BEGIN TRANSACTION OrgPlayerSave
	-- moving Player from source organization to destination
	BEGIN TRY
		INSERT INTO [dbo].[OrgPlayer]
		(UserId,OrganizationId,SportsId,ContractStatusId,MemberStatusId,JoinDate,JoinStatus,LastStatus,ReleaseDate
		,ReferredBy,LastRosterDate,MemberTypeId,IsActive,CreatedBy,CreatedDate,Notes,AllowEditPlayerProfile)
		SELECT T.UserId, @ToOrgId, @DefaultSportsId, OP.ContractStatusId, OP.MemberStatusId, OP.JoinDate, OP.JoinStatus, OP.LastStatus, OP.ReleaseDate
			, OP.ReferredBy, OP.LastRosterDate, OP.MemberTypeId, OP.IsActive, @RequestingUserId, @CurDate, OP.Notes, OP.AllowEditPlayerProfile
		FROM 
			#Tmp_Users T
		INNER JOIN
			[dbo].[OrgPlayer] OP WITH (NOLOCK)
			ON T.UserId = OP.UserId
		LEFT JOIN
			OrgPlayer OP1 
			ON T.UserId = OP1.UserId
			AND OP1.OrganizationId = @ToOrgId
			AND OP1.DeletedDate IS NULL
		WHERE
			OP.OrganizationId = @FromOrgId
			AND OP.DeletedDate IS NULL
			AND OP1.PlayerId IS NULL;
	END TRY
	BEGIN CATCH
		ROLLBACK TRANSACTION OrgPlayerSave;
		SET @MsgTypE = 'ERROR'
		SET @MsgText = 'Error in Player Trasfer'
		INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
		Values(Error_number(),Error_Message(),'Sp.OrgPlayerMove',
		'Data Insert error in OrgPlayer', Error_Line(), GetUtcDate(),@RequestingUserId);		
		RETURN;
	END CATCH;
	
	-- INSERT PLAYERSPORTS
	INSERT INTO PlayerDraft
	(UserId, SportsId, IsActive, CreatedBy, CreatedDate)
	SELECT T.UserId, @DefaultSportsId, 1, @RequestingUserId, @CurDate
	FROM
		#Tmp_Users T
	LEFT JOIN
		PlayerDraft PD
		on T.UserId = PD.UserId
		AND PD.SportsId = @DefaultSportsId
	WHERE
		PD.PlayerDraftId IS NULL;

	INSERT INTO PlayerDraft
	(UserId, SportsId, IsActive, CreatedBy, CreatedDate)
	SELECT T.UserId,OP.SportsId, 1, @RequestingUserId, @CurDate
	FROM
		#Tmp_Users T
	INNER JOIN
			[dbo].[OrgPlayer] OP WITH (NOLOCK)
			ON T.UserId = OP.UserId
	LEFT JOIN
		PlayerDraft PD
		on T.UserId = PD.UserId
		AND PD.SportsId = OP.SportsId
	WHERE
		OP.OrganizationId = @FromOrgId
		AND PD.PlayerDraftId IS NULL;
		

	
	-- updating New Players user status according to the source Organization
	BEGIN TRY
	INSERT INTO [dbo].[OrgUserStatus]
	(OrganizationId, UserId, UserStatusId, EffectiveDate, CreatedBy, CreatedDate, Remarks, EffectiveToDate)
	SELECT @ToOrgId, T.UserId, OUS.UserStatusId, OUS.EffectiveDate, @RequestingUserId, @CurDate, OUS.Remarks, OUS.EffectiveToDate
	FROM
		#Tmp_Users T
	LEFT JOIN
		[dbo].[VWOrgUserlatestStatus] OUS WITH (NOLOCK)
		ON OUS.UserId = T.UserId
		AND OUS.OrganizationId = @FromOrgId;
	END TRY
	BEGIN CATCH
		ROLLBACK TRANSACTION OrgPlayerSave;
		SET @MsgTypE = 'ERROR'
		SET @MsgText = 'Error in inserting user status'
		INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
		Values(Error_number(),Error_Message(),'Sp.OrgPlayerMove',
		'Data Insert error in OrgUserStatus', Error_Line(), GetUtcDate(),@RequestingUserId);		
		RETURN;
	END CATCH;
	
	COMMIT TRANSACTION OrgPlayerSave;
	
	SET @MsgType= 'OK';
	SET @MsgText = 'OK';
	
END;
	