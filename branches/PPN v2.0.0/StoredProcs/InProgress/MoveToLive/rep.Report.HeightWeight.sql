
/* THIS PROCEDURE IS USED FOR Report for NHL Player Ranking from weight and height
@Created By: Deepshikha Khadgi
Created Date: 06-10-2016

Test: 

Exec  [dbo].[rep.Report.HeightWeight]
	@OrganizationId	= 18,
	@SeasonId =0,
	@SeasonTeamId=0,
	@UserIds = '',
	@Field = '',
	@Dir = ''
*/
/*	
@Updated By : 
Updated Date : 
Changed Remarks : 
*/


ALTER PROCEDURE [dbo].[rep.Report.HeightWeight]
    (
      @OrganizationId INT ,
      @SeasonId INT = NULL ,
      @SeasonTeamId INT = NULL ,
	  @UserIds		VARCHAR(50)= '',
      @RequestingUserId INT = NULL ,
      @PageNumber INT = 1 ,
      @ShowDeleted SMALLINT = 0 ,
      @PageSize INT = 20 ,
      @ShowAll INT = 1 ,
      @Field VARCHAR(50) = NULL ,
      @Dir VARCHAR(6) = NULL
    )
	AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @TotalRecords INT = 0;
	
	CREATE TABLE #Tmp_Players
	(UserId INT, PlayerId INT, PlayerName VARCHAR(200), Height INT, Weight INT, Positions VARCHAR(500));
	
	-- IF UserIds is not null  
	IF ISNULL(@UserIds,'') <> '' AND ISNULL(@SeasonTeamId,0) = 0 AND ISNULL(@SeasonId,0) = 0
	BEGIN
		-- convert comma seperated into tabular form
		--SELECT items INTO #Tmp_Users FROM dbo.splitby(@UserIds,',');
		INSERT INTO #Tmp_Players
		(UserId, PlayerId, PlayerName, Height, Weight)
		SELECT UI.UserId AS UserId, OP.PlayerId AS PlayerId
			,(UI.FullName) AS PlayerName
			, ISNULL((ISNULL(ULB1.MeasuredValue, UP.Height)),0) AS Height
			, ISNULL(ISNULL(ULB2.MeasuredValue, UP.Weight),0) AS Weight
		FROM
			[dbo].[VW_UserProfile] UI WITH (NOLOCK)
		INNER JOIN
			[dbo].[UserProfile] UP WITH (NOLOCK)
			ON UI.UserId = UP.UserId
		INNER JOIN
			[dbo].[OrgPlayer] OP WITH (NOLOCK)
			ON OP.UserId = UI.UserId
		LEFT JOIN
			dbo.VWUserLatestBioMeasurement ULB1
			ON ULB1.UserId = UI.UserId
			AND ULB1.BioCategory = 'height'
		LEFT JOIN
			dbo.VWUserLatestBioMeasurement ULB2
			ON ULB2.UserId = UI.UserId
			AND ULB2.BioCategory = 'weight'
		WHERE
			OP.OrganizationId = @OrganizationId
			AND UI.UserId IN (SELECT items FROM dbo.splitby(@UserIds,','))
			AND UP.DeletedDate IS NULL
			AND OP.DeletedDate IS NULL
			
		-- GET PLAYER PREFERRED POSITION
	END;
	ELSE IF ISNULL(@SeasonTeamId,0) <> 0
	BEGIN
		INSERT INTO #Tmp_Players
		(UserId, PlayerId,PlayerName, Height, Weight)
		SELECT UI.UserId AS UserId, OP.PlayerId AS PlayerId
			,(UI.FullName) AS PlayerName
			, ISNULL((ISNULL(ULB1.MeasuredValue, UP.Height)),0) AS Height
			, ISNULL(ISNULL(ULB2.MeasuredValue, UP.Weight),0) AS Weight
		FROM
			[dbo].[VW_UserProfile] UI WITH (NOLOCK)
		INNER JOIN
			[dbo].[UserProfile] UP WITH (NOLOCK)
			ON UI.UserId = UP.UserId
		INNER JOIN
			[dbo].[OrgPlayer] OP WITH (NOLOCK)
			ON OP.UserId = UI.UserId
		INNER JOIN
			[dbo].[OrgSeasonTeamRoster] OSTR WITH (NOLOCK)
			ON OSTR.PlayerId = OP.PlayerId
		LEFT JOIN
			dbo.VWUserLatestBioMeasurement ULB1
			ON ULB1.UserId = UI.UserId
			AND ULB1.BioCategory = 'height'
		LEFT JOIN
			dbo.VWUserLatestBioMeasurement ULB2
			ON ULB2.UserId = UI.UserId
			AND ULB2.BioCategory = 'weight'
		WHERE
			OP.OrganizationId = @OrganizationId
			AND OSTR.SeasonTeamId = @SeasonTeamId
			AND UI.UserId IN (ISNULL((SELECT items FROM dbo.splitby(@UserIds,',')), UI.UserId))
			AND UP.DeletedDate IS NULL
			AND OP.DeletedDate IS NULL
			AND OSTR.DeletedDate IS NULL
			
	END;
	ELSE IF ISNULL(@SeasonId,0) <> 0 
	BEGIN
		INSERT INTO #Tmp_Players
		(UserId, PlayerId,PlayerName, Height, Weight)
		SELECT UI.UserId AS UserId, OP.PlayerId AS PlayerId
			,(UI.FullName) AS PlayerName
			, ISNULL((ISNULL(ULB1.MeasuredValue, UP.Height)),0) AS Height
			, ISNULL(ISNULL(ULB2.MeasuredValue, UP.Weight),0) AS Weight
		FROM
			[dbo].[VW_UserProfile] UI WITH (NOLOCK)
		INNER JOIN
			[dbo].[UserProfile] UP WITH (NOLOCK)
			ON UI.UserId = UP.UserId
		INNER JOIN
			[dbo].[OrgPlayer] OP WITH (NOLOCK)
			ON OP.UserId = UI.UserId
		INNER JOIN
			[dbo].[SeasonPlayer] SP WITH (NOLOCK)
			ON SP.PlayerId = OP.PlayerId
		LEFT JOIN
			dbo.VWUserLatestBioMeasurement ULB1
			ON ULB1.UserId = UI.UserId
			AND ULB1.BioCategory = 'height'
		LEFT JOIN
			dbo.VWUserLatestBioMeasurement ULB2
			ON ULB2.UserId = UI.UserId
			AND ULB2.BioCategory = 'weight'
		WHERE
			OP.OrganizationId = @OrganizationId
			AND SP.SeasonId = @SeasonId
			AND UI.UserId IN (ISNULL((SELECT items FROM dbo.splitby(@UserIds,',')), UI.UserId))
			AND UP.DeletedDate IS NULL
			AND OP.DeletedDate IS NULL
			AND SP.DeletedDate IS NULL
	END;
	ELSE -- IF UserIds are null, SeasonTeamId is null and SeasonId is null
	BEGIN
		INSERT INTO #Tmp_Players
		(UserId, PlayerId, PlayerName, Height, Weight)
		SELECT UI.UserId AS UserId, OP.PlayerId AS PlayerId
			,(UI.FullName) AS PlayerName
			, ISNULL((ISNULL(ULB1.MeasuredValue, UP.Height)),0) AS Height
			, ISNULL(ISNULL(ULB2.MeasuredValue, UP.Weight),0) AS Weight
		FROM
			[dbo].[VW_UserProfile] UI WITH (NOLOCK)
		INNER JOIN
			[dbo].[UserProfile] UP WITH (NOLOCK)
			ON UI.UserId = UP.UserId
		INNER JOIN
			[dbo].[OrgPlayer] OP WITH (NOLOCK)
			ON OP.UserId = UI.UserId
		LEFT JOIN
			dbo.VWUserLatestBioMeasurement ULB1
			ON ULB1.UserId = UI.UserId
			AND ULB1.BioCategory = 'height'
		LEFT JOIN
			dbo.VWUserLatestBioMeasurement ULB2
			ON ULB2.UserId = UI.UserId
			AND ULB2.BioCategory = 'weight'
		WHERE
			OP.OrganizationId = @OrganizationId
			--AND UI.UserId IN ISNULL((SELECT items FROM dbo.splitby(@UserIds,',')), UI.UserId)
			AND UP.DeletedDate IS NULL
			AND OP.DeletedDate IS NULL
	END;
	
	-- UPDATE ROSTER POSITION JSON
	UPDATE 
		T
	SET 
		Positions =   ISNULL(CSV.PositionName,'') 
	FROM #Tmp_Players T
	LEFT JOIN 
		(		
		SELECT 
			TP_A.PlayerId
			,PositionName = 
			STUFF((SELECT ', ' +  P.ShortName 
					FROM 
						#Tmp_Players TP		
					INNER JOIN
						VWPlayerLatestTeam VPLT
						ON TP.PlayerId = VPLT.PlayerId
					INNER JOIN 
						[dbo].[OrgSeasonTeamRosterPlayerPosition] TRPP WITH (NOLOCK)
						ON TRPP.TeamRosterId = VPLT.TeamRosterId
						AND TRPP.PlayerId = VPLT.PlayerId
					INNER JOIN
						[dbo].[Position] P WITH (NOLOCK)
						ON P.Positionid = TRPP.PositionId
					WHERE 
						TP.PlayerId = TP_A.PlayerId
				  FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'), 1, 2, '')
		FROM 
			#Tmp_Players TP_A			
		GROUP BY TP_A.PlayerId
		) CSV
	ON T.PlayerId = CSV.PlayerId
	
	
	SELECT * INTO #Tmp_Players1 FROM  #Tmp_Players WHERE 1 = 0
	
	ALTER TABLE  #Tmp_Players1 ADD RowNumber INT IDENTITY;
	
	DECLARE @SQL NVARCHAR(MAX) = N'INSERT INTO #Tmp_Players1
									SELECT * FROM #Tmp_Players ORDER BY  '
									+ (CASE WHEN ISNULL(@Field,'') = '' THEN 'PlayerName' ELSE @Field END) + ' '+
									(CASE WHEN ISNULL(@Dir,'') = '' THEN 'ASC' ELSE @Dir END) 
	PRINT @SQL
									
	EXECUTE sp_executeSQL      -- Dynamic T-SQL
            @SQL
	
	SELECT  T.PlayerId ,
			T.UserId ,
			T.PlayerName ,
			T.Positions 
			,(CASE WHEN ISNULL(T.Height,0) = 0 THEN '-' ELSE (CAST(CAST(T.Height/12 AS INT) AS VARCHAR(6)) + ''' ' + CAST(CAST(T.Height % 12 AS INT) AS VARCHAR(6)) + '"') END) AS Height
			,(CASE WHEN ISNULL(T.Weight,0) = 0 THEN '-' ELSE CAST(T.Weight AS VARCHAR(10)) END ) AS Weight
	FROM    
		#Tmp_Players1 T
	WHERE
		( @ShowAll = 1
			  OR ( RowNumber > ( ( @PageNumber - 1 ) * @PageSize ) )
			)
			AND ( (@ShowAll = 1
				  OR RowNumber <= ( ( @PageNumber - 1 ) * @PageSize )
				  + @PageSize)
				)
		ORDER BY RowNumber;
				
	-- Finally Bind Pagination Info
	SELECT  @TotalRecords = COUNT(1)	FROM    #Tmp_Players1;

	IF ( ISNULL(@ShowAll, 0) <> 1 )
	BEGIN
		SELECT  @PageNumber AS PageNumber ,
				@PageSize AS PageSize ,
				@TotalRecords AS TotalRecords ,
				CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages;
	END;
	
	DROP TABLE #Tmp_Players1;
	DROP TABLE #Tmp_Players;


END; 