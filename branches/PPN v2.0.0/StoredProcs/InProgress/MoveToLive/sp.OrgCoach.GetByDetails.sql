
/* THIS PROCEDURE IS USED TO FETCH THE COACH LIST CURRENTLY TIE UP WITH THE ORGANIZATION
-- ADDITIONALY, THIS WILL INCLUDE ROLES, ASSIGNED TEAMS, LEVELS, STATUS AND SPECIALITY AS WELL
@Created By: Prashant
Created Date: 27-Feb-2015 

Test: 
EXEC [dbo].[sp.OrgCoach.GetByDetails]
	@CoachId = 0
	,@OrganizationId = 2
	,@ShowTerminatedCoaches = 0
	,@RootURL = 'http://localhost'
	,@PageNumber =1
	,@PageSize = 100
	,@ShowDeleted = 0
	,@ShowAll = 0
	,@RequestingUserId = 1517

	
@Updated By : Manoj Kumar Shrestha
Updated Date : 06-Mar-2015
Changed Remarks : OrgCoachRole Table is dropped, So coach role is not required

@Updated By : Manoj Kumar Shrestha
Updated Date : 26-Mar-2015
Changed Remarks : Speciality selection part
*/
ALTER PROCEDURE [dbo].[sp.OrgCoach.GetByDetails]
(
	@CoachUserId		INT = 0
	,@CoachId			INT = 0
	,@SportsId			INT = 0
	,@OrganizationId	INT = 0
	,@ShowTerminatedCoaches BIT = 0
	,@ShowImage			BIT  = 0
	,@PageNumber		INT = 1			-- which page number you want to show
	,@ShowDeleted		SMALLINT = 0
	,@PageSize			INT = 20		-- represents Number of records per Page
	,@ShowAll			INT = 0   -- 1 represents show all and '0' represents do not show all
	,@Field				VARCHAR(200) =''
	,@Direction			VARCHAR(200) =''
	,@RootURL VARCHAR(200) = ''
	,@RequestingUserId  INT,
	@SearchText VARCHAR(500) = ''
)
AS 

BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @TotalRecords INT = 0;
	
	 IF(@SportsId = 0 AND EXISTS(SELECT 1 FROM [dbo].[OrganizationInfo] WITH(NOLOCK) WHERE DeletedDate Is NULL AND OrganizationId = @OrganizationId))
		BEGIN
			SELECT
				@SportsId = DefaultSportsId
			FROM [dbo].[OrganizationInfo]  WITH(NOLOCK)
			WHERE OrganizationId = @OrganizationId
		END


	--CREATE TABLE #CoachDetails(RowNumber INT,CoachId INT,UserId INT, FullName VARCHAR(200), CoachTitle VARCHAR(2), PhoneNumber VARCHAR(20), UserEmail VARCHAR(300), ReportToFullName VARCHAR(200),UserProfileImage VARCHAR(MAX),CoachRole VARCHAR(MAX), PlayLevel VARCHAR(MAX), Gender VARCHAR(2), AssignedTeams VARCHAR(MAX), CoachStatus VARCHAR(40), Speciality VARCHAR(MAX),Notes VARCHAR(500))
	CREATE TABLE #CoachDetails(
	RowNumber INT,CoachId INT,UserId INT, DontSendEmail bit, UserRoleId INT, UserRoleName VARCHAR(60), FullName VARCHAR(200), 
	CoachTitleId INT, CoachTitle VARCHAR(100), PhoneNumber VARCHAR(20), UserEmail VARCHAR(300), LastLoginDate DATETIME, ReportToFullName VARCHAR(200),
	UserProfileImage VARCHAR(MAX), PlayingCategory VARCHAR(MAX), Gender VARCHAR(2), AssignedTeamCount INT, 
	AvailableId INT, CoachStatus VARCHAR(40),ContractStatusId INT, ContractStatus VARCHAR(40), Speciality VARCHAR(MAX),Notes VARCHAR(500)
	, UserStatusId INT , UserStatusName VARCHAR(60))
	
	--INSERT INTO #CoachDetails(RowNumber,CoachId,UserId, FullName,CoachTitle,CoachTitleShortName, PhoneNumber,UserEmail,ReportToFullName,UserProfileImage,Gender,CoachStatus,Notes)
	INSERT INTO #CoachDetails(RowNumber,CoachId,UserId,DontSendEmail, UserRoleId , UserRoleName, FullName, CoachTitleId, CoachTitle, 
	PhoneNumber,UserEmail, LastLoginDate, ReportToFullName,UserProfileImage,Gender,AvailableId,CoachStatus, ContractStatusId,ContractStatus, Notes
	,UserStatusId , UserStatusName )

	SELECT 
		ROW_NUMBER() OVER (ORDER BY UI.FullName, O.OrganizationName) AS RowNumber
		,OC.CoachId AS CoachId
		,OC.UserId aS UserId
		,UI.DontSendEmail AS DontSendEmail
		,ISNULL(OUR.UserRoleId,0) AS UserRoleId
		,ISNULL(UR.[DisplayName] ,'') AS UserRoleName
		,(UI.FullName) AS FullName
		,OCT.CoachTitleId AS CoachTitleId
		,ISNULL(CT.CoachTitle,'') AS CoachTitle
		,ISNULL(UP.PhoneNumber,'') AS PhoneNumber
		,UI.[UserEmail] AS UserEmail
		,UI.[LastLogin] AS LastLoginDate
		,(UI_R.FullName) AS ReportToFullName
		--, '' AS UserProfileImage
		,CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END AS UserProfileImage
		,ISNULL(UP.Gender,'') AS Gender
		,ISNULL(CAS.AvailableId,0) AS AvailableId
		,ISNULL(CAS.AvailState,'') AS CoachStatus
		,ISNULL(PLC.ContractStatusId,0) AS ContractStatusId
		,CS_A.StatusName As ContractStatus
		--,ISNULL(CS.StatusName,'') AS ContractStatus
		--,'' AS Notes
		,ISNULL(OC.CoachNote,'') AS Notes
		,ISNULL(VULS.UserStatusId,0) as UserStatusId
		,ISNULL(CS1.StatusName,'') AS UserStatusName
		
	FROM 
		[dbo].[OrganizationCoach] OC WITH(NOLOCK)
	INNER JOIN 
		[dbo].[VW_UserProfile] UI WITH(NOLOCK) ON OC.UserId = UI.UserId
	INNER JOIN 
		[dbo].[UserProfile] UP WITH(NOLOCK) ON OC.UserId = UP.UserId
	LEFT JOIN
		VWOrgUserLatestStatus VULS
		ON OC.OrganizationId = VULS.OrganizationId
		AND OC.UserId = VULS.UserId
	LEFT JOIN
		[dbo].[ContractStatus] CS1 WITH (NOLOCK)
		ON CS1.StatusId = VULS.UserStatusId
		AND CS1.DeletedDate IS NULL
	LEFT JOIN 
		[dbo].[VW_UserProfile] UI_R WITH(NOLOCK) 
		ON OC.ReportTo = UI_R.UserId
	LEFT JOIN 
		[dbo].[OrganizationInfo] O WITH(NOLOCK)	ON OC.OrganizationId = O.OrganizationId
	LEFT JOIN 
		[dbo].[AvailableState] CAS WITH(NOLOCK)	ON CAS.AvailableId = OC.AvailableId
	--LEFT JOIN
	--	[dbo].[ContractStatus] CS WITH (NOLOCK)
	--	ON CS.StatusId = OC.ContractStatusId
	LEFT JOIN	
		[dbo].[VWOrgPlayerlatestcontractStatus] PLC
		ON OC.OrganizationId = PLC.OrganizationId
		AND OC.UserId = PLC.UserId
	LEFT JOIN
		[dbo].[ContractStatus] CS_A WITH (NOLOCK)
		ON PLC.ContractStatusId = CS_A.StatusId
		AND CS_A.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[OrganizationUserRoles] OUR WITH(NOLOCK) ON (OUR.UserId = UP.UserId AND OUR.OrganizationId = O.OrganizationId)
	LEFT JOIN 
		[dbo].[UserRole] UR WITH(NOLOCK) ON UR.UserRoleId = OUR.UserRoleId
	LEFT JOIN 
		(SELECT CoachId, CoachTitleId FROM [dbo].[OrgCoachTitle]  WITH(NOLOCK)
			WHERE DeletedDate IS NULL) OCT 
		ON OCT.CoachId = OC.CoachId
	LEFT JOIN
		[dbo].[CoachTitle] CT WITH (NOLOCK) ON OCT.CoachTitleId = CT.CoachTitleId
	WHERE 
		(ISNULL(@CoachUserId,0) = 0 OR OC.UserId = @CoachUserId)
		AND (ISNULL(@CoachId,0) = 0 OR OC.CoachId = @CoachId)
		AND (ISNULL(@OrganizationId,0) = 0 OR OC.OrganizationId = @OrganizationId)
		--AND (ISNULL(@SportsId,0) = 0 OR OC.SportsId = @SportsId)
		AND LOWER(UI.FullName) LIKE '%'+ LOWER(
			CASE 
				WHEN @SearchText IS NULL 
				THEN UI.FullName
				ELSE REPLACE(@SearchText,' ','')
			END)  +'%'
		AND OC.DeletedDate IS NULL
		AND UP.DeletedDate IS NULL
		AND O.DeletedDate IS NULL
		AND CAS.DeletedDate IS NULL
		AND OUR.DeletedDate IS NULL
		AND UR.DeletedDate Is NULL
		
	-- If @ShowTerminatedCoaches is False, then remove terminated coaches from the result
	IF ISNULL(@ShowTerminatedCoaches,0) = 0
	BEGIN
		DELETE FROM #CoachDetails WHERE UserStatusName = 'Terminated'
	END
	

	UPDATE 
		CD
	SET 
		CD.Speciality = '['+ISNULL(CSV.SpecialityCSV,'') + ']'
	FROM #CoachDetails CD
	LEFT JOIN 
		(
		
		SELECT 
			CWS_A.CoachId
			,SpecialityCSV= 
			STUFF((SELECT ', ' + '{"Speciality":' + '"' + S_B.[Speciality]+'",' + '"SpecialityId":' + '' + CAST(S_B.[SpecialityId] AS VARCHAR(4))+ ' }'
				   FROM 
						[dbo].[CoachSpeciality] S_B WITH(NOLOCK)
					INNER JOIN 
						[dbo].[CoachWiseSpeciality] CWS_B WITH(NOLOCK) ON CWS_B.SpecialityId = S_B.SpecialityId
					WHERE CWS_B.CoachId= CWS_A.CoachId
					AND S_B.DeletedDate IS NULL
					AND CWS_B.DeletedDate IS NULL
				  FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'), 1, 2, '')
		FROM 
			[dbo].[CoachSpeciality] S_A WITH(NOLOCK)
		INNER JOIN 
			[dbo].[CoachWiseSpeciality] CWS_A WITH(NOLOCK) ON CWS_A.SpecialityId = S_A.SpecialityId
		WHERE 
			CWS_A.DeletedDate Is NULL
			AND S_A.DeletedDate IS NULL
			AND CWS_A.DeletedDate IS NULL
		GROUP BY CWS_A.CoachId
		) CSV
	ON CD.CoachId = CSV.CoachId


	/*
	-- Update Coach Title JSON
	UPDATE 
		CD
	SET 
		CD.CoachTitle = '['+ISNULL(CSV.TitleCSV,'') + ']'
	FROM #CoachDetails CD
	LEFT JOIN 
		(
		
		SELECT 
			CWS_A.CoachId
			,TitleCSV= 
			STUFF((SELECT ', ' + '{"Title":' + '"' + S_B.[CoachTitle]+'",' + '"CoachTitleId":' + '' + CAST(S_B.[CoachTitleId] AS VARCHAR(4))+ ' }'
				   FROM 
						[dbo].[CoachTitle] S_B WITH(NOLOCK)
					INNER JOIN 
						[dbo].[OrgCoachTitle] CWS_B WITH(NOLOCK) ON CWS_B.CoachTitleId = S_B.CoachTitleId
					WHERE CWS_B.CoachId= CWS_A.CoachId
					AND S_B.DeletedDate IS NULL
					AND CWS_B.DeletedDate IS NULL
				  FOR XML PATH('')), 1, 2, '')
		FROM 
			[dbo].[CoachTitle] S_A WITH(NOLOCK)
		INNER JOIN 
			[dbo].[OrgCoachTitle] CWS_A WITH(NOLOCK) ON CWS_A.CoachTitleId = S_A.CoachTitleId
		WHERE 
			CWS_A.DeletedDate Is NULL
			AND S_A.DeletedDate IS NULL
		GROUP BY CWS_A.CoachId
		) CSV
	ON CD.CoachId = CSV.CoachId
	*/


		-- Update Coach Assigned Team JSON 

	UPDATE 
		CD
	SET 
			CD.AssignedTeamCount = ISNULL(JSON.AssignedTeamCount,0)
	FROM #CoachDetails CD
	LEFT JOIN 
		(
		
		SELECT 	STC_A.CoachId
			,COUNT(STC_A.CoachId) AS AssignedTeamCount
		FROM 
			[dbo].[SeasonTeamCoach] STC_A WITH(NOLOCK)
		WHERE +
			STC_A.DeletedDate Is NULL
		GROUP BY STC_A.CoachId
		) JSON
	ON CD.CoachId = JSON.CoachId

	-- Update Coach Play Level
	-- Use table CoachForPlayLevel

	UPDATE 
		CD
	SET 
		CD.PlayingCategory = '['+ ISNULL(JSON.CoachPlayingCategoryJSON,'')+ ']'
	FROM #CoachDetails CD
	LEFT JOIN 
		(
			SELECT 
			CPC_A.CoachId
			,CoachPlayingCategoryJSON= 
			STUFF((SELECT ', ' 
								+ '{"CoachPlayingCategoryId":' + '' + CAST( ISNULL(CPC_B.[CoachPlayId],0) AS VARCHAR(4)) +',' 
								+ '"PlayingCategoryId":' + '' + CAST(ISNULL(PC_B.[PlayingCategoryId],0) AS VARCHAR(5))+', ' 
								+ '"PlayingCategoryName":' + '"' + ISNULL(PC_B.PlayingCategoryName,'') + '" }'
				   FROM 
						[dbo].[CoachForPlayCategory] CPC_B WITH(NOLOCK)
					INNER JOIN 
						[dbo].[PlayingCategory] PC_B WITH(NOLOCK) ON PC_B.[PlayingCategoryId] = CPC_B.[PlayingCategoryId]
					WHERE 
						CPC_B.CoachId = CPC_A.CoachId
						AND CPC_B.DeletedDate Is NULL
						AND PC_B.DeletedDate IS NULL
				  FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'), 1, 2, '')
		FROM 
			[dbo].[CoachForPlayCategory] CPC_A WITH(NOLOCK)
		WHERE 
			CPC_A.DeletedDate Is NULL
		GROUP BY CPC_A.CoachId
		) JSON
	ON CD.CoachId = JSON.CoachId
	
	-- Update Coach Roles
	-- Use table CoachForPlayLevel

	/*UPDATE 
		CD
	SET 
		CD.CoachRole = '['+ ISNULL(JSON.CoachRoleJSON,'') + ']'
	FROM #CoachDetails CD
	LEFT JOIN 
		(
		
		SELECT 
			OCR_A.CoachId
			,CoachRoleJSON= 
			STUFF((SELECT ', ' 
								+ '{"OrgCoachRole":' + '"' + CAST( ISNULL(OCR_B.OrgCoachRole,0) AS VARCHAR(4)) +'",' 
								+ '"CoachRoleId":' + '"' + CAST(ISNULL(CR_B.CoachRoleId,0) AS VARCHAR(5))+'", ' 
								+ '"RoleName":' + '"' + ISNULL(CR_B.RoleName,'') + '" }'
				   FROM 
						[dbo].[OrgCoachRole] OCR_B WITH(NOLOCK)
					INNER JOIN 
						[dbo].[CoachRole] CR_B WITH(NOLOCK) ON CR_B.CoachRoleId = OCR_B.CoachRoleId
					WHERE 
						OCR_B.CoachId = OCR_A.CoachId
						AND OCR_B.DeletedDate Is NULL
						AND CR_B.DeletedDate IS NULL
				  FOR XML PATH('')), 1, 2, '')
		FROM 
			[dbo].[OrgCoachRole] OCR_A WITH(NOLOCK)
		WHERE 
			OCR_A.DeletedDate Is NULL
		GROUP BY OCR_A.CoachId
		) JSON
	ON CD.CoachId = JSON.CoachId*/

	-- SELECTING TOTAL RECORD COUNT

	SELECT @TotalRecords = count(1) FROM #CoachDetails;
	
	IF(@ShowImage = 1)
		BEGIN
			UPDATE CD
			SET CD.UserProfileImage = ISNULL(UP.UserProfileImage,'')
			FROM 
				#CoachDetails CD
			LEFT JOIN 
				 [dbo].[UserProfile] UP ON UP.[UserId] = CD.UserId
		
		END
		
	-- ADDED FOR SORTING PURPOSE ONLY ======
	SELECT * INTO #CoachDetails1 FROM #CoachDetails WHERE 1 = 0;
	
	
	
	ALTER TABLE #CoachDetails1 ADD RowNumber1 INT IDENTITY;	
	
	DECLARE @SQL NVARCHAR(MAX) = N'INSERT INTO #CoachDetails1
									SELECT * FROM #CoachDetails ORDER BY  '
									+ (CASE WHEN ISNULL(@Field,'') = '' THEN 'RowNumber' ELSE @Field END) + ' '+
									(CASE WHEN ISNULL(@Direction,'') = '' THEN 'ASC' ELSE @Direction END) 
									
	EXECUTE sp_executeSQL      -- Dynamic T-SQL
            @SQL	
	-- ADDED FOR SORTING PURPOSE ONLY ====== END


	--PAGINATION AS PER GIVEN PARAMETER
	SELECT * FROM #CoachDetails1
	WHERE (@ShowAll= 1 OR (RowNumber1 > ((@PageNumber - 1) * @PageSize))) 
		AND (@ShowAll = 1 OR ( RowNumber1 <= (@PageNumber * @PageSize)))
		ORDER BY RowNumber1;
	
	
		
	SELECT @PageNumber PageNumber, @PageSize PageSize, @TotalRecords TotalRecords, 
		CAST(CEILING(CAST(@TotalRecords AS REAL)/@PageSize) AS INT) AS TotalPages;
	
	
	DROP TABLE  #CoachDetails;
	
	DROP TABLE #CoachDetails1;
		
END;




