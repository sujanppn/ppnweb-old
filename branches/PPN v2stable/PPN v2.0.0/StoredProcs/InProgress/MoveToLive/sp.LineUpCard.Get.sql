/*
Created by:      Prashant
Created Date:    3/31/2015
Desc:            To Get Data From [dbo].[LineUpCard] 
Test: 
EXEC [dbo].[sp.LineUpCard.Get]
@LineUpCardId = 0
,@LineUpNumber = 0
,@PlayerId = 0
,@TeamRosterId = 0
,@SeasonTeamId = 0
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

ALTER PROCEDURE [dbo].[sp.LineUpCard.Get]
(
	@LineUpCardId INT = 0
	,@LineUpNumber INT = 0
	,@PlayerId INT = 0
	,@TeamRosterId INT = 0
	,@SeasonTeamId INT = 0
	,@PageNumber INT = 1
	,@ShowDeleted SMALLINT = 0
	,@PageSize INT = 20
	,@RootURL VARCHAR(200) = ''
	,@ShowAll INT = 0
) AS 
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @TotalRecords INT = 0,@CutoffMonth	INT,@CutOffDay INT;
	DECLARE @CurrentDate Datetime = GETUTCDATE();
	DECLARE @SeasonId INT, @SportsId INT;
	
	SELECT @SeasonId = SeasonId ,@CutoffMonth = CutoffMonth, @CutOffDay = CutOffDay
	FROM
		[dbo].[OrgSeasonTeam] WITH (NOLOCK)
	WHERE SeasonTeamId = @SeasonTeamId
	AND DeletedDate IS NULL;
	
	
	--CREATING TEMPORARY TABLE 
	CREATE TABLE #TBL_LineUpCard(RowNumber INT IDENTITY(1,1) ,LineUpCardId INT ,LineUpNumber INT,PlayerId INT, UserId INT, TeamRosterId INT
								,SeasonTeamId INT,DesignatedHitterId INT, IsDesignatedHitter BIT,IsSubstitute BIT
								, FirstName VARCHAR(50), LastName VARCHAR(50), UserFullName VARCHAR(200), CreatedDate DATETIME, CreatedBy INT
								, DeletedDate DATETIME, DeletedBy INT, UserProfileImage VARCHAR(800)
								, PositionName VARCHAR(60), PositionNumber VARCHAR(2),PositionId INT
								,PlayerPosition VARCHAR(MaX),PlayerHitterType VARCHAR(MAX)
								,GraduationYear VARCHAR(4), JerseyNumber VARCHAR(3),DominantJSON VARCHAR(MAX)
								, AvailableState VARCHAR(30), DOB VARCHAR(30), PlayerAge INT );
	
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
	( LineUpCardId, LineUpNumber, PlayerId, UserId, TeamRosterId, SeasonTeamId, DesignatedHitterId, IsDesignatedHitter
	, IsSubstitute, CreatedDate, CreatedBy, DeletedDate, DeletedBy, PositionNumber,PositionId, FirstName, LastName, UserFullName, UserProfileImage, JerseyNumber,GraduationYear,AvailableState, DOB, PlayerAge)
	SELECT
		ISNULL(L.[LineUpCardId],0) AS LineUpCardId
		,ISNULL(L.[LineUpNumber],0) AS LineUpNumber
		,ISNULL(L.[PlayerId],0) AS PlayerId
		, ISNULL(OP.Userid,0) As UserId
		,ISNULL(L.[TeamRosterId],0) AS TeamRosterId
		,ISNULL(L.[SeasonTeamId],0) AS SeasonTeamId
		,(SELECT PlayerId FROM [dbo].[LineUpCard] WITH (NOLOCK) WHERE LineupCardId = ISNULL(L.[DesignatedHitterId],0)) AS DesignatedHitterId     --ISNULL(L.[DesignatedHitterId],0) AS DesignatedHitterId
		,ISNULL(L.[IsDesignatedHitter],1) AS IsDesignatedHitter
		,ISNULL(L.[IsSubstitute],1) AS IsSubstitute
		,ISNULL(CONVERT(VARCHAR(10),L.[CreatedDate],1),'') AS CreatedDate
		,ISNULL(L.[CreatedBy],0) AS CreatedBy
		,ISNULL(CONVERT(VARCHAR(10),L.[DeletedDate],1),'') AS DeletedDate
		,ISNULL(L.[DeletedBy],0) AS DeletedBy
		,P.PositionNumber AS PositionNumber
		,P.PositionId AS PositionId
		,UI.FirstName As FirstName
		,UI.LastName AS LastName
		,UI.FullName AS UserFullName
		,CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END AS UserProfileImage
		,ST.JerseyNumber
		,UP.HighSchoolGraduation AS GraduationYear
		, ISNULL(A.AvailState,'Available') AS AvailableState
		, FORMAT ( UI.BirthDate, 'd', 'en-US' ) AS DOB
		,(CASE WHEN @CutoffMonth IS NOT NULL AND @CutoffDay IS NOT NULL
					THEN [dbo].[Fn.UserCutoffAge] (OP.UserId,@CutoffMonth,@CutoffDay)
					ELSE [dbo].[Fn.UserAge](OP.UserId, OI.DefaultSportsId) END) AS PlayerAge
	--INTO #TBL_LineUpCard
	FROM 
		--TMP_TBL T
	--INNER JOIN 
		[dbo].[LineUpCard] L  WITH(NOLOCK) 
		--ON L.LineUpCardId = T.LineUpCardId
	INNER JOIN 
		[dbo].[OrgPlayer] OP WiTH(NOLOCK) 
		ON OP.PlayerId = L.PlayerId
	INNER JOIN
		[dbo].[OrganizationInfo] OI WITH (NOLOCK)
		ON OI.OrganizationId = OP.OrganizationId
	INNER JOIN
		[dbo].[SeasonPlayer] SP WITH (NOLOCK)
		ON OP.PlayerId = SP.PlayerId
	INNER JOIN 
		[dbo].[VW_UserProfile] UI WITH(NOLOCK) 
		ON UI.UserId = OP.UserId
	INNER JOIN 
		[dbo].[UserProfile] UP WITH(NOLOCK) 
		ON UP.UserId = UI.UserId
	INNER JOIN 
		[dbo].[OrgSeasonTeamRoster] ST
		ON L.TeamRosterId = ST.TeamRosterId
	LEFT JOIN
		[dbo].[Position] P
		ON L.PositionId = P.PositionId
	LEFT JOIN
		[dbo].[UserUnavailableNote] UN WITH (NOLOCK)
		ON UP.UserId = UN.UserId
		AND FromDate <=  @CurrentDate
		AND ToDate >  @CurrentDate  
	LEFT JOIN	
		[dbo].[AvailableState] A WITH (NOLOCK) 
		ON UN.AvailableId = A.AvailableId
	WHERE 
		(ISNULL(@LineUpCardId,0) = 0 OR L.LineUpCardId = @LineUpCardId)
		AND SP.SeasonId = @SeasonId
		AND SP.IsActive = 1
		AND (ISNULL(@LineUpNumber,0) = 0 OR L.LineUpNumber = @LineUpNumber)
		AND (ISNULL(@PlayerId,0) = 0 OR L.PlayerId = @PlayerId)
		AND (ISNULL(@TeamRosterId,0) = 0 OR L.TeamRosterId = @TeamRosterId)
		AND (ISNULL(@SeasonTeamId,0) = 0 OR L.SeasonTeamId = @SeasonTeamId)
		AND (L.DeletedDate IS NULL)
		AND OP.DeletedDate IS NULL
		AND SP.DeletedDate IS NULL
		AND ST.DeletedDate IS NULL
		AND UP.DeletedDate IS NULL
		

	-- selecting sportsId
	SELECT @SportsId = OS.SportsId
	FROM 
		[dbo].[OrgSeasonTeam] OS
	INNER JOIN 
		#TBL_LineUpCard T
		ON OS.SeasonTeamId = T.SeasonTeamId


	--Update DominantJSON	
	UPDATE 
		T
	SET 
		DominantJSON = '['+ISNULL(CSV.DominantJSON,'') + ']'
	FROM #TBL_LineUpCard T
	LEFT JOIN 
		(
		
		SELECT 
			P.UserId
			,DominantJSON = 
			STUFF((SELECT ', ' + '{"DominantPlaceId":' + '"' + CAST(ISNULL(PDS_B.DominantPlaceId,0) AS VARCHAR(4)) 
							   +'",' + '"DominantType":' + '"' + ISNULL(PDS_B.DominantType,'') 
							   +'",' + '"ShortName":' + '"' + SDP_B.ShortName 
							   + '",' + + '"DominantPlaceName":' + '"' + SDP_B.DominantPlaceName +  '"}'
				   FROM 
						[dbo].[SportsDominantPlace] SDP_B WITH(NOLOCK)
					LEFT JOIN 
						[dbo].[PlayerDominantSide] PDS_B WITH(NOLOCK) 
						ON PDS_B.[DominantPlaceId] = SDP_B.[DominantPlaceId]
						AND PDS_B.UserId= P.UserId
						AND PDS_B.DeletedDate IS NULL
					INNER JOIN 
						#TBL_LineUpCard P_A 
						ON P_A.UserId = PDS_B.UserId
					WHERE SDP_B.SportsId = @SportsId					
					AND SDP_B.DeletedDate IS NULL
				  FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'), 1, 2, '')
		FROM 
			#TBL_LineUpCard P 
		) CSV
	ON T.UserId = CSV.UserId
	
	
	
	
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
						#TBL_LineUpCard T_B
						ON OS.SeasonTeamId = T_B.SeasonTeamId
					WHERE PP_B.UserId= PP_A.UserId
					--AND PP_B.SportsId = @SportsId
					AND PP_B.DeletedDate IS NULL
					AND P.DeletedDate IS NULL
				  FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'), 1, 2, '')
		FROM 
			[dbo].[PlayerPosition] PP_A WITH(NOLOCK)
		INNER JOIN 
			[dbo].[OrgSeasonTeam] OS_A
			ON OS_A.SportsId = PP_A.SportsId
		INNER JOIN 
			#TBL_LineUpCard T_A
			ON OS_A.SeasonTeamId = T_A.SeasonTeamId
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
				  FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'), 1, 2, '')
		FROM 
			[dbo].[PlayerHitterType] PH_A WITH(NOLOCK)
		WHERE PH_A.DeletedDate Is NULL
		GROUP BY PH_A.UserId
		) CSV
	ON T.UserId = CSV.UserId
	
	
		
		

	 SELECT 
		RowNumber
		,LineUpCardId
		,(UserFullName) AS UserFullName
		,PlayerId
		,UserProfileImage
		,LineUpNumber
		,DesignatedHitterId
		,IsDesignatedHitter
		,IsSubstitute
		,JerseyNumber
		,GraduationYear
		,PositionNumber
		,PositionId
		,DominantJSON
		,PlayerPosition
		,PlayerHitterType
		,AvailableState
		,DOB
		,PlayerAge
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



