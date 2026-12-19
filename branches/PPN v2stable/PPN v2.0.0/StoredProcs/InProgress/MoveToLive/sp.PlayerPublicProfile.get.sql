
/*THIS PROCEDURE IS USED TO GET THE USER PUBLIC PROFILE
@Created By: Manoj Kumar Shrestha
Created Date: 20-May-20015
Test: 
	EXEC [dbo].[sp.PlayerPublicProfile.get] 
		@UserId = 335
		,@OrganizationId=0
		,@SportId=1
		,@RequestingUserId = 335
		,@RootURL = 'http://localhost'

	EXEC [dbo].[sp.MyTeams.Get] @OrganizationId = 0, @UserId = 335, @SportsId = 1 ;
	
Address Type : 1 -- Mailing, 2 -- Billing, 3 -- Shipping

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
	
	DECLARE @jerseyNumber VARCHAR(5) = NULL, @IsParent BIT = 0, @IsAdmin BIT = 0
	DECLARE @CurDate DATETIME = GETUTCDATE(), @OrgProfilePhoto VARCHAR(1000), @OrgName VARCHAR(200);
	
	SET @RootURL = (SELECT Value from ServerSetting WHERE Name = 'RootUrl');

	IF ISNULL(@SportId,0) = 0
	 SET @SportId = 1
	 
	IF ISNULL(@OrganizationId,0) <> 0
	BEGIN
		SET @SportId = (SELECT DefaultSportsId FROM [dbo].[OrganizationInfo] WITH (NOLOCK)
							WHERE OrganizationId = @OrganizationId
							AND DeletedDate IS NULL)

		SELECT @jerseyNumber = JerseyNumber from  VWPlayerJersey V
			JOIN OrgPlayer OP ON V.PlayerId = OP.PlayerId
			WHERE OP.UserId = @UserId AND OrganizationId = @OrganizationId
			


	END;
	ELSE
	BEGIN
	--select 'manoj1',@UserId,@SportId
		SELECT @jerseyNumber = PreferredJerseyNumber FROM PlayerDraft WHERE UserId = @UserId AND SportsId = @SportId AND DeletedDate IS NULL
	END
	
	-- check requesting user is parent of player or not
	IF EXISTS (SELECT 1
						FROM
						ParentPlayerMap
					WHERE
						PlayerUserId = @UserId
						AND ParentUserId = @RequestingUserId)
	BEGIN
		SET @IsParent = CAST(1 AS BIT);
	END;

	-- CHECK requesting User is Admin or not
	IF ([dbo].[Fn.IsOrgExecutive] (@RequestingUserId,@OrganizationId)) = 1 OR 
		([dbo].[Fn.AdminUserRole.check] (@RequestingUserId,@OrganizationId,'NAME')) = 'Org_Admin' 
	BEGIN
		SET @IsAdmin = CAST(1 AS BIT);
	END;
	
	
	SELECT @OrgProfilePhoto = ProfilePhoto, @OrgName = OrganizationName 
	FROM 
		[dbo].[OrganizationInfo] WITH (NOLOCK) 
	WHERE 
		OrganizationId = @OrganizationId 
	

	-- getting myteam from the '[sp.MyTeams.Get]' procedure
	CREATE TABLE #TmpMyTeams
		(
			Id INT,
			SeasonTeamId INT,
			SeasonTeamName VARCHAR(800),
			TotalPlayers	INT,
			RosterPhoto VARCHAR(300),
			SportsId INT,
			SportsName VARCHAR(50),
			Gender VARCHAR(20),
			OrganizationId	INT
			,OrganizationName VARCHAR(300)
			, SeasonName VARCHAR(300)
			, HasOrganizationLicense BIT
			, IsLicenseActive BIT
			, LicenseExpireDate DATETIME
			, PlayerRank INT
			, RoleName VARCHAR(40)
			, OrganizationStatus BIT
			,RosterStatus VARCHAR(2)
			,GameRosterId BIGINT, Rostername VARCHAR(200),TeamScore INT, OpponentTeamName VARCHAR(200)
			,OpponentScore INT, IsHomeGame BIT, GameTimeZone VARCHAR(100), GameDateEventTimeZone DATETIME,GameDateUTC DATETIME
		)
		
	Insert into #TmpMyTeams	(Id, SeasonTeamId, SeasonTeamName,TotalPlayers, RosterPhoto, SportsId, SportsName, Gender, OrganizationId
	,OrganizationName, SeasonName,HasOrganizationLicense
			,IsLicenseActive, LicenseExpireDate,PlayerRank, RoleName,OrganizationStatus, RosterStatus
		, GameRosterId,Rostername
		,TeamScore, OpponentTeamName,OpponentScore, IsHomeGame, GameTimeZone, GameDateEventTimeZone, GameDateUTC)
	EXEC [dbo].[sp.MyTeams.Get] @OrganizationId = @OrganizationId, @UserId = @UserId, @SportsId = @SportId ;
	
			
		
	--- User has role Organization Admin or Orgnazation regional coach
	-- Checked Organization admin in parent organization also
	-- Requesting User Is Parent of Player
	IF @IsAdmin = 1
		OR @IsParent = 1
	BEGIN
		SELECT ISNULL(UI.UserName,'') AS UserName, ISNULL(UI.FirstName,'') AS FirstName, ISNULL(UI.LastName,'') AS LastName
			 ,VUI.FullName
			,CAST((CASE WHEN @IsAdmin = 1 THEN 1 ELSE 0 END) AS BIT) AS IsAdmin
			, ISNULL(UI.UserEmail,'') AS UserEmail
			,ISNULL(Up.ParentEmail1,'') AS ParentEmail1
			,ISNULL(Up.ParentEmail2,'') AS ParentEmail2
			,ISNULL(UP.PhoneNumber,'') AS PhoneNumber
			,ISNULL(UP.CellNumber,'') AS CellNumber
			,ISNULL(UP.DailyCalorie,0) AS DailyCalorieTarget
			,ISNULL(@SportId,0) AS SportsId
			,(SELECT SportsName FROM [dbo].[SportsType] WITH (NOLOCK) WHERE SportsId = @SportId) AS SportsName
			,ISNULL(UP.EthnicityId,0) AS EthnicityId
			, UI.EditionCategoryId, ISNULL(EC.EditionCategoryName,'') AS UserType
			,UP.Gender, CONVERT(VARCHAR(12),UP.BirthDate,101) /*+ ' (' + CAST((datediff(day,UP.BirthDate,CONVERT(date, getdate()))/365) AS VARCHAR) +' yrs)')*/ AS BirthDate
			, UN.AvailableId, ISNULL(A.AvailState,'') AS AvailState, UP.Height, UP.Weight, UP.WeightUnitId
			,UP.Height / 12 AS HeightFeet
			,UP.Height % 12 AS HeightInch
			, ISNULL(M.UnitName,'') AS WeightUnitName, ISNULL(M.ShortName,'') AS WeightUnitShortName
			, (CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage
			, up.HighSchoolGraduation AS GraduationYear
			, (SELECT Biography FROM [dbo].PlayerDraft WITH (NOLOCK) WHERE UserId = @UserId AND SportsId = @SportId and DeletedDate IS NULL) AS Biography
			,([dbo].[Fn.UserAge] (@UserId,@SportId)) AS Age
			--, (YEAR(@CurDate) - Year(UP.BirthDate)) AS Age
			, ISNULL(AD1.Address1,'') AS Address1, ISNULL(AD1.Address2,'') AS Address2, ISNULL(AD1.City,'') AS City
			, AD1.ZipCode
			, AD1.StateId
			, ISNULL(S.StateName,'') AS StateName
			, AD1.CountryId
			, ISNULL(C.CountryName,'') AS CountryName
			, (CASE WHEN UP.[ProfileVideoPath] IS NOT NULL AND UP.[ProfileVideoPath] <> '' THEN CAST(1 AS BIT) ELSE CAST(0 AS BIT) END) AS HasProfileVideoPath
			,UP.[ProfileVideoURL] as ProfileVideoURL
			,@jerseyNumber AS JerseyNumber
			,UI.UserId
			,'[' + ISNULL(SUBSTRING ((select ',' + '{"Name":"'+sdp.dominantplacename+'","Value":"'+ ISNULL(pds.dominantType,'') +'"}'
			
						FROM
							SportsDominantPlace sdp
						LEFT JOIN
							PlayerDominantSide pds
							ON sdp.dominantplaceId = pds.DominantPlaceId
							AND pds.UserId = @UserId
							AND pds.DeletedDate IS NULL
						WHERE 
							sdp.SportsId = @SportId						
							AND sdp.DeletedDate IS NULL
						
						FOR XML PATH ('') , root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'
						),2,20000),'') + ']' AS  DominantPlaceList
			,(CASE WHEN @OrgProfilePhoto IS NOT NULL AND @OrgProfilePhoto <> '' THEN @RootURL+@OrgProfilePhoto ELSE '' END) AS OrganizationLogo
			, ISNULL(@OrgName,'') AS OrganizationName
			, (CASE WHEN OP.PlayerId IS NULL THEN CAST(0 AS BIT) ELSE ISNULL(OP.AllowEditPlayerProfile,1) END) AS AllowEditPlayerProfile
			,CAST((CASE WHEN (SELECT COUNT(*) FROM CardNumber WHERE UserId = UI.UserId) = 0 THEN 0 ELSE 1 END) AS BIT) AS HasCreditCard
			,CAST(1 AS BIT) AS IsPaidMember
			,ISNULL(UP.UpdatedDate,UP.CreatedDate) AS ProfileUpdateOnUtc 
			
		INTO #Tmp_UserPublicProfile
		FROM 
			[dbo].[UserInfo] UI WITH (NOLOCK)
	     INNER JOIN
		  VW_UserProfile VUI 
		  ON VUI.UserId = UI.UserId
		INNER JOIN
			[dbo].[UserProfile] UP WITH (NOLOCK)
			ON UI.UserId = UP. UserId
		LEFT JOIN
			dbo.UserUnavailableNote UN
			ON UN.UserId = UI.UserId
			AND @CurDate >= UN.FromDate
			AND @CurDate <= UN.ToDate 
		LEFT JOIN
			[dbo].[MeasurementUnit] M WITH (NOLOCK)
			ON UP.WeightUnitId = M.MeasurementId
		LEFT JOIN
			[dbo].[EditionCategory] EC WITH (NOLOCK)
			ON UI.EditionCategoryId = EC.EditionCategoryId
		LEFT JOIN
			[dbo].[AvailableState] A WITH (NOLOCK)
			ON UN.AvailableId = A.AvailableId
		LEFT JOIN
			(SELECT TOP 1 AddressId, UserId, Address1, Address2, City, StateId, CountryId, ZipCode FROM [dbo].[Address] WITH (NOLOCK)
				WHERE UserId = @UserId 
				AND OrganizationId IS NULL
				AND DeletedDate IS NULL ORDER BY AddressType, CreatedDate DESC) AD1
			ON UI.UserId = AD1.UserId
		LEFT JOIN
			[dbo].[Country] C WITH (NOLOCK)
			ON AD1.CountryId = C.CountryId
		LEFT JOIN
			[dbo].[StateProvince] S WITH (NOLOCK)
			ON AD1.StateId = S.StateId
		LEFT JOIN
			[dbo].[OrgPlayer] OP WITH (NOLOCK)
			ON UI.UserId = OP.UserId
			AND OP.OrganizationId = @OrganizationId
		WHERE 
			UI.UserId = @UserId;
			
			
		--
		ALTER TABLE #Tmp_UserPublicProfile ADD FirstPreferredPosition VARCHAR(100), PreferredPosition VARCHAR(MAX);
		
		UPDATE 
			T
		SET
			T.FirstPreferredPosition = P.PositionName
		FROM
			#Tmp_UserPublicProfile T
		INNER JOIN	
			[dbo].[PlayerPosition] PP WITH (NOLOCK)
			ON T.UserId = PP.UserId
		INNER JOIN
			[dbo].[Position] P WITH (NOLOCK)
			ON PP.PositionId = P.PositionId
		WHERE
			PP.SportsId = @SportId
			AND PP.DisplayOrder = 1
			AND PP.DeletedDate IS NULL
			AND P.DeletedDate IS NULL

		UPDATE 
			T
		SET
			T.PreferredPosition = STUFF((SELECT ', ' + P.PositionName 
					FROM 
						[dbo].[PlayerPosition] PP WITH (NOLOCK)
					INNER JOIN
						[dbo].[Position] P WITH (NOLOCK)
						ON PP.PositionId = P.PositionId
					WHERE
						PP.SportsId = @SportId
						AND PP.UserId = T.UserId
						AND PP.DeletedDate IS NULL
						AND P.DeletedDate IS NULL for xml path(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),1,2,'')
		FROM
			#Tmp_UserPublicProfile T
		
			
			
				
		SELECT T.*, ISNULL(STUFF((SELECT ','+ SeasonTeamName
						FROM #TmpMyTeams
						FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),1,1,''),'') AS SeasonTeamNames FROM #Tmp_UserPublicProfile T;	
		
		DROP TABLE #Tmp_UserPublicProfile
	END;
	ELSE
	BEGIN
		SELECT ISNULL(UI.UserName,'') AS UserName, ISNULL(UI.FirstName,'') AS FirstName, ISNULL(UI.LastName,'') AS LastName
			,VUI.FullName
			, CAST(0 AS BIT) AS IsAdmin
			, CASE WHEN @RequestingUserId = @UserId THEN UI.UserEmail ELSE '' END AS UserEmail
			, CASE WHEN @RequestingUserId = @UserId THEN ISNULL(UP.ParentEmail1,'') ELSE '' END AS ParentEmail1
			, CASE WHEN @RequestingUserId = @UserId THEN ISNULL(UP.ParentEmail2,'') ELSE '' END AS ParentEmail2
			, CASE WHEN @RequestingUserId = @UserId THEN ISNULL(UP.PhoneNumber,'') ELSE '' END AS PhoneNumber
			, CASE WHEN @RequestingUserId = @UserId THEN ISNULL(UP.CellNumber,'') ELSE '' END AS CellNumber
			,ISNULL(UP.DailyCalorie,0) AS DailyCalorieTarget
			,ISNULL(@SportId,0) AS SportsId
			, (SELECT SportsName FROM [dbo].[SportsType] WITH (NOLOCK) WHERE SportsId = @SportId) AS SportsName
			,ISNULL(UP.EthnicityId,0) AS EthnicityId
			, UI.EditionCategoryId, ISNULL(EC.EditionCategoryName,'') AS UserType
			,UP.Gender, CONVERT(VARCHAR(12),UP.BirthDate,101) /*+ ' (' + CAST((datediff(day,UP.BirthDate,CONVERT(date, getdate()))/365) AS VARCHAR) +' yrs)')*/ AS BirthDate
			, UN.AvailableId, ISNULL(A.AvailState,'') AS AvailState, UP.Height, UP.Weight, UP.WeightUnitId
			,UP.Height / 12 AS HeightFeet
			,UP.Height % 12 AS HeightInch
			, ISNULL(M.UnitName,'') AS WeightUnitName, ISNULL(M.ShortName,'') AS WeightUnitShortName
			, (CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage
			, UP.HighSchoolGraduation AS GraduationYear
			, (SELECT Biography FROM [dbo].PlayerDraft WITH (NOLOCK) WHERE UserId = @UserId AND SportsId = @SportId and DeletedDate IS NULL) AS Biography
			,([dbo].[Fn.UserAge] (@UserId,@SportId)) AS Age
			--, (YEAR(@CurDate) - Year(UP.BirthDate)) AS Age
			, ISNULL(AD1.Address1,'') AS Address1, ISNULL(AD1.Address2,'') AS Address2, ISNULL(AD1.City,'') AS City
			, AD1.ZipCode
			, AD1.StateId
			, ISNULL(S.StateName,'') AS StateName
			, AD1.CountryId
			, ISNULL(C.CountryName,'') AS CountryName
			, (CASE WHEN UP.[ProfileVideoPath] IS NOT NULL AND UP.[ProfileVideoPath] <> '' THEN CAST(1 AS BIT) ELSE CAST(0 AS BIT) END) AS HasProfileVideoPath
			,UP.[ProfileVideoURL] as ProfileVideoURL
			,@jerseyNumber AS JerseyNumber
			,UI.UserId
			 ,'[' + ISNULL(SUBSTRING ((select ',' + '{"Name":"'+sdp.dominantplacename+'","Value":"'+ ISNULL(pds.dominantType,'') +'"}'  
						FROM
							SportsDominantPlace sdp
						LEFT JOIN
							PlayerDominantSide pds
							ON sdp.dominantplaceId = pds.DominantPlaceId
							AND pds.UserId = @UserId
							AND pds.DeletedDate IS NULL
						WHERE 
							sdp.SportsId = @SportId						
							AND sdp.DeletedDate IS NULL
						
						FOR XML PATH (''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)' 
						),2,20000),'') + ']' AS  DominantPlaceList
			,(CASE WHEN @OrgProfilePhoto IS NOT NULL AND @OrgProfilePhoto <> '' THEN @RootURL+@OrgProfilePhoto ELSE '' END) AS OrganizationLogo
			, ISNULL(@OrgName,'') AS OrganizationName
			, CAST(0 AS BIT) AS AllowEditPlayerProfile
			,CAST((CASE WHEN (SELECT COUNT(*) FROM CardNumber WHERE UserId = UI.UserId) = 0 THEN 0 ELSE 1 END) AS BIT) AS HasCreditCard
			,CAST(1 AS BIT) AS IsPaidMember
			,ISNULL(UP.UpdatedDate,UP.CreatedDate) AS ProfileUpdateOnUtc 
			INTO #Tmp_UserPublicProfile1
		FROM 
			[dbo].[UserInfo] UI WITH (NOLOCK)
	     INNER JOIN
			 VW_UserProfile VUI
			 ON VUI.UserId = UI.UserId
		INNER JOIN
			[dbo].[UserProfile] UP WITH (NOLOCK)
			ON UI.UserId = UP. UserId
		LEFT JOIN
			dbo.UserUnavailableNote UN
			ON UN.UserId = UI.UserId
			AND @CurDate >= UN.FromDate
			AND @CurDate <= UN.ToDate
		LEFT JOIN
			[dbo].[MeasurementUnit] M WITH (NOLOCK)
			ON UP.WeightUnitId = M.MeasurementId
		LEFT JOIN
			[dbo].[EditionCategory] EC WITH (NOLOCK)
			ON UI.EditionCategoryId = EC.EditionCategoryId
		LEFT JOIN
			[dbo].[AvailableState] A WITH (NOLOCK)
			ON UN.AvailableId = A.AvailableId
		LEFT JOIN
			(SELECT TOP 1 AddressId, UserId, Address1, Address2, City, StateId, CountryId, ZipCode FROM [dbo].[Address] WITH (NOLOCK)
				WHERE UserId = @UserId 
				AND OrganizationId IS NULL
				AND DeletedDate IS NULL ORDER BY AddressType, CreatedDate DESC) AD1
			ON UI.UserId = AD1.UserId
		LEFT JOIN
			[dbo].[Country] C WITH (NOLOCK)
			ON AD1.CountryId = C.CountryId
		LEFT JOIN
			[dbo].[StateProvince] S WITH (NOLOCK)
			ON AD1.StateId = S.StateId
		LEFT JOIN
			[dbo].[OrgPlayer] OP WITH (NOLOCK)
			ON UI.UserId = OP.UserId
			AND OP.OrganizationId = @OrganizationId
		WHERE 
			UI.UserId = @UserId;
		
		--
		ALTER TABLE #Tmp_UserPublicProfile1 ADD FirstPreferredPosition VARCHAR(100), PreferredPosition VARCHAR(MAX);
		
		UPDATE 
			T
		SET
			T.FirstPreferredPosition = P.PositionName
		FROM
			#Tmp_UserPublicProfile1 T
		INNER JOIN	
			[dbo].[PlayerPosition] PP WITH (NOLOCK)
			ON T.UserId = PP.UserId
		INNER JOIN
			[dbo].[Position] P WITH (NOLOCK)
			ON PP.PositionId = P.PositionId
		WHERE
			PP.SportsId = @SportId
			AND PP.DisplayOrder = 1
			AND PP.DeletedDate IS NULL
			AND P.DeletedDate IS NULL	

		UPDATE 
			T
		SET
			T.PreferredPosition = STUFF((SELECT ', ' + P.PositionName 
					FROM 
						[dbo].[PlayerPosition] PP WITH (NOLOCK)
					INNER JOIN
						[dbo].[Position] P WITH (NOLOCK)
						ON PP.PositionId = P.PositionId
					WHERE
						PP.SportsId = @SportId
						AND PP.UserId = T.UserId
						AND PP.DeletedDate IS NULL
						AND P.DeletedDate IS NULL for xml path(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),1,2,'')
		FROM
			#Tmp_UserPublicProfile1 T
	 
		SELECT T.*, ISNULL(STUFF((SELECT ', '+ SeasonTeamName
					FROM #TmpMyTeams
					FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),1,1,''),'') AS SeasonTeamNames FROM #Tmp_UserPublicProfile1 T;	

		DROP TABLE #Tmp_UserPublicProfile1
	END;
	
	DROP TABLE  #TmpMyTeams;
		
	--SELECT * FROM #Tmp_UserPublicProfile;	

END;
