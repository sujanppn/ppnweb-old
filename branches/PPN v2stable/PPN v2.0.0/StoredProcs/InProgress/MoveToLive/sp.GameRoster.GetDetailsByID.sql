

/*
Created by:      Manoj Kumar Shrestha
Created Date:    20-Aug-2015
Desc:            To Get Data From [dbo].[sp.GameRoster.GetDetailsByID] 

Test: 
EXEC [dbo].[sp.GameRoster.GetDetailsByID]
@GameRosterId = 3257,
@RootURL = 'http://localhost',
@UserId=3,
@OrderList  = 'ALL'


*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.GameRoster.GetDetailsById]
(
	@GameRosterId BIGINT
	,@RootURL VARCHAR(200) = ''
	,@OrderList VARCHAR(20) = 'ALL'
	,@UserId INT
) AS 

BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

--======== SELECTING SEASONTEAMID =========
	DECLARE @SeasonTeamId INT;
	SELECT @SeasonTeamId = SeasonTeamId 
	FROM 
		[dbo].[GameRoster] WITH (NOLOCK)
	WHERE 
		GameRosterId = @GameRosterId;

-- BEGIN OF ROLES VERIFICATION
	-- GET LIST OF ALL THE USER ROLES
	-- CHECK ROLES BY ACTION, IF NOT ALLOWED RETURN WITH ERROR MESSAGE 
	CREATE TABLE #REQUEST_ROLES(Season_Org_Id INT,RoleId INT, RoleName VARCHAR(60), CategoryType VARCHAR(25))

	INSERT INTO  #REQUEST_ROLES(Season_Org_Id, RoleId, RoleName, CategoryType)
	EXEC [dbo].[sp.RolesByUser.Get] 
		@RequestingUserId = @UserId
		,@SeasonTeamId = @SeasonTeamId

	--select * from #REQUEST_ROLES

	-- If table #REQUEST_ROLES Doesn't contain any data related to ORGANIZATION category Type
	-- Then the user has no rights to view data from another organization. 
	-- Display unauthorized error.

	IF NOT EXIsTS (SELECT 1 FROM #REQUEST_ROLES WHERE CategoryType = 'ORGANIZATION')
		BEGIN
			SELECT * FROM [dbo].[MessageFormat] WHERE [MsgCode] = 'GET_ORG_AUTH_ERR'
			RETURN;
		END
	

	DECLARE @CanEdit BIT = NULL
	DECLARE @SuperRoleType VARCHAR(60) = ''
	DECLARE @SuperCategory VARCHAR(20) = ''
	SELECT TOP 1 
		@CanEdit = 1
		,@SuperRoleType = UR.RoleName 
		,@SuperCategory = RR.CategoryType
	FROM #REQUEST_ROLES RR
	INNER JOIN [dbo].[UserRole] UR WITH(NOLOCK) ON UR.RoleName = RR.RoleName
	WHERE 
		RR.CategoryType = 'ORGANIZATION' AND UR.ShortName IN ('RC','OA')
		AND DeletedDate IS NULL
		OrDER BY UR.DisplayOrder



	-- Populate Lookup List based on OrderList value
	SELECT 
		items
	INTO #LookupList
	FROM [dbo].[SplitBy](@OrderList,',')



	-- Get Basic Info 
	DECLARE @OrganizationId INT = 0
	DECLARE @SportsId INT = 0

	SELECT 
		@OrganizationId = O.OrganizationId
		,@SportsId = O.SportsId
	FROM 
		[dbo].[OrgSeasonTeam] O  WITH(NOLOCK) 
	INNER JOIN [dbo].[OrgSeason] OS WITH(NOLOCK)
		ON O.SeasonId = OS.SeasonId
	WHERE 
		O.SeasonTeamId = @SeasonTeamId
		AND O.DeletedDate IS NULL
		AND OS.DeletedDate IS NULL;




-- Populate Coach details to Temporary table and finally display in second order
-- TeamPhone & TeamEmail requires information from HeadCoach hence should be populated from HC rather than letting user insert to table.

	CREATE TABLE #TeamCoachDetails
	(
		RowNumber INT
		,GameRosterCoachId INT
		,SeasonTeamId	INT
		,CoachId	INT
		,UserId		INT
		,FullName 	VARCHAR(100)
		,CoachTitle	VARCHAR(5)
		,CoachTitleFull	VARCHAR(30)
		,DisplayOrder 	INT
		,PhoneNumber	VARCHAR(25)
		,CoachType		VARCHAR(5)
		,UserEmail		VARCHAR(300)
		,ReportTo		INT
		,ReportTo_FullName VARCHAR(100)
		,UserProfileImage VARCHAR(MAX)
	);

	INSERT INTO #TeamCoachDetails
	(RowNumber, GameRosterCoachId, SeasonTeamId, CoachId, UserId, FullName, CoachTitle
	, CoachTitleFull, DisplayOrder, PhoneNumber, CoachType, UserEmail,ReportTo,  ReportTo_FullName, UserProfileImage)
	EXEC [dbo].[sp.GameRosterCoach.Get]
	@GameRosterId = @GameRosterId 
	,@RootURL = @RootURL
	,@RequestingUserId = @UserId


	-- ORDER 0: Display OK Message
	SELECT * FROM [dbo].[MessageFormat] WHERE MsgCode = 'GET_OK'

	
			
			DECLARE @SeasonSponsorJSON VARCHAR(8000) = '['
			SELECT
				@SeasonSponsorJSON  +=  ISNULL(SUBSTRING(
					(SELECT ',' 
								+ '{"Id":' +  CAST( ISNULL(O.[OrgSponsorId],0) AS VARCHAR(4)) +',' 
								+ '"Value":' + '"' + ISNULL(O.[SponsorName] ,'') + '" }'
					FROM
						[dbo].[SeasonTeamSponsor] OS WITH(NOLOCK)
					INNER JOIN 
						[dbo].[OrgSponsor] O WITH(NOLOCK) ON O.[OrgSponsorId] = OS.OrgSponsorId
					WHERE 
						OS.DeletedDate IS NULL
						AND OS.DeletedDate IS NULL
						AND OS.SeasonTeamId = @SeasonTeamId
					ORDER BY O.OrgSponsorId
					FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),2,200000),'');

					SET @SeasonSponsorJSON+=']'
			IF @SeasonSponsorJSON IS NULL
				SET @SeasonSponsorJSON = '[]';
	
	--********** SEASON TEAM DETAILS NOT REQUIRED IN GAME ROSTER DETAILS ********
	---- ORDER 1: SEASON TEAM DETAILS ON ONE ROW
	---- Get Data for OrgSeason Team With Details
	---- Populate Sponsor as JSON value
	----DECLARE @OrgSponsorJSON VARCHAR(8000) = ''


	--SELECT
	--	ISNULL(O.[SeasonTeamId],0) AS SeasonTeamId
	--	--,ISNULL(O.[SeasonYear],0) AS SeasonYear
	--	,OS.OrganizationId
	--	,OS.SeasonStartDate AS SeasonStart
	--	,OS.SeasonEndDate AS SeasonEnd
	--	,ISNULL(O.[SeasonId],0) AS SeasonId
	--	, OS.SeasonName 		
	--	, O.SeasonTeamName
	--	,ISNULL(O.TeamColor,O.TeamColor) AS TeamColor
	--	,O.Gender AS Gender
	--	--,ISNULL(OT.[PlayLevelId],0) AS PlayLevelId
	--	--,ISNULL(PL.[ShortName],'') AS PlayLevelShortName
	--	--,ISNULL(OT.[AgeGroupId],0) AS AgeGroupId
	--	--,ISNULL(AG.[ShortName],'') AS AgeGroupShortName
	--	,ISNULL(O.[TeamCode],'') AS TeamCode
	--	,ISNULL(VCI.UserEmail,'') AS UserMail
	--	--,ISNULL(ISNULL(VCI.PhoneNumber,VCI.CellNumber),'') AS TeamPhone
	--	,ISNULL(HCDetails.UserEmail,'') AS TeamMail
	--	,ISNULL(HCDetails.PhoneNumber,'') AS TeamPhone
	--	,ISNULL(O.[AllowCreateRoster],1) AS AllowCreateRoster
	--	,ISNULL(O.PlayingCategoryId,0) AS PlayingCategoryId
	--	,ISNULL(PC.PlayingCategoryName,'') AS PlayingCategoryName
	--	--,ISNULL(@OrgSponsorJSON ,'') AS OrgSponsorJSON
	--	,ISNULL(@SeasonSponsorJSON ,'') AS SeasonSponsorJSON
	--	,ISNULL(PC.MinRosterSize,0) AS MinRosterSize
	--	,IsNULL(PC.MaxRosterSize,0) AS MaxRosterSize
	--	,O.RosterCreateDate AS RosterCreateDate
	--	--,ISNULL(O.[RosterPhoto],'') AS RosterPhoto
	--	,CASE WHEN O.[RosterPhoto] IS NOT NULL AND O.[RosterPhoto] <> '' THEN @RootURL+O.[RosterPhoto] ELSE '' END AS RosterPhoto
	--	, (CASE WHEN O.[RosterStatus] = 'N' THEN 'New' WHEN O.[RosterStatus] = 'S'  THEN 'Saved' 
	--		WHEN O.[RosterStatus] = 'P' THEN 'Pending For Approval' WHEN O.[RosterStatus] = 'A'  THEN 'Approved'
	--		WHEN O.[RosterStatus] = 'R' THEN 'Rejected' ELSE 'New' END) AS RosterStatus
	--	,ISNULL(O.[IsActive],1) AS IsActive
	--	,ISNULL(O.SeasonTeamName,'') AS SeasonTeamName
	--	,ISNULL(O.League,'') AS League
	--	,ISNULL(OI.GoverningOrganization,'') AS GoverningOrganization
	--	,(SELECT ISNULL(FirstName + ' '+ LastName, FirstName) FROM UserInfo UI WITH (NOLOCK) WHERE UserId = O.CreatedBy) AS CreatedBy
	--	,ISNULL(O.CreatedDate,'') AS CreatedDate
	--	,(SELECT ISNULL(FirstName + ' '+ LastName, FirstName) FROM UserInfo UI WITH (NOLOCK) WHERE UserId = O.UpdatedBy) AS UpdatedBy
	--	,ISNULL(O.UpdatedDate,'') AS UpdatedDate
	--	,ISNULL(@SuperRoleType ,'') AS PrimaryRoleType
	--	,ISNULL(@SuperCategory,'') AS PrimaryRoleCategory
	--	 ,R.RoleName
	--	,R.CategoryType
	--	, ISNULL(O.DefaultFormation,'') AS DefaultFormation
	--FROM 
	--	[dbo].[OrgSeasonTeam] O  WITH(NOLOCK) 
	--INNER JOIN [dbo].[OrgSeason] OS WITH(NOLOCK)
	--	ON O.SeasonId = OS.SeasonId
	--LEFT JOIN [dbo].[VW_CoachInfo] VCI WITH (NOLOCK)
	--	ON O.CoachId = VCI.CoachId
	--INNER JOIN 
	--	[dbo].[PlayingCategory] PC WITH(NOLOCK) ON PC.PlayingCategoryId = O.PlayingCategoryId
		
	--INNER JOIN 
	--	[dbo].[OrganizationInfo] OI WITH(NOLOCK) ON OI.OrganizationId = O.OrganizationId
	--LEFT JOIN 
	--	#REQUEST_ROLES R ON (R.Season_Org_Id = O.SeasonTeamId AND R.CategoryType = 'SEASON'
	--							AND R.RoleName IN ('Season_Assistant_Coach','Season_Head_Coach','Season_Team_Manager')
	--						)
	--/*LEFT JOIN [dbo].[AgeGroup] AG WITH(NOLOCK)
	--	ON AG.GroupId = O.AgeGroupId
	--LEFT JOIN [dbo].[PlayLevel] PL WITH(NOLOCK)
	--	ON PL.PlayLevelId = O.PlayLevelId*/
	--LEFT JOIN 
	--	(SELECT	
	--		*
	--	FROM 
	--		#TeamCoachDetails 
	--	WHERE CoachTitle = 'HC'
	--	) HCDetails
	--	ON HCDetails.SeasonTeamId = O.SeasonTeamId

	--WHERE 
	--	O.SeasonTeamId = @SeasonTeamId
	--	AND O.DeletedDate IS NULL
	--	AND OS.DeletedDate IS NULL
	--	AND PC.DeletedDate IS NULL
				
	---=========== ORDER 2 : GAME ROSTER OR EVENT DETAIL =============

	SELECT EM.EventMetaId, EM.EventTitle, EM.StartDate, EM.EndDate, EM.Opponent, EM.AllDayFlag
	,CAST([TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (EM.EventTimeZone,EM.[StartDate])  AS DATETIME) AS StartDateWithTimeZone
	,CAST([TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (EM.EventTimeZone,EM.[EndDate]) AS DATETIME) AS EndDateWithTimeZone
	,[dbo].[Fn.EventLocation.Get](EM.EventMetaId) AS Location
	,EM.EventTimeZone
	,(CASE WHEN GR.GameRosterStatus = 'N' THEN 'New' WHEN GR.GameRosterStatus = 'S'  THEN 'Saved' 
		WHEN GR.GameRosterStatus = 'P' THEN 'Pending For Approval' WHEN GR.GameRosterStatus = 'A'  THEN 'Approved'
		WHEN GR.GameRosterStatus = 'R' THEN 'Rejected' ELSE 'New' END) AS GameRosterStatus,
	GR.RosterFormation,
	OST.DefaultFormation,
	OST.SeasonTeamId, OST.SeasonTeamName,
	(CASE WHEN OST.RosterPhoto IS NOT NULL AND OST.RosterPhoto <> '' THEN @RootURL + OST.RosterPhoto ELSE 
		@RootURL + O.ProfilePhoto END) AS RosterPhoto,
	ISNULL(OST.TeamColor,'') AS TeamColor,
	ISNULL(PC.MinRosterSize,0) AS MinRosterSize,
	ISNULL(PC.MaxRosterSize,0) AS MaxRosterSize,
	(SELECT ISNULL(FirstName + ' '+ LastName, FirstName) FROM UserInfo UI WITH (NOLOCK) WHERE UserId = ISNULL( GR.UpdatedBy, GR.CreatedBy))  AS UpdatedBy
	,ISNULL(GR.UpdatedDate, GR.CreatedDate) AS UpdatedDate
	FROM 
		GameRoster GR WITH (NOLOCK)
	INNER JOIN
		EventMeta EM WITH (NOLOCK)
		ON GR.GameRosterId = EM.EventMetaId
	INNER JOIN
		OrgSeasonTeam OST WITH (NOLOCK)
		ON OST.SeasonTeamId = GR.SeasonTeamId
	INNER JOIN
		OrganizationInfo O WITH (NOLOCK)
		ON OST.OrganizationId = O.OrganizationId
	INNER JOIN 
		[dbo].[PlayingCategory] PC WITH (NOLOCK) 
		ON PC.PlayingCategoryId = OST.PlayingCategoryId
	LEFT JOIN
		[dbo].[EventMetaLocation] EML WITH (NOLOCK)
		ON EML.EventMetaId = EM.EventMetaId
	LEFT JOIN
		[dbo].[Location] L WITH (NOLOCK)
		ON L.LocationId = EML.LocationId
	LEFT JOIN
		[dbo].[StateProvince] SP WITH (NOLOCK)
		ON SP.StateId = L.StateId
	/*LEFT JOIN
		GMGameStat GS WITH (NOLOCK)
		ON GR.GameRosterId = GS.GameRosterId
		AND GS.DeletedDate IS NULL*/
	WHERE 
		GR.GameRosterId = @GameRosterId
			
			-- ORDER 2: COACH DETAILS AS LIST
			-- Get data for season team Coaches
			SELECT * FROM #TeamCoachDetails ORDER BY DisplayOrder;
			
			-- ORDER 8: GET Game ROSTER Player WITH MULTIPLE-POSITIONS
			
			--====GET Game ROSTER Player POSITION DETAILS INTO TEMPTABLE
			Create Table #Tmp_PlayerRosterPositions 
			(
				RowNumber INT,
				GamePlayerPositionId INT,
				PlayerId INT,
				UserId INT,
				UserFullName VARCHAR(512),
				DisplayName VARCHAR(512),
				GraduationYear VARCHAR(512),
				UserProfileImage VARCHAR(MAX),
				PositionId INT, 
				PositionName VARCHAR(100),
				PositionPriority INT,
				PositionColor VARCHAR(12),
				ShortName VARCHAR(10),
				PlayerPosition VARCHAR(100),
				PlayerHitterType VARCHAR(100),
				JerseyNumber VARCHAR(4),
				DominantJSON VARCHAR(MAX),
				PositionSerialNo INT
			)

			INSERT INTO #Tmp_PlayerRosterPositions
			EXEC [dbo].[sp.GameRosterPlayerPosition.Get]
				@GameRosterId =@GameRosterId
				,@RootURL = @RootURL
				,@ShowAll = 1

			SELECT PlayerId, UserId, UserFullName, DisplayName, UserProfileImage, JerseyNumber, DominantJSON, 
			STUFF((
				SELECT ', ' + ShortName FROM #Tmp_PlayerRosterPositions
				WHERE PlayerId = T.PlayerId
				FOR XML PATH(''), TYPE).value('.[1]', 'NVARCHAR(MAX)'), 1, 2, '') AS ShortNames, 
			STUFF((
				SELECT ', ' + PositionName FROM #Tmp_PlayerRosterPositions
				WHERE PlayerId = T.PlayerId
				FOR XML PATH(''), TYPE).value('.[1]', 'NVARCHAR(MAX)'), 1, 2, '') AS PositionNames
			FROM #Tmp_PlayerRosterPositions T
			GROUP BY PlayerId, UserId, UserFullName, DisplayName, UserProfileImage, JerseyNumber, DominantJSON

			
	
	--IF @OrderList IN( 'APPROVE','ALL')
	IF EXISTS (SELECT 1 FROM #LookupList WHERE items IN ('ALL'))
		BEGIN
			-- ORDER 3: GET SEASON ROSTER DETAILS
			--====GET Game ROSTER Player POSITION DETAILS FROM TEMPTABLE
			SELECT * FROM #Tmp_PlayerRosterPositions

			-- ORDER 4: GET Game ROSTER player DETAILS			
			EXEC [dbo].[sp.GameRosterPlayer.Get]
				@GameRosterId =@GameRosterId
				,@RootURL = @RootURL
				,@ShowAll = 1
								
			-- ORDER 5: GET Game ROSTER Available Player
			SELECT PlayerId, UserFullName, DisplayName
			, (CASE WHEN ISNULL([UserProfileImage],'')  <> '' THEN @RootURL+[UserProfileImage] ELSE '' END) AS UserProfileImage
			, LastSeasonTeamId, LastSeasonTeamName, GraduationYear, PlayerAge, AvailableState, DominantJSON,
				PlayerHitterType, PlayerPosition, LastPosition, JerseyNumber
				FROM [dbo].[view_GameRosterAvailablePlayer]
			WHERE LastSeasonTeamId = @SeasonTeamId;
			
			/*	EXEC [dbo].[sp.SeasonTeamAvailablePlayer]
				@SeasonTeamId =@SeasonTeamId
				,@RootURL = @RootURL
				,@ShowAll = 1
			*/

			-- ORDER 6: GET SPORTS WISE POSITION
			EXEC [dbo].[sp.SportsPosition.Get]
				@SeasonTeamId = @SeasonTeamId
				,@ShowAll = 1
			
			---- ORDER 7: GET LIneUp CART Details for Season
			EXEC [dbo].[sp.GameLineUpCard.Get]
				@GameRosterId = @GameRosterId
				,@RootURL = @RootURL
				,@ShowAll = 1
		END;
			
		
	
END


