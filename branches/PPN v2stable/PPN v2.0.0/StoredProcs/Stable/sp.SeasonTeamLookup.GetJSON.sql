

/*THIS PROCEDURE IS USED TO GET Season List and Year List
@Created By: Manoj Kumar Shrestha
Created Date: 20-Mar-20015
Test: 

	DECLARE @LookupJSON VARCHAR(MAX)

	EXEC [dbo].[sp.SeasonTeamLookup.GetJSON] 
		@OrganizationId = 3143
		,@SportsId = 0
		,@LookupForCSV = 'ALL'
		,@LookupJSON = @LookupJSON OUTPUT

	SELECT @LookupJSON
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.SeasonTeamLookup.GetJSON]
(
	@OrganizationId		INT
	,@SportsId 		INT
	,@LookupForCSV VARCHAR(500) = 'ALL'
	,@LookupJSON VARCHAR(MAX) OUTPUT
)
AS
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @CurDate DATE = GETUTCDATE();
	SET @LookupForCSV = UPPER(RTRIM(@LookupForCSV));
	SET @LookupJSON = '';
	
	
	IF @SportsId = 0
		BEGIN
			SELECT 
				@SportsId = DefaultSportsId
			FROM [dbo].[OrganizationInfo]
			WHERE OrganizationId = @OrganizationId
		END
	SELECT 
		items
	INTO #LookupList
	FROM [dbo].[SplitBy](@LookupForCSV,',');
	
	-- Fill for Season List
	SET @LookupJSON += '"SEASONLIST" : ['
	IF EXISTS (SELECT 1 FROM #LookupList WHERE items IN ('SEASONLIST','ALL'))
		BEGIN

			SELECT 		
				@LookupJSON  +=  ISNULL(SUBSTRING(
					(SELECT ',' 
								+ '{"Id":' +  CAST( O.SeasonId AS VARCHAR(4)) +',' 
								+ '"Value":' + '"' + O.SeasonName + '",'
								+'"StartDate":'+ '"'+CAST(O.SeasonStartDate AS VARCHAR(20)) + '",'
								+'"EndDate":' + '"' + CAST(O.SeasonEndDate AS VARCHAR(20)) + '" }'
																
								/*+ '"Value":' + '"' + O.SeasonName + ' (' +DateName( month , DateAdd( month , O.SeasonStartMonth , -1 )) 
								+ ' ' + CAST(O.SeasonStartDay AS VARCHAR(2)) + ' - ' + DateName( month , DateAdd( month , O.SeasonEndMonth , -1 ))
								+ ' ' + CAST(O.SeasonEndDay AS VARCHAR(2))+ ')" }'*/
					FROM 
						[dbo].[OrgSeason] O WITH(NOLOCK)
					WHERE O.OrganizationId = @OrganizationId 
					AND O.IsActive = 1
					AND @CurDate BETWEEN O.SeasonStartDate AND O.SeasonEndDate  -- to get current
					AND O.DeletedDate IS NULL
					ORDER BY O.[SeasonName]
					FOR XML PATH('')),2,200000),'');
		END;
		
		SET @LookupJSON += ']';

		print  @LookupJSON
	
	-- Fill for Year List
	SET @LookupJSON += ', "YEARLIST" : ['
	IF EXISTS (SELECT 1 FROM #LookupList WHERE items IN ('YEARLIST','ALL'))
	BEGIN
		DECLARE  @MinYear INT, @MaxYear INT;
		SET @MinYear = YEAR(Getdate())-3;
		SET @MaxYear = YEAR(Getdate())+1;
		
		WHILE @MinYear <= @MaxYear
		BEGIN
			SET @LookupJSON += CAST(@MinYear AS VARCHAR(4)) + ',';
			SET @MinYear = @MinYear + 1;
	
		END;  -- END OF WHILE LOOP
	
		SET @LookupJSON = LEFT(@LookupJSON,DATALENGTH(@LookupJSON)-1);
	END ;  	-- YEARLIST END IF
	
	SET @LookupJSON += ']';
	print  @LookupJSON
	
	-- Fill for PlayingCategory
	SET @LookupJSON += ', "PLAYINGCATEGORY" : ['
	IF EXISTS (SELECT 1 FROM #LookupList WHERE items IN ('PLAYINGCATEGORY','ALL'))
	BEGIN
		IF EXISTS (SELECT 1 FROM [dbo].[PlayingCategory] WITH(NOLOCK) WHERE  DeletedDate IS NULL)
		BEGIN
		SELECT 		
		@LookupJSON  +=  ISNULL(SUBSTRING(
			(SELECT ',' 
						+ '{"Id":' +  CAST( PlayingCategoryId AS VARCHAR(4)) +',' 
						+ '"Value":' + '"' + ISNULL(PlayingCategoryName,'') + '" }'
			FROM [dbo].[PlayingCategory] WITH(NOLOCK)
			WHERE OrganizationId = @OrganizationId
			AND DeletedDate IS NULL
			ORDER BY [PlayingCategoryName]
			FOR XML PATH('')),2,200000),'');
		END;
	END ;  	-- PLAYINGCATEGORY END IF
	
	SET @LookupJSON += ']';
		print  @LookupJSON
	
	-- Fill for TeamType
	SET @LookupJSON += ', "TEAMTYPE" : ['
	IF EXISTS (SELECT 1 FROM #LookupList WHERE items IN ('TEAMTYPE','ALL'))
	BEGIN
		SELECT 		
		@LookupJSON  +=  ISNULL(SUBSTRING(
			(SELECT ',' 
						+ '{"Id":' +  CAST( TeamTypeId AS VARCHAR(4)) +',' 
						+ '"Value":' + '"' + TeamTypeName + '" }'
			FROM [dbo].[TeamType] WITH(NOLOCK)
			WHERE DeletedDate IS NULL
			ORDER BY [TeamTypeName]
			FOR XML PATH('')),2,200000),'');		
	END ;  	-- TeamType END IF
	
	SET @LookupJSON += ']';
	
	DECLARE @Sports INT;
	
	SELECT @Sports = DefaultSportsId 
		FROM [dbo].[OrganizationInfo]
	WHERE OrganizationId = @OrganizationId;
	
	-- Fill for Team Skill Level
	SET @LookupJSON += ', "TEAMSKILLLEVEL" : ['
	IF EXISTS (SELECT 1 FROM #LookupList WHERE items IN ('TEAMSKILLLEVEL','ALL'))
	BEGIN
		SELECT 		
		@LookupJSON  +=  ISNULL(SUBSTRING(
			(SELECT ',' 
						+ '{"Id":' +  CAST( TeamSkillLevelId AS VARCHAR(4)) +',' 
						+ '"Value":' + '"' + TeamSkillName + '" }'
			FROM [dbo].[TeamSkillLevel] WITH(NOLOCK)
			WHERE SportsId = @Sports
			AND DeletedDate IS NULL
			ORDER BY [TeamSkillName]
			FOR XML PATH('')),2,200000),'');		
	END ;  	-- Team Skill Level END IF

		
	SET @LookupJSON += ']';
		print  @LookupJSON
	-- Fill for Age Level
	SET @LookupJSON += ', "AGELEVEL" : ['
	IF EXISTS (SELECT 1 FROM #LookupList WHERE items IN ('AGELEVEL','ALL'))
	BEGIN
		IF EXISTS (SELECT 1 FROM [dbo].OrganizationInfo 
					WHERE OrganizationId =@OrganizationId 
					AND OrganizationTypeId IN (SELECT organizationTypeId from OrganizationType where AgeLevelDisplay = 1))
		BEGIN
			SELECT
			@LookupJSON  +=  ISNULL(SUBSTRING(
				(SELECT ',' 
							+ '{"Id":' +  CAST( GroupId AS VARCHAR(4)) +',' 
							+ '"Value":' + '"' + GroupName + '",'
							+ '"ShortName":' + '"' + [ShortName] + '" }'
				FROM [dbo].[AgeGroup] WITH(NOLOCK)
				WHERE SportsId = @Sports
				AND DeletedDate IS NULL
				ORDER BY [UptoAge], GroupName
				FOR XML PATH('')),2,200000),'');		
		END; 	-- OrganizationType END IF
	END ;  	-- Age Level END IF

	SET @LookupJSON += ']';
	
	-- Fill for Sports Wise POsition
	SET @LookupJSON += ', "SPORTSPOSITION" : ['
	IF EXISTS (SELECT 1 FROM #LookupList WHERE items IN ('SPORTSPOSITION','ALL'))
	BEGIN
		IF EXISTS (SELECT 1 FROM [dbo].[Position] WHERE SportsId =@SportsId )
		BEGIN
			SELECT
			@LookupJSON  +=  ISNULL(SUBSTRING(
				(SELECT ',' 
							+ '{"Id":' +  CAST( P.[PositionId] AS VARCHAR(4)) +',' 
							+ '"Value":' + '"' + P.PositionName + '",'
							+ '"ShortName":' + '"' + ISNULL(P.ShortName,'') + '" }'
				FROM 
					[dbo].[Position] P WITH(NOLOCK) 
				WHERE 
					P.SportsId = @SportsId
					AND P.DeletedDate IS NULL
				ORDER BY P.[PositionName]
				FOR XML PATH('')),2,200000),'');		
		END; 	-- OrganizationType END IF
	END ;  	-- Age Level END IF

	SET @LookupJSON += ']';

	-- Fill for ORGANIZATION SPONSER
	SET @LookupJSON += ', "ORGSPONSER" : ['
	IF EXISTS (SELECT 1 FROM #LookupList WHERE items IN ('ORGSPONSER','ALL'))
	BEGIN
		IF EXISTS (SELECT 1 FROM [dbo].[OrgSponsor] WHERE [OrganizationId] =@OrganizationId)
		BEGIN
			SELECT
			@LookupJSON  +=  ISNULL(SUBSTRING(
				(SELECT ',' 
							+ '{"Id":' +  CAST( O.OrgSponsorId AS VARCHAR(4)) +',' 
							+ '"Value":' + '"' + ISNULL(O.[SponsorName],'') + '" }'
				FROM
					[dbo].[OrgSponsor] O WITH(NOLOCK)
				WHERE 
					O.DeletedDate IS NULL
					AND O.OrganizationId = @OrganizationId
				ORDER BY O.[SponsorName]
				FOR XML PATH('')),2,200000),'');		
		END; 	-- OrganizationType END IF
	END ;  	-- Age Level END IF

	SET @LookupJSON += ']';

	SET @LookupJSON = '{' + @LookupJSON + '}'

END; -- END OF PROCEDURE




