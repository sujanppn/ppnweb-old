
/*THIS PROCEDURE IS USED TO GET THE USER PUBLIC PROFILE
@Created By: sundar neupane
Created Date: 20-May-20015
Test: 
	EXEC [dbo].[sp.CoachPublicProfile.get] 
		@UserId = 3
		,@OrganizationId=62
		,@SeasonId = 1
		,@SportId=1
		,@RequestingUserId = 373
		,@RootURL = 'http://localhost'


*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.CoachPublicProfile.get]
(
	@UserId 	INT
	,@OrganizationId INT=0
	,@SeasonId INT = 0
	,@SportId INT = 0
	,@RequestingUserId INT = NULL
	,@RootURL	VARCHAR(200) = ''
)
AS

BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE  @OrgProfilePhoto VARCHAR(1000), @OrgName VARCHAR(200), @DefaultSportsId INT, @CurDate DATETIME = GETUTCDATE();
	
	SELECT @OrgProfilePhoto = ProfilePhoto, @OrgName = OrganizationName, @DefaultSportsId = DefaultSportsId
	FROM 
		[dbo].[OrganizationInfo] WITH (NOLOCK) 
	WHERE 
		OrganizationId = @OrganizationId 
		
	IF ISNULL(@SportId,0) = 0
		SET @SportId = @DefaultSportsId
		
	IF ISNULL(@SportId,0) = 0
		SET @SportId = 1
		

	SELECT ISNULL(UI.UserName,'') AS UserName, ISNULL(UI.FirstName,'') AS FirstName, ISNULL(UI.LastName,'') AS LastName
		  , ISNULL(UI.UserEmail,'') AS UserEmail
		, UI.EditionCategoryId, ISNULL(EC.EditionCategoryName,'') AS UserType
		,ISNULL(UP.SportsId,0) AS SportsId
		,(SELECT SportsName FROM [dbo].[SportsType] WITH (NOLOCK) WHERE SportsId = UP.SportsId) AS SportsName
		,ISNULL(UP.EthnicityId,0) AS EthnicityId
		,UP.Gender, CONVERT(VARCHAR(12),UP.BirthDate,101) /*+ ' (' + CAST((datediff(day,UP.BirthDate,CONVERT(date, getdate()))/365) AS VARCHAR) +' yrs)')*/ AS BirthDate
		, UN.AvailableId, ISNULL(A.AvailState,'') AS AvailState, UP.Height, UP.Weight, UP.WeightUnitId
		,UP.Height / 12 AS HeightFeet
		,UP.Height % 12 AS HeightInch
		, ISNULL(M.UnitName,'') AS WeightUnitName, ISNULL(M.ShortName,'') AS WeightUnitShortName
		, (CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage
		, (SELECT MAX(Biography) FROM [dbo].CoachSportsInfo WITH (NOLOCK) WHERE UserId = @UserId AND SportsId = @SportId and DeletedDate IS NULL) AS Biography
		,(SELECT  [dbo].[Fn.UserAge] (@UserId,Null)) AS Age
		, ISNULL(AD1.Address1,'') AS Address1, ISNULL(AD1.Address2,'') AS Address2, ISNULL(AD1.City,'') AS City, AD1.ZipCode, AD1.StateId
		, ISNULL(S.StateName,'') AS StateName
		, AD1.CountryId, ISNULL(C.CountryName,'') AS CountryName
		,UI.UserId
		,(CASE WHEN @OrgProfilePhoto IS NOT NULL AND @OrgProfilePhoto <> '' THEN @RootURL+@OrgProfilePhoto ELSE '' END) AS OrganizationLogo
		, ISNULL(@OrgName,'') AS OrganizationName
		,UP.PhoneNumber
		,UP.CellNumber 
		--, T.CoachTitle
		,UR.DisplayName AS RoleName
		,UR.RoleName AS RoleNameLookup
		,UP.DailyCalorie AS DailyCalorieTarget
	INTO #Tmp_CoachPublicProfile
	FROM 
		[dbo].[UserInfo] UI WITH (NOLOCK)
	INNER JOIN
		[dbo].[UserProfile] UP WITH (NOLOCK)
		ON UI.UserId = UP. UserId
	/*LEFT JOIN	
		[dbo].[OrganizationCoach] OC WITH (NOLOCK)
		ON UI.UserId = OC.UserId
	LEFT JOIN
		[dbo].[OrgSeason] OS WITH (NOLOCK)
		ON OC.OrganizationId = OS.OrganizationId
	LEFT JOIN
		[dbo].[OrgCoachTitle] CT WITH (NOLOCK)
		ON OC.CoachId = CT.CoachId
	LEFT JOIN
		[dbo].[CoachTitle] T WITH (NOLOCK)
		ON CT.CoachTitleId = T.CoachTitleId	*/
	LEFT JOIN
		[dbo].[MeasurementUnit] M WITH (NOLOCK)
		ON UP.WeightUnitId = M.MeasurementId
	LEFT JOIN
		[dbo].[EditionCategory] EC WITH (NOLOCK)
		ON UI.EditionCategoryId = EC.EditionCategoryId
	LEFT JOIN
		dbo.UserUnavailableNote UN
		ON UN.UserId = UI.UserId
		AND @CurDate >= UN.FromDate
		AND @CurDate <= UN.ToDate 
	LEFT JOIN
		[dbo].[AvailableState] A WITH (NOLOCK)
		ON UN.AvailableId = A.AvailableId
	LEFT JOIN
		(SELECT TOP 1 AddressId, UserId, Address1, Address2, City, StateId, CountryId, ZipCode FROM [dbo].[Address] WITH (NOLOCK)
			WHERE UserId = @UserId and OrganizationId is null and deletedDate is null AND addressType IS NULL) AD1
		ON UI.UserId = AD1.UserId
	LEFT JOIN
		[dbo].[Country] C WITH (NOLOCK)
		ON AD1.CountryId = C.CountryId
	LEFT JOIN
		[dbo].[StateProvince] S WITH (NOLOCK)
		ON AD1.StateId = S.StateId
	LEFT JOIN
		OrganizationUserRoles OUR WITH (NOLOCK)
		ON OUR.UserId = UI.UserId
		AND OUR.OrganizationId = @OrganizationId
		AND OUR.DeletedDate IS NULL
	LEFT JOIN
		UserRole UR WITH (NOLOCK)
		ON UR.UserRoleId = OUR.UserRoleId
	WHERE 
		UI.UserId = @UserId
		/*AND OS.SeasonId = @SeasonId
		AND OC.DeletedDate IS NULL
		AND OS.DeletedDate IS NULL
		AND CT.DeletedDate IS NULL
		AND T.DeletedDate IS NULL;*/
		
	ALTER TABLE #Tmp_CoachPublicProfile ADD CoachTitle VARCHAR(60);
	
	IF ISNULL(@SeasonId,0) <> 0 
	BEGIN
		SELECT @OrganizationId = OrganizationId 
		FROM 
			[dbo].[OrgSeason]
		WHERE
			SeasonId = @SeasonId
			AND DeletedDate IS NULL;		
	END;
		
	--=== UPDATE THE COACH Title		
	UPDATE
		TMP
	SET
		TMP.CoachTitle = T.CoachTitle
	FROM
		#Tmp_CoachPublicProfile TMP
	INNER JOIN	
		[dbo].[OrganizationCoach] OC WITH (NOLOCK)
		ON TMP.UserId = OC.UserId
	LEFT JOIN
		[dbo].[OrgCoachTitle] CT WITH (NOLOCK)
		ON OC.CoachId = CT.CoachId
		AND CT.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[CoachTitle] T WITH (NOLOCK)
		ON CT.CoachTitleId = T.CoachTitleId
		AND T.DeletedDate IS NULL
	WHERE
		OC.OrganizationId  = @OrganizationId
		AND OC.DeletedDate IS NULL;

				
	 CREATE TABLE #TmpMyTeams
		(
			Id INT,
			SeasonTeamId INT,
			SeasonTeamName VARCHAR(800),
			TotalPlayers INT,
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
			,OrganizationStatus BIT
			,RosterStatus VARCHAR(2)
			,GameRosterId BIGINT, Rostername VARCHAR(200),TeamScore INT, OpponentTeamName VARCHAR(200)
			,OpponentScore INT, IsHomeGame BIT, GameTimeZone VARCHAR(100), GameDateEventTimeZone DATETIME,GameDateUTC DATETIME
		)


		Insert into #TmpMyTeams		
    EXEC [dbo].[sp.MyTeams.Get] @OrganizationId = @OrganizationId, @UserId = @UserId, @SeasonId = @SeasonId, @AssignedTeamOnly = 1 ;

	
	SELECT T.*, ISNULL(STUFF((SELECT ', '+ SeasonTeamName
					FROM #TmpMyTeams
					FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),1,1,''),'') AS SeasonTeamNames FROM #Tmp_CoachPublicProfile T;	
DROP TABLE  #TmpMyTeams
DROP TABLE  #Tmp_CoachPublicProfile
		
	--SELECT * FROM #Tmp_UserPublicCoachProfile;	

END;

