
/*
Created by:      Prashant
Created Date:    2/19/2015
Desc:            To Get Data From [dbo].[sp.OrgSeasonTeam.GetDetailsByID] 
Test: 
EXEC [dbo].[sp.OrgSeasonTeam.GetDetailsByID]
@SeasonTeamId = 134,
@RootURL = 'http://localhost',
@UserId=0,
@OrderList  = ''


*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.OrgSeasonTeam.GetDetailsByID]
(
	@SeasonTeamId INT
	,@RootURL VARCHAR(200) = ''
	,@OrderList VARCHAR(20) = 'ALL'
	,@UserId INT
) AS 
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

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

	SELECT
		STC.[TeamCoachId]
		,STC.[SeasonTeamId]
		,STC.[CoachId]
		,(UI.FirstName +' ' + UI.LastName ) AS FullName
		,OC.[UserId] AS UserId
		,STC.[CoachTitle] AS CoachTitle
		, UR.DisplayName AS CoachTitleFull
		, UR.DisplayOrder AS DisplayOrder
		--,ISNULL(OCT.[ShortName],'') aS CoachTitleShortName
		--,ISNULL(OCT.[ShortName],'') aS CoachTitle
		--,ISNULL(OCT.[CoachTitle],'') AS CoachTitle
		--,ISNULL(STC.[CoachSpecialityId],0) AS CoachSpecialityId
		,ISNULL(CS.Speciality,'') AS Speciality
		,ISNULL(OC.ReportTo,0) AS ReportTo
		,CASE WHEN  UI_R.FirstName IS NULL THEN '' ELSE  UI_R.FirstName +' ' + UI_R.LastName END  AS ReportTo_FullName
		,MT.[ShortName] AS CoachType
		,UI.UserEmail
		,ISNULL(UP.PhoneNumber,'') AS PhoneNumber
		,CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END AS UserProfileImage
		--,UI.PHoneNUmber /*Implements later*/
	INTO #TeamCoachDetails
	FROM 
		[dbo].[SeasonTeamCoach] STC WITH(NOLOCK)
	INNER JOIN 
		[dbo].[OrganizationCoach] OC WITH(NOLOCK) ON STC.CoachId = OC.CoachId
	INNER JOIN 
		[dbo].[UserInfo] UI WITH(NOLOCK) ON UI.UserId = OC.UserId
	INNER JOIN 
		[dbo].[UserProfile] UP WITH(NOLOCK) ON UP.UserId = OC.UserId
	LEFT JOIN 
		[dbo].[CoachWiseSpeciality] CWS WITH(NOLOCK) ON CWS.CoachSpecialityId = ''--STC.CoachSpecialityId
	LEFT JOIN 
		[dbo].[CoachSpeciality] CS WITH(NOLOCK) ON CWS.SpecialityId = CS.SpecialityId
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
		AND CS.DeletedDate IS NULL
		--AND OC.SportsId = @SportsId
		--AND OC.OrganizationId = @OrganizationId
		AND STC.SeasonTeamId =  @SeasonTeamId
		AND UR.CategoryType = 'SEASON'
		AND UR.DeletedDate IS NULL;

	
	DECLARE @SeasonSponsorJSON VARCHAR(8000) = '['
	IF @OrderList = 'APPROVE'
		BEGIN
			
			-- ORDER 1: SEASON TEAM DETAILS ON ONE ROW
			-- Get Data for OrgSeason Team With Details
			-- Populate Sponsor as JSON value
			--DECLARE @OrgSponsorJSON VARCHAR(8000) = ''
			
			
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
				,ISNULL(PC.MinRosterSize,0) AS MinRosterSize
				,IsNULL(PC.MaxRosterSize,0) AS MaxRosterSize
				--,ISNULL(@OrgSponsorJSON ,'') AS OrgSponsorJSON
				,ISNULL(@SeasonSponsorJSON ,'') AS SeasonSponsorJSON
				,O.RosterCreateDate AS RosterCreateDate
				--,ISNULL(O.[RosterPhoto],'') AS RosterPhoto
				,CASE WHEN O.[RosterPhoto] IS NOT NULL AND O.[RosterPhoto] <> '' THEN @RootURL+O.[RosterPhoto] ELSE '' END AS RosterPhoto
				, (CASE WHEN O.[RosterStatus] = 'N' THEN 'New' WHEN O.[RosterStatus] = 'S'  THEN 'Saved' 
					WHEN O.[RosterStatus] = 'P' THEN 'Pending For Approval' WHEN O.[RosterStatus] = 'A'  THEN 'Approved'
					WHEN O.[RosterStatus] = 'D' THEN 'Declined' ELSE 'New' END) AS RosterStatus
				,ISNULL(O.[IsActive],1) AS IsActive
				,ISNULL(O.SeasonTeamName,'') AS SeasonTeamName
				,ISNULL(O.League,'') AS League
				,ISNULL(OI.GoverningOrganization,'') AS GoverningOrganization
				, ISNULL(O.DefaultFormation, '') AS DefaultFormation
				,(SELECT ISNULL(FirstName + ' '+ LastName, FirstName) FROM UserInfo UI WITH (NOLOCK) WHERE UserId = O.CreatedBy) AS CreatedBy
				,ISNULL(O.CreatedDate,'') AS CreatedDate
				,(SELECT ISNULL(FirstName + ' '+ LastName, FirstName) FROM UserInfo UI WITH (NOLOCK) WHERE UserId = O.UpdatedBy) AS UpdatedBy
				,ISNULL(O.UpdatedDate,'') AS UpdatedDate
			FROM 
				[dbo].[OrgSeasonTeam] O  WITH(NOLOCK) 
			INNER JOIN [dbo].[OrgSeason] OS WITH(NOLOCK)
				ON O.SeasonId = OS.SeasonId
			LEFT JOIN [dbo].[VW_CoachInfo] VCI WITH (NOLOCK)
				ON O.CoachId = VCI.CoachId
			LEFT JOIN 
				[dbo].[PlayingCategory] PC WITH(NOLOCK) ON PC.PlayingCategoryId = O.PlayingCategoryId
			INNER JOIN 
				[dbo].[OrganizationInfo] OI WITH(NOLOCK) ON OI.OrganizationId = O.OrganizationId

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
			
			-- ORDER 2: COACH DETAILS AS LIST
			-- Get data for season team Coaches
			SELECT * FROM #TeamCoachDetails ORDER BY DisplayOrder;
			
			-- ORDER 3: ORGANIZATION PLAYER AS LIST
			EXEC  [dbo].[sp.OrgSeasonTeamPlayer.Get]
				@SeasonTeamId = @SeasonTeamId
				,@RootURL = @RootURL
				,@ShowAll = 1
			
			/*-- ORDER 3: GET SEASON ROSTER DETAILS
			EXEC [dbo].[sp.OrgSeasonTeamRosterPlayerPosition.Get]
				@SeasonTeamId =@SeasonTeamId
				,@RootURL = @RootURL
				,@ShowAll = 1*/
		END;
	ELSE 
		BEGIN	

			-- ORDER 1: SEASON TEAM DETAILS ON ONE ROW
			-- Get Data for OrgSeason Team With Details

			-- Populate Sponsor as JSON value
			--DECLARE @OrgSponsorJSON VARCHAR(8000) = ''
			
			--SELECT
			--	@OrgSponsorJSON  +=  SUBSTRING(
			--		(SELECT ',' 
			--					+ '{"Id":' +  CAST( O.OrgSponsorId AS VARCHAR(4)) +',' 
			--					+ '"Value":' + '"' + ISNULL(O.[SponsorName],'') + '" }'
			--		FROM
			--			[dbo].[OrgSponsor] O WITH(NOLOCK)
			--		WHERE 
			--			O.DeletedDate IS NULL
			--			AND O.OrganizationId = @OrganizationId
			--		ORDER BY O.OrgSponsorId
			--		FOR XML PATH('')),2,200000);		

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
				,ISNULL(@SeasonSponsorJSON ,'') AS SeasonSponsorJSON
				,O.RosterCreateDate AS RosterCreateDate
				--,ISNULL(O.[RosterPhoto],'') AS RosterPhoto
				,CASE WHEN O.[RosterPhoto] IS NOT NULL AND O.[RosterPhoto] <> '' THEN @RootURL+O.[RosterPhoto] ELSE '' END AS RosterPhoto
				, (CASE WHEN O.[RosterStatus] = 'N' THEN 'New' WHEN O.[RosterStatus] = 'S'  THEN 'Saved' 
					WHEN O.[RosterStatus] = 'P' THEN 'Pending For Approval' WHEN O.[RosterStatus] = 'A'  THEN 'Approved'
					WHEN O.[RosterStatus] = 'D' THEN 'Declined' ELSE 'New' END) AS RosterStatus
				,ISNULL(O.[IsActive],1) AS IsActive
				,ISNULL(O.SeasonTeamName,'') AS SeasonTeamName
				,ISNULL(O.League,'') AS League
				,ISNULL(OI.GoverningOrganization,'') AS GoverningOrganization
				,ISNULL(O.DefaultFormation,'') AS DefaultFormation
				,(SELECT ISNULL(FirstName + ' '+ LastName, FirstName) FROM UserInfo UI WITH (NOLOCK) WHERE UserId = O.CreatedBy) AS CreatedBy
				,ISNULL(O.CreatedDate,'') AS CreatedDate
				,(SELECT ISNULL(FirstName + ' '+ LastName, FirstName) FROM UserInfo UI WITH (NOLOCK) WHERE UserId = O.UpdatedBy) AS UpdatedBy
				--,ISNULL(O.UpdatedDate,'') AS UpdatedDate
				,O.UpdatedDate  AS UpdatedDate
			FROM 
				[dbo].[OrgSeasonTeam] O  WITH(NOLOCK) 
			INNER JOIN [dbo].[OrgSeason] OS WITH(NOLOCK)
				ON O.SeasonId = OS.SeasonId
			LEFT JOIN [dbo].[VW_CoachInfo] VCI WITH (NOLOCK)
				ON O.CoachId = VCI.CoachId
			LEFT JOIN 
				[dbo].[PlayingCategory] PC WITH(NOLOCK) ON PC.PlayingCategoryId = O.PlayingCategoryId
				AND PC.DeletedDate IS NULL
			INNER JOIN 
				[dbo].[OrganizationInfo] OI WITH(NOLOCK) ON OI.OrganizationId = O.OrganizationId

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
				

			-- ORDER 2: COACH DETAILS AS LIST
			-- Get data for season team Coaches
			SELECT * FROM #TeamCoachDetails  ORDER BY DisplayOrder;

			-- ORDER 3: ORGANIZATION PLAYER AS LIST
			EXEC  [dbo].[sp.OrgSeasonTeamPlayer.Get]
				@SeasonTeamId = @SeasonTeamId
				,@RootURL = @RootURL
				,@ShowAll = 1

			-- ORDER 4: GET SEASON ROSTER DETAILS
			
			EXEC [dbo].[sp.OrgSeasonTeamRoster.Get]
				@SeasonTeamId =@SeasonTeamId
				,@RootURL = @RootURL
				,@ShowAll = 1

			-- ORDER 5: GET SEASON ROSTER POSITION DETAILS
				EXEC [dbo].[sp.OrgSeasonTeamRosterPlayerPosition.Get]
				@SeasonTeamId =@SeasonTeamId
				,@RootURL = @RootURL
				,@ShowAll = 1


			-- ORDER 6: GET SPORTS WISE POSITION
			EXEC [dbo].[sp.SportsPosition.Get]
				@SeasonTeamId = @SeasonTeamId
				,@ShowAll = 1

			---- ORDER 7: GET LIneUp CART Details for Season
			EXEC [dbo].[sp.LineUpCard.Get]
				@SeasonTeamId = @SeasonTeamId
				,@RootURL = @RootURL
				,@ShowAll = 1
		END;

	---- ORDER 7: GET LOOKUP FOR PLAYING CATEGORY
	--EXEC [dbo].[sp.PlayingCategory.Get]
	--	@OrganizationId= @OrganizationId
	--	,@SportsId = @SportsId
	--	,@ShowAll = 1

	---- ORDER 8: GET LOOKUP FOR ORGANIZATION SPONSER
	
	--	EXEC [dbo].[sp.OrgSponsor.Get]
	--		@OrganizationId = @OrganizationId
	--		,@Showall = 1

		--select name from sys.procedures where object_definition(object_id) like '%sponser%'
END



