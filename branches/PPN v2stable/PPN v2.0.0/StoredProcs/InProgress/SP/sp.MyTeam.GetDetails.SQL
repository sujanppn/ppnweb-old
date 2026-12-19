
/*
Created by: Prashant
Created Date:4/1/2015
Desc: Get My Teams Data

Test: 
EXEC [dbo].[sp.MyTeam.GetDetails]
	--@OrganizationID = 0
	@UserId  = 1517
	,@DefaultSeasonTeamId = 215
	,@PageNumber = 1
	,@RootUrl = 'http://localhost'
	,@PageSize = 2
	,@ShowDeleted = 1
	,@ShowAll = 1

*/


/*
Updated By: Manoj Kumar Shrestha
Change Log Date: 28-Aug-2017
Desc: UserLicense, PPNEdition table is not in use. So, EditionType and PPNStatus is null
*/


ALTER PROCEDURE [dbo].[sp.MyTeam.GetDetails]
(
	@UserId				INT
	--,@OrganizationId	INT = 0
	,@DefaultSeasonTeamId INT 
	,@RootURL			VARCHAR(200) = ''
	,@PageNumber		INT = 1
	,@ShowDeleted		SMALLINT = 0
	,@PageSize			INT = 20
	,@ShowAll			INT = 1

)AS
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @DefaultSportsId INT, @CurDate DATE = GETUTCDATE();
	DECLARE @TotalRecords INT = 0,@CutoffMonth	INT,@CutOffDay INT;;
	DECLARE @UserEditionCategoryName  VARCHAR(40) 
	DECLARE @IsEditableFlag BIT = 0 -- Initially false for player
	DECLARE @JerseyNumber INT;
	DECLARE @ContractStatus VARCHAR(100) = '', @OrganizationId INT , @SportsId INT;

	-- Check if Player Or Coach
	SELECT 
		@UserEditionCategoryName = EC.[EditionCategoryName]
	FROM 
		[dbo].[EditionCategory] EC WITH(NOLOCk)
	INNER JOIN 
		[dbo].[UserInfo] UI WITH(NOLOCk)  ON UI.EditionCategoryId = EC.EditionCategoryId
	WHERE 
		UI.UserId = @UserId
		AND UI.DeletedDate IS NULL
		AND EC.DeletedDate IS NULL
		
	
	-- 
	SELECT @OrganizationId = OI.OrganizationId, @SportsId = OI.DefaultSportsId
		,@CutoffMonth = OS.CutoffMonth, @CutOffDay = OS.CutOffDay
	FROM
		[dbo].[OrgSeasonTeam] OS WITH (NOLOCK)
	INNER JOIN 
		[dbo].[OrganizationInfo] OI WITH (NOLOCK)
		ON OI.OrganizationId = OS.OrganizationId
	WHERE
		OS.SeasonTeamId = @DefaultSeasonTeamId;
		
	-- Check if user is coach and current organization id falls under select user roles.
	IF (@UserEditionCategoryName = 'Coach')
		BEGIN

			-- {ON PROGRESS}
			-- 
			-- Set Editable to True
			SET @IsEditableFlag = 1
			Print 'On Progress'

			-- Set Jersey Number
			SELECT 
				@JerseyNumber = STC.JerseyNumber
			FROM 
				[dbo].[SeasonTeamCoach] STC WiTH(NOLOCK) 
			INNER JOIN 
				[dbo].[OrganizationCoach] OC WITH(NOLOCK) ON OC.CoachId = STC.CoachId
			WHERE
				STC.DeletedDate IS NULL
				AND OC.DeletedDate IS NULL
				AND OC.UserId = @UserId
				AND SeasonTeamId = @DefaultSeasonTeamId
			
			
		END
	ELSE
		BEGIN
			SELECT 
				@JerseyNumber = OsTR.[JerseyNumber]
			FROM 
				[dbo].[OrgSeasonTeamRoster] OSTR WITH(NOLOCK) 
			INNER JOIN 
				[dbo].[OrgPlayer] OP WITH(NOLOCK) ON OP.PlayerId = OSTR.PlayerId
			INNER  JOIN
				VWOrgUserLatestStatus VUL
				ON OP.OrganizationId = VUL.OrganizationId
				AND OP.UserId = VUL.UserId
			INNER JOIN 
				ContractStatus CS 
				ON VUL.UserStatusId = CS.StatusId 
				AND CS.DeletedDate IS NULL
			WHERE
				OP.UserId = @UserId
				AND SeasonTeamId = @DefaultSeasonTeamId
				AND CS.LookupName = 'activeUserstatus'
				--AND @CurDate BETWEEN VLS.EffectiveDate AND EffectiveToDate
				AnD OsTR.DeletedDate IS NULL
				AND OP.DeletedDate IS NULL
		END

	SELECT 
		@DefaultSportsId = OI.DefaultSportsId
	FROM [dbo].[OrgSeasonTeam] OST WITH(NOLOCK)
	INNER JOIN [dbo].[OrganizationInfo] OI WiTH(NOLOCK) ON OI.OrganizationId = OST.OrganizationId
	WHERE SeasonTeamId = @DefaultSeasonTeamId

	 print @DefaultSportsId


