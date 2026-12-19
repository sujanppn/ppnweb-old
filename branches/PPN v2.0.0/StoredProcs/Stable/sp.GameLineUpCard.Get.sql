

-- [sp.OrgSeasonTeamRosterPlayerPosition.Get]

/* Read data from GameLineUpCard table
Created by:      Manoj Kumar Shrestha
Created Date:    20-Aug-2015
Desc:            To Get Data From [dbo].[GameLineUpCard] 
Test: 
EXEC [dbo].[sp.GameLineUpCard.Get]
@GameLineUpCardId = 0
,@LineUpNumber = 0
,@GameRosterPlayerId = 0
,@GameRosterId = 2217
,@PageNumber = 1
,@PageSize = 2
,@ShowDeleted = 0
,@ShowAll = 1

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.GameLineUpCard.Get]
(
	@GameLineUpCardId INT = 0
	,@LineUpNumber INT = 0
	,@GameRosterPlayerId INT =  NULL
	,@GameRosterId BIGINT =  NULL
	,@PageNumber INT = 1
	,@ShowDeleted SMALLINT = 0
	,@PageSize INT = 20
	,@RootURL VARCHAR(200) = ''
	,@RequestingUserId INT = Null
	,@ShowAll INT = 0
) AS 
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @TotalRecords INT = 0;
	DECLARE @CurrentDate Datetime = GETUTCDATE();
	
	--CREATING TEMPORARY TABLE 
	CREATE TABLE #TBL_LineUpCard(RowNumber INT IDENTITY(1,1) ,GameLineUpCardId INT ,LineUpNumber INT, UserId INT,PlayerId INT
								,GameRosterId INT,
								DesignatedHitterId INT, IsDesignatedHitter BIT,IsSubstitute BIT
								,FirstName VARCHAR(50), LastName VARCHAR(50), CreatedDate DATETIME, CreatedBy INT
								, DeletedDate DATETIME, DeletedBy INT, UserProfileImage VARCHAR(800)
								, PositionName VARCHAR(60), PositionNumber VARCHAR(2),PositionId INT
								,PlayerPosition VARCHAR(MaX),PlayerHitterType VARCHAR(MAX)
								,GraduationYear VARCHAR(4), JerseyNumber VARCHAR(3),DominantJSON VARCHAR(MAX)
								, AvailableState VARCHAR(30) );
	
	/*WITH TMP_TBL AS
	(
	SELECT
	(ROW_NUMBER() OVER(ORDER BY L.LineUpNumber))  AS RowNumber
	,L.LineUpCardId
	FROM
	[dbo].[LineUpCard] L WITH(NOLOCK)
	WHERE 
		(ISNULL(@LineUpCardId,0) = 0 OR L.LineUpCardId = @LineUpCardId)
		AND (ISNULL(@LineUpNumber,0) = 0 OR L.LineUpNumber = @LineUpNumber)
		AND (ISNULL(@PlayerId,0) = 0 OR L.PlayerId = @PlayerId)
		AND (ISNULL(@TeamRosterId,0) = 0 OR L.TeamRosterId = @TeamRosterId)
		AND (ISNULL(@SeasonTeamId,0) = 0 OR L.SeasonTeamId = @SeasonTeamId)
		AND (L.DeletedDate IS NULL)
	)*/
	
	
	

	INSERT INTO #TBL_LineUpCard
	( GameLineUpCardId, LineUpNumber,PlayerId,GameRosterId , UserId, DesignatedHitterId, IsDesignatedHitter
	, IsSubstitute, CreatedDate, CreatedBy, DeletedDate, DeletedBy, PositionName, PositionNumber,PositionId, FirstName, LastName
	, UserProfileImage, JerseyNumber,GraduationYear,AvailableState)
	SELECT
		ISNULL(L.[GameLineUpCardId],0) AS GameLineUpCardId
		,ISNULL(L.[LineUpNumber],0) AS LineUpNumber
		,ISNULL(OP.[PlayerId],0) AS PlayerId
		, ISNULL(OP.Userid,0) As UserId
		,ISNULL(L.[GameRosterId],0) AS GameRosterId
		,ISNULL(OP1.[PlayerId],0) AS DesignatedHitterId
		,ISNULL(L.[IsDesignatedHitter],1) AS IsDesignatedHitter
		,ISNULL(L.[IsSubstitute],1) AS IsSubstitute
		,ISNULL(CONVERT(VARCHAR(10),L.[CreatedDate],1),'') AS CreatedDate
		,ISNULL(L.[CreatedBy],0) AS CreatedBy
		,ISNULL(CONVERT(VARCHAR(10),L.[DeletedDate],1),'') AS DeletedDate
		,ISNULL(L.[DeletedBy],0) AS DeletedBy
		, P.PositionName AS PositionName
		,P.PositionNumber AS PositionNumber
		,P.PositionId AS PositionId
		,UI.FirstName As FirstName
		,UI.LastName AS LastName
		,CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END AS UserProfileImage
		,GP.JerseyNumber
		,(SELECT [dbo].[FN_UserGraduation](0,UI.UserId)) AS GraduationYear
		, ISNULL(A.AvailState,'Available') AS AvailableState
	--INTO #TBL_LineUpCard
	FROM 
		--TMP_TBL T
	--INNER JOIN 
		[dbo].[GameLineUpCard] L  WITH(NOLOCK) 
		--ON L.LineUpCardId = T.LineUpCardId
	INNER JOIN
		[dbo].[GameRosterPlayer] GP WITH(NOLOCK)
		ON L.GameRosterPlayerId =GP.GameRosterPlayerId
	INNER JOIN 
		[dbo].[OrgPlayer] OP WiTH(NOLOCK) 
		ON OP.PlayerId = GP.PlayerId
	INNER JOIN 
		[dbo].[UserInfo] UI WITH(NOLOCK) 
		ON UI.UserId = OP.UserId
	INNER JOIN 
		[dbo].[UserProfile] UP WITH(NOLOCK) 
		ON UP.UserId = UI.UserId
	INNER JOIN 
		[dbo].[GameRoster] GR
		ON L.GameRosterId = GR.GameRosterId
	LEFT JOIN
		[dbo].[GameLineUpCard] L1  WITH(NOLOCK) 
		ON L.DesignatedHitterId =  L1.GameLineupCardId
		AND L1.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[GameRosterPlayer] GP1 WITH(NOLOCK)
		ON L1.GameRosterPlayerId = GP1.GameRosterPlayerId
		AND GP1.DeletedDate IS NULL
	LEFT JOIN 
		[dbo].[OrgPlayer] OP1 WiTH(NOLOCK) 
		ON OP1.PlayerId = GP1.PlayerId
		AND OP1.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[Position] P
		ON L.PositionId = P.PositionId
	LEFT JOIN
		[dbo].[UserUnavailableNote] UN WITH (NOLOCK)
		ON UP.UserId = UN.UserId
		AND @CurrentDate BETWEEN FromDate AND ToDate
	LEFT JOIN	
		[dbo].[AvailableState] A WITH (NOLOCK) 
		ON UN.AvailableId = A.AvailableId
	WHERE 
		(ISNULL(@GameLineUpCardId,0) = 0 OR L.GameLineUpCardId = @GameLineUpCardId)
		AND (ISNULL(@LineUpNumber,0) = 0 OR L.LineUpNumber = @LineUpNumber)
		AND (ISNULL(@GameRosterPlayerId,0) = 0 OR L.GameRosterPlayerId = @GameRosterPlayerId)
		AND (ISNULL(@GameRosterId,0) = 0 OR L.GameRosterId = @GameRosterId)
		AND (L.DeletedDate IS NULL)
		AND OP.DeletedDate IS NULL
		AND UI.DeletedDate IS NULL
		AND GR.DeletedDate IS NULL
		AND UP.DeletedDate IS NULL
		AND  ISNULL(OP1.ContractStatusId,0) NOT In (Select StatusId from
				ContractStatus where UseFor ='Contract' AND StatusName in('Expired','Rejected','Released'));
				
			
		
	
	--Update DominantJSON	
	UPDATE 
		T
	SET 
		DominantJSON = '['+ISNULL(CSV.DominantJSON,'') + ']'
	FROM #TBL_LineUpCard T
	LEFT JOIN 
		(
		
		SELECT 
			PDS_A.UserId
			,DominantJSON = 
			STUFF((SELECT ', ' + '{"DominantPlaceId":' + '"' + CAST(PDS_B.DominantPlaceId AS VARCHAR(4)) 
							   +'",' + '"DominantType":' + '"' + PDS_B.DominantType 
							   +'",' + '"ShortName":' + '"' + SDP_B.ShortName 
							   + '",' + + '"DominantPlaceName":' + '"' + SDP_B.DominantPlaceName +  '"}'
				   FROM 
						[dbo].[PlayerDominantSide] PDS_B WITH(NOLOCK)
					INNER JOIN 
						[dbo].[SportsDominantPlace] SDP_B WITH(NOLOCK) 
						ON PDS_B.[DominantPlaceId] = SDP_B.[DominantPlaceId]
					INNER JOIN 
						#TBL_LineUpCard P 
						ON P.UserId = PDS_B.UserId
					WHERE PDS_B.UserId= PDS_A.UserId
					AND PDS_B.DeletedDate IS NULL
					AND SDP_B.DeletedDate IS NULL
				  FOR XML PATH('')), 1, 2, '')
		FROM 
			[dbo].[PlayerDominantSide] PDS_A WITH(NOLOCK)
		INNER JOIN 
			#TBL_LineUpCard P ON P.UserId = PDS_A.UserId
		WHERE PDS_A.DeletedDate Is NULL
		GROUP BY PDS_A.UserId
		) CSV
	ON T.UserId = CSV.UserId
	
	DECLARE @SportsId INT;
	
	SELECT @SportsId = OS.SportsId
	FROM 
		[dbo].[OrgSeasonTeam] OS
	INNER JOIN
		[dbo].[GameRoster] GR WITH (NOLOCK)
		ON OS.SeasonTeamId = GR.SeasonTeamId
	INNER JOIN 
		#TBL_LineUpCard T
		ON GR.GameRosterId = T.GameRosterId
	WHERE
		OS.DeletedDate IS NULL
		AND OS.Rosterstatus ='A'
		AND GR.DeletedDate IS NULL
	
	
	--Update PlayerPOsition
	UPDATE 
		T
	SET 
		PlayerPosition = ISNULL(CSV.PositionName,'')
	FROM #TBL_LineUpCard T
	LEFT JOIN 
		(
		
		SELECT 
			PP_A.UserId
			,PositionName = 
			STUFF((SELECT ', ' + P.PositionName
				   FROM 
						[dbo].[PlayerPosition] PP_B WITH(NOLOCK)
					INNER JOIN 
						[dbo].[Position] P WITH(NOLOCK) 
						ON PP_B.PositionId = P.PositionId
					INNER JOIN 
						[dbo].[OrgSeasonTeam] OS
						ON OS.SportsId = PP_B.SportsId
					INNER JOIN
						[dbo].[GameRoster] GR WITH (NOLOCK)
						ON OS.SeasonTeamId = GR.SeasonTeamId
					INNER JOIN 
						#TBL_LineUpCard T_B
						ON GR.GameRosterId = T_B.GameRosterId
					WHERE PP_B.UserId= PP_A.UserId
					--AND PP_B.SportsId = @SportsId
					AND PP_B.DeletedDate IS NULL
					AND OS.RosterStatus ='A'
					AND P.DeletedDate IS NULL
				  FOR XML PATH('')), 1, 2, '')
		FROM 
			[dbo].[PlayerPosition] PP_A WITH(NOLOCK)
		INNER JOIN 
			[dbo].[OrgSeasonTeam] OS_A
			ON OS_A.SportsId = PP_A.SportsId
		INNER JOIN
			[dbo].[GameRoster] GR_A WITH (NOLOCK)
			ON OS_A.SeasonTeamId = GR_A.SeasonTeamId
		INNER JOIN 
			#TBL_LineUpCard T_A
			ON GR_A.GameRosterId = T_A.GameRosterId
		WHERE PP_A.DeletedDate Is NULL
		GROUP BY PP_A.UserId
		) CSV
	ON T.UserId = CSV.UserId
	
	-- Update Player Hitter Type
	UPDATE 
		T
	SET 
		PlayerHitterType = ISNULL(CSV.HitterTypeName,'')
	FROM #TBL_LineUpCard T
	LEFT JOIN 
		(
		
		SELECT 
			PH_A.UserId
			,HitterTypeName= 
			STUFF((SELECT ', ' + H.[HitterTypeName]
				   FROM 
						[dbo].[PlayerHitterType] PH_B WITH(NOLOCK)
					INNER JOIN 
						[dbo].[HitterType] H WITH(NOLOCK) 
						ON PH_B.HitterTypeId= H.HitterTypeId
					WHERE PH_B.UserId= PH_A.UserId
					AND PH_B.DeletedDate IS NULL
					AND H.DeletedDate IS NULL
					--GROUP BY PP_B.PositionId
				  FOR XML PATH('')), 1, 2, '')
		FROM 
			[dbo].[PlayerHitterType] PH_A WITH(NOLOCK)
		WHERE PH_A.DeletedDate Is NULL
		GROUP BY PH_A.UserId
		) CSV
	ON T.UserId = CSV.UserId
	
	
		
		

	 SELECT 
		RowNumber
		,GameLineUpCardId
		,(FirstName +  ' ' + LastName) AS UserFullName
		,PlayerId
		,UserProfileImage
		,LineUpNumber
		,DesignatedHitterId
		,IsDesignatedHitter
		,IsSubstitute
		,JerseyNumber
		,GraduationYear
		,PositionName
		,PositionNumber
		,PositionId
		,DominantJSON
		,PlayerPosition
		,PlayerHitterType
		,AvailableState
	 FROM #TBL_LineUpCard
	 WHERE 
	 (@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
	 AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	 ORDER BY LineUpNumber,  IsDesignatedHitter DESC 
	 
	 -- Finally Bind Pagination Info
	 SELECT @TotalRecords = COUNT(1) FROM #TBL_LineUpCard

	 IF(ISNULL(@ShowAll,0) <> 1)
		BEGIN
		 SELECT
		 @PageNumber AS PageNumber
		 ,@PageSize AS PageSize
		 ,@TotalRecords AS TotalRecords
		 ,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
		END
END



