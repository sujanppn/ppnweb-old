

/* THIS PROCEDURE IS USED FOR PLAYER TRACKER
@Created By: Manoj Kumar Shrestha
Created Date: 08-APR-2015 

Test: 

Exec  [dbo].[sp.PlayerTracker.Get]
	@OrgId	= 2
	,@SeasonId = 52
	,@SeasonTeamId = 90
	,@PlayerId = 0
	,@RootURL = 'http://localhost'
	,@RequestingUserId = NULL
	,@PageNumber = 1
	,@PageSize = 1
	,@ShowDeleted = 0
	,@ShowAll = 1

*/
/*	
@Updated By : MANOJ KUMAR SHRESTHA
Updated Date : 15-APR-2015
Changed Remarks : FOR ORGANIZATION WISE PLAYER SELECTION
*/

ALTER PROCEDURE [dbo].[sp.PlayerTracker.Get]
(
	@OrgId		INT = 0
	,@SeasonId		INT = 0
	,@SeasonTeamId		INT = 0
	,@PlayerId			INT =NULL
	,@PlayerName		VARCHAR(100) = NULL
	,@RootURL VARCHAR(200) = ''
	,@RequestingUserId	INT = NULL
	,@PageNumber		INT = 1
	,@ShowDeleted		SMALLINT = 0
	,@PageSize			INT = 20
	,@ShowAll			INT = 1
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
	,@Field				VARCHAR(50) = NULL
	,@Dir				VARCHAR(6) = NULL
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @SportsId INT;
	DECLARE @TotalRecords INT = 0;
	
	IF ISNULL(@OrgId,0) = 0 
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Organization id should not be null'
		RETURN;
	END;
	
	IF ISNULL(@SeasonId,0) = 0 
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Season id should not be null'
		RETURN;
	END;
	
	SELECT @SportsId = DefaultSportsId FROM [dbo].[OrganizationInfo]
		WHERE OrganizationId = @OrgId
		AND DeletedDate IS NULL;
	
		
	--SELECTING SportsId
	IF ISNULL(@SeasonTeamId,0) > 0 
	BEGIN
		SELECT  @SportsId = SportsId
		FROM
			[dbo].[OrgSeasonTeam] WITH (NOLOCK)
		WHERE 
			SeasonTeamId = @SeasonTeamId
			AND DeletedDate IS NULL;
	END;
	
	
	-- CREATING Temporary Table
	CREATE TABLE #Tmp_PlayerRoster
	(RowNumber INT IDENTITY, UserId INT, PlayerId INT, PlayerName VARCHAR(100), SeasonTeamId INT, SeasonTeamName VARCHAR(60)
	, EligibleTeams VARCHAR(MAX), UserStatusId INT,UserStatusLookUp VARCHAR(60)
	, UserStatus VARCHAR(60), ContractStatusId INT, ContractStatusLookUp VARCHAR(60), ContractStatus VARCHAR(60), Evaluation NUMERIC(9,4) , Gender VARCHAR(1), BirthDate DATETIME
	, GraduationYear SMALLINT, PreferredPosition VARCHAR(MAX), HitterType VARCHAR(MAX), LicenseTypeId INT, LicenseType 	VARCHAR(60)
	, PPNStatusId INT, PPNStatus	VARCHAR(60), UserProfileImage VARCHAR(300));

	-- IF SEASON TEAM IS CHOOSEN
	IF ISNULL(@SeasonTeamId,0) > 0
		BEGIN
			--Inserting Basic Info in Temp Table
			INSERT INTO #Tmp_PlayerRoster
				(UserId, PlayerId, PlayerName, UserStatusId, UserStatusLookUp, UserStatus,ContractStatusId, ContractStatusLookUp, ContractStatus, Evaluation, Gender, BirthDate
				,GraduationYear, LicenseTypeId, LicenseType
				, PPNStatusId, PPNStatus, SeasonTeamId, SeasonTeamName, UserProfileImage)
			SELECT 
				UI.UserId AS UserId
				,P.PlayerId As PlayerId
				, ISNULL((UI.FirstName+' ' + UI.LastName),UI.FirstName) AS PlayerName
				,US.UserStatusId AS UserStatusId
				,CS.LookupName AS UserStatusLookUp
				,CS.StatusName As UserStatus
				,PLC.ContractStatusId AS ContractStatusId
				,CS_A.LookupName AS ContractStatusLookUp
				,CS_A.StatusName As ContractStatus
				,[dbo].[Fn.PlayersLatestEvaluation] (UI.UserId) AS Evaluation
				,UP.Gender As Gender
				,UP.BirthDate AS BirthDate
				,(SELECT MAX(GraduationYear) FROM [dbo].[AcademicInfo] WITH (NOLOCK)
					WHERE UserId = UI.UserId
					AND DeletedDate IS NULL)AS GraduationYear 
				,PPN.EditionId AS LicenseTypeId
				,PPN.EditionType As LicenseType
				,M.MemberStatusId AS PPNStatusId
				,M.StatusName	AS PPNStatus
				,OSTR.SeasonTeamId
				, ST.SeasonTeamName
				,(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage
			FROM 
				[dbo].[OrgSeasonTeamRoster] OSTR WITH (NOLOCK)
			INNER JOIN
				[dbo].[OrgSeasonTeam] ST WITH (NOLOCK)
				ON OSTR.SeasonTeamId = ST.SeasonTeamId
			INNER JOIN
				[dbo].[OrgPlayer] P	WITH (NOLOCK)
				ON OSTR.PlayerId = P.PlayerId
			INNER JOIN 
				[dbo].[SeasonPlayer] SP WITH (NOLOCK)
				ON SP.PlayerId = p.PlayerId
				AND SP.SeasonId = ST.SeasonId
			INNER JOIN
				[dbo].[UserInfo] UI WITH (NOLOCK)
				ON UI.UserId = P.UserId
			INNER JOIN
				[dbo].[UserProfile] UP WITH (NOLOCK)
				ON UP.UserId = UI.UserId
			LEFT JOIN	
				[dbo].[VWOrgUserlatestStatus] US
				ON P.OrganizationId = US.OrganizationId
				AND P.UserId = US.UserId
			LEFT JOIN
				[dbo].[UserLicense] UL WITH (NOLOCK)
				ON UL.UserId = UI.UserId
			LEFT JOIN
				[dbo].PPNEdition PPN WITH (NOLOCK)
				ON UL.EditionId = PPN.EditionId
			LEFT JOIN
				[dbo].[MemberStatus] M WITH (NOLOCK)
				ON M.MemberStatusId = UL.MemberStatusId
			LEFT JOIN
				[dbo].[ContractStatus] CS WITH (NOLOCK)
				ON US.UserStatusId = CS.StatusId
			LEFT JOIN	
				[dbo].[VWOrgPlayerlatestcontractStatus] PLC
				ON P.OrganizationId = PLC.OrganizationId
				AND P.UserId = PLC.UserId
			LEFT JOIN
				[dbo].[ContractStatus] CS_A WITH (NOLOCK)
				ON PLC.ContractStatusId = CS_A.StatusId
				AND CS_A.DeletedDate IS NULL
			WHERE 
				OSTR.SeasonTeamId = CASE WHEN ISNULL(@SeasonTeamId,0) = 0 THEN OSTR.[SeasonTeamId] ELSE @SeasonTeamId END
				AND OSTR.PlayerId = CASE WHEN ISNULL(@PlayerId,0) = 0 THEN OSTR.[PlayerId] ELSE @PlayerId END
				AND LOWER(ISNULL((UI.FirstName+ UI.LastName),UI.FirstName)) 
					LIKE '%'+ LOWER(CASE WHEN @PlayerName IS NULL THEN ISNULL((UI.FirstName+ UI.LastName),UI.FirstName) ELSE REPLACE(@PlayerName,' ','')END)  +'%'
				AND OSTR.DeletedDate IS NULL
				AND SP.DeletedDate IS NULL
				AND ST.DeletedDate IS NULL
				AND P.DeletedDate IS NULL
				AND UI.DeletedDate IS NULL
				/*AND ISNULL(PCS.ContractStatusId,0) NOT IN (Select StatusId from
				ContractStatus where UseFor ='Contract' AND StatusName in('Expired','Rejected','Released'))*/
			--ORDER BY STR.PlayerId;
		END;
	ELSE -- SESONSON TEAM ID IS NULL BUT ORGANIZATION ID IS NOT NULL
		BEGIN
			--Inserting Basic Info in Temp Table
			INSERT INTO #Tmp_PlayerRoster
				(UserId, PlayerId, PlayerName, UserStatusId, UserStatusLookUp, UserStatus,ContractStatusId, ContractStatusLookUp, ContractStatus, Evaluation, Gender, BirthDate
				,GraduationYear, LicenseTypeId, LicenseType
				, PPNStatusId, PPNStatus, SeasonTeamId, SeasonTeamName, UserProfileImage)
			SELECT 
				UI.UserId AS UserId
				,P.PlayerId As PlayerId
				, ISNULL((UI.FirstName+' ' + UI.LastName),UI.FirstName) AS PlayerName
				,US.UserStatusId AS UserStatusId
				,CS.LookupName AS UserStatusLookUp
				,CS.StatusName As UserStatus
				,PLC.ContractStatusId AS ContractStatusId
				,CS_A.LookupName AS ContractStatusLookUp
				,CS_A.StatusName As ContractStatus
				, [dbo].[Fn.PlayersLatestEvaluation] (UI.UserId) AS Evaluation
				,UP.Gender As Gender
				,UP.BirthDate AS BirthDate
				,(SELECT MAX(GraduationYear) FROM [dbo].[AcademicInfo] WITH (NOLOCK)
					WHERE UserId = UI.UserId
					AND DeletedDate IS NULL)AS GraduationYear 
				,PPN.EditionId AS LicenseTypeId
				,PPN.EditionType As LicenseType
				,M.MemberStatusId AS PPNStatusId
				,M.StatusName	AS PPNStatus
				, 0 AS SeasonTeamId
				, NULL as SeasonTeamName
				,(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage
			FROM 
				[dbo].[OrgPlayer] P	WITH (NOLOCK)
			INNER JOIN
				[dbo].[SeasonPlayer] SP WITH (NOLOCK)
				ON P.PlayerId = SP.PlayerId
			INNER JOIN
				[dbo].[UserInfo] UI WITH (NOLOCK)
				ON UI.UserId = P.UserId
			INNER JOIN
				[dbo].[UserProfile] UP WITH (NOLOCK)
				ON UP.UserId = UI.UserId
			LEFT JOIN	
				[dbo].[VWOrgUserlatestStatus] US
				ON P.OrganizationId = US.OrganizationId
				AND P.UserId = US.UserId
			LEFT JOIN
				[dbo].[UserLicense] UL WITH (NOLOCK)
				ON UL.UserId = UI.UserId
				AND UL.DeletedDate IS NULL
			LEFT JOIN
				[dbo].PPNEdition PPN WITH (NOLOCK)
				ON UL.EditionId = PPN.EditionId
				AND PPN.DeletedDate IS NULL
			LEFT JOIN
				[dbo].[MemberStatus] M WITH (NOLOCK)
				ON M.MemberStatusId = UL.MemberStatusId
				AND M.DeletedDate IS NULL
			LEFT JOIN
				[dbo].[ContractStatus] CS WITH (NOLOCK)
				ON US.UserStatusId = CS.StatusId
				AND CS.DeletedDate IS NULL
			LEFT JOIN	
				[dbo].[VWOrgPlayerlatestcontractStatus] PLC
				ON P.OrganizationId = PLC.OrganizationId
				AND P.UserId = PLC.UserId
			LEFT JOIN
				[dbo].[ContractStatus] CS_A WITH (NOLOCK)
				ON PLC.ContractStatusId = CS_A.StatusId
				AND CS_A.DeletedDate IS NULL
			WHERE 
				SP.SeasonId = CASE WHEN ISNULL(@SeasonId,0) = 0 THEN SP.[SeasonId] ELSE @SeasonId END
				AND P.PlayerId = CASE WHEN ISNULL(@PlayerId,0) = 0 THEN P.[PlayerId] ELSE @PlayerId END
				AND LOWER(ISNULL((UI.FirstName+ UI.LastName),UI.FirstName)) 
					LIKE '%'+ LOWER(CASE WHEN @PlayerName IS NULL THEN ISNULL((UI.FirstName+ UI.LastName),UI.FirstName) ELSE REPLACE(@PlayerName,' ','')END)  +'%'
				AND SP.DeletedDate IS NULL
				AND P.DeletedDate IS NULL
				AND UI.DeletedDate IS NULL
				/*AND ISNULL(PCS.ContractStatusId,0) NOT IN (Select StatusId from
				ContractStatus where UseFor ='Contract' AND StatusName in('Expired','Rejected','Released'))*/

			--ORDER BY P.PlayerId;
			
			-- UPDATE JERSEY NUMBER, CONTRACT STATUS
			UPDATE 
				T
			SET 
				T.SeasonTeamId = ST.SeasonTeamId
				,T.SeasonTeamName = ST.SeasonTeamName
			FROM 
				#Tmp_PlayerRoster T
			INNER JOIN
				[dbo].[OrgSeasonTeamRoster] OSTR WITH (NOLOCK)
				ON T.PlayerId = OSTR.PlayerId
			INNER JOIN
				[dbo].[OrgSeasonTeam] ST WITH (NOLOCK)
				ON OSTR.SeasonTeamId = ST.SeasonTeamId
			WHERE
				ST.SeasonId = @SeasonId
				AND OSTR.DeletedDate IS NULL
				AND ST.DeletedDate IS NULL;
				
			/*UPDATE 
				T
			SET 
				--T.JerseyNumber = STR.JerseyNumber
				--,T.ContractStatusId = STR.ContractStatusId
				--,T.ContractStatus = CS.StatusName 
				T.SeasonTeamId = PT.SeasonTeamId
				,T.SeasonTeamName = ST.SeasonTeamName
				--,T.AvailableId = PT.AvailableId
				--, T.AvailStateName = A.AvailState
			FROM 
				#Tmp_PlayerRoster T
			INNER JOIN
				VWPlayerLatestTeam PT
				ON T.PlayerId = PT.PlayerId
			INNER JOIN
				[dbo].[OrgSeasonTeam] ST WITH (NOLOCK)
				ON PT.SeasonTeamId = ST.SeasonTeamId
			WHERE
				ST.DeletedDate IS NULL;	*/
				
				
						
			/*UPDATE 
				T
			SET 
				T.AvailableId = (Select AvailableId FROM [dbo].[AvailableState] WITH (NOLOCK) WHERE AvailState = 'Available')
				, T.AvailStateName = 'Available'
			FROM 
				#Tmp_PlayerRoster T	
			WHERE T.AvailAbleId IS NULL*/
			
		END;
		
	--========== Updating Eligible Team
	UPDATE
		T
	SET 
		EligibleTeams = '['+ ISNULL(EligibleTeamJSON,'') +']'
	FROM 
		#Tmp_PlayerRoster T
	LEFT JOIN
		(SELECT 
			PET_B.PlayerId
			,EligibleTeamJSON =
				STUFF((SELECT ', '+'{"SeasonTeamId":'+''+CAST(PET_A.EligibleSeasonTeamId AS VARCHAR(4))
							+ ',' + '"TeamName":' + '"'+ ST.SeasonTeamName +  '"}'
						FROM 
							[dbo].[PlayerSeasonalEligibleTeam] PET_A WITH (NOLOCK)
						INNER JOIN
							[dbo].[OrgSeasonTeam] ST WITH (NOLOCK)
							ON PET_A.EligibleSeasonTeamId = ST.SeasonTeamId
						INNER JOIN
							#Tmp_PlayerRoster P
							ON PET_A.PlayerId = P.PlayerId
						WHERE 
							PET_A.PlayerId = PET_B.PlayerId
							AND PET_A.DeletedDate IS NULL
							AND ST.DeletedDate IS NULL
						FOR XML PATH ('')),1,2,'')
		FROM 
			[dbo].[PlayerSeasonalEligibleTeam] PET_B WITH (NOLOCK)
		INNER JOIN
			#Tmp_PlayerRoster P_B
			ON PET_B.PlayerId = P_B.PlayerId
		WHERE 
			PET_B.DeletedDate IS NULL
		GROUP BY 
			PET_B.PlayerId) E
		ON T.PlayerId = E.PlayerId
		
	-- UPDATING PREFERRED POSITION		
	UPDATE 
		T
	SET 
		PreferredPosition = (CASE WHEN CSV.PositionName IS NOT NULL THEN  '['+ CSV.PositionName + ']' ELSE NULL END)
	FROM #Tmp_PlayerRoster T
	LEFT JOIN 
		(		
		SELECT 
			TP_A.PlayerId
			,PositionName = 
			STUFF((SELECT ', ' + '{"PositionId":' + '' + CAST(OPP.PositionId AS VARCHAR(10)) 
							   +',' + '"PositionName":' + '"' + P.PositionName 
								+'",' + '"ShortName":' + '"' + P.ShortName +  '"}'
					FROM 
						#Tmp_PlayerRoster TP	
					INNER JOIN
						(SELECT * FROM [dbo].[OrgPlayerPosition] WITH (NOLOCK)
							WHERE PlayerId = TP_A.PlayerId
							AND DeletedDate IS NULL) OPP
						ON TP.PlayerId = OPP.PlayerId
					INNER JOIN
						[dbo].[Position] P WITH (NOLOCK)
						ON OPP.PositionId = P.PositionId
					WHERE 
						OPP.DeletedDate IS NULL
						AND P.DeletedDate IS NULL				
					FOR XML PATH('')), 1, 2, '')
		FROM 
			#Tmp_PlayerRoster TP_A			
		INNER JOIN 
			[dbo].[OrgPlayerPosition] OPP_A
			ON TP_A.PlayerId = OPP_A.PlayerId
		WHERE OPP_A.DeletedDate IS NULL
		GROUP BY TP_A.PlayerId
		) CSV
	ON T.PlayerId = CSV.PlayerId
	
	-- IF SEASON POSITION NOT FOUND THEN UPDATE THE DATA FROM PLAYER POSITION
	UPDATE 
		T
	SET 
		PreferredPosition = (CASE WHEN CSV.PositionName IS NOT NULL THEN '['+ ISNULL(CSV.PositionName,'') + ']' ELSE PreferredPosition END)
	FROM #Tmp_PlayerRoster T
	LEFT JOIN 
		(		
		SELECT 
			TP_A.UserId
			,PositionName = 
			STUFF((SELECT ', ' + '{"PositionId":' + '' + CAST(PP_B.PositionId AS VARCHAR(4)) 
							   +',' + '"PositionName":' + '"' + (SELECT PositionName FROM [dbo].[Position] WITH (NOLOCK) 
																	WHERE PositionId = PP_B.PositionId)
								+'",' + '"ShortName":' + '"' + (SELECT ShortName FROM [dbo].[Position] WITH (NOLOCK) 
																	WHERE PositionId = PP_B.PositionId) +  '"}'
					FROM 
						#Tmp_PlayerRoster TP						
					INNER JOIN 
						(SELECT * FROM [dbo].[PlayerPosition] WITH(NOLOCK)
							WHERE UserId= TP_A.UserId
							AND SportsId = @SportsId
							AND DeletedDate IS NULL)  PP_B
						ON TP.UserId = PP_B.UserId
					/*INNER JOIN 
						(SELECT * FROM [dbo].[SeasonPosition] WITH (NOLOCK) 
						WHERE SeasonTeamId = (CASE WHEN ISNULL(@SeasonTeamId,0) = 0 THEN SeasonTeamId ELSE @SeasonTeamId END) AND DeletedDate IS NULL) SP
						ON TP.PlayerId = SP.PlayerId	*/	
					WHERE 
						TP.PreferredPosition IS NULL					
				  FOR XML PATH('')), 1, 2, '')
		FROM 
			#Tmp_PlayerRoster TP_A			
		INNER JOIN 
			(SELECT * FROM [dbo].[PlayerPosition] WITH(NOLOCK)
							WHERE SportsId = @SportsId
							AND DeletedDate IS NULL) PP_A 
			ON PP_A.UserId = TP_A.UserId
		/*INNER JOIN 
			(SELECT * FROM [dbo].[SeasonPosition] 
				WHERE  SeasonTeamId = (CASE WHEN ISNULL(@SeasonTeamId,0) = 0 THEN SeasonTeamId ELSE @SeasonTeamId END) AND DeletedDate IS NULL) SP_A
			ON TP_A.PlayerId = SP_A.PlayerId*/
		WHERE 
			TP_A.PreferredPosition IS NULL
		GROUP BY TP_A.UserId
		) CSV
	ON T.UserId = CSV.UserId
	
	
	-- UPDATING HITTER TYPE	
	UPDATE 
		T
	SET 
		HitterType = (CASE WHEN CSV.HitterTypeName IS NOT NULL THEN '['+ ISNULL(CSV.HitterTypeName,'') + ']' ELSE NULL END)
	FROM #Tmp_PlayerRoster T
	LEFT JOIN 
		(		
		SELECT 
			TP_A.PlayerId
			,HitterTypeName = 
			STUFF((SELECT ', ' + '{"HitterTypeId":' + '' + CAST(OPH.HitterTypeId AS VARCHAR(4)) 
							   +',' + '"HitterTypeName":' + '"' + (SELECT HitterTypeName FROM [dbo].[HitterType] WITH (NOLOCK) 
																	WHERE HitterTypeId = OPH.HitterTypeId)+  '"}'
					FROM 
						#Tmp_PlayerRoster TP						
					/*LEFT JOIN 
						(SELECT * FROM [dbo].[PlayerHitterType] WITH(NOLOCK)
							WHERE UserId= TP_A.UserId
							AND DeletedDate IS NULL)  PH_B
						ON TP.UserId = PH_B.UserId*/
					INNER JOIN 
						(SELECT * FROM [dbo].[OrgPlayerHitter] WITH (NOLOCK)
						WHERE
							PlayerId = TP_A.PlayerId
							AND DeletedDate IS NULL) OPH
						/*(SELECT * FROM [dbo].[SeasonHitter] WITH (NOLOCK) 
						WHERE 
							PlayerId = TP_A.PlayerId
							AND SeasonTeamId = (CASE WHEN ISNULL(@SeasonTeamId,0) <= 0 THEN SeasonTeamId ELSE @SeasonTeamId END) 
							AND DeletedDate IS NULL) SH*/
						ON TP.PlayerId = OPH.PlayerId
					FOR XML PATH('')), 1, 2, '')
		FROM 
			#Tmp_PlayerRoster TP_A			
		/*LEFT JOIN 
			(SELECT * FROM [dbo].[PlayerHitterType] WITH(NOLOCK)
							WHERE DeletedDate IS NULL) PH_A 
			ON PH_A.UserId = TP_A.UserId*/
		INNER JOIN 
			[dbo].[OrgPlayerHitter] OPH_A
			/*(SELECT * FROM [dbo].[SeasonHitter] 
			WHERE SeasonTeamId = (CASE WHEN ISNULL(@SeasonTeamId,0) <= 0 THEN SeasonTeamId ELSE @SeasonTeamId END) AND DeletedDate IS NULL) SH_A*/
			ON TP_A.PlayerId = OPH_A.PlayerId
		WHERE OPH_A.DeletedDate IS NULL
		GROUP BY TP_A.PlayerId
		) CSV
	ON T.PlayerId = CSV.PlayerId
	
	
	--- IF SEASON HITTER NOT FOUND THEN SELECT FROM PLAYER HITTER
	UPDATE 
		T
	SET 
		HitterType = (CASE WHEN CSV.HitterTypeName IS NOT NULL THEN '['+ ISNULL(CSV.HitterTypeName,'') + ']' ELSE HitterType END)
	FROM #Tmp_PlayerRoster T
	LEFT JOIN 
		(		
		SELECT 
			TP_A.UserId
			,HitterTypeName = 
			STUFF((SELECT ', ' + '{"HitterTypeId":' + '' + CAST(PH_B.HitterTypeId AS VARCHAR(4)) 
							   +',' + '"HitterTypeName":' + '"' + (SELECT HitterTypeName FROM [dbo].[HitterType] WITH (NOLOCK) 
																	WHERE HitterTypeId = PH_B.HitterTypeId)+  '"}'
					FROM 
						#Tmp_PlayerRoster TP						
					INNER JOIN 
						(SELECT * FROM [dbo].[PlayerHitterType] WITH(NOLOCK)
							WHERE UserId= TP_A.UserId
							AND DeletedDate IS NULL)  PH_B
						ON TP.UserId = PH_B.UserId
					/*LEFT JOIN 
						(SELECT * FROM [dbo].[SeasonHitter] WITH (NOLOCK) 
						WHERE PlayerId = TP_A.PlayerId
							AND SeasonTeamId = (CASE WHEN ISNULL(@SeasonTeamId,0) = 0 THEN SeasonTeamId ELSE @SeasonTeamId END) AND DeletedDate IS NULL) SH
						ON TP.PlayerId = SH.PlayerId*/
					WHERE
						TP.HitterType IS NULL
				  FOR XML PATH('')), 1, 2, '')
		FROM 
			#Tmp_PlayerRoster TP_A			
		INNER JOIN 
			(SELECT * FROM [dbo].[PlayerHitterType] WITH(NOLOCK)
							WHERE DeletedDate IS NULL) PH_A 
			ON PH_A.UserId = TP_A.UserId
		/*LEFT JOIN 
			(SELECT * FROM [dbo].[SeasonHitter] 
			WHERE SeasonTeamId = (CASE WHEN ISNULL(@SeasonTeamId,0) = 0 THEN SeasonTeamId ELSE @SeasonTeamId END) AND DeletedDate IS NULL) SH_A
			ON TP_A.PlayerId = SH_A.PlayerId*/
		WHERE 
			TP_A.HitterType IS NULL
		GROUP BY TP_A.UserId
		) CSV
	ON T.UserId = CSV.UserId
	
	UPDATE 
		#Tmp_PlayerRoster
	SET 
		PreferredPosition ='[]'
	WHERE 
		PreferredPosition IS NULL;
		
	UPDATE 
		#Tmp_PlayerRoster
	SET 
		HitterType ='[]'
	WHERE 
		HitterType IS NULL;	
	
	-- CREATING Temporary Table
	CREATE TABLE #Tmp_PlayerRoster1
	(RowNumber INT IDENTITY, UserId INT, PlayerId INT, PlayerName VARCHAR(100), SeasonTeamId INT, SeasonTeamName VARCHAR(60)
	, EligibleTeams VARCHAR(MAX),  UserStatusId INT,UserStatusLookUp VARCHAR(60)
	, UserStatus VARCHAR(60), ContractStatusId INT, ContractStatusLookUp VARCHAR(60), ContractStatus VARCHAR(60), Evaluation NUMERIC(9,4), Gender VARCHAR(1), BirthDate DATETIME
	, GraduationYear SMALLINT, PreferredPosition VARCHAR(MAX), HitterType VARCHAR(MAX), LicenseTypeId INT, LicenseType 	VARCHAR(60)
	 ,PPNStatusId INT, PPNStatus	VARCHAR(60), UserProfileImage VARCHAR(300));
	
	DECLARE @SQL NVARCHAR(MAX) = N'INSERT INTO #Tmp_PlayerRoster1
								(UserId, PlayerId, PlayerName, SeasonTeamId,SeasonTeamName, EligibleTeams, UserStatusId, UserStatusLookUp, UserStatus,ContractStatusId, ContractStatusLookUp, ContractStatus, Evaluation,Gender, BirthDate, GraduationYear, PreferredPosition, HitterType, LicenseTypeId
								, LicenseType, PPNStatusId, PPNStatus, UserProfileImage)
							SELECT UserId, PlayerId, PlayerName, SeasonTeamId,SeasonTeamName, EligibleTeams, UserStatusId, UserStatusLookUp, UserStatus,ContractStatusId, ContractStatusLookUp, ContractStatus, Evaluation ,Gender, BirthDate, GraduationYear, PreferredPosition, HitterType, LicenseTypeId
							, LicenseType, PPNStatusId, PPNStatus, UserProfileImage
							FROM #Tmp_PlayerRoster ORDER BY '+ (CASE WHEN ISNULL(@Field,'') = '' THEN 'UserId' ELSE @Field END) + ' '+
							(CASE WHEN ISNULL(@Dir,'') = '' THEN 'ASC' ELSE @Dir END) 
							
	EXECUTE sp_executeSQL      -- Dynamic T-SQL
            @SQL
	
	
	SELECT * FROM #Tmp_PlayerRoster1
	WHERE 
		(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
		AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize));

	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #Tmp_PlayerRoster1;

	IF (ISNULL(@ShowAll,0) <> 1)
	BEGIN
		SELECT
			@PageNumber AS PageNumber
			,@PageSize AS PageSize
			,@TotalRecords AS TotalRecords
			,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END
		
	DROP TABLE #Tmp_PlayerRoster;	
	DROP TABLE #Tmp_PlayerRoster1;		
	
END; 





