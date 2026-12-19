/*THIS PROCEDURE IS USED TO GET THE USER PUBLIC PROFILE
@Created By: Manoj Kumar Shrestha
Created Date: 20-May-20015
Test: 
	EXEC [dbo].[sp.PlayerPublicProfile.get] 
		@UserId = 374
		,@OrganizationId=2
		,@SportId=1
		,@RequestingUserId = 3
		,@RootURL = 'http://localhost'


*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.PlayerPublicProfile.get]
(
	@UserId 	INT
	,@OrganizationId INT=0
	,@SportId INT =1
	,@RequestingUserId INT = NULL
	,@RootURL	VARCHAR(200) = ''
)
AS

BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	-- getting myteam from the '[sp.MyTeams.Get]' procedure
	CREATE TABLE #TmpMyTeams
		(
			Id INT,
			SeasonTeamId INT,
			SeasonTeamName VARCHAR(800),
			RosterPhoto VARCHAR(300),
			SportsId INT,
			SportsName VARCHAR(50),
			Gender VARCHAR(20)
		)
		
	Insert into #TmpMyTeams		
	EXEC [dbo].[sp.MyTeams.Get] @OrganizationId = @OrganizationId, @UserId = @UserId ;
		
		
	--- User has role Organization Admin or Orgnazation regional coach
	IF EXISTS (SELECT 1 FROM [dbo].[OrganizationUserRoles] WITH (NOLOCK)
				WHERE OrganizationId = @OrganizationId
				AND UserId = @RequestingUserId
				AND UserRoleId IN (SELECT UserRoleId FROM [dbo].[UserRole] WITH (NOLOCK)
									WHERE CategoryType = 'ORGANIZATION'
									AND ShortName IN ('OA','RC')
									AND DeletedDate IS NULL)
				AND DeletedDate IS NULL)
	BEGIN
		SELECT ISNULL(UI.UserName,'') AS UserName, ISNULL(UI.FirstName,'') AS FirstName, ISNULL(UI.LastName,'') AS LastName
			,CAST(1 AS BIT) AS IsAdmin
			, ISNULL(UI.UserEmail,'') AS UserEmail
			,ISNULL(Up.ParentEmail1,'') AS ParentEmail1
			,ISNULL(Up.ParentEmail2,'') AS ParentEmail2
			,ISNULL(UP.PhoneNumber,'') AS PhoneNumber
			,ISNULL(UP.DailyCalorie,0) AS DailyCalorieTarget
			,ISNULL(UP.SportsId,0) AS SportsId
			,ISNULL(UP.EthnicityId,0) AS EthnicityId
			, UI.EditionCategoryId, ISNULL(EC.EditionCategoryName,'') AS UserType
			,UP.Gender, ISNULL(CONVERT(VARCHAR(12),UP.BirthDate,101),'') /*+ ' (' + CAST((datediff(day,UP.BirthDate,CONVERT(date, getdate()))/365) AS VARCHAR) +' yrs)')*/ AS BirthDate
			, UP.AvailableId, ISNULL(A.AvailState,'') AS AvailState, UP.Height, UP.Weight, UP.WeightUnitId
			,UP.Height / 12 AS HeightFeet
			,UP.Height % 12 AS HeightInch
			, ISNULL(M.UnitName,'') AS WeightUnitName, ISNULL(M.ShortName,'') AS WeightUnitShortName
			, (CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage
			, (SELECT MAX(GraduationYear) FROM [dbo].[AcademicInfo] WITH (NOLOCK) WHERE UserId = @UserId and DeletedDate IS NULL) AS GraduationYear
			, (SELECT MAX(Biography) FROM [dbo].PlayerDraft WITH (NOLOCK) WHERE UserId = @UserId and DeletedDate IS NULL) AS Biography
			,([dbo].[Fn.UserAge] (@UserId,null)) AS Age
			, ISNULL(AD1.Address1,'') AS Address1, ISNULL(AD1.Address2,'') AS Address2, ISNULL(AD1.City,'') AS City, AD1.ZipCode, AD1.StateId
			, ISNULL(S.StateName,'') AS StateName
			, AD1.CountryId, ISNULL(C.CountryName,'') AS CountryName
			, (CASE WHEN UP.[ProfileVideoPath] IS NOT NULL AND UP.[ProfileVideoPath] <> '' THEN CAST(1 AS BIT) ELSE CAST(0 AS BIT) END) AS HasProfileVideoPath
			 ,'[' + ISNULL(SUBSTRING ((select ',' + '{"Name":"'+sdp.dominantplacename+'","Value":"'+ pds.dominantType +'"}'  
		  from
		PlayerDominantSide pds
	   inner join
		SportsDominantPlace sdp
		on sdp.dominantplaceId = pds.DominantPlaceId
		where pds.UserId = @UserId
		AND pds.DeletedDate IS NULL
		AND sdp.DeletedDate IS NULL
		
		FOR XML PATH ('') 
		),2,20000),'') + ']' AS  DominantPlaceList
		INTO #Tmp_UserPublicProfile
		FROM 
			[dbo].[UserInfo] UI WITH (NOLOCK)
		INNER JOIN
			[dbo].[UserProfile] UP WITH (NOLOCK)
			ON UI.UserId = UP. UserId
		LEFT JOIN
			[dbo].[MeasurementUnit] M WITH (NOLOCK)
			ON UP.WeightUnitId = M.MeasurementId
		LEFT JOIN
			[dbo].[EditionCategory] EC WITH (NOLOCK)
			ON UI.EditionCategoryId = EC.EditionCategoryId
		LEFT JOIN
			[dbo].[AvailableState] A WITH (NOLOCK)
			ON UP.AvailableId = A.AvailableId
		LEFT JOIN
			(SELECT TOP 1 AddressId, UserId, Address1, Address2, City, StateId, CountryId, ZipCode FROM [dbo].[Address] WITH (NOLOCK)
				WHERE UserId = @UserId and DeletedDate is null) AD1
			ON UI.UserId = AD1.UserId
		LEFT JOIN
			[dbo].[Country] C WITH (NOLOCK)
			ON AD1.CountryId = C.CountryId
		LEFT JOIN
			[dbo].[StateProvince] S WITH (NOLOCK)
			ON AD1.StateId = S.StateId
		WHERE 
			UI.UserId = @UserId;
			
				
		SELECT T.*, ISNULL(STUFF((SELECT ','+ SeasonTeamName
						FROM #TmpMyTeams
						FOR XML PATH('')),1,1,''),'') AS SeasonTeamNames FROM #Tmp_UserPublicProfile T;	
		
		DROP TABLE #Tmp_UserPublicProfile
	END;
	ELSE
	BEGIN
		SELECT ISNULL(UI.UserName,'') AS UserName, ISNULL(UI.FirstName,'') AS FirstName, ISNULL(UI.LastName,'') AS LastName
			, CAST(0 AS BIT) AS IsAdmin
			, CASE WHEN @RequestingUserId = @UserId THEN UI.UserEmail ELSE '' END AS UserEmail
			, CASE WHEN @RequestingUserId = @UserId THEN ISNULL(UP.ParentEmail1,'') ELSE '' END AS ParentEmail1
			, CASE WHEN @RequestingUserId = @UserId THEN ISNULL(UP.ParentEmail2,'') ELSE '' END AS ParentEmail2
			, CASE WHEN @RequestingUserId = @UserId THEN ISNULL(UP.PhoneNumber,'') ELSE '' END AS PhoneNumber
			,ISNULL(UP.DailyCalorie,0) AS DailyCalorieTarget
			,ISNULL(UP.SportsId,0) AS SportsId
			,ISNULL(UP.EthnicityId,0) AS EthnicityId
			, UI.EditionCategoryId, ISNULL(EC.EditionCategoryName,'') AS UserType
			,UP.Gender, ISNULL(CONVERT(VARCHAR(12),UP.BirthDate,101),'') /*+ ' (' + CAST((datediff(day,UP.BirthDate,CONVERT(date, getdate()))/365) AS VARCHAR) +' yrs)')*/ AS BirthDate
			, UP.AvailableId, ISNULL(A.AvailState,'') AS AvailState, UP.Height, UP.Weight, UP.WeightUnitId
			,UP.Height / 12 AS HeightFeet
			,UP.Height % 12 AS HeightInch
			, ISNULL(M.UnitName,'') AS WeightUnitName, ISNULL(M.ShortName,'') AS WeightUnitShortName
			, (CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage
			, (SELECT MAX(GraduationYear) FROM [dbo].[AcademicInfo] WITH (NOLOCK) WHERE UserId = @UserId and DeletedDate IS NULL) AS GraduationYear
			, (SELECT MAX(Biography) FROM [dbo].PlayerDraft WITH (NOLOCK) WHERE UserId = @UserId and DeletedDate IS NULL) AS Biography
			,([dbo].[Fn.UserAge] (@UserId,null)) AS Age
			, ISNULL(AD1.Address1,'') AS Address1, ISNULL(AD1.Address2,'') AS Address2, ISNULL(AD1.City,'') AS City, AD1.ZipCode, AD1.StateId
			, ISNULL(S.StateName,'') AS StateName
			, AD1.CountryId, ISNULL(C.CountryName,'') AS CountryName
			, (CASE WHEN UP.[ProfileVideoPath] IS NOT NULL AND UP.[ProfileVideoPath] <> '' THEN CAST(1 AS BIT) ELSE CAST(0 AS BIT) END) AS HasProfileVideoPath
			 ,'[' + ISNULL(SUBSTRING ((select ',' + '{"Name":"'+sdp.dominantplacename+'","Value":"'+ pds.dominantType +'"}'  
		  from
		PlayerDominantSide pds
	   inner join
		SportsDominantPlace sdp
		on sdp.dominantplaceId = pds.DominantPlaceId
		where pds.UserId = @UserId
		AND pds.DeletedDate IS NULL
		AND sdp.DeletedDate IS NULL		
		FOR XML PATH ('') 
		),2,20000),'') + ']' AS  DominantPlaceList
		INTO #Tmp_UserPublicProfile1
		FROM 
			[dbo].[UserInfo] UI WITH (NOLOCK)
		INNER JOIN
			[dbo].[UserProfile] UP WITH (NOLOCK)
			ON UI.UserId = UP. UserId
		LEFT JOIN
			[dbo].[MeasurementUnit] M WITH (NOLOCK)
			ON UP.WeightUnitId = M.MeasurementId
		LEFT JOIN
			[dbo].[EditionCategory] EC WITH (NOLOCK)
			ON UI.EditionCategoryId = EC.EditionCategoryId
		LEFT JOIN
			[dbo].[AvailableState] A WITH (NOLOCK)
			ON UP.AvailableId = A.AvailableId
		LEFT JOIN
			(SELECT TOP 1 AddressId, UserId, Address1, Address2, City, StateId, CountryId, ZipCode FROM [dbo].[Address] WITH (NOLOCK)
				WHERE UserId = @UserId and DeletedDate is null) AD1
			ON UI.UserId = AD1.UserId
		LEFT JOIN
			[dbo].[Country] C WITH (NOLOCK)
			ON AD1.CountryId = C.CountryId
		LEFT JOIN
			[dbo].[StateProvince] S WITH (NOLOCK)
			ON AD1.StateId = S.StateId
		WHERE 
			UI.UserId = @UserId;
		
			
	 
		SELECT T.*, ISNULL(STUFF((SELECT ','+ SeasonTeamName
					FROM #TmpMyTeams
					FOR XML PATH('')),1,1,''),'') AS SeasonTeamNames FROM #Tmp_UserPublicProfile1 T;	

		DROP TABLE #Tmp_UserPublicProfile1
	END;
	
	DROP TABLE  #TmpMyTeams;
		
	--SELECT * FROM #Tmp_UserPublicProfile;	

END;
