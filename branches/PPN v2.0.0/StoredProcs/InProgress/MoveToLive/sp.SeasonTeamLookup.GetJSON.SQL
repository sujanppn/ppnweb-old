
/*THIS PROCEDURE IS USED TO GET Season List and Year List
@Created By: Manoj Kumar Shrestha
Created Date: 20-Mar-20015
Test: 

	DECLARE @LookupJSON VARCHAR(MAX)

	EXEC [dbo].[sp.SeasonTeamLookup.GetJSON] 
		@OrganizationId = 2502
		,@SportsId = 1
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

	DECLARE @CurDate DATE = GETUTCDATE(), @OrganizationTypeId INT;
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
								+ '{"Id":' +  CAST( O.SeasonId AS VARCHAR(12)) +',' 
								+ '"Value":' + '"' +[dbo].[Fn.JSONFormatter](O.SeasonName)  + '",'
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
					FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),2,200000),'');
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
						+ '{"Id":' +  CAST( P.PlayingCategoryId AS VARCHAR(10)) +',' 
						+ '"UptoAge":' + CAST(A.UptoAge AS VARCHAR(6)) + ','
						+ '"Value":' + '"' + ISNULL(P.PlayingCategoryName,'') + '" }'
			FROM [dbo].[PlayingCategory] P WITH(NOLOCK)
			INNER JOIN	
				AgeGroup A
				ON A.GroupId = P.AgeGroupId
			WHERE P.OrganizationId = @OrganizationId
			AND P.DeletedDate IS NULL
			AND A.DeletedDate IS NULL
			ORDER BY P.[PlayingCategoryName]
			FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),2,200000),'');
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
						+ '{"Id":' +  CAST( TeamTypeId AS VARCHAR(10)) +',' 
						+ '"Value":' + '"' + TeamTypeName + '" }'
			FROM [dbo].[TeamType] WITH(NOLOCK)
			WHERE DeletedDate IS NULL
			ORDER BY [TeamTypeName]
			FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),2,200000),'');		
	END ;  	-- TeamType END IF
	
	SET @LookupJSON += ']';
	
	DECLARE @Sports INT;
	
	SELECT @Sports = DefaultSportsId, @OrganizationTypeId = OrganizationTypeId 
		FROM [dbo].[OrganizationInfo]
	WHERE OrganizationId = @OrganizationId;
	
	-- Fill for Team Skill Level
	SET @LookupJSON += ', "TEAMSKILLLEVEL" : ['
	IF EXISTS (SELECT 1 FROM #LookupList WHERE items IN ('TEAMSKILLLEVEL','ALL'))
	BEGIN
		IF EXISTS (SELECT 1 FROM [dbo].[Organizationtype] WITH (NOLOCK)
						WHERE OrganizationTypeId = @OrganizationTypeId
						AND ShortName = 'Pro'
						AND DeletedDate IS NULL)
		BEGIN
			SELECT 		
			@LookupJSON  +=  ISNULL(SUBSTRING(
				(SELECT ',' 
							+ '{"Id":' +  CAST( TeamSkillLevelId AS VARCHAR(10)) +',' 
							+ '"Value":' + '"' + TeamSkillName + '" }'
				FROM [dbo].[TeamSkillLevel] WITH(NOLOCK)
				WHERE ISNULL(SportsId,@SportsId) = @SportsId
				AND OrganizationTypeId = @OrganizationTypeId
				AND DeletedDate IS NULL
				ORDER BY [TeamSkillName]
				FOR XML PATH(''), root('MyString'), type 
						 ).value('/MyString[1]','varchar(max)'),2,200000),'');		
		END;
		ELSE
		BEGIN
			SELECT 		
			@LookupJSON  +=  ISNULL(SUBSTRING(
				(SELECT ',' 
							+ '{"Id":' +  CAST( TeamSkillLevelId AS VARCHAR(10)) +',' 
							+ '"Value":' + '"' + TeamSkillName + '" }'
				FROM [dbo].[TeamSkillLevel] WITH(NOLOCK)
				WHERE ISNULL(SportsId,@SportsId) = @SportsId
				AND ISNULL(OrganizationTypeId,@OrganizationTypeId)= @OrganizationTypeId
				AND DeletedDate IS NULL
				ORDER BY [TeamSkillName]
				FOR XML PATH(''), root('MyString'), type 
						 ).value('/MyString[1]','varchar(max)'),2,200000),'');
		END;
	
		/*IF EXISTS(SELECT 1 FROM [dbo].[TeamSkillLevel] WITH(NOLOCK)
					WHERE SportsId = @Sports
					AND DeletedDate IS NULL)
		BEGIN
			IF EXISTS (SELECT 1 FROM [dbo].[Organizationtype] WITH (NOLOCK)
						WHERE OrganizationTypeId = @OrganizationTypeId
						AND ShortName = 'Pro'
						AND DeletedDate IS NULL)
			BEGIN
				SELECT 
				@LookupJSON  +=  ISNULL(SUBSTRING(
				(SELECT ',' 
							+ '{"Id":' +  CAST( TeamSkillLevelId AS VARCHAR(4)) +',' 
							+ '"Value":' + '"' + TeamSkillName + '" }'
				FROM [dbo].[TeamSkillLevel] WITH(NOLOCK)
				WHERE SportsId = @Sports
				AND ShortName = 'Pro'
				AND DeletedDate IS NULL
				ORDER BY [TeamSkillName]
				FOR XML PATH(''), root('MyString'), type 
						 ).value('/MyString[1]','varchar(max)'),2,200000),'');	
			END;
			ELSE
			BEGIN
				SELECT 		
				@LookupJSON  +=  ISNULL(SUBSTRING(
					(SELECT ',' 
								+ '{"Id":' +  CAST( TeamSkillLevelId AS VARCHAR(4)) +',' 
								+ '"Value":' + '"' + TeamSkillName + '" }'
					FROM [dbo].[TeamSkillLevel] WITH(NOLOCK)
					WHERE SportsId = @Sports
					AND ShortName <> 'Pro'
					AND DeletedDate IS NULL
					ORDER BY [TeamSkillName]
					FOR XML PATH(''), root('MyString'), type 
							 ).value('/MyString[1]','varchar(max)'),2,200000),'');
			END;
		END;
		ELSE
		BEGIN
			SELECT 		
			@LookupJSON  +=  ISNULL(SUBSTRING(
				(SELECT ',' 
							+ '{"Id":' +  CAST( TeamSkillLevelId AS VARCHAR(4)) +',' 
							+ '"Value":' + '"' + TeamSkillName + '" }'
				FROM [dbo].[TeamSkillLevel] WITH(NOLOCK)
				WHERE SportsId IS NULL
				AND DeletedDate IS NULL
				ORDER BY [TeamSkillName]
				FOR XML PATH(''), root('MyString'), type 
						 ).value('/MyString[1]','varchar(max)'),2,200000),'');
		END;*/
	END ;  	-- Team Skill Level END IF

		
	SET @LookupJSON += ']';
		print  @LookupJSON

	Declare @useDefaultShortName BIT = 1
	IF ISNULL(@SportsId,0) = (SELECT SportsId from SportsType WHERE DefSportsId = 'baseball')
	BEGIN
		Set @useDefaultShortName = 0
	END
	-- Fill for Age Level ( for Playing Category only)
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
							+ '{"Id":' +  CAST( GroupId AS VARCHAR(10)) +',' 
							+ '"Value":' + '"' + GroupName + '",'
							+ '"UptoAge":' + CAST(UptoAge AS VARCHAR(6))  + ','
							+ '"ShortName":' + '"' + CASE WHEN (@useDefaultShortName = 1) THEN [DefaultShortName] ELSE [ShortName] END  + '" }'
				FROM [dbo].[AgeGroup] WITH(NOLOCK)
				WHERE IsActive = 1
				AND	DeletedDate IS NULL
				ORDER BY [UptoAge], GroupName
				FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),2,200000),'');		
		END; 	-- OrganizationType END IF

		---- If AgeLevelDisplay = NULL then for those orgs, select Age Level = 'All Ages' 
		ELSE
			BEGIN
			SELECT
			@LookupJSON  +=  ISNULL(SUBSTRING(
				(SELECT ',' 
							+ '{"Id":' +  CAST((Select GroupId from AgeGroup where ShortName='All' and DeletedDate is NULL) AS VARCHAR(10)) +',' 
							+ '"Value":' + '"' + 'All Ages' + '",'
							+ '"UptoAge":' + CAST(100 AS VARCHAR(6)) + ','
							+ '"ShortName":' + '"' + 'All'  + '" }'
				FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),2,200000),'');		
		END; 
		---- End of AgeLevelDisplay = NULL condition

	END ;  	-- Age Level END IF

	SET @LookupJSON += ']';
	
	-- Fill for Age Level for Sports 
	SET @LookupJSON += ', "AGELEVELWITHSPORTS" : ['
	IF EXISTS (SELECT 1 FROM #LookupList WHERE items IN ('AGELEVELWITHSPORTS','ALL'))
	BEGIN
		
		SELECT
		@LookupJSON  +=  ISNULL(SUBSTRING(
			(SELECT ',' 
						+ '{"Id":' +  CAST( A.GroupId AS VARCHAR(10)) +',' 
						+ '"Value":' + '"' + A.GroupName + '",'
						+ '"ShortName":' + '"' + CASE WHEN (@useDefaultShortName = 1) THEN A.[DefaultShortName] ELSE A.[ShortName] END + '" }'
			FROM [dbo].[AgeGroup] A WITH(NOLOCK)
			
			WHERE
				A.IsActive = 1
				AND A.DeletedDate IS NULL
			ORDER BY [UptoAge], GroupName
			FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),2,200000),'');		
		--END; 	-- OrganizationType END IF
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
							+ '{"Id":' +  CAST( P.[PositionId] AS VARCHAR(12)) +',' 
							+ '"Value":' + '"' + P.PositionName + '",'
							+ '"ShortName":' + '"' + ISNULL(P.ShortName,'') + '" }'
				FROM 
					[dbo].[Position] P WITH(NOLOCK) 
				WHERE 
					P.SportsId = @SportsId
					AND P.DeletedDate IS NULL
				ORDER BY P.[PositionName]
				FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),2,200000),'');		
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
							+ '{"Id":' +  CAST( O.OrgSponsorId AS VARCHAR(12)) +',' 
							+ '"Value":' + '"' + ISNULL(O.[SponsorName],'') + '" }'
				FROM
					[dbo].[OrgSponsor] O WITH(NOLOCK)
				WHERE 
					O.DeletedDate IS NULL
					AND O.OrganizationId = @OrganizationId
				ORDER BY O.[SponsorName]
				FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),2,200000),'');		
		END; 	-- OrganizationType END IF
	END ;  	-- Age Level END IF

	SET @LookupJSON += ']';


	-- UserRole for SeasonTeam
	
	IF EXISTS (SELECT 1 FROM #LookupList WHERE items IN ('SEASONTEAMROLE','ALL'))
	BEGIN
		SET @LookupJSON += ', "SEASONTEAMROLE" : ['
		SELECT
			@LookupJSON  +=  ISNULL(SUBSTRING(
			(SELECT ',' 
						+ '{"UserRoleId":' +  CAST(UR.UserRoleId AS VARCHAR(3)) +',' 
						+ '"DisplayName":' + '"' + ISNULL(UR.[DisplayName],'') + '",'
						+ '"ShortName": "' +  ISNULL(UR.ShortName, '') + '" }'
			FROM
				[dbo].[UserRole] UR WITH(NOLOCK)
			WHERE 
				UR.CategoryType = 'SEASON' AND
				UR.DeletedDate IS NULL AND
				UR.IsActive = 1				
			ORDER BY UR.[DisplayOrder]
			FOR XML PATH(''), root('MyString'), type 
    				).value('/MyString[1]','varchar(max)'),2,200000),'');

		SET @LookupJSON += ']';
	END;


	SET @LookupJSON = '{' + @LookupJSON + '}'

END; -- END OF PROCEDURE




