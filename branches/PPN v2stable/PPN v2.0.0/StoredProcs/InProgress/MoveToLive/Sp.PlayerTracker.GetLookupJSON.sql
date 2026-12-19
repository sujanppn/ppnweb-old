
/* THIS FUNCTION IS USED TO GET LOOKUP JSON FOR PLAYER TRACKER ROSTER
@Created By: Manoj Kumar Shrestha
Created Date: 12-APR-2015 

Test: 

DECLARE @LookupJSON VARCHAR(MAX)
EXEC [dbo].[Sp.PlayerTracker.GetLookupJSON]
	@OrganizationId	= 8519
	,@SportsId	 =1
	,@PlayerId	 = 27389
	,@RequestingUserId=16640
	,@SeasonId=15186
	,@LookupForCSV  = 'ALL'
	,@LookupJSON = @LookupJSON OUTPUT
	
SELECT @LookupJSON


*/
/*	
@Updated By :
Updated Date :
Changed Remarks :
*/


ALTER PROCEDURE [dbo].[Sp.PlayerTracker.GetLookupJSON]
(
	@OrganizationId		INT = 0
	,@SportsId			INT = 0
	,@PlayerId			INT = 0
	,@SeasonId		INT = 0
	,@RequestingUserId	INT = NULL
	,@LookupForCSV VARCHAR(500) = 'ALL'
	,@LookupJSON VARCHAR(MAX) OUTPUT
)
AS
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	SET @LookupForCSV = UPPER(RTRIM(@LookupForCSV))
	SET @LookupJSON = ''
	
	DECLARE @Org_SportsId INT, @Org_SeasonTeamId INT;

	SELECT 
		items
	INTO #LookupList
	FROM [dbo].[SplitBy](@LookupForCSV,',');
	
	
	-- SELECTING Sports Type
	IF ISNULL(@SportsId,0) = 0
		BEGIN
			IF ISNULL(@OrganizationId,0) <> 0
				BEGIN
					SELECT @Org_SportsId = DefaultSportsId 
					FROM 
						[dbo].[OrganizationInfo] WITH (NOLOCK)
					WHERE OrganizationId = @OrganizationId
					AND DeletedDate IS NULL;
				END;
			ELSE IF ISNULL(@SeasonId,0) <> 0
				BEGIN
					SELECT @Org_SportsId = O.DefaultSportsId 
					FROM 
						[dbo].[OrgSeason] OS WITH (NOLOCK)
					INNER JOIN
						[dbo].[OrganizationInfo] O WITH (NOLOCK)
						ON OS.OrganizationId = O.OrganizationId
					WHERE OS.SeasonId = @SeasonId
					AND O.DeletedDate IS NULL
					AND OS.DeletedDate IS NULL;
				END;
			ELSE IF ISNULL(@PlayerId, 0) <> 0
				BEGIN
					SELECT @Org_SportsId = O.DefaultSportsId 
					FROM 
						[dbo].[OrgPlayer] OP WITH (NOLOCK)
					INNER JOIN
						[dbo].[OrganizationInfo] O WITH (NOLOCK)
						ON OP.OrganizationId = O.OrganizationId
					WHERE OP.PlayerId = @PlayerId
					AND OP.DeletedDate IS NULL
					AND o.DeletedDate IS NULL;  
				END;
		END;
	ELSE
		BEGIN
			SET @Org_SportsId = @SportsId;
		END;
