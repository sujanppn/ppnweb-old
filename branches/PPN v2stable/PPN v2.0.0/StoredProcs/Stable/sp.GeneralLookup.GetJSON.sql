


/*THIS PROCEDURE IS USED TO GET General List
@Created By: Manoj Kumar Shrestha
Created Date: 25-Mar-20015
Test: 

	DECLARE @LookupJSON VARCHAR(MAX)

	EXEC [dbo].[sp.GeneralLookup.GetJSON] 
		@LookupForCSV = 'country'
		,@LookupJSON = @LookupJSON OUTPUT

	SELECT @LookupJSON
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.GeneralLookup.GetJSON]
(
	@SportsId INT = NULL
	,@LookupForCSV VARCHAR(500) = 'ALL'
	,@LookupJSON VARCHAR(MAX) OUTPUT
)
AS
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	SET @LookupForCSV = UPPER(RTRIM(@LookupForCSV));
	SET @LookupJSON = '';
	
	-- SELECTING INPUT PARAMTER FOR SEARCH
	SELECT 
		items
	INTO #LookupList
	FROM [dbo].[SplitBy](@LookupForCSV,',');	
	
	-- CHECKING FOR INPUT PARAMETER 'ORGANIZATIONTYPE'
	IF EXISTS (SELECT 1 FROM #LookupList WHERE items IN ('ORGANIZATIONTYPE','ALL')) AND
		EXISTS (SELECT 1 FROM [dbo].[OrganizationType] WITH(NOLOCK) WHERE  DeletedDate IS NULL)
		BEGIN
			
			-- Fill for Season List
			SET @LookupJSON += '"ORGANIZATIONTYPE" : ['
			
			SELECT 		
				@LookupJSON  +=  ISNULL(SUBSTRING(
					(SELECT ',' 
								+ '{"Id":' +  CAST( OrganizationTypeId AS VARCHAR(10)) +',' 
								+ '"Value":' + '"' + OrgTypeName +  '",'
								+ '"ShortName":' + '"' + [ShortName] + '" }'
					FROM [dbo].[OrganizationType] WITH(NOLOCK)
					WHERE DeletedDate IS NULL
					ORDER BY [OrganizationTypeId]
					FOR XML PATH('')),2,200000),'');
					
			SET @LookupJSON += ']';
		END;	
		print  @LookupJSON
		
	-- CHECKING FOR INPUT PARAMETER 'COUNTRY'
	IF EXISTS (SELECT 1 FROM #LookupList WHERE items IN ('COUNTRY','ALL')) AND
		EXISTS (SELECT 1 FROM [dbo].[PlayingCategory] WITH(NOLOCK) WHERE  DeletedDate IS NULL)
	BEGIN
		-- Fill for COUNTRY
		SET @LookupJSON += ', "COUNTRY" : ['
		
		SELECT 		
		@LookupJSON  +=  ISNULL(SUBSTRING(
			(SELECT ',' 
						+ '{"Id":' +  CAST( CountryId AS VARCHAR(4)) +',' 
						+ '"Value":' + '"' + ISNULL(CountryName,'') +  '",'
						+ '"ThreeLetterIsoCode":' + '"' + [ThreeLetterIsoCode] + '" }'
			FROM [dbo].[Country] WITH(NOLOCK)
			WHERE DeletedDate IS NULL
			AND Published = 1
			ORDER BY [CountryName]
			FOR XML PATH('')),2,200000),'');
		
		SET @LookupJSON += ']';
	END ;  	-- COUNTRY END IF
	
	-- CHECKING FOR INPUT PARAMETER 'USERSTATUS'
	IF EXISTS (SELECT 1 FROM #LookupList WHERE items IN ('USERSTATUS','ALL')) AND
		EXISTS (SELECT 1 FROM [dbo].[ContractStatus] WITH(NOLOCK) WHERE UseFor = 'userstatus' AND DeletedDate IS NULL)
	BEGIN
		-- Fill for USERSTATUS
		SET @LookupJSON += ', "USERSTATUS" : ['
		
		SELECT 		
		@LookupJSON  +=  ISNULL(SUBSTRING(
			(SELECT ',' 
						+ '{"Id":' +  CAST( StatusId AS VARCHAR(4)) +',' 
						+ '"Value":' + '"' + ISNULL(StatusName,'') +  '",'
						+ '"LookUp":' + '"' + [LookupName] + '" }'
			FROM [dbo].[ContractStatus] WITH(NOLOCK)
			WHERE UseFor = 'userstatus'
			AND DeletedDate IS NULL
			ORDER BY [StatusName]
			FOR XML PATH('')),2,200000),'');
		
		SET @LookupJSON += ']';
	END ;  	-- USERSTATUS END IF
	
	-- CHECKING FOR INPUT PARAMETER 'CONTRACTSTATUS'
	IF EXISTS (SELECT 1 FROM #LookupList WHERE items IN ('CONTRACTSTATUS','ALL')) AND
		EXISTS (SELECT 1 FROM [dbo].[ContractStatus] WITH(NOLOCK) WHERE UseFor = 'contract' AND DeletedDate IS NULL)
	BEGIN
		-- Fill for USERSTATUS
		SET @LookupJSON += ', "CONTRACTSTATUS" : ['
		
		SELECT 		
		@LookupJSON  +=  ISNULL(SUBSTRING(
			(SELECT ',' 
						+ '{"Id":' +  CAST( StatusId AS VARCHAR(4)) +',' 
						+ '"Value":' + '"' + ISNULL(StatusName,'') +  '",'
						+ '"LookUp":' + '"' + [LookupName] + '" }'
			FROM [dbo].[ContractStatus] WITH(NOLOCK)
			WHERE UseFor = 'contract'
			AND DeletedDate IS NULL
			ORDER BY [StatusName]
			FOR XML PATH('')),2,200000),'');
		
		SET @LookupJSON += ']';
	END ;  	-- CONTRACTSTATUS END IF
	
	-- CHECKING FOR INPUT PARAMETER 'AGEGROUP'
	IF EXISTS (SELECT 1 FROM #LookupList WHERE items IN ('AGEGROUP','ALL')) AND
		EXISTS (SELECT 1 FROM [dbo].[AgeGroup] WITH(NOLOCK) 
				WHERE SportsId = (CASE WHEN ISNULL(@SportsId,0) = 0 THEN SportsId ELSE @SportsId END) AND  DeletedDate IS NULL)
	BEGIN
		-- Fill for AGEGROUP
		SET @LookupJSON += ', "AGEGROUP" : ['
		
		SELECT 		
		@LookupJSON  +=  ISNULL(SUBSTRING(
			(SELECT ',' 
						+ '{"Id":' +  CAST( GroupId AS VARCHAR(4)) +',' 
						+ '"Value":' + '"' + ISNULL(GroupName,'') +  '",'
						+ '"UptoAge":' + '' + CAST([UptoAge] AS VARCHAR(4)) + ' }'
			FROM [dbo].[AgeGroup] WITH(NOLOCK)
			WHERE SportsId = (CASE WHEN ISNULL(@SportsId,0) = 0 THEN SportsId ELSE @SportsId END)
				AND DeletedDate IS NULL
			ORDER BY [DisplayOrder],[GroupId]
			FOR XML PATH('')),2,200000),'');
		
		SET @LookupJSON += ']';
	END ;  	-- AGEGROUP END IF
	
	-- CHECKING FOR INPUT PARAMETER 'GAMETYPE'
	IF EXISTS (SELECT 1 FROM #LookupList WHERE items IN ('GAMETYPE','ALL')) AND
		EXISTS (SELECT 1 FROM [dbo].[GameType] WITH(NOLOCK) 
				WHERE DeletedDate IS NULL)
	BEGIN
		-- Fill for AGEGROUP
		SET @LookupJSON += ', "GAMETYPE" : ['
		
		SELECT 		
		@LookupJSON  +=  ISNULL(SUBSTRING(
			(SELECT ',' 
						+ '{"Id":' +  CAST( GameId AS VARCHAR(4)) +',' 
						+ '"Value":' + '"' + ISNULL(GameName,'') +  '" }'
			FROM [dbo].[GameType] WITH(NOLOCK)
			WHERE DeletedDate IS NULL
			ORDER BY [DisplayOrder],[GameId]
			FOR XML PATH('')),2,200000),'');
		
		SET @LookupJSON += ']';
	END ;  	-- GAMETYPE END IF
	
	
	-- CHECKING FOR INPUT PARAMETER 'PPNTIMEZONE'
	IF EXISTS (SELECT 1 FROM #LookupList WHERE items IN ('PPNTIMEZONE','ALL')) AND
		EXISTS (SELECT 1 FROM [TSqlToolbox].[DateTimeUtil].[Timezone] WITH(NOLOCK) 
				WHERE UseInPPN = 1)
	BEGIN
		-- Fill for TIME ZONE
		SET @LookupJSON += ', "PPNTIMEZONE" : ['
		
		SELECT 		
		@LookupJSON  +=  ISNULL(SUBSTRING(
			(SELECT ',' 
						+ '{"Id":' +  CAST( Id AS VARCHAR(4)) +',' 
						+ '"Identifier":' + '"' + ISNULL(Identifier,'') +  '" ,'
						+ '"DisplayName":' + '"' + ISNULL(DisplayName,'') +  '" ,'
						+ '"OffsetMin":' + '"' + CAST(BaseUtcOffsetSec/60 AS VARCHAR(10)) +  '" }'
			FROM [TSqlToolbox].[DateTimeUtil].[Timezone] WITH(NOLOCK)
			WHERE UseInPPN = 1
			ORDER BY Id
			FOR XML PATH('')),2,200000),'');
		
		SET @LookupJSON += ']';
	END ;  	-- GAMETYPE END IF
	
	-- CHECKING FOR INPUT PARAMETER 'ARRIVALTIME'
	IF EXISTS (SELECT 1 FROM #LookupList WHERE items IN ('ARRIVALTIME','ALL')) 
	BEGIN
		-- Fill for ARRIVALTIME
		SET @LookupJSON += ', "ARRIVALTIME" : ['
		
		SELECT 		
		@LookupJSON  += (SELECT 
						'{"Id":' +  CAST( 5 AS VARCHAR(4)) +',' 
						+ '"Value":' + '"' + [dbo].[fn.ArrivalTime] (5) +  '" }'
						+ ', {"Id":' +  CAST( 10 AS VARCHAR(4)) +',' 
						+ '"Value":' + '"' + [dbo].[fn.ArrivalTime] (10) +  '" }'
						+ ', {"Id":' +  CAST( 15 AS VARCHAR(4)) +',' 
						+ '"Value":' + '"' + [dbo].[fn.ArrivalTime] (15) +  '" }'
						+ ', {"Id":' +  CAST( 30 AS VARCHAR(4)) +',' 
						+ '"Value":' + '"' + [dbo].[fn.ArrivalTime] (30) +  '" }'
						+ ', {"Id":' +  CAST( 45 AS VARCHAR(4)) +',' 
						+ '"Value":' + '"' + [dbo].[fn.ArrivalTime] (45) +  '" }'
						+ ', {"Id":' +  CAST( 60 AS VARCHAR(4)) +',' 
						+ '"Value":' + '"' + [dbo].[fn.ArrivalTime] (60) +  '" }'
						FOR XML PATH(''));
		
		
		SET @LookupJSON += ']';
	END ;  	-- GAMETYPE END IF
	
	-- CHECKING FOR INPUT PARAMETER 'KPMType'
	IF EXISTS (SELECT 1 FROM #LookupList WHERE items IN ('KPMTYPE','ALL')) AND
		EXISTS (SELECT 1 FROM [dbo].[KpmType] WITH(NOLOCK) 
				WHERE DeletedDate IS NULL)
	BEGIN
		-- Fill for AGEGROUP
		SET @LookupJSON += ', "KPMTYPE" : ['
		
		SELECT 		
		@LookupJSON  +=  ISNULL(SUBSTRING(
			(SELECT ',' 
						+ '{"Id":' +  CAST( KpmTypeId AS VARCHAR(4)) +',' 
						+ '"Value":' + '"' + ISNULL(KpmTypeName,'') +  '" }'
			FROM [dbo].[KpmType] WITH(NOLOCK)
			WHERE DeletedDate IS NULL
			ORDER BY [KpmTypeId]
			FOR XML PATH('')),2,200000),'');
		
		SET @LookupJSON += ']';
	END ;  	-- KPMTYPE END IF
	

	IF Substring(@LookupJSON,1,1) = ','
	BEGIN
		SET @LookupJSON = STUFF(@LookupJSON,1,1,'');
	END;
	
	SET @LookupJSON = '{' + @LookupJSON + '}'

END; -- END OF PROCEDURE




