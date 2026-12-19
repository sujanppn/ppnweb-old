/*THIS PROCEDURE IS USED TO GET THE USER PUBLIC PROFILE
@Created By: Manoj Kumar Shrestha
Created Date: 20-May-20015
Test: 
	EXEC [dbo].[sp.UserPublicProfile.get]
		@UserId = 318
		,@OrganizationId=8
		,@RootURL = 'http://localhost'


*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.UserPublicProfile.get]
(
	@UserId 	INT
	,@OrganizationId int=0
	,@RootURL	VARCHAR(200) = ''
)
AS

BEGIN

	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @SportsId INT, @CurDate DATETIME = GETUTCDATE();

	SELECT @SportsId = SportsId FROM [dbo].[UserProfile] WITH (NOLOCK)
		WHERE UserId = @UserId
		AND DeletedDate IS NULL;

	SELECT ISNULL(UI.UserName,'') AS UserName, ISNULL(UI.FirstName,'') AS FirstName, ISNULL(UI.LastName,'') AS LastName, ISNULL(UI.UserEmail,'') AS UserEmail
		, UI.EditionCategoryId, ISNULL(EC.EditionCategoryName,'') AS UserType
		,UP.Gender, CONVERT(VARCHAR(12),UP.BirthDate,101) /*+ ' (' + CAST((datediff(day,UP.BirthDate,CONVERT(date, getdate()))/365) AS VARCHAR) +' yrs)')*/ AS BirthDate
		, UN.AvailableId, ISNULL(A.AvailState,'') AS AvailState, UP.Height, UP.Weight, UP.WeightUnitId
		, ISNULL(M.UnitName,'') AS WeightUnitName, ISNULL(M.ShortName,'') AS WeightUnitShortName
		, (CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage
		, (SELECT HighSchoolGraduation FROM [dbo].[UserProfile] WITH (NOLOCK) WHERE UserId = @UserId and DeletedDate IS NULL) AS GraduationYear
		, (SELECT MAX(Biography) FROM [dbo].CoachSportsInfo WITH (NOLOCK) WHERE UserId = @UserId and DeletedDate IS NULL) AS Biography
		, ISNULL(AD1.Address1,'') AS Address1, ISNULL(AD1.Address2,'') AS Address2, ISNULL(AD1.City,'') AS City, AD1.ZipCode, AD1.StateId
		, ISNULL(S.StateName,'') AS StateName
		, AD1.CountryId, ISNULL(C.CountryName,'') AS CountryName 
		,ISNULL(UP.UpdatedDate,UP.CreatedDate) AS ProfileUpdateOnUtc 

		 ,'[' + ISNULL(SUBSTRING ((select ',' + '{"Name":"'+sdp.dominantplacename+'","Value":"'+ ISNULL(pds.dominantType,'') +'"}'  
						FROM
							SportsDominantPlace sdp
						LEFT JOIN
							PlayerDominantSide pds
							ON sdp.dominantplaceId = pds.DominantPlaceId
							AND pds.UserId = @UserId
							AND pds.DeletedDate IS NULL
						WHERE 
							sdp.SportsId = @SportsId						
							AND sdp.DeletedDate IS NULL
						
						FOR XML PATH ('') , root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'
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
		dbo.UserUnavailableNote UN
		ON UN.UserId = UI.UserId
		AND @CurDate >= UN.FromDate
		AND @CurDate <= UN.ToDate 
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
	WHERE 
		UI.UserId = @UserId;
		
			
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

	Insert into #TmpMyTeams		
    EXEC [dbo].[sp.MyTeams.Get] @OrganizationId = @OrganizationId, @UserId = @UserId ;

	
	SELECT T.*, ISNULL(STUFF((SELECT ','+ SeasonTeamName
					FROM #TmpMyTeams
					FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),1,1,''),'') AS SeasonTeamNames FROM #Tmp_UserPublicProfile T;	
DROP TABLE  #TmpMyTeams
DROP TABLE #Tmp_UserPublicProfile
		
	--SELECT * FROM #Tmp_UserPublicProfile;	

END;
