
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
	SELECT ISNULL(UI.UserName,'') AS UserName, ISNULL(UI.FirstName,'') AS FirstName, ISNULL(UI.LastName,'') AS LastName, ISNULL(UI.UserEmail,'') AS UserEmail
		, UI.EditionCategoryId, ISNULL(EC.EditionCategoryName,'') AS UserType
		,UP.Gender, ISNULL(CONVERT(VARCHAR(12),UP.BirthDate,101),'') /*+ ' (' + CAST((datediff(day,UP.BirthDate,CONVERT(date, getdate()))/365) AS VARCHAR) +' yrs)')*/ AS BirthDate
		, UP.AvailableId, ISNULL(A.AvailState,'') AS AvailState, UP.Height, UP.Weight, UP.WeightUnitId
		, ISNULL(M.UnitName,'') AS WeightUnitName, ISNULL(M.ShortName,'') AS WeightUnitShortName
		, (CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage
		, (SELECT HighSchoolGraduation FROM [dbo].[UserProfile] WITH (NOLOCK) WHERE UserId = @UserId and DeletedDate IS NULL) AS GraduationYear
		, (SELECT MAX(Biography) FROM [dbo].CoachSportsInfo WITH (NOLOCK) WHERE UserId = @UserId and DeletedDate IS NULL) AS Biography
		, ISNULL(AD1.Address1,'') AS Address1, ISNULL(AD1.Address2,'') AS Address2, ISNULL(AD1.City,'') AS City, AD1.ZipCode, AD1.StateId
		, ISNULL(S.StateName,'') AS StateName
		, AD1.CountryId, ISNULL(C.CountryName,'') AS CountryName

		 ,'[' + ISNULL(SUBSTRING ((select ',' + '{"Name":"'+sdp.dominantplacename+'","Value":"'+ pds.dominantType +'"}'  
      from
	PlayerDominantSide pds
   inner join
	SportsDominantPlace sdp
	on sdp.dominantplaceId = pds.DominantPlaceId
    where pds.UserId = @UserId
	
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
			WHERE UserId = @UserId) AD1
		ON UI.UserId = AD1.UserId
	LEFT JOIN
		[dbo].[Country] C WITH (NOLOCK)
		ON AD1.CountryId = C.CountryId
	LEFT JOIN
		[dbo].[StateProvince] S WITH (NOLOCK)
		ON AD1.StateId = S.StateId
	WHERE 
		UI.UserId = @UserId;
		
			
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

	
	SELECT T.*, ISNULL(STUFF((SELECT ','+ SeasonTeamName
					FROM #TmpMyTeams
					FOR XML PATH('')),1,1,''),'') AS SeasonTeamNames FROM #Tmp_UserPublicProfile T;	
DROP TABLE  #TmpMyTeams
DROP TABLE #Tmp_UserPublicProfile
		
	--SELECT * FROM #Tmp_UserPublicProfile;	

END;