-- Populate Coach details to Temporary table and finally display in second order
-- TeamPhone & TeamEmail requires information from HeadCoach hence should be populated from HC rather than letting user insert to table.

	SELECT
		STC.[TeamCoachId]
		,STC.[SeasonTeamId]
		,STC.[CoachId]
		,(UI.FirstName +' ' + UI.LastName ) AS FullName
		,OC.[UserId]
		,STC.[CoachTitle]
		,UR.DisplayName AS CoachTitleFull
		,ISNULL(CS.Speciality,'') AS Speciality
		,ISNULL(OC.ReportTo,0) AS ReportTo
		,CASE WHEN  UI_R.FirstName IS NULL THEN '' ELSE  UI_R.FirstName +' ' + UI_R.LastName END  AS ReportTo_FullName
		,MT.[ShortName] AS CoachType
		,UI.UserEmail
		,ISNULL(UP.PhoneNumber,'') AS PhoneNumber
		,CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END AS UserProfileImage
		,UR.DisplayOrder
		,ISNULL(AVS.AvailState,'Available') AS AvailState
		,UU.ToDate AS ExpectedReturnDate
		,UU.Remarks AS UnAvailableNote
		--,UI.PHoneNUmber /*Implements later*/
	INTO #TeamCoachDetails
	FROM 
		[dbo].[SeasonTeamCoach] STC WITH(NOLOCK)
	INNER JOIN
		[dbo].[UserRole] UR WITH (NOLOCK)
		ON UR.ShortName = STC.CoachTitle
		AND UR.CategoryType = 'SEASON'
	INNER JOIN 
		[dbo].[OrganizationCoach] OC WITH(NOLOCK) ON STC.CoachId = OC.CoachId
	INNER JOIN 
		[dbo].[UserInfo] UI WITH(NOLOCK) ON UI.UserId = OC.UserId
	INNER JOIN 
		[dbo].[UserProfile] UP WITH(NOLOCK) ON UP.UserId = OC.UserId
	INNER  JOIN
		VWOrgUserLatestStatus VUL
		ON OC.OrganizationId = VUL.OrganizationId
		AND OC.UserId = VUL.UserId
	INNER JOIN 
		ContractStatus CS1 
		ON VUL.UserStatusId = CS1.StatusId 
		AND CS1.DeletedDate IS NULL
	LEFT JOIN
		UserUnavailableNote UU WITH (NOLOCK)
		ON UU.UserId = OC.UserId
		AND (UU.OrganizationId = @OrganizationId
			OR UU.SportsId = @SportsId)
		AND UU.FromDate <= @CurDate
		AND UU.ToDate >= @CurDate
	LEFT JOIN 
		[dbo].[AvailableState] AVS WITH(NOLOCK) 
		ON UU.AvailableId = AVS.AvailableId
		AND AVS.DeletedDate IS NULL
	LEFT JOIN 
		[dbo].[CoachWiseSpeciality] CWS WITH(NOLOCK) ON CWS.CoachSpecialityId = ''--STC.CoachSpecialityId
	LEFT JOIN 
		[dbo].[CoachSpeciality] CS WITH(NOLOCK) ON CWS.SpecialityId = CS.SpecialityId
	LEFT JOIN 	
		[dbo].[UserInfo] UI_R WITH(NOLOCK) ON UI_R.UserId = OC.ReportTo
	LEFT JOIN 
		[dbo].[MemberType] MT WITH(NOLOCK) ON MT.MemberTypeId = OC.MemberTypeId
	
	--LEFT JOIN 
	--	[dbo].[OrgCoachTitle] OCT WITH(NOLOCK) ON OCT.CoachTitleId = OC.CoachTitleId
	WHERE 
		 CS1.LookupName = 'activeUserstatus'
		--AND @CurDate BETWEEN VLS.EffectiveDate AND EffectiveToDate
		AND STC.DeletedDate IS NULL
		AND UR.DeletedDate IS NULL
		AND OC.DeletedDate IS NULL
		AND UI.DeletedDate IS NULL
		--AND UP.DeletedDate IS NULL
		AND CS.DeletedDate IS NULL
		--AND OC.SportsId = @SportsId
		--AND OC.OrganizationId = @OrganizationId
		AND STC.SeasonTeamId =  @DefaultSeasonTeamId
	ORDER BY UR.DisplayOrder

	print 'manoj1'


	-- Get Team Roster Details based on season team from the list. 
	SELECT
		ROW_NUMBER() OVER(ORDER BY UI.[FirstName])  AS RowNumber
		,UI.UserId
		,OP.PlayerId AS PlayerId
		,OSTR.SeasonTeamId
		,OSTR.JerseyNumber AS JerseyNumber
		,(UI.FirstName + ' '  + UI.LastName)  AS PlayerName
		,ISNULL(AVS.AvailState,'Available') AS AvailState
		,UU.ToDate AS ExpectedReturnDate
		,UU.Remarks AS UnAvailableNote
		,CASE WHEN UP.UserProfileImage IS NOT NULL THEN @RootURL+ UP.UserProfileImage ELSE '' END AS UserProfileImage
		--,(SELECT PositionName FROM [dbo].[Position] WITH (NOLOCK) WHERE PositionId = PP.PositionId)  AS  PlayerPositions
		, (SELECT TOP 1 P.PositionName
				   FROM 
						[dbo].[OrgSeasonTeamRosterPlayerPosition] PP WITH(NOLOCK)
					INNER JOIN 
						[dbo].[Position] P WITH(NOLOCK) 
						ON PP.PositionId = P.PositionId
					WHERE  PP.TeamRosterId =  OSTR.TeamRosterId
					AND PP.PlayerId= OP.PlayerId
					AND PP.DeletedDate IS NULL
					AND P.DeletedDate IS NULL
					ORDER BY PP.PositionPriority ASC) AS PlayerPositions
		/*, (SELECT 
			STUFF((SELECT ', ' + P.PositionName
				   FROM 
						[dbo].[OrgSeasonTeamRosterPlayerPosition] PP_B WITH(NOLOCK)
					INNER JOIN 
						[dbo].[Position] P WITH(NOLOCK) ON PP_B.PositionId = P.PositionId
					WHERE  PP_B.TeamRosterId =  OSTR.TeamRosterId
					AND PP_B.PlayerId= OP.PlayerId
					AND PP_B.DeletedDate IS NULL
					AND P.DeletedDate IS NULL
					ORDER BY P.PositionName
				  FOR XML PATH('')), 1, 2, '')) PlayerPositions*/
		,[dbo].[InchesToFeet](UP.Height) AS Height
		--,OP.PlayerId
		, (CASE WHEN UP.[Weight] > 0 AND
			 ISNULL(MU.ShortName,'lbs') = 'lbs' THEN CAST( CAST(UP.[Weight] AS INT) AS VARCHAR(10))
			WHEN  UP.[Weight] > 0 THEN  CAST(CAST(UP.[Weight]/0.4536 AS INT) AS VARCHAR(10))   END) + ' lbs' AS [Weight]
		,CAST((UP.BirthDate) AS VARCHAR(10)) AS BirthDate
		,(CASE WHEN @CutoffMonth IS NOT NULL AND @CutoffDay IS NOT NULL
					THEN [dbo].[Fn.UserCutoffAge] (UI.UserId,@CutoffMonth,@CutoffDay)
					ELSE [dbo].[Fn.UserAge](UI.UserId, @SportsId) END) AS Age
		,UP.PhoneNumber AS PhoneNumber
		,UI.UserEmail AS Email
		-- {ON PROGRESS} Calculate PPN Status Based on Expire Date
		-- Other conditions needed to be apply. Work on progress.
		,NULL AS PPNStatus
		,NULL AS EditionType
		--,MU.ShortName
		,'['+ ISNULL(DS.SportsDominants,'')  +']' AS SportsDominants
	INTO #TMP_SeasonTeamPlayerList
	FROM 
		[dbo].[OrgSeasonTeam] OST WITH(NOLOCK) --#TMP_SeasonTeamList TMP 
	INNER JOIN 
		[dbo].[OrgSeasonTeamRoster] OSTR WiTH(NOLOCK) ON OSTR.SeasonTeamId = OST.SeasonTeamId
	INNER JOIN 
		[dbo].[OrgPlayer] OP WiTH(NOLOCK) ON OP.PlayerId = OSTR.PlayerId
	INNER JOIN 
		[dbo].[UserInfo] UI WITH(NOLOCK) ON UI.UserId = OP.UserId
	INNER JOIN 
		[dbo].[UserProfile] UP WITH(NOLOCK) ON UI.UserId = UP.UserId
	LEFT JOIN
		UserUnavailableNote UU WITH (NOLOCK)
		ON UU.UserId = OP.UserId
		AND UU.FromDate <= @CurDate
		AND UU.ToDate >= @CurDate
		AND (UU.OrganizationId = @OrganizationId
			OR UU.SportsId = @SportsId)
	LEFT JOIN 
		[dbo].[AvailableState] AVS WITH(NOLOCK) 
		ON UU.AvailableId = AVS.AvailableId
		AND AVS.DeletedDate IS NULL
	LEFT JOIN 
		[dbo].[MeasurementUnit] MU WITH(NOLOCK) ON MU.MeasurementId = UP.WeightUnitId
	INNER  JOIN
		VWOrgUserLatestStatus VUL
		ON OP.OrganizationId = VUL.OrganizationId
		AND OP.UserId = VUL.UserId
	INNER JOIN 
		ContractStatus CS 
		ON VUL.UserStatusId = CS.StatusId 
		AND CS.DeletedDate IS NULL
	/*LEFT JOIN
		(SELECT * FROM [dbo].[OrgSeasonTeamRosterPlayerPosition] WITH (NOLOCK) 
			WHERE PositionPriority = 0
			AND DeletedDate IS NULL)PP
		ON OSTR.TeamRosterId = PP.TeamRosterId
		AND OP.PlayerId = PP.PlayerId*/
	/*LEFT JOIN 
		(
			SELECT	
				OSTRPP_A.[PlayerId] 
				,ISNULL(SUBSTRING(
				(SELECT ', ' 
							--+ '{"PositionName":"'  + P.PositionName +'" , "Id": "'+ CAST(P.PositionId AS VARCHAR(10)) + '"}'
							+  ISNULL(P.ShortName,'')
				FROM 
					[dbo].[OrgSeasonTeamRosterPlayerPosition] OSTRPP_B WITH(NOLOCK)
				INNER JOIN 
					[dbo].[Position] P WITH(NOLOCK) ON OSTRPP_B.PositionId = P.PositionId
				WHERE 
					OSTRPP_B.DeletedDate Is NULL
					AND P.DeletedDate IS NULL
					AND OSTRPP_B.PlayerId = OSTRPP_A.PlayerId
				FOR XML PATH('')),2,200000),'') AS PositionNameCSV
				FROM  
					[dbo].[OrgSeasonTeamRosterPlayerPosition] OSTRPP_A
				INNER JOIN 
					[dbo].[OrgSeasonTeamRoster] OSTR WITH(NOLOCK) ON OSTR.TeamRosterId  = OSTRPP_A.TeamRosterId
			
			WHERE 
			OSTRPP_A.DeletedDate IS NULL
			AND OSTR.SeasonTeamId = @DefaultSeasonTeamId
			GROUP BY OSTRPP_A.PlayerId
		) PP ON PP.PlayerId =  OP.PlayerId*/
	LEFT JOIN 
		(
			SELECT	
				PDS_A.[UserId] 
				,ISNULL(SUBSTRING(
				(SELECT ',' 
							+ '{"Name":"'+ SDP.DominantPlaceName +'","Value":"'+ PDS_B.DominantType +'"}'
				FROM 
					[dbo].[PlayerDominantSide] PDS_B WITH(NOLOCK)
				INNER JOIN 
				 [dbo].[SportsDominantPlace] SDP WITH(NOLOCK) ON PDS_B.DominantPlaceId = SDP.DominantPlaceId
				WHERE 
					PDS_B.UserId = PDS_A.UserId
					AND SDP.SportsId = @DefaultSportsId
					AND PDS_B.DeletedDate Is NULL
					AND SDP.DeletedDate IS NULL
				FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),2,200000),'') AS SportsDominants
				FROM  
					[dbo].[PlayerDominantSide] PDS_A WITH(NOLOCK)
				INNER JOIN 
					[dbo].[OrgPlayer] OP WITH(NOLOCK) ON OP.UserId = PDS_A.UserId
				INNER JOIN 
					[dbo].[OrgSeasonTeamRoster] OSTR WITH(NOLOCK) ON OSTR.PlayerId = OP.PlayerId
				INNER JOIN 
					[dbo].[OrgSeasonTeam] OST WITH(NOLOCK) ON OST.SeasonTEamId = OSTR.SeasonTeamId
				INNER  JOIN
					VWOrgUserLatestStatus VUL
					ON OP.OrganizationId = VUL.OrganizationId
					AND OP.UserId = VUL.UserId
				INNER JOIN 
					ContractStatus CS 
					ON VUL.UserStatusId = CS.StatusId 
					AND CS.DeletedDate IS NULL
				WHERE 
					PDS_A.DeletedDate Is NULL
					AND CS.LookupName = 'activeUserstatus'
					--AND @CurDate BETWEEN VLS.EffectiveDate AND EffectiveToDate
					AND OP.DeletedDate IS NULL
					AND OSTR.DeletedDate IS NULL
					AND OST.DeletedDate Is NULL
					AND OST.SeasonTeamId  = @DefaultSeasonTeamId
				GROUP BY PDS_A.UserId

		) DS ON DS.UserId = UI.UserId
	WHERE 
		OSTR.DeletedDate IS NULL
		AND CS.LookupName = 'activeUserstatus'
		--AND @CurDate BETWEEN VLS.EffectiveDate AND EffectiveToDate
		AND OST.DeletedDate IS NULL
		AND OP.DeletedDate IS NULL
		AND UI.DEletedDate IS NULL
		--AND ISNULL(PP.PositionPriority,1) = 1
		AND MU.DeletedDate Is NULL
		AND OST.SeasonTeamId= @DefaultSeasonTeamId
		
		
	/*ALTER TABLE #TMP_SeasonTeamPlayerList ADD PlayerPosition VARCHAR(MAX);
	
	UPDATE 
		#TMP_SeasonTeamPlayerList
	SET 
		PlayerPosition = (SELECT */
		
	-- Get Season team details
	SELECT 
		OST.[SeasonTeamId]
		,OST.SeasonTeamName
		,CASE WHEN OST.RosterPhoto IS NOT NULL THEN @RootURL+ OST.RosterPhoto ELSE '' END AS RosterPhoto
		,ST.SportsId
		,ISNULL(ST.[SportsName],'') AS SportsName
		,OST.Gender
		,@JerseyNumber AS JerseyNumber
		--,ISNULL(@JerseyNumber,'') AS JerseyNumber
		,PC.PlayingCategoryName AS PlayingCategoryName
		,OS.SeasonName AS SeasonName
		,OI.OrganizationName
		,OI.OrganizationId
		,A.Address1 AS Address1
		,A.Address2 AS Address2
		,OI.EmailAddress
		,ISNULL(OI.PhoneNumber,'') AS PhoneNumber
		,ISNULL(OI.GoverningOrganization,'') AS GoverningOrganization
		,ISNULL(OST.League,'') AS League
		,ISNULL(OI.Website,'')  AS Website
		,ISNULL(@ContractStatus,'') AS ContractStatus
	INTO #SeasonTeamDetails
	FROM 
		[dbo].[OrgSeasonTeam] OST WITH(NOLOCK)
	INNER JOIN 
		[dbo].[SportsType] ST WITH(NOLOCK) ON ST.SportsId = OST.SportsId
	 INNER JOIN 
		[dbo].[PlayingCategory] PC WITH(NOLOCK) ON PC.PlayingCategoryId = OST.PlayingCategoryId
	INNER JOIN 
		[dbo].[OrgSeason] OS WITH(NOLOCK) ON OS.SeasonId = OST.SeasonId
	INNER JOIN 
		[dbo].[OrganizationInfo] OI WITH(NOLOCK) ON OI.OrganizationId = OST.OrganizationId
	LEFT JOIN 
		[dbo].[Address] A WITH(NOLOCK) 
		ON A.OrganizationId = OI.OrganizationId
		AND A.AddressType IS NULL
		AND A.DeletedDate IS NULL
	WHERE 
		(OST.SeasonTeamId = @DefaultSeasonTeamId)
		AND OST.DeletedDate IS NULL
		AND ST.DeletedDate IS NULL
		AND PC.DeletedDate IS nULL
		AND OS.DeletedDate IS NULL
		AND OI.DeletedDate IS NULL
		AND A.DeletedDate IS NULL
	
	print 'manoj3'
	-- ORDER 1: GET SEASON TEAM INFORMATION
	-- Get data for season team
		SELECT * FROM #SeasonTeamDetails

			-- ORDER 2: COACH DETAILS AS LIST
	-- Get data for season team Coaches
	SELECT * FROM #TeamCoachDetails ORDER BY DisplayOrder
		
	-- ORDER 3: GET SEASON TEAM PLAYER DETAILS
	-- Get data for season team Players
	 SELECT * FROM #TMP_SeasonTeamPlayerList
	 WHERE 
	 (@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
	 AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))

	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #TMP_SeasonTeamPlayerList;

	-- ORDER 4: GET PAGINATION DETAILS
	-- Get pagination data
	SELECT
		@PageNumber AS PageNumber
		,@PageSize AS PageSize
		,@TotalRecords AS TotalRecords
		,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages;
		


	DROP TABLE #TeamCoachDetails
	DROP TABLE #TMP_SeasonTeamPlayerList

END;





