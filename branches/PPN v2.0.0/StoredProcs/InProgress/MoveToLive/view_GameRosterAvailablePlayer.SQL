
/*
SELECT * FROM [dbo].[view_GameRosterAvailablePlayer]
WHERE LastSeasonTeamId = 111
*/

ALTER VIEW [dbo].[view_GameRosterAvailablePlayer]
AS
 SELECT
	
	A.PlayerId, 
	UI.FullName AS UserFullName, 
	(SELECT [dbo].[fn_UserDisplayName] (UI.UserId)) AS DisplayName,
	CASE WHEN UP.[UserProfileImage] IS NOT NULL THEN UP.[UserProfileImage] ELSE '' END AS UserProfileImage, 
	OST.SeasonTeamId AS LastSeasonTeamId, 
	SeasonTeamName AS LastSeasonTeamName, 
	(SELECT [dbo].[FN_UserGraduation](0,UI.UserId)) AS GraduationYear,
	[dbo].[Fn.UserAge](OP.UserId, 1) AS PlayerAge,
	ISNULL(AV.AvailState, 'Available') AS AvailableState,
	ISNULL(CSV.DominantJSON, '') AS DominantJSON,
	ISNULL(PHT.HitterTypeName, '') AS PlayerHitterType,
	ISNULL(PP.PositionName, '') AS PlayerPosition,
	'' AS LastPosition,
	A.JerseyNumber
 FROM
	(
	SELECT PlayerId, SeasonTeamId, JerseyNumber 
	FROM
		(SELECT PlayerId, SeasonTeamId, JerseyNumber 
			FROM  OrgSeasonTeamRoster OSTR 
			WHERE DeletedDate IS NULL 
		UNION 
		SELECT PlayerId, EligibleSeasonTeamId, NULL JerseyNumber 
			FROM PlayerSeasonalEligibleTeam PET
			WHERE DeletedDate IS NULL) AS A
	) A
	JOIN OrgSeasonTeam OST ON a.SeasonTeamId = OST.SeasonTeamId
	JOIN OrgPlayer OP ON a.PlayerId = OP.PlayerId
	JOIN [dbo].[VW_UserProfile] UI ON OP.UserId = UI.UserId
	JOIN UserProfile UP ON UI.UserId = UP.UserId
	LEFT JOIN
		[dbo].[UserUnavailableNote] UN WITH (NOLOCK)
		ON UP.UserId = UN.UserId
		AND GETUTCDATE() BETWEEN FromDate AND ToDate
	LEFT JOIN	
		[dbo].[AvailableState] AV WITH (NOLOCK) 
		ON UN.AvailableId = AV.AvailableId
	LEFT JOIN 
		(		
		SELECT 
			OP_A.PlayerId,
			DominantJSON = '[' +
			STUFF((SELECT ', ' + '{"DominantPlaceId":' + '"' + CAST(PDS_B.DominantPlaceId AS VARCHAR(4)) 
							   +'",' + '"DominantType":' + '"' + PDS_B.DominantType 
							   +'",' + '"ShortName":' + '"' + SDP_B.ShortName 
							   + '",' + + '"DominantPlaceName":' + '"' + SDP_B.DominantPlaceName +  '"}'
				   FROM 
						[dbo].[PlayerDominantSide] PDS_B WITH(NOLOCK)
					INNER JOIN 
						[dbo].[SportsDominantPlace] SDP_B WITH(NOLOCK) ON PDS_B.[DominantPlaceId] = SDP_B.[DominantPlaceId]
					INNER JOIN
						[dbo].[OrgPlayer] OP_B WITH (NOLOCK)
						ON PDS_B.UserId = OP_B.UserId
					INNER JOIN
						[dbo].[OrganizationInfo] OI WITH (NOLOCK)
						ON OP_B.OrganizationId = OI.OrganizationId
						AND SDP_B.SportsId = OI.DefaultSportsId
					WHERE OP_B.PlayerId= OP_A.PlayerId
					AND OP_B.DeletedDate IS NULL
					AND OI.DeletedDate IS NULL
					AND PDS_B.DeletedDate IS NULL
					AND SDP_B.DeletedDate IS NULL
				  FOR XML PATH('')), 1, 2, '')
			+ ']'
		FROM 
			[dbo].[OrgPlayer] OP_A WITH(NOLOCK)
		WHERE OP_A.DeletedDate Is NULL
		GROUP BY OP_A.PlayerId
		) CSV
	ON OP.PlayerId = CSV.PlayerId
	LEFT JOIN 
		(
		
		SELECT 
			OP_A.PlayerId
			,HitterTypeName= 
			STUFF((SELECT ', ' + H.[HitterTypeName]
				   FROM 
						[dbo].[PlayerHitterType] PH_B WITH(NOLOCK)
					INNER JOIN 
						[dbo].[HitterType] H WITH(NOLOCK) ON PH_B.HitterTypeId= H.HitterTypeId
					INNER JOIN
						[dbo].[OrgPlayer] OP_B WITH (NOLOCK)
						ON PH_B.UserId = OP_B.UserId
					INNER JOIN
						[dbo].[OrganizationInfo] OI WITH (NOLOCK)
						ON OP_B.OrganizationId = OI.OrganizationId
						AND PH_B.SportsId = OI.DefaultSportsId
					WHERE 
						OP_B.PlayerId = OP_A.PlayerId
						AND OP_B.DeletedDate IS NULL
						AND OI.DeletedDate IS NULL
						AND PH_B.DeletedDate IS NULL
						AND H.DeletedDate IS NULL
					FOR XML PATH('')), 1, 2, '')
		FROM 
			[dbo].[OrgPlayer] OP_A WITH(NOLOCK)
		WHERE OP_A.DeletedDate Is NULL
		GROUP BY OP_A.PlayerId
		) PHT
	ON OP.PlayerId = PHT.PlayerId
	LEFT JOIN 
		(		
		SELECT 
			OP_A.PlayerId
			,PositionName = 
			STUFF((SELECT ', ' + P.PositionName
				   FROM 
						[dbo].[PlayerPosition] PP_B WITH(NOLOCK)
					INNER JOIN 
						[dbo].[Position] P WITH(NOLOCK) ON PP_B.PositionId = P.PositionId
					INNER JOIN
						[dbo].[OrgPlayer] OP_B WITH (NOLOCK)
						ON PP_B.UserId = OP_B.UserId
					INNER JOIN
						[dbo].[OrganizationInfo] OI WITH (NOLOCK)
						ON OP_B.OrganizationId = OI.OrganizationId
						AND P.SportsId = OI.DefaultSportsId
					WHERE OP_B.PlayerId = OP_A.PlayerId
					AND OP_B.DeletedDate IS NULL
					AND OI.DeletedDate IS NULL
					AND PP_B.DeletedDate IS NULL
					AND P.DeletedDate IS NULL
					--GROUP BY PP_B.PositionId
				  FOR XML PATH('')), 1, 2, '')
		FROM 
			[dbo].[OrgPlayer] OP_A WITH(NOLOCK)
		WHERE OP_A.DeletedDate Is NULL
		GROUP BY OP_A.PlayerId
		) PP
	ON OP.PlayerId = PP.PlayerId


GO


