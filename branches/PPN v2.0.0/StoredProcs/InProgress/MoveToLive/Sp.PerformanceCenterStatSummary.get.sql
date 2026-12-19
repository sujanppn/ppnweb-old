
/*TO GET TEAM'S OR Individual player performance
@Created By: Manoj Kumar Shrestha
Created Date: 04-Jan-2017
Test: 


EXEC [dbo].[Sp.PerformanceCenterStatSummary.get]
	@SeasonTeamIds		 = '10,111'
	,@UserId			 = 19
	,@RequestingUserId	 = 3
	,@RootURL  = 'https://api.ppnsports.com'
	

*/

/*
Updated By: 
Change Log Date: 
Desc:
*/

ALTER PROCEDURE [dbo].[Sp.PerformanceCenterStatSummary.get]
(
	@SeasonTeamIds		VARCHAR(100) = ''
	,@UserId			INT = 0
	,@RequestingUserId	INT = 0
	,@RootURL VARCHAR(300) = 'https://api.ppnsports.com'
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @SportsId INT, @TotalGamePlayed INT , @TotalScore INT, @SportsLookUp VARCHAR(20), @FieldName VARCHAR(60), @Stats VARCHAR(MAX)
		,@Cnt INT;
	
	
	select Items AS SeasonTeamId INTO #Tmp_SeasonTeam from [dbo].[SplitBy](@SeasonTeamIds,',');
	
	-- check if Seasonteams are from same sports or not
	SELECT @Cnt = COUNT(1) FROM 
	(SELECT OI.DefaultSportsId
	FROM
		dbo.OrgSeasonTeam OST
	INNER JOIN
		#Tmp_SeasonTeam T
		ON OST.SeasonTeamId = T.SeasonTeamId
	INNER JOIN
		dbo.OrganizationInfo OI
		ON OI.OrganizationId = OST.OrganizationId
	INNER JOIN
		dbo.SportsType ST
		ON ST.SportsId = OI.DefaultSportsId
	GROUP BY OI.DefaultSportsId) A
	
	IF @Cnt > 1 
	BEGIN
		RETURN;
	END;
	
	IF EXISTS (SELECT 1 FROM #Tmp_SeasonTeam)
	BEGIN
		-- Get SportsType
		SELECT @SportsId = OI.DefaultSportsId, @SportsLookUp = ST.DefSportsId
		FROM
			dbo.OrgSeasonTeam OST
		INNER JOIN
			#Tmp_SeasonTeam T
			ON OST.SeasonTeamId = T.SeasonTeamId
		INNER JOIN
			dbo.OrganizationInfo OI
			ON OI.OrganizationId = OST.OrganizationId
		INNER JOIN
			dbo.SportsType ST
			ON ST.SportsId = OI.DefaultSportsId
		GROUP BY OI.DefaultSportsId,ST.DefSportsId
	END;
	ELSE
	BEGIN
		SELECT @SportsId = UP.SportsId, @SportsLookUp = ST.DefSportsId
		FROM
			dbo.UserProfile UP
		INNER JOIN
			dbo.SportsType ST
			ON ST.SportsId = UP.SportsId
		WHERE
			UP.UserId = @UserId;
	END;
	
		
	-- Requesting user is coach
	IF EXISTS (SELECT 1 FROM dbo.UserInfo UI
				INNER JOIN
					dbo.EditionCategory EC
					ON EC.EditionCategoryId = UI.EditionCategoryId
				WHERE
					UI.UserId = @RequestingUserId
					AND EC.ShortName = 'CO')
	BEGIN
		-- WANT TO CHECK TEAM'S PERFORMANCE (UserId will not provide)
		IF ISNULL(@UserId,0) = 0 OR @UserId = @RequestingUserId
		BEGIN
			-- Total Game Played
			SELECT @TotalGamePlayed = COUNT(1) 
			FROM
				dbo.GameRoster GR
			INNER JOIN
				#Tmp_SeasonTeam T
				ON GR.SeasonTeamId = T.SeasonTeamId
			WHERE
				GR.GameRosterStatus = 'A'
				AND GR.DeletedDate IS NULL;
			
			--================
			IF @SportsLookUp = 'baseball'
			BEGIN
				-- Total Score
				SELECT @TotalScore = SUM(GS.Runs), @FieldName = 'Runs'
				FROM
					GMBaseballPlayerStat GS
				INNER JOIN
					dbo.GameRoster GR
					ON GR.GameRosterId = GS.GameRosterId
				INNER JOIN
					#Tmp_SeasonTeam T
					ON GR.SeasonTeamId = T.SeasonTeamId
				WHERE
					GR.GameRosterStatus = 'A'
					AND GR.DeletedDate IS NULL
					AND GS.DeletedDate IS NULL;
					 
				
				-- Individual Game Roster Record
				SELECT @Stats = '[' + ISNULL((STUFF((SELECT ', ' +
						'{"GameRosterId":' + CAST(GR.GameRosterId AS VARCHAR(10)) + ','
						+ '"GameCount":" GM ' + CAST((ROW_NUMBER() OVER (ORDER BY GR.GameRosterId)) AS VARCHAR(3)) + '",'
						+'"FieldName1":"AtBat" ,' 
						+'"TotalValue1":' + ISNULL(CAST(SUM(GS.AtBat) AS VARCHAR(10)),0) + ','
						+'"FieldName2":"BatHits" ,' 
						+'"TotalValue2":' + ISNULL(CAST(SUM(GS.BatHits) AS VARCHAR(10)),0) + ','
						+'"FieldName3":"QABs" ,' 
						+'"TotalValue3":' + ISNULL(CAST(SUM(GS.QABs) AS VARCHAR(10)),0) + '}'
						
					FROM
						GMBaseballPlayerStat GS
					INNER JOIN
						dbo.GameRoster GR
						ON GR.GameRosterId = GS.GameRosterId
					INNER JOIN
						#Tmp_SeasonTeam T
						ON GR.SeasonTeamId = T.SeasonTeamId
					WHERE
						GR.GameRosterStatus = 'A'
						AND GR.DeletedDate IS NULL
						AND GS.DeletedDate IS NULL
					GROUP BY GR.GameRosterId
					ORDER BY GR.GameRosterId
				FOR XML PATH ('') , root('MyString'), type 
						 ).value('/MyString[1]','varchar(max)'),1,2,'')),'') + ']' ;
					
			END;
			ELSE IF @SportsLookUp = 'Soccer'
			BEGIN	
				-- Total Score
				SELECT @TotalScore = SUM(GS.Goals), @FieldName = 'Goals'
				FROM
					GMSoccerPlayerStat GS
				INNER JOIN
					dbo.GameRoster GR
					ON GR.GameRosterId = GS.GameRosterId
				INNER JOIN
					#Tmp_SeasonTeam T
					ON GR.SeasonTeamId = T.SeasonTeamId
				WHERE
					GR.GameRosterStatus = 'A'
					AND GR.DeletedDate IS NULL
					AND GS.DeletedDate IS NULL;
				
				-- Individual GameRoster Record	
				SELECT @Stats = '[' + ISNULL((STUFF((SELECT ', ' +
						'{"GameRosterId":' + CAST(GR.GameRosterId AS VARCHAR(10)) + ','
						+ '"GameCount":" GM ' + CAST((ROW_NUMBER() OVER (ORDER BY GR.GameRosterId)) AS VARCHAR(3)) + '",'
						+'"FieldName1":"Goals" ,' 
						+'"TotalValue1":' + ISNULL(CAST(SUM(GS.Goals) AS VARCHAR(10)),0) + ','
						+'"FieldName2":"Assists" ,' 
						+'"TotalValue2":' + ISNULL(CAST(SUM(GS.Assists) AS VARCHAR(10)),0) + ','
						+'"FieldName3":"Shots On Goal" ,' 
						+'"TotalValue3":' + ISNULL(CAST(SUM(GS.ShotsOnGoal) AS VARCHAR(10)),0) + '}'
						
					FROM
						GMSoccerPlayerStat GS
					INNER JOIN
						dbo.GameRoster GR
						ON GR.GameRosterId = GS.GameRosterId
					INNER JOIN
						#Tmp_SeasonTeam T
						ON GR.SeasonTeamId = T.SeasonTeamId
					WHERE
						GR.GameRosterStatus = 'A'
						AND GR.DeletedDate IS NULL
						AND GS.DeletedDate IS NULL
					GROUP BY GR.GameRosterId
					ORDER BY GR.GameRosterId
				FOR XML PATH ('') , root('MyString'), type 
						 ).value('/MyString[1]','varchar(max)'),1,2,'')),'') + ']';
					
			END;
				
			SELECT @TotalGamePlayed AS TotalGamePlayed, ISNULL(@TotalScore,0) AS TotalScore, @FieldName AS FieldName, @Stats AS Stats
			
			RETURN;
		END;
	END;
	
	--======= for rest of  all case
	IF @SportsLookUp = 'baseball'
	BEGIN	
		-- Total Game Played
		SELECT @TotalGamePlayed = COUNT(1) 
		FROM
			dbo.GameRoster GR
		INNER JOIN
			#Tmp_SeasonTeam T
			ON GR.SeasonTeamId = T.SeasonTeamId
		INNER JOIN
			dbo.GameRosterPlayer GRP
			ON GR.GameRosterId = GRP.GameRosterId
		INNER JOIN
			dbo.OrgPlayer OP
			ON OP.PlayerId = GRP.PlayerId
		INNER JOIN
			dbo.GMBaseballPlayerStat GS
			ON GS.GameRosterId = GRP.GameRosterId
			AND GS.PlayerId = GRP.PlayerId
		WHERE
			GR.GameRosterStatus = 'A'
			AND OP.UserId = @UserId
			AND GR.DeletedDate IS NULL
			AND GS.DeletedDate IS NULL
			AND GRP.DeletedDate IS NULL;
		
		-- Total Score
		SELECT @TotalScore = SUM(GS.Runs), @FieldName = 'Runs'
		FROM
			dbo.GMBaseballPlayerStat GS
		INNER JOIN
			dbo.GameRoster GR
			ON GR.GameRosterId = GS.GameRosterId
		INNER JOIN
			#Tmp_SeasonTeam T
			ON GR.SeasonTeamId = T.SeasonTeamId
		INNER JOIN
			dbo.OrgPlayer OP
			ON OP.PlayerId = GS.PlayerId
		WHERE
			GR.GameRosterStatus = 'A'
			AND OP.UserId = @UserId			
			AND GR.DeletedDate IS NULL
			AND GS.DeletedDate IS NULL;
			
		--======= Individual GameRoster Record	
		SELECT @Stats =  '[' + ISNULL((STUFF((SELECT ', ' +
				'{"GameRosterId":' + CAST(GR.GameRosterId AS VARCHAR(10)) + ','
				+ '"GameCount":" GM ' + CAST((ROW_NUMBER() OVER (ORDER BY GR.GameRosterId)) AS VARCHAR(3)) + '",'
				+'"FieldName1":"AtBat" ,' 
				+'"TotalValue1":' + ISNULL(CAST(GS.AtBat AS VARCHAR(10)),0) + ','
				+'"FieldName2":"BatHits" ,' 
				+'"TotalValue2":' + ISNULL(CAST(GS.BatHits AS VARCHAR(10)),0) + ','
				+'"FieldName3":"QABs" ,' 
				+'"TotalValue3":' + ISNULL(CAST(GS.QABs AS VARCHAR(10)),0) + '}'
				
			FROM
				dbo.GMBaseballPlayerStat GS
			INNER JOIN
				dbo.GameRoster GR
				ON GR.GameRosterId = GS.GameRosterId
			INNER JOIN
				#Tmp_SeasonTeam T
				ON GR.SeasonTeamId = T.SeasonTeamId
			INNER JOIN
				dbo.OrgPlayer OP
				ON OP.PlayerId = GS.PlayerId
			WHERE
				GR.GameRosterStatus = 'A'
				AND OP.UserId = @UserId	
				AND GR.DeletedDate IS NULL
				AND GS.DeletedDate IS NULL
			ORDER BY GR.GameRosterId
		FOR XML PATH ('') , root('MyString'), type 
				 ).value('/MyString[1]','varchar(max)'),1,2,'')),'') + ']';
				 
		SELECT @TotalGamePlayed AS TotalGamePlayed, ISNULL(@TotalScore,0) AS TotalScore, @FieldName AS FieldName, @Stats AS Stats
			
			RETURN;

	END;
	ELSE IF @SportsLookUp = 'Soccer'
	BEGIN	
		-- Total Game Played
		SELECT @TotalGamePlayed = COUNT(1) 
		FROM
			dbo.GameRoster GR
		INNER JOIN
			#Tmp_SeasonTeam T
			ON GR.SeasonTeamId = T.SeasonTeamId
		INNER JOIN
			dbo.GameRosterPlayer GRP
			ON GR.GameRosterId = GRP.GameRosterId
		INNER JOIN
			dbo.OrgPlayer OP
			ON OP.PlayerId = GRP.PlayerId
		INNER JOIN
			dbo.GMSoccerPlayerStat GS
			ON GS.GameRosterId = GRP.GameRosterId
			AND GS.PlayerId = GRP.PlayerId
		WHERE
			GR.GameRosterStatus = 'A'
			AND OP.UserId = @UserId
			AND GR.DeletedDate IS NULL
			AND GS.DeletedDate IS NULL
			AND GRP.DeletedDate IS NULL;
			
		-- Total Score
		SELECT @TotalScore = SUM(GS.Goals), @FieldName = 'Goals'
		FROM
			GMSoccerPlayerStat GS
		INNER JOIN
			dbo.GameRoster GR
			ON GR.GameRosterId = GS.GameRosterId
		INNER JOIN
			#Tmp_SeasonTeam T
			ON GR.SeasonTeamId = T.SeasonTeamId
		INNER JOIN
			dbo.OrgPlayer OP
			ON OP.PlayerId = GS.PlayerId
		WHERE
			GR.GameRosterStatus = 'A'
			AND OP.UserId = @UserId			
			AND GR.DeletedDate IS NULL
			AND GS.DeletedDate IS NULL;
			
		--Individual GameRoster Record	
		SELECT @Stats = '[' + ISNULL((STUFF((SELECT ', ' +
				'{"GameRosterId":' + CAST(GR.GameRosterId AS VARCHAR(10)) + ','
				+ '"GameCount":" GM ' + CAST((ROW_NUMBER() OVER (ORDER BY GR.GameRosterId)) AS VARCHAR(3)) + '",'
				+'"FieldName1":"Goals" ,' 
				+'"TotalValue1":' + ISNULL(CAST(GS.Goals AS VARCHAR(10)),0) + ','
				+'"FieldName2":"Assists" ,' 
				+'"TotalValue2":' + ISNULL(CAST(GS.Assists AS VARCHAR(10)),0) + ','
				+'"FieldName3":"Shots On Goal" ,' 
				+'"TotalValue3":' + ISNULL(CAST(GS.ShotsOnGoal AS VARCHAR(10)),0) + '}'
				
			FROM
				GMSoccerPlayerStat GS
			INNER JOIN
				dbo.GameRoster GR
				ON GR.GameRosterId = GS.GameRosterId
			INNER JOIN
				#Tmp_SeasonTeam T
				ON GR.SeasonTeamId = T.SeasonTeamId
			INNER JOIN
				dbo.OrgPlayer OP
				ON OP.PlayerId = GS.PlayerId
			WHERE
				GR.GameRosterStatus = 'A'
				AND OP.UserId = @UserId	
				AND GR.DeletedDate IS NULL
				AND GS.DeletedDate IS NULL
			ORDER BY GR.GameRosterId
		FOR XML PATH ('') , root('MyString'), type 
				 ).value('/MyString[1]','varchar(max)'),1,2,'')),'') + ']' ;
				 
		SELECT @TotalGamePlayed AS TotalGamePlayed, ISNULL(@TotalScore,0) AS TotalScore, @FieldName AS FieldName, @Stats AS Stats
			
		RETURN;		 
	END;
	
	
	
	
	
END;