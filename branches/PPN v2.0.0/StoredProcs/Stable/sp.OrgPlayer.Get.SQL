

/* THIS PROCEDURE IS USED FOR Organization PLAYER TRACKER
@Created By: Manoj Kumar Shrestha
Created Date: 01-Feb-2016 

Test: 

Exec  [dbo].[sp.OrgPlayer.Get]
	@OrgId	= 2
	,@PlayerId = 0
	,@RootURL = 'http://localhost'
	,@RequestingUserId = NULL
	,@PageNumber = 1
	,@PageSize = 1
	,@ShowDeleted = 0
	,@ShowAll = 1

*/
/*	
@Updated By : 
Updated Date : 
Changed Remarks : 
*/


ALTER PROCEDURE [dbo].[sp.OrgPlayer.Get]
(
	@OrgId		INT = 0
	,@PlayerId			INT =NULL
	,@PlayerName		VARCHAR(100) = NULL
	,@RootURL VARCHAR(200) = ''
	,@RequestingUserId	INT = NULL
	,@PageNumber		INT = 1
	,@ShowDeleted		SMALLINT = 0
	,@PageSize			INT = 20
	,@ShowAll			INT = 1
	,@Field				VARCHAR(50) = NULL
	,@Dir				VARCHAR(6) = NULL
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @OrganizationId INT,  @SportsId INT;
	DECLARE @TotalRecords INT = 0;
	
	IF ISNULL(@OrgId,0) = 0 
	BEGIN
		RETURN;
	END;
		
	IF ISNULL(@OrgId,0) <> 0 
	BEGIN
		SET @OrganizationId = @OrgId;
		SELECT @SportsId = DefaultSportsId FROM [dbo].[OrganizationInfo]
			WHERE OrganizationId = @OrgId
			AND DeletedDate IS NULL;
	END;
		
	
	
	
	-- CREATING Temporary Table
	CREATE TABLE #Tmp_OrgPlayerInfo
	(RowNumber INT IDENTITY, UserId INT, PlayerId INT, PlayerName VARCHAR(100)	, UserStatusId INT,UserStatusLookUp VARCHAR(60)
	, UserStatus VARCHAR(60), ContractStatusId INT, ContractStatusLookUp VARCHAR(60), ContractStatus VARCHAR(60)
	, Evaluation NUMERIC(9,4) , Gender VARCHAR(1), BirthDate DATETIME
	, GraduationYear SMALLINT, PreferredPosition VARCHAR(MAX), HitterType VARCHAR(MAX), LicenseTypeId INT, LicenseType 	VARCHAR(60)
	, PPNStatusId INT, PPNStatus	VARCHAR(60), UserProfileImage VARCHAR(300));

	
	
	--Inserting Basic Info in Temp Table
	INSERT INTO #Tmp_OrgPlayerInfo
		(UserId, PlayerId, PlayerName,  UserStatusId, UserStatusLookUp, UserStatus,ContractStatusId, ContractStatusLookUp, ContractStatus, Evaluation, Gender, BirthDate
		,GraduationYear, LicenseTypeId, LicenseType
		,PPNStatusId, PPNStatus, UserProfileImage)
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
		,UP.HighSchoolGraduation AS GraduationYear 
		,PPN.EditionId AS LicenseTypeId
		,PPN.EditionType As LicenseType
		,M.MemberStatusId AS PPNStatusId
		,M.StatusName	AS PPNStatus
		,(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage
	FROM 
		[dbo].[OrgPlayer] P	WITH (NOLOCK)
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
		P.OrganizationId = CASE WHEN ISNULL(@OrgId,0) = 0 THEN P.[OrganizationId] ELSE @OrgId END
		AND P.PlayerId = CASE WHEN ISNULL(@PlayerId,0) = 0 THEN P.[PlayerId] ELSE @PlayerId END
		AND LOWER(ISNULL((UI.FirstName+ UI.LastName),UI.FirstName)) 
			LIKE '%'+ LOWER(CASE WHEN @PlayerName IS NULL THEN ISNULL((UI.FirstName+ UI.LastName),UI.FirstName) ELSE REPLACE(@PlayerName,' ','')END)  +'%'
		AND P.DeletedDate IS NULL
		AND UI.DeletedDate IS NULL
									
			
			
		
		
		
	-- UPDATING PREFERRED POSITION		
	UPDATE 
		T
	SET 
		PreferredPosition = (CASE WHEN CSV.PositionName IS NOT NULL THEN  '['+ CSV.PositionName + ']' ELSE NULL END)
	FROM #Tmp_OrgPlayerInfo T
	LEFT JOIN 
		(		
		SELECT 
			TP_A.PlayerId
			,PositionName = 
			STUFF((SELECT ', ' + '{"PositionId":' + '"' + CAST(OPP.PositionId AS VARCHAR(10)) 
							   +'",' + '"PositionName":' + '"' + P.PositionName 
								+'",' + '"ShortName":' + '"' + P.ShortName +  '"}'
					FROM 
						#Tmp_OrgPlayerInfo TP	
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
			#Tmp_OrgPlayerInfo TP_A			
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
	FROM #Tmp_OrgPlayerInfo T
	LEFT JOIN 
		(		
		SELECT 
			TP_A.UserId
			,PositionName = 
			STUFF((SELECT ', ' + '{"PositionId":' + '"' + CAST(PP_B.PositionId AS VARCHAR(4)) 
							   +'",' + '"PositionName":' + '"' + (SELECT PositionName FROM [dbo].[Position] WITH (NOLOCK) 
																	WHERE PositionId = PP_B.PositionId)
								+'",' + '"ShortName":' + '"' + (SELECT ShortName FROM [dbo].[Position] WITH (NOLOCK) 
																	WHERE PositionId = PP_B.PositionId) +  '"}'
					FROM 
						#Tmp_OrgPlayerInfo TP						
					INNER JOIN 
						(SELECT * FROM [dbo].[PlayerPosition] WITH(NOLOCK)
							WHERE UserId= TP_A.UserId
							AND SportsId = @SportsId
							AND DeletedDate IS NULL)  PP_B
						ON TP.UserId = PP_B.UserId
					WHERE 
						TP.PreferredPosition IS NULL					
				  FOR XML PATH('')), 1, 2, '')
		FROM 
			#Tmp_OrgPlayerInfo TP_A			
		INNER JOIN 
			(SELECT * FROM [dbo].[PlayerPosition] WITH(NOLOCK)
							WHERE SportsId = @SportsId
							AND DeletedDate IS NULL) PP_A 
			ON PP_A.UserId = TP_A.UserId
		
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
	FROM #Tmp_OrgPlayerInfo T
	LEFT JOIN 
		(		
		SELECT 
			TP_A.PlayerId
			,HitterTypeName = 
			STUFF((SELECT ', ' + '{"HitterTypeId":' + '"' + CAST(OPH.HitterTypeId AS VARCHAR(4)) 
							   +'",' + '"HitterTypeName":' + '"' + (SELECT HitterTypeName FROM [dbo].[HitterType] WITH (NOLOCK) 
																	WHERE HitterTypeId = OPH.HitterTypeId)+  '"}'
					FROM 
						#Tmp_OrgPlayerInfo TP						
					
					INNER JOIN 
						(SELECT * FROM [dbo].[OrgPlayerHitter] WITH (NOLOCK)
						WHERE
							PlayerId = TP_A.PlayerId
							AND DeletedDate IS NULL) OPH
						
						ON TP.PlayerId = OPH.PlayerId
					FOR XML PATH('')), 1, 2, '')
		FROM 
			#Tmp_OrgPlayerInfo TP_A			
		
		INNER JOIN 
			[dbo].[OrgPlayerHitter] OPH_A
			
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
	FROM #Tmp_OrgPlayerInfo T
	LEFT JOIN 
		(		
		SELECT 
			TP_A.UserId
			,HitterTypeName = 
			STUFF((SELECT ', ' + '{"HitterTypeId":' + '"' + CAST(PH_B.HitterTypeId AS VARCHAR(4)) 
							   +'",' + '"HitterTypeName":' + '"' + (SELECT HitterTypeName FROM [dbo].[HitterType] WITH (NOLOCK) 
																	WHERE HitterTypeId = PH_B.HitterTypeId)+  '"}'
					FROM 
						#Tmp_OrgPlayerInfo TP						
					INNER JOIN 
						(SELECT * FROM [dbo].[PlayerHitterType] WITH(NOLOCK)
							WHERE UserId= TP_A.UserId
							AND DeletedDate IS NULL)  PH_B
						ON TP.UserId = PH_B.UserId
					
					WHERE
						TP.HitterType IS NULL
				  FOR XML PATH('')), 1, 2, '')
		FROM 
			#Tmp_OrgPlayerInfo TP_A			
		INNER JOIN 
			(SELECT * FROM [dbo].[PlayerHitterType] WITH(NOLOCK)
							WHERE DeletedDate IS NULL) PH_A 
			ON PH_A.UserId = TP_A.UserId
		
		WHERE 
			TP_A.HitterType IS NULL
		GROUP BY TP_A.UserId
		) CSV
	ON T.UserId = CSV.UserId
	
	UPDATE 
		#Tmp_OrgPlayerInfo
	SET 
		PreferredPosition ='[]'
	WHERE 
		PreferredPosition IS NULL;
		
	UPDATE 
		#Tmp_OrgPlayerInfo
	SET 
		HitterType ='[]'
	WHERE 
		HitterType IS NULL;	
	
	-- CREATING Temporary Table
	CREATE TABLE #Tmp_OrgPlayerInfo1
	(RowNumber INT IDENTITY, UserId INT, PlayerId INT, PlayerName VARCHAR(100), UserStatusId INT,UserStatusLookUp VARCHAR(60)
	, UserStatus VARCHAR(60), ContractStatusId INT, ContractStatusLookUp VARCHAR(60), ContractStatus VARCHAR(60), Evaluation NUMERIC(9,4), Gender VARCHAR(1), BirthDate DATETIME
	, GraduationYear SMALLINT, PreferredPosition VARCHAR(MAX), HitterType VARCHAR(MAX), LicenseTypeId INT, LicenseType 	VARCHAR(60)
	 ,PPNStatusId INT, PPNStatus	VARCHAR(60), UserProfileImage VARCHAR(300));
	
	DECLARE @SQL NVARCHAR(MAX) = N'INSERT INTO #Tmp_OrgPlayerInfo1
								(UserId, PlayerId, PlayerName, UserStatusId, UserStatusLookUp, UserStatus,ContractStatusId, ContractStatusLookUp, ContractStatus, Evaluation,Gender, BirthDate, GraduationYear, PreferredPosition, HitterType, LicenseTypeId
								, LicenseType, PPNStatusId, PPNStatus, UserProfileImage)
							SELECT UserId, PlayerId, PlayerName, UserStatusId, UserStatusLookUp, UserStatus,ContractStatusId, ContractStatusLookUp, ContractStatus, Evaluation ,Gender, BirthDate, GraduationYear, PreferredPosition, HitterType, LicenseTypeId
							, LicenseType, PPNStatusId, PPNStatus, UserProfileImage
							FROM #Tmp_OrgPlayerInfo ORDER BY '+ (CASE WHEN ISNULL(@Field,'') = '' THEN 'UserId' ELSE @Field END) + ' '+
							(CASE WHEN ISNULL(@Dir,'') = '' THEN 'ASC' ELSE @Dir END) 
							
	EXECUTE sp_executeSQL      -- Dynamic T-SQL
            @SQL
	
	
	SELECT * FROM #Tmp_OrgPlayerInfo1
	WHERE 
		(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
		AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize));

	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #Tmp_OrgPlayerInfo1;

	IF (ISNULL(@ShowAll,0) <> 1)
	BEGIN
		SELECT
			@PageNumber AS PageNumber
			,@PageSize AS PageSize
			,@TotalRecords AS TotalRecords
			,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END
		
	DROP TABLE #Tmp_OrgPlayerInfo;	
	DROP TABLE #Tmp_OrgPlayerInfo1;		
	
END; 





