
/*
select * from UserInfo
select * from UserProfile
Select * from seasonteamcoach
select * from OrgSeasonTeam
select * from AvailableState
select * from Address
select * from MeasurementUnit
select * from EditionCategory
select * from StateProvince

exec getPublicProfile @UserId = 3

*/

ALTER procedure [dbo].[getPublicProfile]
(
	@UserId INT = 3,
	@RootURL	VARCHAR(200) = ''
)


AS

BEGIN

	SET @RootURL = (SELECT Value from ServerSetting WHERE Name = 'RootUrl');
	SELECT DISTINCT
		ISNULL(UI.UserName,'') AS USERNAME,
		ISNULL(UI.FirstName,'') AS FirstName,
		ISNULL(UI.LastName,'') AS LastName,
		CONVERT(VARCHAR(12),UP.BirthDate,101) AS Birthdate,
		UP.Height,UP.Weight,
		UP.AvailableId, 
		ISNULL(A.AvailState,'') AS AvailState,
		(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage,
		ISNULL(AD.Address1,'') AS Address1,
		ISNULL(AD.Address1,'') AS Address2,
		ISNULL(AD.City,'') AS City,
		ISNULL(AD.StateId,'')AS stateName,
		(select stuff((Select ','+cast(OS.SeasonTeamName as varchar(20))
	 from OrgSeasonTeam os for xml path ('')),1,1,'')) AS SeasonTeamName
		
	  INTO #Tmp_getCoachPublicProfile
	 From
	 [dbo].[UserInfo] UI WITH (NOLOCK)
	 inner join
	  [dbo].[UserProfile] UP WITH (NOlOCK)
	  ON UI.UserId=UP.UserId
	  left join
	 [dbo].[MeasurementUnit] M WITH (NOLOCK)
		ON UP.WeightUnitId = M.MeasurementId
	  left join
	  [dbo].[EditionCategory]EC WITH (NOLOCK)
	  ON UI.EditionCategoryId = EC.EditionCategoryId
	  left join
	  [dbo].[AvailableState] A WITH (NOLOCK)
	  ON UP.AvailableId = A.AvailableId
	  left join
	  [dbo].[Address] AD WITH (NOLOCK)
	  ON  UI.UserId = AD.UserId
	  left join
	  [dbo].[StateProvince] S WITH (NOLOCK)
	  ON AD.StateId = S.StateId
	  left join
	  [dbo].[SeasonTeamCoach] ST WITH (NOLOCK)
	  ON A.AvailableId=ST.AvailableId
	  left join
	  [dbo].[OrgSeasonTeam] OS WITH (NOLOCK)
	  ON ST.SeasonTeamId=OS.SeasonTeamId
	  
	  WHERE
	  UI.UserId = @UserId;

	  SELECT * FROM #Tmp_getCoachPublicProfile;

	END;


