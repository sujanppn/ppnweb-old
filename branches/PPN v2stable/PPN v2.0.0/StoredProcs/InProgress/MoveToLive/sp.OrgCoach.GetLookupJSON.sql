--select defaultsportsid from Organizationinfo where organizationid = 1060

/*
Created By: Prashant Chalise
Created ON: 3/12/2015

Desc: Get Lookup values while editing Coach details.

DECLARE @LookupJSON VARCHAR(MAX)

EXEC [dbo].[sp.OrgCoach.GetLookupJSON] 
	@LookupForCSV = 'ALL'
	,@LookupJSON = @LookupJSON OUTPUT
	--,@OrganizationId = 1060

SELECT @LookupJSON

*/
/*	
@Updated By : Manoj Kumar Shrestha
Updated Date : 12-APR-2015
Changed Remarks : Parameter (@OrganizationId, @SportsId, @CoachId) are added 
		AND Cotractstaus, Playing category is selected
*/

ALTER PROCEDURE [dbo].[sp.OrgCoach.GetLookupJSON]
(
	@OrganizationId		INT = 0
	,@SportsId			INT = 0
	,@CoachId			INT = 0
	,@LookupForCSV VARCHAR(500) = 'ALL'
	,@LookupJSON VARCHAR(MAX) OUTPUT
)
AS
BEGIN
	SET @LookupForCSV = UPPER(RTRIM(@LookupForCSV))
	SET @LookupJSON = ''
	DECLARE @VSportsId INT

	IF ISNULL(@SportsId,0) <> 0
		BEGIN
		-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
		SET NOCOUNT ON;

			SET @VSportsId = @SportsId;
		END;

	IF ISNULL(@OrganizationId,0)<> 0 AND ISNULL(@SportsId,0) = 0 
		BEGIN
			SELECT @VSportsId = DefaultSportsId 
			FROM 
				[dbo].[OrganizationInfo] WITH (NOLOCK)
			WHERE OrganizationId = @OrganizationId;
		END;
	
		print 'sportsid'
		print @VSPortsId
		--PRINT 'SportsId'+cast(@VSportsId as varchar(10));
	


	SELECT 
		items
	INTO #LookupList
	FROM [dbo].[SplitBy](@LookupForCSV,',')

	-- Fill for AvailableState
	-- & Close It
	SET @LookupJSON += '"AVAILABLESTATE" : ['
	IF EXISTS (SELECT 1 FROM #LookupList WHERE items IN ('AVAILABLESTATE','ALL'))
		BEGIN
			SELECT 
		
			@LookupJSON  +=  ISNULL(SUBSTRING(
				(SELECT ',' 
							+ '{"Id":' +  CAST( AvailableId AS VARCHAR(4)) +',' 
							+ '"Value":' + '"' + AvailState + '" }'
				FROM [dbo].[AvailableState] WITH(NOLOCK)
				WHERE DeletedDate IS NULL
				ORDER BY DisplayOrder,[AvailState]
				FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),2,200000),'')
		END
	SET @LookupJSON += ']'


	-- Fill for Organization Coach Title
	-- & Close It
	SET @LookupJSON += ', "COACHTITLE" : ['
	IF EXISTS (SELECT 1 FROM #LookupList WHERE items IN ('COACHTITLE','ALL'))
		BEGIN
			SELECT 
		
			@LookupJSON  +=  ISNULL(SUBSTRING(
				(SELECT ',' 
							+ '{"Id":'  + CAST( [CoachTitleId] AS VARCHAR(4)) +',' 
							+ '"Value":' + '"' + [CoachTitle] +'",' 
							+ '"ShortName":' + '"' + [ShortName] + '" }'
				FROM [dbo].[CoachTitle] WITH(NOLOCK)
				WHERE DeletedDate IS NULL
				ORDER BY [CoachTitle]
				FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),2,200000),'')
		END
	SET @LookupJSON += ']'

		/*-- FIND OUT THE SPORTS 
		DECLARE @Org_SportsId INT;
		IF @OrganizationId IS NOT NULL
			BEGIN
				IF @SportsId IS NOT NULL
					BEGIN
						@Org_SportsId = @SportsId
					END;
				ELSE
					BEGIN
						SELECT @Org_SportsId = DefaultSportsId FROM [dbo].[OrganizationInfo] WITH (NOLOCK);
					END;
			END;*/
	-- Fill for PlayingCategory
		IF  ISNULL(@OrganizationId,0) <> 0
			BEGIN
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
						--AND SportsId = @Org_SportsId
						AND DeletedDate IS NULL
						ORDER BY [PlayingCategoryName]
						FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),2,200000),'');
					END;
				END ;  	-- PLAYINGCATEGORY END IF
			
				SET @LookupJSON += ']';
					print  @LookupJSON
			END;
		
		-- Fill for Contract Status
		-- & Close It
		SET @LookupJSON += ', "CONTRACTSTATUS" : ['
		IF EXISTS (SELECT 1 FROM #LookupList WHERE items IN ('CONTRACTSTATUS','ALL'))
			BEGIN
				SELECT 
			
				@LookupJSON  +=  ISNULL(SUBSTRING(
					(SELECT ',' 
								+ '{"Id":'  + CAST( [StatusId] AS VARCHAR(4)) +',' 
								+ '"Value":' + '"' + [StatusName] + '" }'
					FROM [dbo].[ContractStatus] WITH(NOLOCK)
					WHERE DeletedDate IS NULL
					AND UseFor = 'contract'
					ORDER BY [StatusName]
					FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),2,200000),'')
			END
		SET @LookupJSON += ']'



		-- Fill for Coach Speciality
		-- & Close It
		SET @LookupJSON += ', "COACHSPECIALITY" : ['
		IF EXISTS (SELECT 1 FROM #LookupList WHERE items IN ('COACHSPECIALITY','ALL'))
			BEGIN
				SELECT 
			
				@LookupJSON  +=  ISNULL(SUBSTRING(
					(SELECT ',' 
								+ '{"Id":'  + CAST( [SpecialityId] AS VARCHAR(4)) +',' 
								+ '"Value":' + '"' + [Speciality] + '" }'
					FROM [dbo].[CoachSpeciality] WITH(NOLOCK)
					WHERE (SportsId IS NULL OR SportsId = @VSportsId OR ISNULL(@VSportsId,0) = 0)
					AND DeletedDate IS NULL
					ORDER BY [Speciality]
					FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),2,200000),'')
			END
		SET @LookupJSON += ']'

	-- Fill for Coach Roles
	-- & Close It
	-- [TEMPORARY CHANGE: NEED TO REPLACE THE VALUE FOR COACH & ADMIN ROLES WITH DATA FROM TABLE INSTEAD OF HARD-CODE VALUES]
	SET @LookupJSON += ', "ORGANIZATIONCOACHROLES" : ['
	IF EXISTS (SELECT 1 FROM #LookupList WHERE items IN ('ORGANIZATIONCOACHROLES','ALL'))
		BEGIN

			SELECT 
		
			@LookupJSON  +=  ISNULL(SUBSTRING(
				(SELECT ',' 
							+ '{"Id":'  + CAST( [UserRoleId] AS VARCHAR(4)) +',' 
							+ '"Value":' + '"' + [DisplayName] + '" }'
				FROM [dbo].[UserRole] WITH(NOLOCK)
				WHERE 
					[CategoryType] = 'ORGANIZATION'
					AND IsActive=1  AND DeletedDate IS NULL
				ORDER BY ParentRoleId,DisplayName
				FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),2,200000),'')
		
			--SET @LookupJSON  +=  '{"Id":'+ @AdminRoleId +',"Value":"Admin"},{"Id":'+@CoachRoleId+',"Value":"Coach"}'
		END
	SET @LookupJSON += ']'

	-- Finally Add Start & End Tags to Lookup JSON

	SET @LookupJSON = '{' + @LookupJSON + '}'
END


