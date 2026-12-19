
/*
Created by:      Prashant
Created Date:    4/132/2015
Desc:            To Get Data for Player Tracker Eligibility
Test: 
EXEC [dbo].[sp.PlayerTrackerEligibility_V2.Get]
@OrganizationId  = 8
,@SeasonTeamId = null
--,@Field = 'Birth Certificate'
--,@Direction = 'desc'
,@RootURL = ''
,@UserId = 374
,@PageNumber = 1
,@PageSize = 5
,@ShowAll = 0



*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.PlayerTrackerEligibility_V2.Get]
(
     @OrganizationId INT
	,@SeasonId 	INT
	,@SeasonTeamId INT  = NULL
	,@UserId INT
	,@PlayerName VARCHAR(100) = NULL
	,@RootURL VARCHAR(200) = ''
	,@Field VARCHAR(50) = NULL
	,@Direction VARCHAR(4) = NULL
	,@PageNumber INT = 1
	,@PageSize INT = 20
	,@ShowAll INT = 0	
) AS 
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @OrderBy VARCHAR(60) = 'UserId'

	IF(ISNULL(@Field,'') <> '' AND ISNULL(@Direction,'') <> '')
		BEGIN
			SET @OrderBy = 'ORDER BY [' + @Field + '] ' +  @Direction;
		END

	DECLARE @SQL VARCHAR(MAX) = '';
	DECLARE @ColumnsCSV VARCHAR(8000) = '';

	DECLARE @Row_Index INT = 0;
	DECLARE @Row_Value1 VARCHAR(100) = '';


	--CREATE TABLE #EligibilityList(EligibilityCriteriaId INT, [EligibleCriteriaName] VARCHAR(100))
	-- Temporary tables that holds information for Dynamic columns names.

	SELECT 
			EC.[EligibilityCriteriaId]
			,EC.[EligibleCriteriaName]
			,EC.[DocumentTypeId]
	INTO #EligibilityList
	FROM 
		[dbo].[EligibilityCriteria] EC WITH(NOLOCK)
	INNER JOIN 
		[dbo].[OrgPlayerEligibilitySettings] OPES WITH(NOLOCK) ON EC.EligibilityCriteriaId = OPES.EligibilityCriteriaId
	INNER JOIN 
		[dbo].[DocumentType] DT WITH(NOLOCK) ON DT.DocumentTypeId = EC.DocumentTypeId
	WHERE 
		EC.DeletedDate IS NULL
		AND OPES.DeletedDate IS NULL
		AND DT.DeletedDate IS NULL
		AND OPES.OrganizationId = @OrganizationId
		AND OPES.IsActive = 1
	ORDER BY EC.[EligibilityCriteriaId]

	SET @SQL += '
	CREATE TABLE #TMP_MAIN(
					Id INT IDENTITY(1,1)
					,UserId INT
					,FullName VARCHAR(300)
					,SeasonTeamId INT
					,SeasonTeamName VARCHAR(60)
					,JerseyNumber VARCHAR(3)
					,UserProfileImage	VARCHAR(300)
					,Contracts_Status VARCHAR(100)
					';


	WHILE EXISTS(SELECT 1 FROM #EligibilityList WHERE EligibilityCriteriaId > @Row_Index)
		BEGIN
			SELECT TOP 1
				@Row_Index = [EligibilityCriteriaId]
				,@Row_Value1 = [EligibleCriteriaName]
			FROM #EligibilityList
			WHERE [EligibilityCriteriaId] > @Row_Index
			ORDER BY [EligibilityCriteriaId];

			SET @SQL += ', [' + @Row_Value1 + '] VARCHAR(10)';
			SET @ColumnsCSV+= CASE WHEN @ColumnsCSV = '' THEN '' ELSE ',' END +  '[' + @Row_Value1 + ']' ;
		END

	SET @SQL +=');';
	
	/*
	SELECT
				UI.UserId
				,OP.[PlayerId]
				,CASE WHEN ISNULL(@SeasonTeamId,0) = 0 THEN '' ELSE  ISNULL(CS.StatusName,'')  END AS Contracts_Status
			INTO #SeasonPlayerList
			FROM 
				[dbo].[UserInfo] UI WITH(NOLOCK)
			INNER JOIN 
				[dbo].[OrgPlayer] OP WITH(NOLOCK) ON OP.UserId = UI.UserId
			LEFT JOIN 
				[dbo].[OrgSeasonTeamRoster] OST WITH(NOLOCK) ON OST.PlayerId = OP.PlayerId
			LEFT JOIN 
				[dbo].[ContractStatus] CS WITH(NOLOCK) ON CS.[StatusId] = OST.ContractStatusId
			WHERE 
				OP.DeletedDate IS NULL
				AND UI.DeletedDate IS NULL
				AND OST.DeletedDate IS NULL
				AND (OST.SeasonTeamId = @SeasonTeamId OR (ISNULL(@SeasonTeamId,0) = 0))
				AND OP.OrganizationId  = @OrganizationId
			Group by
				UI.UserId,OP.PlayerId,CS.StatusName
	*/

	-- ADDED BY MANOJ ====== '17-APR-2015' ========= BEGIN
	CREATE TABLE #SeasonPlayerList (UserId INT, PlayerId INT, Contracts_Status VARCHAR(60), SeasonTeamId INT, SeasonTeamName VARCHAR(60)
			,JerseyNumber VARCHAR(3), UserProfileImage VARCHAR(300));
	
	IF ISNULL(@SeasonTeamId,0) > 0 
		BEGIN
		
			INSERT INTO #SeasonPlayerList (UserId, PlayerId, Contracts_Status, SeasonTeamId, SeasonTeamName, JerseyNumber, UserProfileImage)
			SELECT
						UI.UserId
						,OP.[PlayerId]
						,(CASE WHEN ISNULL(@SeasonTeamId,0) <= 0 THEN '' ELSE  ISNULL(CS.StatusName,'')  END) AS Contracts_Status
						, ST.SeasonTeamId
						, ST.SeasonTeamName
						, OST.JerseyNumber
						,(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage
					FROM 
						[dbo].[UserInfo] UI WITH(NOLOCK)
					INNER JOIN
						[dbo].[UserProfile] UP WITH (NOLOCK)
						ON UI.UserId = UP.UserId
					INNER JOIN 
						[dbo].[OrgPlayer] OP WITH(NOLOCK) ON OP.UserId = UI.UserId
					INNER JOIN
						VWOrgUserLatestStatus VUL
						ON OP.OrganizationId = VUL.OrganizationId
						AND OP.UserId = VUL.UserId
					INNER JOIN
						[dbo].[SeasonPlayer] SP WITH (NOLOCK) 
						ON OP.PlayerId = SP.PlayerId
					INNER JOIN 
						[dbo].[OrgSeasonTeamRoster] OST WITH(NOLOCK) ON OST.PlayerId = OP.PlayerId
					INNER JOIN
						[dbo].[OrgSeasonTeam] ST WITH (NOLOCK)
						ON OST.SeasonTeamId = ST.SeasonTeamId
					LEFT JOIN 
						[dbo].[ContractStatus] CS WITH(NOLOCK) ON CS.[StatusId] = OST.ContractStatusId
					WHERE 
						SP.SeasonId = @SeasonId
						AND SP.DeletedDate IS NULL
						AND OP.DeletedDate IS NULL
						AND UI.DeletedDate IS NULL
						AND OST.DeletedDate IS NULL
						AND ST.DeletedDate IS NULL
						AND VUL.UserStatusId NOT IN (Select StatusId FROM ContractStatus 
								WHERE UseFor ='userstatus' AND LookupName IN('inactiveUserstatus','releasedUserstatus'))
						AND LOWER(ISNULL((UI.FirstName+ UI.LastName),UI.FirstName)) 
							LIKE '%'+ LOWER(CASE WHEN @PlayerName IS NULL THEN ISNULL((UI.FirstName+ UI.LastName),UI.FirstName) ELSE REPLACE(@PlayerName,' ','')END)  +'%'
						AND (OST.SeasonTeamId = @SeasonTeamId OR (ISNULL(@SeasonTeamId,0) <= 0))
					--Group by
					--	UI.UserId,OP.PlayerId,CS.StatusName
					--Order By
					--	OP.PlayerId;
					
		END;
	ELSE
		BEGIN
			INSERT INTO #SeasonPlayerList (UserId, PlayerId, UserProfileImage)
			SELECT
						UI.UserId
						,OP.[PlayerId]
						,(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage
					FROM 
						[dbo].[UserInfo] UI WITH(NOLOCK)
					INNER JOIN
						[dbo].[UserProfile] UP WITH (NOLOCK)
						ON UI.UserId = UP.UserId
					INNER JOIN 
						[dbo].[OrgPlayer] OP WITH(NOLOCK) ON OP.UserId = UI.UserId
					INNER JOIN
						VWOrgUserLatestStatus VUL
						ON OP.OrganizationId = VUL.OrganizationId
						AND OP.UserId = VUL.UserId
					INNER JOIN
						[dbo].[SeasonPlayer] SP WITH (NOLOCK) 
						ON OP.PlayerId = SP.PlayerId
					WHERE 
						SP.SeasonId = @SeasonId
						AND SP.DeletedDate IS NULL
						AND OP.DeletedDate IS NULL
						AND UI.DeletedDate IS NULL
						AND VUL.UserStatusId NOT IN (Select StatusId FROM ContractStatus 
							WHERE UseFor ='userstatus' AND LookupName IN('inactiveUserstatus','releasedUserstatus'))
						AND LOWER(ISNULL((UI.FirstName+ UI.LastName),UI.FirstName)) 
							LIKE '%'+ LOWER(CASE WHEN @PlayerName IS NULL THEN ISNULL((UI.FirstName+ UI.LastName),UI.FirstName) ELSE REPLACE(@PlayerName,' ','')END)  +'%'
						AND OP.OrganizationId  = @OrganizationId
					--Order By
					--	OP.PlayerId;
			
			-- UPDATING CONTRACT STATUS			
			UPDATE 
				T
			SET 
				T.Contracts_Status = CS.StatusName 
				,T.SeasonTeamId = ST.SeasonTeamId
				,T.SeasonTeamName = ST.SeasonTeamName
				,T.JerseyNumber = STR.JerseyNumber
				
			FROM 
				#SeasonPlayerList T
			INNER JOIN
				[dbo].[OrgSeasonTeamRoster] STR WITH (NOLOCK)
				ON T.PlayerId = STR.PlayerId
			INNER JOIN
				[dbo].[OrgSeasonTeam] ST WITH (NOLOCK)
				ON STR.SeasonTeamId = ST.SeasonTeamId
			INNER JOIN
				(SELECT STR1.PlayerId AS PlayerId,  MAX(STR1.TeamRosterId) AS TeamRosterId
				FROM 
					[dbo].[OrgSeasonTeamRoster] STR1 WITH (NOLOCK)
				INNER JOIN 
					#SeasonPlayerList T1
					ON STR1.PlayerId =  T1.PlayerId
				WHERE 
					STR1.DeletedDate IS NULL
				GROUP BY STR1.PlayerId) AS Derived
				ON STR.TeamRosterid = Derived.TeamRosterId
			LEFT JOIN 
				[dbo].[ContractStatus] CS WITH (NOLOCK)
				ON STR.ContractStatusId = CS.StatusId
			WHERE
				STR.DeletedDate IS NULL
				AND ST.DeletedDate IS NULL;
		END;
		
		-- ADDED BY MANOJ ====== '17-APR-2015' ========= END

	IF ISNULL(@ColumnsCSV,'') =''
	BEGIN
		SET @SQL += '		
				SELECT
					*
				INTO #TMP_PlayerList
				FROM
				(
					SELECT 
						UI.UserId
						,(UI.FirstName + '' '' + UI.LastName) AS FullName
						, SPL.SeasonTeamId, SPL.SeasonTeamName
						, SPL.JerseyNumber, SPL.UserProfileImage
						,SPL.Contracts_Status AS Contracts_Status
						
					FROM
						#SeasonPlayerList SPL
					INNER JOIN [dbo].[UserInfo] UI ON UI.UserId = SPL.UserId
					WHERE 
						 UI.DeletedDate IS NULL
						
				) AS P
					';
						
			SET @SQL +='INSERT INTO #TMP_MAIN(UserId,FullName,SeasonTeamId, SeasonTeamName, JerseyNumber, UserProfileImage, Contracts_Status )';
		END;
	ELSE
		BEGIN
			SET @SQL += '		
				SELECT
					*
				INTO #TMP_PlayerList
				FROM
				(
					SELECT 
						UI.UserId
						,(UI.FirstName + '' '' + UI.LastName) AS FullName
						, SPL.SeasonTeamId, SPL.SeasonTeamName
						, SPL.JerseyNumber, SPL.UserProfileImage
						,SPL.Contracts_Status AS Contracts_Status
						,CASE WHEN ISNULL(UD.UserDocId,0) = 0 THEN ''No'' ELSE ''Yes'' END AS HasUserDoc
						,EC.[EligibleCriteriaName]
					FROM
						#SeasonPlayerList SPL
					INNER JOIN [dbo].[UserInfo] UI ON UI.UserId = SPL.UserId
					LEFT JOIN [dbo].[UserDoc] AS UD ON UD.UserId = SPL.UserId
					LEFT JOIN [dbo].[EligibilityCriteria] AS EC ON EC.DocumentTypeId = UD.DocumentTypeId
					WHERE 
						UD.DeletedDate IS NULL
						AND UI.DeletedDate IS NULL
						AND EC.DeletedDate IS NULL
				) AS P
					PIVOT
					(
						MIN(P.HasUserDoc)
						FOR P.[EligibleCriteriaName] in ('+@ColumnsCSV+')
					) AS PIV
					';
			SET @SQL +='INSERT INTO #TMP_MAIN(UserId,FullName,SeasonTeamId, SeasonTeamName, JerseyNumber, UserProfileImage, Contracts_Status,'+ @ColumnsCSV + ')';
		END;

	SET @SQL += ' SELECT * FROM 	#TMP_PlayerList ' + @OrderBy + '; ';
	
	SET @SQL +='DECLARE @TotalRecords INT = 0;  SELECT @TotalRecords = COUNT(1) FROM #TMP_MAIN; ';

	SET @SQL +='SELECT 
			_A.Id
			,_A.UserId
			,_A.FullName
			,_A.SeasonTeamId
			,_A.SeasonTeamName
			,_A.JerseyNumber
			,_A.UserProfileImage
			,_A.Contracts_Status
			,ISNULL(SUBSTRING(
			(SELECT '','' + ''{'

	SET @Row_Index = 0;
	SET @Row_Value1 = '';
	SET @ColumnsCSV = '';

	WHILE EXISTS(SELECT 1 FROM #EligibilityList WHERE EligibilityCriteriaId > @Row_Index)
	BEGIN
		SELECT TOP 1
			@Row_Index = [EligibilityCriteriaId]
			,@Row_Value1 = [EligibleCriteriaName]
		FROM #EligibilityList
		WHERE [EligibilityCriteriaId] > @Row_Index
		ORDER BY [EligibilityCriteriaId];
		
		SET @ColumnsCSV += CASE WHEN @ColumnsCSV = '' THEN '' ELSE ',' END + '"'+ @Row_Value1 + '": "''+ISNULL(_B.['+@Row_Value1+'],''No'') +''"' ;
		
	END
	SET @SQL +=@columnsCSV;

	SET @SQL +='}'' FROM 
				#TMP_MAIN _B
			WHERE 
				_B.UserId = _A.UserId
			FOR XML PATH('''')),2,200000),'''') AS Eligibility
		FROM 
			#TMP_MAIN _A
		WHERE 
		((('+ CAST(@ShowAll AS VARCHAR(1))+' =1) OR (_A.Id > '+ CAST((((@PageNumber-1) * @PageSize)) AS VARCHAR(3)) +'))
		 AND  (('+ CAST(@ShowAll AS VARCHAR(1)) +' = 1) OR (Id <='+CAST((((@PageNumber-1) * @PageSize) +@PageSize) AS VARCHAR(3)) + ')))'

	SET @SQL +='
	SELECT '
	 + CAST(@PageNumber AS VARCHAR(4)) + ' AS PageNumber'
	 +', '+ CAST(@PageSize AS VARCHAR(4)) + ' AS PageSize'
	 +',  @TotalRecords  AS TotalRecords'
	 +', CAST(CEILING(CAST(@TotalRecords AS FLOAT) / '+CAST(@PageSize AS VARCHAR(2))+') AS INT) AS TotalPages';

	--SELECT @SQL

	
	EXEC (@SQL);
	
	
END




