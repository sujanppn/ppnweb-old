
/* This procedure is used to get list of Hitter handicap user
Created by:      Manoj Kumar Shrestha
Created Date:    05-Feb-2019 
Desc:            To Get Data From [dbo].[InviteesAttendance], [dbo].[HitterHandicap]
Test: 


	EXEC [dbo].[Rep.HitterHandicap.PlayerList]
	@EventMetaId = 746118
	,@RequestingUserId	= 335
	,@Field 	= ''
	,@Dir	= ''
	,@PageNumber  = 1
	,@PageSize  = 20
	,@ShowAll  = 1
	
	
*/

/*
Updated By: 	
Change Log Date: 
Desc:

*/


ALTER PROCEDURE [dbo].[Rep.HitterHandicap.PlayerList]
(
	@EventMetaId BIGINT
	,@RequestingUserId INT = NULL
	,@Field 	VARCHAR(40)=''
	,@Dir		VARCHAR(5) =''
	,@RootURL	VARCHAR(200) = ''
	,@PageNumber INT = 1
	,@PageSize INT = 20
	,@ShowAll INT = 0
)
AS

BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @TotalRecords INT = 0,@IsSignUpRequired BIT,@OrganizationId INT, @IsTeamEvent BIT ;
	DECLARE @LatestRetakeId INT, @LatestRetakeNo SMALLINT,@LatestRetakeDate DATE
	
	SET @RootURL = (SELECT Value from ServerSetting WHERE Name = 'RootUrl');
	
	-- CHECK IF Event Required Signup or not 
	SELECT @IsSignUpRequired = IsSignUpRequired, @OrganizationId = OwnerOrganizationId
		,@IsTeamEvent = IsTeamEvent
	FROM
		[dbo].[EventMeta] WITH (NOLOCK)
	WHERE
		EventMetaId = @EventMetaId 
	
	CREATE TABLE #Tmp_HHPlayer
	(
		UserId			INT
		,PlayerName 	VARCHAR(300)
		,UserEmail		VARCHAR(300)
		,BirthDate		DATE
		,Height			INT
		,Weight			NUMERIC(6,2)
		,PhoneNumber	VARCHAR(50)
		,UserProfileImage VARCHAR(200)
		,GradYear		SMALLINT
		,UserStatusName	VARCHAR(50)
		,UserStatusLookUpName VARCHAR(50)
		,TotalVelo		INT
		,OverAllHH		NUMERIC(12,2)
	);
	
	CREATE TABLE #Tmp_HHPlayer_Final
	(
		RowNumber		INT
		,UserId			INT
		,PlayerName 	VARCHAR(300)
		,UserEmail		VARCHAR(300)
		,BirthDate		DATE
		,Height			INT
		,Weight			NUMERIC(6,2)
		,PhoneNumber	VARCHAR(50)
		,UserProfileImage VARCHAR(200)
		,GradYear		SMALLINT
		,UserStatusName	VARCHAR(50)
		,UserStatusLookUpName VARCHAR(50)
		,TotalVelo		INT
		,OverAllHH		NUMERIC(12,2)
	);
	
	IF @IsSignUpRequired = 1 
	BEGIN
		INSERT INTO #Tmp_HHPlayer
		(UserId, PlayerName,UserEmail, BirthDate, Height, Weight,  PhoneNumber,UserProfileImage, GradYear
			,UserStatusName, UserStatusLookUpName, TotalVelo, OverAllHH)
		SELECT 
			UI.UserId AS UserId
			,UI.FullName AS PlayerName
			,UI.UserEmail As UserEmail
			,UI.BirthDate AS BirthDate
			,UI.Height As Height
			,UI.Weight As Weight
			,UI.PhoneNumber As PhoneNumber
			,(CASE WHEN UI.[UserProfileImage] IS NOT NULL AND UI.[UserProfileImage] <> '' THEN @RootURL+UI.[UserProfileImage] ELSE '' END) AS UserProfileImage
			,UI.HighSchoolGraduation AS GradYear
			,C.StatusName AS UserStatusName	
			,C.LookUpName AS UserStatusLookUpName
			,LHH.TotalVelo AS TotalVelo
			,LHH.OverAllHH AS OverAllHH	
		FROM
			InviteesAttendance IA
		INNER JOIN
			EventMeta EM
			ON EM.EventMetaId = IA.EventMetaId
		INNER JOIN
			VW_UserProfile UI
			ON UI.UserId = IA.UserId 
		LEFT JOIN
			VW_LastTakeHHSummary LHH
			ON IA.EventMetaId = LHH.EventMetaId
			AND IA.UserId = LHH.UserId
		LEFT JOIN
			VWOrgUserLatestStatus VLS
			ON VLS.UserId = IA.UserId
			AND VLS.OrganizationId = EM.OwnerOrganizationId
		LEFT JOIN	
			ContractStatus C
			ON C.StatusId = VLS.UserStatusId
			AND C.DeletedDate IS NULL
		WHERE
			IA.EventMetaId = @EventMetaId
			AND UI.EditionCategoryShortName = 'PL'
			AND IA.IsSignUped = 1 
			AND IA.DeletedDate IS NULL;
	END;
	ELSE -- IF Signup required is false
	BEGIN
		-- SELECTING EventAccepted Player 
		INSERT INTO #Tmp_HHPlayer
		(UserId, PlayerName,UserEmail, BirthDate, Height, Weight,  PhoneNumber,UserProfileImage, GradYear
			,UserStatusName, UserStatusLookUpName, TotalVelo, OverAllHH)
		SELECT 
			UI.UserId AS UserId
			,UI.FullName AS PlayerName
			,UI.UserEmail As UserEmail
			,UI.BirthDate AS BirthDate
			,UI.Height As Height
			,UI.Weight As Weight
			,UI.PhoneNumber As PhoneNumber
			,(CASE WHEN UI.[UserProfileImage] IS NOT NULL AND UI.[UserProfileImage] <> '' THEN @RootURL+UI.[UserProfileImage] ELSE '' END) AS UserProfileImage
			,UI.HighSchoolGraduation AS GradYear
			,C.StatusName AS UserStatusName	
			,C.LookUpName AS UserStatusLookUpName
			,LHH.TotalVelo AS TotalVelo
			,LHH.OverAllHH AS OverAllHH	
		FROM
			InviteesAttendance IA
		INNER JOIN
			EventMeta EM
			ON EM.EventMetaId = IA.EventMetaId
		INNER JOIN
			VW_UserProfile UI
			ON UI.UserId = IA.UserId 
		LEFT JOIN
			VW_LastTakeHHSummary LHH
			ON IA.EventMetaId = LHH.EventMetaId
			AND IA.UserId = LHH.UserId
		LEFT JOIN
			VWOrgUserLatestStatus VLS
			ON VLS.UserId = IA.UserId
			AND VLS.OrganizationId = EM.OwnerOrganizationId
		LEFT JOIN	
			ContractStatus C
			ON C.StatusId = VLS.UserStatusId
			AND C.DeletedDate IS NULL
		WHERE
			IA.EventMetaId = @EventMetaId
			AND UI.EditionCategoryShortName = 'PL'
			AND IA.AcceptEvent = 1 
			AND IA.DeletedDate IS NULL;

		-- selecting player from team invited
		INSERT INTO #Tmp_HHPlayer
		(UserId, PlayerName,UserEmail, BirthDate, Height, Weight,  PhoneNumber,UserProfileImage, GradYear
			,UserStatusName, UserStatusLookUpName, TotalVelo, OverAllHH)
		SELECT 
			UI.UserId AS UserId
			,UI.FullName AS PlayerName
			,UI.UserEmail As UserEmail
			,UI.BirthDate AS BirthDate
			,UI.Height As Height
			,UI.Weight As Weight
			,UI.PhoneNumber As PhoneNumber
			,(CASE WHEN UI.[UserProfileImage] IS NOT NULL AND UI.[UserProfileImage] <> '' THEN @RootURL+UI.[UserProfileImage] ELSE '' END) AS UserProfileImage
			,UI.HighSchoolGraduation AS GradYear
			,C.StatusName AS UserStatusName	
			,C.LookUpName AS UserStatusLookUpName
			,LHH.TotalVelo AS TotalVelo
			,LHH.OverAllHH AS OverAllHH	
		FROM
			[dbo].[EventInvitees] EI WITH (NOLOCK)
		INNER JOIN 
			[dbo].[OrgPlayer] OP WITH(NOLOCK)
			ON EI.InviteeCode = OP.PlayerId
		INNER JOIN
			VW_UserProfile UI
			ON UI.UserId = OP.UserId 
		LEFT JOIN
			VW_LastTakeHHSummary LHH
			ON EI.EventMetaId = LHH.EventMetaId
			AND UI.UserId = LHH.UserId
		LEFT JOIN
			VWOrgUserLatestStatus VLS
			ON VLS.UserId = UI.UserId
			AND VLS.OrganizationId = @OrganizationId
		LEFT JOIN	
			ContractStatus C
			ON C.StatusId = VLS.UserStatusId
			AND C.DeletedDate IS NULL
		WHERE
			EI.EventMetaId = @EventMetaId
			AND UI.EditionCategoryShortName = 'PL'
			AND EI.InviteeType = 'P' 
			AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_HHPlayer)
			AND EI.DeletedDate is NULL
			AND OP.DeletedDate IS NULL
		
		-- selecting player from team invited
		INSERT INTO #Tmp_HHPlayer
		(UserId, PlayerName,UserEmail, BirthDate, Height, Weight,  PhoneNumber,UserProfileImage, GradYear
			,UserStatusName, UserStatusLookUpName, TotalVelo, OverAllHH)
		SELECT 
			UI.UserId AS UserId
			,UI.FullName AS PlayerName
			,UI.UserEmail As UserEmail
			,UI.BirthDate AS BirthDate
			,UI.Height As Height
			,UI.Weight As Weight
			,UI.PhoneNumber As PhoneNumber
			,(CASE WHEN UI.[UserProfileImage] IS NOT NULL AND UI.[UserProfileImage] <> '' THEN @RootURL+UI.[UserProfileImage] ELSE '' END) AS UserProfileImage
			,UI.HighSchoolGraduation AS GradYear
			,C.StatusName AS UserStatusName	
			,C.LookUpName AS UserStatusLookUpName
			,LHH.TotalVelo AS TotalVelo
			,LHH.OverAllHH AS OverAllHH	
		FROM
			[dbo].[EventInvitees] EI WITH (NOLOCK)
		INNER JOIN
			[dbo].[OrgSeasonTeamRoster] OT WITH (NOLOCK)
			ON EI.InviteeCode = OT.SeasonTeamId					
		INNER JOIN 
			[dbo].[OrgPlayer] OP WITH(NOLOCK)
			ON OT.PlayerId = OP.PlayerId
		INNER JOIN
			VW_UserProfile UI
			ON UI.UserId = OP.UserId 
		LEFT JOIN
			VW_LastTakeHHSummary LHH
			ON EI.EventMetaId = LHH.EventMetaId
			AND UI.UserId = LHH.UserId
		LEFT JOIN
			VWOrgUserLatestStatus VLS
			ON VLS.UserId = UI.UserId
			AND VLS.OrganizationId = @OrganizationId
		LEFT JOIN	
			ContractStatus C
			ON C.StatusId = VLS.UserStatusId
			AND C.DeletedDate IS NULL
		WHERE
			EI.EventMetaId = @EventMetaId
			AND UI.EditionCategoryShortName = 'PL'
			AND (EI.InviteeType = 'T' OR @IsTeamEvent = 1 )
			AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_HHPlayer)
			AND EI.DeletedDate is NULL
			AND OT.DeletedDate IS NULL
			AND OP.DeletedDate IS NULL
			
			
		-- selecting player from Group invited
		INSERT INTO #Tmp_HHPlayer
		(UserId, PlayerName,UserEmail, BirthDate, Height, Weight,  PhoneNumber,UserProfileImage, GradYear
			,UserStatusName, UserStatusLookUpName, TotalVelo, OverAllHH)
		SELECT 
			UI.UserId AS UserId
			,UI.FullName AS PlayerName
			,UI.UserEmail As UserEmail
			,UI.BirthDate AS BirthDate
			,UI.Height As Height
			,UI.Weight As Weight
			,UI.PhoneNumber As PhoneNumber
			,(CASE WHEN UI.[UserProfileImage] IS NOT NULL AND UI.[UserProfileImage] <> '' THEN @RootURL+UI.[UserProfileImage] ELSE '' END) AS UserProfileImage
			,UI.HighSchoolGraduation AS GradYear
			,C.StatusName AS UserStatusName	
			,C.LookUpName AS UserStatusLookUpName
			,LHH.TotalVelo AS TotalVelo
			,LHH.OverAllHH AS OverAllHH	
		FROM
			[dbo].[EventInvitees] EI WITH (NOLOCK)
		INNER JOIN
			[dbo].[OrgGroup] OG WITH (NOLOCK)
			ON EI.InviteeCode = OG.OrgGroupId	
		INNER JOIN
			[dbo].[OrgGroupMember] OGM WITH (NOLOCK)
			ON OG.OrgGroupId = OGM.OrgGroupId				
		INNER JOIN 
			[dbo].[OrgPlayer] OP WITH(NOLOCK)
			ON OP.OrganizationId = OG.OrganizationId
			AND OP.UserId = OGM.UserId
		INNER JOIN
			VW_UserProfile UI
			ON UI.UserId = OP.UserId 
		LEFT JOIN
			VW_LastTakeHHSummary LHH
			ON EI.EventMetaId = LHH.EventMetaId
			AND UI.UserId = LHH.UserId
		LEFT JOIN
			VWOrgUserLatestStatus VLS
			ON VLS.UserId = UI.UserId
			AND VLS.OrganizationId = @OrganizationId
		LEFT JOIN	
			ContractStatus C
			ON C.StatusId = VLS.UserStatusId
			AND C.DeletedDate IS NULL
		WHERE
			EI.EventMetaId = @EventMetaId
			AND UI.EditionCategoryShortName = 'PL'
			AND EI.InviteeType = 'G'
			AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_HHPlayer)
			AND EI.DeletedDate is NULL
			AND OG.DeletedDate IS NULL
			AND OGM.DeletedDate IS NULL
			AND OP.DeletedDate IS NULL
			
		
		-- selecting player from Organization Event
		INSERT INTO #Tmp_HHPlayer
		(UserId, PlayerName,UserEmail, BirthDate, Height, Weight,  PhoneNumber,UserProfileImage, GradYear
			,UserStatusName, UserStatusLookUpName, TotalVelo, OverAllHH)
		SELECT 
			UI.UserId AS UserId
			,UI.FullName AS PlayerName
			,UI.UserEmail As UserEmail
			,UI.BirthDate AS BirthDate
			,UI.Height As Height
			,UI.Weight As Weight
			,UI.PhoneNumber As PhoneNumber
			,(CASE WHEN UI.[UserProfileImage] IS NOT NULL AND UI.[UserProfileImage] <> '' THEN @RootURL+UI.[UserProfileImage] ELSE '' END) AS UserProfileImage
			,UI.HighSchoolGraduation AS GradYear
			,C.StatusName AS UserStatusName	
			,C.LookUpName AS UserStatusLookUpName
			,LHH.TotalVelo AS TotalVelo
			,LHH.OverAllHH AS OverAllHH	
		FROM
			[dbo].[EventMeta] EM WITH (NOLOCK)
		INNER JOIN 
			[dbo].[OrgPlayer] OP WITH(NOLOCK)
			ON OP.OrganizationId = EM.OwnerOrganizationId
		INNER JOIN
			VW_UserProfile UI
			ON UI.UserId = OP.UserId 
		LEFT JOIN
			VW_LastTakeHHSummary LHH
			ON EM.EventMetaId = LHH.EventMetaId
			AND UI.UserId = LHH.UserId
		LEFT JOIN
			VWOrgUserLatestStatus VLS
			ON VLS.UserId = UI.UserId
			AND VLS.OrganizationId = @OrganizationId
		LEFT JOIN	
			ContractStatus C
			ON C.StatusId = VLS.UserStatusId
			AND C.DeletedDate IS NULL
		WHERE
			EM.EventMetaId = @EventMetaId
			AND EM.IsOrganizationEvent =  1
			AND UI.EditionCategoryShortName = 'PL'
			AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_HHPlayer)
			AND OP.DeletedDate IS NULL
			
	END;
	
	
	-- for shorting dynamically
	DECLARE @SQL NVARCHAR(MAX) = 
		N'INSERT INTO #Tmp_HHPlayer_Final (RowNumber,UserId, PlayerName,UserEmail, BirthDate, Height, Weight
		,  PhoneNumber,UserProfileImage, GradYear, UserStatusName, UserStatusLookUpName, TotalVelo, OverAllHH)
		SELECT 
		(ROW_NUMBER() OVER( ORDER BY '
		+ (CASE WHEN ISNULL(@Field,'') = '' THEN 'PlayerName' ELSE @Field END) + ' '+
		(CASE WHEN ISNULL(@Dir,'') = '' THEN 'ASC' ELSE @Dir END) +
		')) AS RowNumber, UserId, PlayerName,UserEmail, BirthDate, Height, Weight
		,  PhoneNumber,UserProfileImage, GradYear, UserStatusName, UserStatusLookUpName, TotalVelo, OverAllHH
		FROM #Tmp_HHPlayer'

		--print @sql
										
	EXECUTE sp_executeSQL      -- Dynamic T-SQL	
		@SQL
	
	Select * from #Tmp_HHPlayer_Final
	WHERE 
		(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
		AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	ORDER BY RowNumber
	
	SELECT @LatestRetakeId = MAX(RetakeId)  , @LatestRetakeNo = MAX(RetakeNo), @LatestRetakeDate = Max(RetakeDate) 
	FROM 
		HitterHandiCapRetake HR 
	WHERE 
		HR.EventMetaId = @EventMetaId;
	
	SELECT @LatestRetakeId  AS LatestRetakeId, ISNULL(@LatestRetakeNo,0) AS LatestRetakeNo, @LatestRetakeDate AS LatestRetakeDate
	
	
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #Tmp_HHPlayer_Final

	-- ONLY WHEN SHOW ALL IS 0
	IF @ShowAll <> 1 
	BEGIN
		SELECT
		@PageNumber AS PageNumber
		,@PageSize AS PageSize
		,@TotalRecords AS TotalRecords
		,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END;
	
	DROP TABLE #Tmp_HHPlayer_Final;
	DROP TABLE #Tmp_HHPlayer;
	
	
END;