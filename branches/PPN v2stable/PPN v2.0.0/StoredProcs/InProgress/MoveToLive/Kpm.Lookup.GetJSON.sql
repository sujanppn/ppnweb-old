
--PBActivityId (for Exercise and Drill),GameStatisticsId (For Stat) and BioCategoryId (For Bio-metrics)
--=========



/*THIS PROCEDURE IS USED TO GET LOOKUP FOR THE KPM
@Created By: Manoj Kumar Shrestha
Created Date: 31-Dec-20015
Test: 

	DECLARE @LookupJSON VARCHAR(MAX)

	EXEC [dbo].[Kpm.Lookup.GetJSON] 
		@KpmTypeId = 1
		,@SportsId = 20
		,@KpmSubTypeId = 1
		,@LookupForCSV = 'ACTIVITYCATEGORYLIST'
		,@LookupJSON = @LookupJSON OUTPUT

	SELECT @LookupJSON
*/

/*
Updated By: Manoj Kumar Shrestha
Change Log Date: 25-Jan-2019
Desc: ActivityCategory list is same for baseball and softball so hardcode is done for it.
*/

ALTER PROCEDURE [dbo].[Kpm.Lookup.GetJSON]
(
	@KpmTypeId		INT
	,@SportsId 		INT
	,@KpmSubTypeId  INT
	,@LookupForCSV VARCHAR(500) = 'ALL'
	,@LookupJSON VARCHAR(MAX) OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	
	
	--======== PBActivityCategory == same for baseball and softball ============
	DECLARE @NextSportsId INT;
	
	IF EXISTS (SELECT 1 FROM SportsType
				WHERE 
					SportsId = @SportsId
					AND DefSportsId = 'baseball'
					AND DeletedDate IS NULL)
	BEGIN
		SELECT @NextSportsId = SportsId
		FROM 
			SportsType
		WHERE 
			DefSportsId = 'softball'
			AND DeletedDate IS NULL;
	END;
	
	IF EXISTS (SELECT 1 FROM SportsType
				WHERE 
					SportsId = @SportsId
					AND DefSportsId = 'softball'
					AND DeletedDate IS NULL)
	BEGIN
		SELECT @NextSportsId = SportsId
		FROM 
			SportsType
		WHERE 
			DefSportsId = 'baseball'
			AND DeletedDate IS NULL;
	END;
	
	--======== PBActivityCategory == same for baseball and softball ============
	
	
	
	SET @LookupForCSV = UPPER(RTRIM(@LookupForCSV));
	SET @LookupJSON = '';
	
	SELECT 
		items
	INTO #LookupList
	FROM [dbo].[SplitBy](@LookupForCSV,',');
	
	--== selecting KPMTypeName 
	DECLARE @KpmTypeName VARCHAR(60);
	
	SELECT @KpmTypeName = LookupName 
	FROM 
		[dbo].[KpmType] WITH (NOLOCK)
	WHERE
		KpmTypeId = @KpmTypeId
		AND DeletedDate IS NULL
	
	SET @LookupJSON += '"ACTIVITYCATEGORYLIST" : ['
	-- Fill for Activity Category
	IF EXISTS (SELECT 1 FROM #LookupList WHERE items IN ('ACTIVITYCATEGORYLIST','ALL'))
	BEGIN	
		
		IF @KpmTypeName IN ('drill','exercise')
		BEGIN
			SELECT 		
				@LookupJSON  +=  ISNULL(SUBSTRING(
					(SELECT ',' 
								+ '{"Id":' +  CAST( PAC.PBActivityCategoryId AS VARCHAR(4)) +',' 
								+ '"Value":' + '"' + ISNULL(PAC.ActivityCategoryName,'')  + '" }'
					FROM 
						[dbo].[PBActivityCategory] PAC WITH(NOLOCK)
					WHERE 
						PAC.PBActivityTypeId = (Select PBActivityTypeId FROM [dbo].[PBActivityType] 
													WHERE LookupName = @KpmTypeName AND DeletedDate IS NULL)
						AND ((CASE WHEN ISNULL(PAC.SportsId,0) = 0 THEN ISNULL(@SportsId,0) ELSE PAC.SportsId END) = (CASE WHEN ISNULL(@SportsId,0) = 0 THEN ISNULL(PAC.SportsId,0) ELSE @SportsId END)
							OR PAC.SportsId = @NextSportsId)
						AND PAC.IsActive = 1
						AND PAC.DeletedDate IS NULL
						ORDER BY PAC.[DisplayOrder], PAC.ActivityCategoryName
						FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),2,200000),'');
		END;
		
		
	END;
	SET @LookupJSON += ']';
	print  @LookupJSON
	
	SET @LookupJSON += ', "STATTYPELIST" : ['
	-- Fill for Stat Type	
	IF EXISTS (SELECT 1 FROM #LookupList WHERE items IN ('STATTYPELIST','ALL'))
	BEGIN
		
		IF @KpmTypeName = 'stats'
		BEGIN
			SELECT 		
				@LookupJSON  +=  ISNULL(SUBSTRING(
					(SELECT ',' 
								+ '{"Id":' +  CAST( PST.StatTypeId AS VARCHAR(4)) +',' 
								+ '"Value":' + '"' + ISNULL(PST.StatTypeName,'')  + '" }'
					FROM 
						[dbo].[PPNStatType] PST WITH(NOLOCK)
					WHERE 
						PST.SportsId =  @SportsId 
						AND PST.IsActive = 1
						AND PST.DeletedDate IS NULL
						ORDER BY PST.[DisplayOrder], PST.StatTypeName
						FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),2,200000),'');
		END;
				
	END;
	SET @LookupJSON += ']';
	print  @LookupJSON
	
	/*
	-- Fill for Activity List	
	SET @LookupJSON += ', "ACTIVITYLIST" : ['
	
	IF EXISTS (SELECT 1 FROM #LookupList WHERE items IN ('ACTIVITYLIST','ALL'))
	BEGIN
		
		IF @KpmTypeName IN ('drill', 'exercise')
		BEGIN
			SELECT 		
				@LookupJSON  +=  ISNULL(SUBSTRING(
					(SELECT ',' 
								+ '{"Id":' +  CAST( PA.PBActivityId AS VARCHAR(4)) +',' 
								+ '"Value":' + '"' + ISNULL(PA.ActivityName,'')  + '" }'
					FROM 
						[dbo].[PBActivity] PA WITH(NOLOCK)
					WHERE 
						PA.PBActivityTypeId = (Select PBActivityTypeId FROM [dbo].[PBActivityType] 
													WHERE LookupName = @KpmTypeName AND DeletedDate IS NULL)
						PA.IsActive =  1
						AND PA.DeletedDate IS NULL
						ORDER BY  PA.ActivityName
						FOR XML PATH('')),2,200000),'');
		END;
				
	END;
	SET @LookupJSON += ']';
	print  @LookupJSON
	*/
	
	-- Fill for GameStat List	
	SET @LookupJSON += ', "GAMESTATLIST" : ['
	
	IF EXISTS (SELECT 1 FROM #LookupList WHERE items IN ('GAMESTATLIST','ALL'))
	BEGIN
		
		IF @KpmTypeName IN ('stats')
		BEGIN
			SELECT 		
				@LookupJSON  +=  ISNULL(SUBSTRING(
					(SELECT ',' 
								+ '{"Id":' +  CAST( GS.GameStatisticsId AS VARCHAR(4)) +',' 
								+ '"Value":' + '"' + ISNULL(GS.StatName,'')  + '" }'
					FROM 
						[dbo].[GameStatistics] GS WITH(NOLOCK)
					WHERE 
						GS.StatTypeId = @KpmSubTypeId
						AND GS.IsActive =  1
						AND GS.DeletedDate IS NULL
						ORDER BY  GS.StatName
						FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),2,200000),'');
		END;
				
	END;
	SET @LookupJSON += ']';
	print  @LookupJSON
	
	-- Fill for BioCategoryList
	SET @LookupJSON += ', "BIOCATEGORYLIST" : ['
	
	IF EXISTS (SELECT 1 FROM #LookupList WHERE items IN ('BIOCATEGORYLIST','ALL'))
	BEGIN
		
		IF @KpmTypeName IN ('biometrics')
		BEGIN
			SELECT 		
				@LookupJSON  +=  ISNULL(SUBSTRING(
					(SELECT ',' 
								+ '{"Id":' +  CAST( BC.BioCategoryId AS VARCHAR(4)) +',' 
								+ '"Value":' + '"' + ISNULL(BC.CategoryName,'')  + '" }'
					FROM 
						[dbo].[BioCategory] BC WITH(NOLOCK)
					WHERE 
						BC.IsActive =  1
						AND BC.ParentCategoryId IS NULL
						AND BC.DeletedDate IS NULL
						ORDER BY BC.DisplayOrder, BC.CategoryName
						FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),2,200000),'');
		END;
				
	END;
	SET @LookupJSON += ']';
	print  @LookupJSON
	
	SET @LookupJSON = '{' + @LookupJSON + '}'
	
END;