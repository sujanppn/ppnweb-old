
/* This procedure is used to get default game roster at first time from Season Team Roster
Created by:      Manoj Kumar Shrestha
Created Date:    25-Aug-2015
Desc:            To Get Data From [dbo].[sp.DefaultGameRoster.GetDetailsByID] 
Test: 
EXEC [dbo].[sp.DefaultGameRoster.GetDetailsById]
@GameRosterId = 1228,
@RootURL = 'http://localhost:81',
@UserId=3


*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.DefaultGameRoster.GetDetailsById]
(
	@GameRosterId BIGINT
	,@RootURL VARCHAR(200) = ''
	,@UserId INT
) AS 

BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @SeasonTeamId INT
	
	SELECT @SeasonTeamId = SeasonTeamId
	FROM
		[dbo].[GameRoster] WITH (NOLOCK)
	WHERE 
		GameRosterId = @GameRosterId
		AND DeletedDate IS NULL;

-- BEGIN OF ROLES VERIFICATION
	-- GET LIST OF ALL THE USER ROLES
	-- CHECK ROLES BY ACTION, IF NOT ALLOWED RETURN WITH ERROR MESSAGE 
	CREATE TABLE #REQUEST_ROLES(Season_Org_Id INT,RoleId INT, RoleName VARCHAR(60), CategoryType VARCHAR(25))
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
	DECLARE @SuperRoleType VARChAR(60) = ''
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


/*
-- Populate Lookup List based on OrderList value
SELECT 
	items
INTO #LookupList
FROM [dbo].[SplitBy](@OrderList,',')
*/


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

	/*SELECT
		STC.[TeamCoachId]
		,STC.[SeasonTeamId]
		,STC.[CoachId]
		,(UI.FirstName +' ' + UI.LastName ) AS FullName
		,OC.[UserId] AS UserId
		,STC.[CoachTitle] AS CoachTitle
		, UR.DisplayName AS CoachTitleFull
		, UR.DisplayOrder AS DisplayOrder
		--,ISNULL(CS.Speciality,'') AS Speciality
		,ISNULL(OC.ReportTo,0) AS ReportTo
		,CASE WHEN  UI_R.FirstName IS NULL THEN '' ELSE  UI_R.FirstName +' ' + UI_R.LastName END  AS ReportTo_FullName
		,MT.[ShortName] AS CoachType
		,UI.UserEmail
		,ISNULL(UP.PhoneNumber,'') AS PhoneNumber
		,CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END AS UserProfileImage
	INTO #TeamCoachDetails
	FROM 
		[dbo].[SeasonTeamCoach] STC WITH(NOLOCK)
	INNER JOIN 
		[dbo].[OrganizationCoach] OC WITH(NOLOCK) ON STC.CoachId = OC.CoachId
	INNER JOIN 
		[dbo].[UserInfo] UI WITH(NOLOCK) ON UI.UserId = OC.UserId
	INNER JOIN 
		[dbo].[UserProfile] UP WITH(NOLOCK) ON UP.UserId = OC.UserId
	--LEFT JOIN 
	--	[dbo].[CoachWiseSpeciality] CWS WITH(NOLOCK) ON CWS.CoachSpecialityId = ''--STC.CoachSpecialityId
	--LEFT JOIN 
	--	[dbo].[CoachSpeciality] CS WITH(NOLOCK) ON CWS.SpecialityId = CS.SpecialityId
	LEFT JOIN 	
		[dbo].[UserInfo] UI_R WITH(NOLOCK) ON UI_R.UserId = OC.ReportTo
	LEFT JOIN 
		[dbo].[MemberType] MT WITH(NOLOCK) ON MT.MemberTypeId = OC.MemberTypeId
	LEFT JOIN
		[dbo].[UserRole] UR WITH (NOLOCK)
		ON STC.CoachTitle = UR.ShortName					

	--LEFT JOIN 
	--	[dbo].[OrgCoachTitle] OCT WITH(NOLOCK) ON OCT.CoachTitleId = OC.CoachTitleId
	WHERE 
		STC.DeletedDate IS NULL
		AND OC.DeletedDate IS NULL
		AND UI.DeletedDate IS NULL
		--AND UP.DeletedDate IS NULL
		--AND CS.DeletedDate IS NULL
		--AND OC.SportsId = @SportsId
		--AND OC.OrganizationId = @OrganizationId
		AND STC.SeasonTeamId =  @SeasonTeamId
	--	AND UR.CategoryType = 'SEASON'
		AND UR.DeletedDate IS NULL;
		*/
	SELECT
		GRC.[GameRosterCoachId]
		, GRC.GameRosterId
		,GRC.[CoachId]
		,GR.SeasonTeamId
		,(UI.FirstName +' ' + UI.LastName ) AS FullName
		,OC.[UserId] AS UserId
		,GRC.[CoachTitle] AS CoachTitle
		, UR.DisplayName AS CoachTitleFull
		, UR.DisplayOrder AS DisplayOrder
		--,ISNULL(CS.Speciality,'') AS Speciality
		,ISNULL(OC.ReportTo,0) AS ReportTo
		,CASE WHEN  UI_R.FirstName IS NULL THEN '' ELSE  UI_R.FirstName +' ' + UI_R.LastName END  AS ReportTo_FullName
		,MT.[ShortName] AS CoachType
		,UI.UserEmail
		,ISNULL(UP.PhoneNumber,'') AS PhoneNumber
		,CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END AS UserProfileImage
	INTO #TeamCoachDetails
	FROM 
		[dbo].[GameRosterCoach] GRC WITH(NOLOCK)
	INNER JOIN
		[dbo].[GameRoster] GR WITH (NOLOCK)
		ON GRC.GameRosterId = GR.GameRosterId
	INNER JOIN 
		[dbo].[OrganizationCoach] OC WITH(NOLOCK) ON GRC.CoachId = OC.CoachId
	INNER JOIN 
		[dbo].[UserInfo] UI WITH(NOLOCK) ON UI.UserId = OC.UserId
	INNER JOIN 
		[dbo].[UserProfile] UP WITH(NOLOCK) ON UP.UserId = OC.UserId
	LEFT JOIN 	
		[dbo].[UserInfo] UI_R WITH(NOLOCK) ON UI_R.UserId = OC.ReportTo
	LEFT JOIN 
		[dbo].[MemberType] MT WITH(NOLOCK) ON MT.MemberTypeId = OC.MemberTypeId
	LEFT JOIN
		[dbo].[UserRole] UR WITH (NOLOCK)
		ON GRC.CoachTitle = UR.ShortName					
	WHERE 
		GRC.GameRosterId =  @GameRosterId
		AND GRC.DeletedDate IS NULL
		AND OC.DeletedDate IS NULL
		AND  ISNULL(OC.ContractStatusId,0) NOT In (Select StatusId from
				ContractStatus where UseFor ='userstatus' AND StatusName IN ('inactiveUserstatus','releasedUserstatus'))
				
			
		AND UI.DeletedDate IS NULL
		AND UR.DeletedDate IS NULL;

	-- ORDER 0: Display OK Message
	SELECT * FROM [dbo].[MessageFormat] WHERE MsgCode = 'GET_OK'



	-- ORDER 1: SEASON TEAM DETAILS ON ONE ROW
			-- Get Data for OrgSeason Team With Details
			-- Populate Sponsor as JSON value
			--DECLARE @OrgSponsorJSON VARCHAR(8000) = ''
			
			/*DECLARE @SeasonSponsorJSON VARCHAR(8000) = '['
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
					FOR XML PATH('')),2,200000),'');

					SET @SeasonSponsorJSON+=']'*/

			SELECT
				ISNULL(O.[SeasonTeamId],0) AS SeasonTeamId
				--,ISNULL(O.[SeasonYear],0) AS SeasonYear
				,OS.OrganizationId
				,OS.SeasonStartDate AS SeasonStart
				,OS.SeasonEndDate AS SeasonEnd
				,ISNULL(O.[SeasonId],0) AS SeasonId
				, OS.SeasonName 				
				, O.SeasonTeamName
				,ISNULL(O.TeamColor,O.TeamColor) AS TeamColor
				,O.Gender AS Gender
				--,ISNULL(OT.[PlayLevelId],0) AS PlayLevelId
				--,ISNULL(PL.[ShortName],'') AS PlayLevelShortName
				--,ISNULL(OT.[AgeGroupId],0) AS AgeGroupId
				--,ISNULL(AG.[ShortName],'') AS AgeGroupShortName
				,ISNULL(O.[TeamCode],'') AS TeamCode
				,ISNULL(VCI.UserEmail,'') AS UserMail
				--,ISNULL(ISNULL(VCI.PhoneNumber,VCI.CellNumber),'') AS TeamPhone
				,ISNULL(HCDetails.UserEmail,'') AS TeamMail
				,ISNULL(HCDetails.PhoneNumber,'') AS TeamPhone
				,ISNULL(O.[AllowCreateRoster],1) AS AllowCreateRoster
				,ISNULL(O.PlayingCategoryId,0) AS PlayingCategoryId
				,ISNULL(PC.PlayingCategoryName,'') AS PlayingCategoryName
				--,ISNULL(@OrgSponsorJSON ,'') AS OrgSponsorJSON
				--,ISNULL(@SeasonSponsorJSON ,'') AS SeasonSponsorJSON
				,ISNULL(PC.MinRosterSize,0) AS MinRosterSize
				,IsNULL(PC.MaxRosterSize,0) AS MaxRosterSize
				,O.RosterCreateDate AS RosterCreateDate
				--,ISNULL(O.[RosterPhoto],'') AS RosterPhoto
				,CASE WHEN O.[RosterPhoto] IS NOT NULL AND O.[RosterPhoto] <> '' THEN @RootURL+O.[RosterPhoto] ELSE '' END AS RosterPhoto
				, (CASE WHEN O.[RosterStatus] = 'N' THEN 'New' WHEN O.[RosterStatus] = 'S'  THEN 'Saved' 
					WHEN O.[RosterStatus] = 'P' THEN 'Pending For Approval' WHEN O.[RosterStatus] = 'A'  THEN 'Approved'
					WHEN O.[RosterStatus] = 'R' THEN 'Rejected' ELSE 'New' END) AS RosterStatus
				,ISNULL(O.[IsActive],1) AS IsActive
				,ISNULL(O.SeasonTeamName,'') AS SeasonTeamName
				,ISNULL(O.League,'') AS League
				,ISNULL(OI.GoverningOrganization,'') AS GoverningOrganization
				,(SELECT ISNULL(FirstName + ' '+ LastName, FirstName) FROM UserInfo UI WITH (NOLOCK) WHERE UserId = O.CreatedBy) AS CreatedBy
				,ISNULL(O.CreatedDate,'') AS CreatedDate
				,(SELECT ISNULL(FirstName + ' '+ LastName, FirstName) FROM UserInfo UI WITH (NOLOCK) WHERE UserId = O.UpdatedBy) AS UpdatedBy
				,ISNULL(O.UpdatedDate,'') AS UpdatedDate
				,ISNULL(@SuperRoleType ,'') AS PrimaryRoleType
				,ISNULL(@SuperCategory,'') AS PrimaryRoleCategory
				 ,R.RoleName
				,R.CategoryType
			FROM 
				[dbo].[OrgSeasonTeam] O  WITH(NOLOCK) 
			INNER JOIN [dbo].[OrgSeason] OS WITH(NOLOCK)
				ON O.SeasonId = OS.SeasonId
			LEFT JOIN [dbo].[VW_CoachInfo] VCI WITH (NOLOCK)
				ON O.CoachId = VCI.CoachId
			INNER JOIN 
				[dbo].[PlayingCategory] PC WITH(NOLOCK) ON PC.PlayingCategoryId = O.PlayingCategoryId
				
			INNER JOIN 
				[dbo].[OrganizationInfo] OI WITH(NOLOCK) ON OI.OrganizationId = O.OrganizationId
			LEFT JOIN 
				#REQUEST_ROLES R ON (R.Season_Org_Id = O.SeasonTeamId AND R.CategoryType = 'SEASON'
										AND R.RoleName IN ('Season_Assistant_Coach','Season_Head_Coach','Season_Team_Manager')
									)
			/*LEFT JOIN [dbo].[AgeGroup] AG WITH(NOLOCK)
				ON AG.GroupId = O.AgeGroupId
			LEFT JOIN [dbo].[PlayLevel] PL WITH(NOLOCK)
				ON PL.PlayLevelId = O.PlayLevelId*/
			LEFT JOIN 
				(SELECT	
					*
				FROM 
					#TeamCoachDetails 
				WHERE CoachTitle = 'HC'
				) HCDetails
				ON HCDetails.SeasonTeamId = O.SeasonTeamId

			WHERE 
				O.SeasonTeamId = @SeasonTeamId
				AND O.DeletedDate IS NULL
				AND OS.DeletedDate IS NULL
				AND PC.DeletedDate IS NULL
	---=========== ORDER 2 : GAME ROSTER OR EVENT DETAIL =============
	SELECT EM.EventTitle, EM.StartDate, EM.EndDate, EM.Opponent, EM.Location, GR.GameRosterStatus
	FROM 
		GameRoster GR WITH (NOLOCK)
	INNER JOIN
		EventMeta EM WITH (NOLOCK)
		ON GR.GameRosterId = EM.EventMetaId
	WHERE 
		GR.GameRosterId = @GameRosterId
			
			-- ORDER 2: COACH DETAILS AS LIST
			-- Get data for season team Coaches
			SELECT * FROM #TeamCoachDetails ORDER BY DisplayOrder;
			
			-- ORDER 3: GET SEASON ROSTER DETAILS
			EXEC [dbo].[sp.OrgSeasonTeamRosterPlayerPosition.Get]
				@SeasonTeamId =@SeasonTeamId
				,@RootURL = @RootURL
				,@ShowAll = 1

	

	
		-- ORDER 4: GET SEASON ROSTER DETAILS
	
	EXEC [dbo].[sp.OrgSeasonTeamRoster.Get]
		@SeasonTeamId =@SeasonTeamId
		,@RootURL = @RootURL
		,@ShowAll = 1

						
	-- ORDER 5: GET SEASON ROSTER POSITION DETAILS
		SELECT * FROM [dbo].[view_GameRosterAvailablePlayer]
			WHERE LastSeasonTeamId = @SeasonTeamId;

	-- ORDER 6: GET SPORTS WISE POSITION
	EXEC [dbo].[sp.SportsPosition.Get]
		@SeasonTeamId = @SeasonTeamId
		,@ShowAll = 1

	---- ORDER 7: GET LIneUp CART Details for Season
	EXEC [dbo].[sp.LineUpCard.Get]
		@SeasonTeamId = @SeasonTeamId
		,@RootURL = @RootURL
		,@ShowAll = 1
	
			
		
	
END