/*
	-- SELECTING SEASON TEAM
	IF ISNULL(@SeasonTeamId, 0) <> 0
		BEGIN
			SET @Org_SeasonTeamId = @SeasonTeamId;
		END;
	ELSE
		BEGIN	
			IF ISNULL(@PlayerId, 0) <> 0
				BEGIN
					SELECT @Org_SeasonTeamId = MAX(SeasonTeamId)    -- TO GET ONLY ONE SEASON TEAM AND LATEST ONE
					FROM 
						[dbo].[OrgSeasonTeamRoster] WITH (NOLOCK)
					WHERE PlayerId = @PlayerId
					AND DeletedDate IS NULL;  
				END;
		END;*/
	
	
	-- Fill for UserStatus
	-- & Close It
	SET @LookupJSON += '"CONTRACTSTATUS" : ['
	
	IF EXISTS (SELECT 1 FROM #LookupList WHERE items IN ('CONTRACTSTATUS','ALL'))
		BEGIN
			SELECT 			
			@LookupJSON  +=  ISNULL(SUBSTRING(
				(SELECT ',' 
							+ '{"Id":'  + CAST( [StatusId] AS VARCHAR(10)) +',' 
							+ '"Value":' + '"' + [StatusName] + '" }'
				FROM [dbo].[ContractStatus] WITH(NOLOCK)
				WHERE DeletedDate IS NULL
				AND UseFor = 'contract'
				ORDER BY [StatusId]
				FOR XML PATH('') , root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),2,200000),'')
			
		END
	SET @LookupJSON += ']'


	-- Fill for AvailableState
	-- & Close It
	SET @LookupJSON += ', "AVAILABLESTATE" : ['
	
	IF EXISTS (SELECT 1 FROM #LookupList WHERE items IN ('AVAILABLESTATE','ALL'))
		BEGIN
			SELECT 			
			@LookupJSON  +=  ISNULL(SUBSTRING(
				(SELECT ',' 
							+ '{"Id":'  + CAST( [AvailableId] AS VARCHAR(10)) +',' 
							+ '"Value":' + '"' + [Availstate] + '" }'
				FROM [dbo].[AvailableState] WITH(NOLOCK)
				WHERE DeletedDate IS NULL
				ORDER BY [AvailableId]
				FOR XML PATH('') , root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),2,200000),'')
			
		END
	SET @LookupJSON += ']'
	
	
		

		
	-- SELECTING PLAYER POSITION
	IF (ISNULL(@Org_SportsId,0) <> 0) 
		BEGIN
			SET @LookupJSON += ', "PLAYERPOSITION" : ['
			IF EXISTS (SELECT 1 FROM #LookupList WHERE items IN ('PLAYERPOSITION','ALL'))
				BEGIN
					SELECT 			
					@LookupJSON  +=  ISNULL(SUBSTRING(
						(SELECT ',' 
									+ '{"Id":'  + CAST( [PositionId] AS VARCHAR(10)) +',' 
									+ '"Value":' + '"' + [PositionName] + '" }'
						FROM [dbo].[Position] WITH(NOLOCK)
						WHERE SportsId = @Org_SportsId
						AND DeletedDate IS NULL
						ORDER BY [PositionId]
						FOR XML PATH('') , root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),2,200000),'')
				END;
			SET @LookupJSON += ']'
		END;

	-- SELECTING HITTER TYPE
	IF @Org_SportsId = 1 
		BEGIN
			SET @LookupJSON += ', "HITTERTYPE" : ['
			IF EXISTS (SELECT 1 FROM #LookupList WHERE items IN ('HITTERTYPE','ALL'))
				BEGIN
					SELECT 			
					@LookupJSON  +=  ISNULL(SUBSTRING(
						(SELECT ',' 
									+ '{"Id":'  + CAST( [HitterTypeId] AS VARCHAR(20)) +',' 
									+ '"Value":' + '"' + [HitterTypeName] + '" }'
						FROM [dbo].[HitterType] WITH(NOLOCK)
						WHERE DeletedDate IS NULL
						ORDER BY [HitterTypeId]
						FOR XML PATH('')),2,200000),'')
				END;
			SET @LookupJSON += ']'
		
		END;
		
	-- SELECTING ELIGIBLE TEAM
	DECLARE @BirthDate DATE, @Age INT, @SeasonYear INT
	IF ISNULL(@PlayerId,0) <> 0
		BEGIN
			--SELECTING BIRTHDATE OF PLAYER
			SELECT @BirthDate = BirthDate 
			FROM 
				[dbo].[UserProfile] UP WITH (NOLOCK)
			INNER JOIN
				[dbo].[OrgPlayer] P WITH (NOLOCK)
				ON P.UserId = UP.UserId
			INNER  JOIN
				VWOrgUserLatestStatus VUL
				ON P.OrganizationId = VUL.OrganizationId
				AND P.UserId = VUL.UserId
			INNER JOIN 
				ContractStatus CS WITH (NOLOCK) 
				ON VUL.UserStatusId = CS.StatusId 
				AND CS.DeletedDate IS NULL
			WHERE 
				P.PlayerId = @PlayerId
				AND P.DeletedDate IS NULL
				AND CS.LookupName = 'activeUserstatus'
				--AND @CurDate BETWEEN VLS.EffectiveDate AND EffectiveToDate
				AND UP.DeletedDate IS NULL;
			
			-- CHECKING FOR THE AGE
			--SELECT @Age = AgeYear FROM VWUserAge
			
			IF @BirthDate IS NOT NULL
				BEGIN
					EXEC [dbo].[sp.AgeCalculator]
					@BirthDate = @BirthDate
					,@SportsId = @Org_SportsId
					,@Age = @Age OUTPUT
				END;
			
			-- SELECTING ELIGIBLE TEAM
			SET @LookupJSON += ', "ELIGIBLETEAM" : ['
			IF EXISTS (SELECT 1 FROM #LookupList WHERE items IN ('ELIGIBLETEAM','ALL'))
				BEGIN
					SELECT 			
					@LookupJSON  +=  ISNULL(SUBSTRING(
						(SELECT ',' 
									+ '{"Id":'  + CAST( [SeasonTeamId] AS VARCHAR(10)) +',' 
									+ '"Value":' + '"' + [SeasonTeamName] + '" }'
						FROM [dbo].[OrgSeasonTeam] WITH(NOLOCK)
						WHERE SeasonId = @SeasonId
						AND RosterStatus IN ('S','A')			--only approved seasonTeam
						AND PlayingCategoryId IN (SELECT PlayingCategoryId FROM [dbo].[PlayingCategory] WITH (NOLOCK)
													WHERE (AgeGroupId IS NULL
													OR (AgeGroupId IN (SELECT GroupId FROM [dbo].[AgeGroup] WITH (NOLOCK)
																		WHERE UptoAge >= @Age
																		AND DeletedDate IS NULL)
															)
														)
													AND DeletedDate IS NULL)
						AND SeasonTeamId NOT IN (SELECT SeasonTeamId FROM [dbo].[OrgSeasonTeamRoster] WITH (NOLOCK)
													WHERE PlayerId = @PlayerId
													AND DeletedDate IS NULL)
												
						AND DeletedDate IS NULL
						ORDER BY [SeasonTeamId]
						FOR XML PATH('') , root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),2,200000),'')
				END;
			SET @LookupJSON += ']'
				
				
			
		
		END;
	
	-- Finally Add Start & End Tags to Lookup JSON

	SET @LookupJSON = '{' + @LookupJSON + '}';



END; 
-- END OF PROCEDURE



