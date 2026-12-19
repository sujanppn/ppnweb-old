/* This Procedure is used to get user detail of group, team or individual
Created by: Manoj Kumar Shrestha
Created Date: 26-Oct-2016


Test: 

EXEC [dbo].[sp.UserProfiles.ByMemberType]
	@RequestingUserId = 3
	,@OrganizationId = 2
	,@MemberListXML = '<Members> 
				<Member> <MemberId> 110 </MemberId> <MemberType>G</MemberType>  
				</Member>				
			</Members>'

-- 'I' Individual, 'T' Team, 'G' Group, 'P' Player, 'C' Coach, 'GR' GameRoster, 'EM' EventMeta
*/


/*
Updated By: 	
Change Log Date: 
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.UserProfiles.ByMemberType]
(
	@OrganizationId		INT
	,@RequestingUserId INT
	,@RootURL	VARCHAR(200) = ''
	,@MemberListXML 	XML
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @OrgSportsId INT, @CurDate DATE = GETUTCDATE();
	
	SELECT @OrgSportsId = DefaultSportsId FROM [dbo].[OrganizationInfo] 
	WHERE OrganizationId = @OrganizationId;
	
	SELECT
		ROW_NUMBER() OVER(ORDER BY doc.col.value('InviteeId[1]','int')) AS ID
		,doc.col.value('MemberId[1]','bigint')MemberId
		,doc.col.value('MemberType[1]','Char(2)')MemberType
	INTO #tmpMemberList
	FROM @MemberListXML.nodes('/Members/Member') doc(col);

	--select * from  #tmpMemberList
	
	CREATE TABLE #TmpUsers
	(UserId INT);
	
	-- GET USER OF INDIVIDUAL INVITEES
	INSERT INTO #TmpUsers (UserId)
	SELECT MemberId
	FROM
		#tmpMemberList
	WHERE
		Membertype = 'I';
		
	-- GET USER FROM OrgPlayer
	INSERT INTO #TmpUsers (UserId)
	SELECT OP.UserId
	FROM
		#tmpMemberList T
	INNER JOIN
		[dbo].[OrgPlayer] OP WITH (NOLOCK)
		ON OP.PlayerId = T.MemberId
	INNER JOIN
		VWOrgUserLatestStatus OUS WITH (NOLOCK)
		ON OP.OrganizationId = OUS.OrganizationId
		AND OP.UserId = OUS.UserId
	INNER JOIN
		[dbo].[ContractStatus] CS WITH (NOLOCK)
		ON OUS.UserStatusId = CS.StatusId
	WHERE
		T.Membertype = 'P'
		AND OP.OrganizationId = @OrganizationId
		AND CS.LookupName = 'activeuserstatus'
		AND OP.DeletedDate IS NULL
		AND OP.UserId NOT IN (SELECT UserId FROM #TmpUsers);
		
	-- GET USER FROM OrganizationCoach
	INSERT INTO #TmpUsers (UserId)
	SELECT OC.UserId
	FROM
		#tmpMemberList T
	INNER JOIN
		[dbo].[OrganizationCoach] OC WITH (NOLOCK)
		ON OC.CoachId = T.MemberId
	INNER JOIN
		VWOrgUserLatestStatus OUS WITH (NOLOCK)
		ON OC.OrganizationId = OUS.OrganizationId
		AND OC.UserId = OUS.UserId
	INNER JOIN
		[dbo].[ContractStatus] CS WITH (NOLOCK)
		ON OUS.UserStatusId = CS.StatusId
	WHERE
		T.Membertype = 'C'
		AND OC.OrganizationId = @OrganizationId
		AND CS.LookupName = 'activeuserstatus'
		AND OC.DeletedDate IS NULL
		AND OC.UserId NOT IN (SELECT UserId FROM #TmpUsers);
		
	-- GET USER FROM GROUP 
	INSERT INTO #TmpUsers (UserId)
	SELECT GM.UserId
	FROM
		#tmpMemberList T
	INNER JOIN
		[dbo].[OrgGroupmember] GM WITH (NOLOCK)
		ON GM.OrgGroupId = T.MemberId
    INNER JOIN
		[dbo].[OrgGroup] OG WITH (NOLOCK)
		ON OG.OrgGroupId = GM.OrgGroupId
	INNER JOIN
		VWOrgUserLatestStatus OUS WITH (NOLOCK)
		ON OG.OrganizationId = OUS.OrganizationId
		AND GM.UserId = OUS.UserId
	INNER JOIN
		[dbo].[ContractStatus] CS WITH (NOLOCK)
		ON OUS.UserStatusId = CS.StatusId
	WHERE
		T.Membertype = 'G'
		AND OG.OrganizationId = @OrganizationId
		AND CS.LookupName = 'activeuserstatus'
		AND GM.DeletedDate IS NULL
		AND GM.UserId NOT IN (SELECT UserId FROM #TmpUsers);
		
	
	-- GET USER FROM Team 
	INSERT INTO #TmpUsers (UserId)
	SELECT OP.UserId
	FROM
		#tmpMemberList T
	INNER JOIN
		[dbo].[OrgSeasonTeamRoster] OSTR WITH (NOLOCK)
		ON OSTR.SeasonTeamId = T.MemberId
	INNER JOIN
		[dbo].[OrgPlayer] OP WITH (NOLOCK)
		ON OSTR.PlayerId = OP.PlayerId
	INNER JOIN
		VWOrgUserLatestStatus OUS WITH (NOLOCK)
		ON OP.OrganizationId = OUS.OrganizationId
		AND OP.UserId = OUS.UserId
	INNER JOIN
		[dbo].[ContractStatus] CS WITH (NOLOCK)
		ON OUS.UserStatusId = CS.StatusId
	WHERE
		T.Membertype = 'T'
		AND OP.OrganizationId = @OrganizationId
		AND CS.LookupName = 'activeuserstatus'
		AND OSTR.DeletedDate IS NULL
		AND OP.DeletedDate IS NULL
		AND OP.UserId NOT IN (SELECT UserId FROM #TmpUsers);
		
	-- GET USER FROM GAMEROSTER
	INSERT INTO #TmpUsers (UserId)
	SELECT OP.UserId
	FROM
		#tmpMemberList T
	INNER JOIN
		[dbo].[GameRosterPlayer] GRP WITH (NOLOCK)
		ON GRP.GameRosterId = T.MemberId
	INNER JOIN
		[dbo].[OrgPlayer] OP WITH (NOLOCK)
		ON GRP.PlayerId = OP.PlayerId
	INNER JOIN
		VWOrgUserLatestStatus OUS WITH (NOLOCK)
		ON OP.OrganizationId = OUS.OrganizationId
		AND OP.UserId = OUS.UserId
	INNER JOIN
		[dbo].[ContractStatus] CS WITH (NOLOCK)
		ON OUS.UserStatusId = CS.StatusId
	WHERE
		T.Membertype = 'GR'
		AND OP.OrganizationId = @OrganizationId
		AND CS.LookupName = 'activeuserstatus'
		AND GRP.DeletedDate IS NULL
		AND OP.DeletedDate IS NULL
		AND OP.UserId NOT IN (SELECT UserId FROM #TmpUsers);
		
	--============== GET USER FROM EVENTMETA
	--===Player type from event invitees
	INSERT INTO #TmpUsers (UserId)
	SELECT OP.UserId
	FROM
		#tmpMemberList T
	INNER JOIN
		EventInvitees EI
		ON EI.EventMetaId = T.MemberId
	INNER JOIN
		[dbo].[OrgPlayer] OP WITH (NOLOCK)
		ON EI.InviteeCode = OP.PlayerId
		AND EI.InviteeType = 'P'
	INNER JOIN
		VWOrgUserLatestStatus OUS WITH (NOLOCK)
		ON OP.OrganizationId = OUS.OrganizationId
		AND OP.UserId = OUS.UserId
	INNER JOIN
		[dbo].[ContractStatus] CS WITH (NOLOCK)
		ON OUS.UserStatusId = CS.StatusId
	WHERE
		T.Membertype = 'EM'	
		AND CS.LookupName = 'activeuserstatus'
		AND EI.DeletedDate IS NULL
		AND OP.DeletedDate IS NULL
		AND OP.UserId NOT IN (SELECT UserId FROM #TmpUsers)
	GROUP BY OP.UserId ;
	
	--==== Team eventinvitees
	INSERT INTO #TmpUsers (UserId)
	SELECT OP.UserId
	FROM
		#tmpMemberList T
	INNER JOIN
		EventInvitees EI
		ON EI.EventMetaId = T.MemberId
	INNER JOIN
		[dbo].[OrgSeasonTeamRoster] OSTR WITH (NOLOCK)
		ON OSTR.SeasonTeamId = EI.InviteeCode
		AND EI.InviteeType = 'T'
	INNER JOIN
		[dbo].[OrgPlayer] OP WITH (NOLOCK)
		ON OSTR.PlayerId = OP.PlayerId
	INNER JOIN
		VWOrgUserLatestStatus OUS WITH (NOLOCK)
		ON OP.OrganizationId = OUS.OrganizationId
		AND OP.UserId = OUS.UserId
	INNER JOIN
		[dbo].[ContractStatus] CS WITH (NOLOCK)
		ON OUS.UserStatusId = CS.StatusId
	WHERE
		T.Membertype = 'EM'	
		AND CS.LookupName = 'activeuserstatus'
		AND OSTR.DeletedDate IS NULL
		AND OP.DeletedDate IS NULL
		AND OP.UserId NOT IN (SELECT UserId FROM #TmpUsers)
	GROUP BY OP.UserId;
	
	--==== Group eventinvitees
	INSERT INTO #TmpUsers (UserId)
	SELECT GM.UserId
	FROM
		#tmpMemberList T
	INNER JOIN
		EventInvitees EI
		ON EI.EventMetaId = T.MemberId
	INNER JOIN
		[dbo].[OrgGroupmember] GM WITH (NOLOCK)
		ON GM.OrgGroupId = EI.InviteeCode
		AND EI.InviteeType = 'G'
    INNER JOIN
		[dbo].[OrgGroup] OG WITH (NOLOCK)
		ON OG.OrgGroupId = GM.OrgGroupId
	INNER JOIN
		VWOrgUserLatestStatus OUS WITH (NOLOCK)
		ON OG.OrganizationId = OUS.OrganizationId
		AND GM.UserId = OUS.UserId
	INNER JOIN
		[dbo].[ContractStatus] CS WITH (NOLOCK)
		ON OUS.UserStatusId = CS.StatusId	
	WHERE
		T.Membertype = 'EM'
		AND CS.LookupName = 'activeuserstatus'
		AND GM.DeletedDate IS NULL
		AND GM.UserId NOT IN (SELECT UserId FROM #TmpUsers)
	GROUP BY GM.UserId;
	
	--==== Event Attendees
	INSERT INTO #TmpUsers (UserId)
	SELECT IA.UserId
	FROM
		#tmpMemberList T
	INNER JOIN
		InviteesAttendance IA
		ON IA.EventMetaId = T.MemberId
	INNER JOIN
		[dbo].[UserInfo] UI WITH (NOLOCK)
		ON UI.UserId = IA.UserId
    INNER JOIN
		VWOrgUserLatestStatus OUS WITH (NOLOCK)
		ON UI.UserId = OUS.UserId
		AND OUS.OrganizationId = @OrganizationId
	INNER JOIN
		[dbo].[ContractStatus] CS WITH (NOLOCK)
		ON OUS.UserStatusId = CS.StatusId	
	WHERE
		T.Membertype = 'EM'
		AND CS.LookupName = 'activeuserstatus'
		AND IA.DeletedDate IS NULL
		AND UI.UserId NOT IN (SELECT UserId FROM #TmpUsers)
	GROUP BY IA.UserId;	
			

	--============ LAST SELECTION PART
	SELECT 
		UI.UserId AS UserId
		,ISNULL(UI.FirstName,'') AS FirstName,
		ISNULL(UI.LastName,'') AS LastName,
		CONVERT(VARCHAR(12),UP.BirthDate,101) AS Birthdate,
		(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage
		,ISNULL(UI.UserEmail,'') AS UserEmail
		,UI.UserCode AS UserGUID
		,UP.HighSchoolGraduation AS GraduationYear
		,(CASE WHEN (ISNULL(VLB1.MeasuredValue,UP.Height)%12) = 0 
			THEN CAST(CAST((ISNULL(VLB1.MeasuredValue,UP.Height)/12) AS INT) AS VARCHAR(20)) + ''' ' 
			ELSE CAST(CAST((ISNULL(VLB1.MeasuredValue,UP.Height)/12) AS INT) AS VARCHAR(20)) + ''' ' 
				+ CAST(CAST((ISNULL(VLB1.MeasuredValue,UP.Height)%12) AS INT) AS VARCHAR(20)) + '"' END) AS Height
		, (CAST(CAST(ISNULL(VLB.MeasuredValue,UP.Weight) AS INT) AS VARCHAR(10)) ) AS Weight
		, (SELECT TOP 1 GPA FROM [dbo].[AcademicInfo] WITH (NOLOCK)
			WHERE UserId = UI.UserId
			AND GraduationYear = (SELECT MAX(GraduationYear) FROM [dbo].[AcademicInfo] WITH (NOLOCK)
									WHERE UserId = UI.UserId AND DeletedDate IS NULL)) AS GPA
		, (SELECT TOP 1 SATScore FROM [dbo].[AcademicInfo] WITH (NOLOCK)
			WHERE UserId = UI.UserId
			AND GraduationYear = (SELECT MAX(GraduationYear) FROM [dbo].[AcademicInfo] WITH (NOLOCK)
									WHERE UserId = UI.UserId AND DeletedDate IS NULL)) AS SATScore
		, (SELECT TOP 1 ACTScore FROM [dbo].[AcademicInfo] WITH (NOLOCK)
			WHERE UserId = UI.UserId
			AND GraduationYear = (SELECT MAX(GraduationYear) FROM [dbo].[AcademicInfo] WITH (NOLOCK)
									WHERE UserId = UI.UserId AND DeletedDate IS NULL)) AS ACTScore
		,@OrgSportsId AS OrgSportsId
		,@OrganizationId AS OrganizationId
		,EC.ShortName AS UserType
		, STUFF(( SELECT '<br><br> ' 
				+ OPN.Note 
				+ ISNULL(('<strong> By: ' +UI1.FirstName + ' ' + UI1.LastName),'')
				+ ' ('
				+ CAST(CAST(OPN.CreatedDate AS DATE) AS VARCHAR(25)) + ') </strong>'
				FROM VWPlayerNotes OPN
				INNER JOIN
					OrgPlayer OP
					ON OP.PlayerId = OPN.PlayerId
				Left JOIN
					UserInfo UI1
					ON UI1.UserId = OPN.CreatedBy
				WHERE 
					OP.UserId = UI.UserId
					AND OP.OrganizationId = @OrganizationId
					AND OP.DeletedDate IS NULL
				ORDER BY OPN.CreatedDate DESC
				FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),1,9,'') AS Notes
		, STUFF((SELECT  ', '
				+  P.PositionName 
				FROM PlayerPosition PP
				INNER JOIN
					Position P
					ON P.PositionId = PP.PositionId
				WHERE
					PP.UserId = UI.UserId
					AND PP.SportsId = @OrgSportsId
					AND PP.DeletedDate IS NULL
				ORDER BY P.PositionName
				FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),1,1,'')	AS Position
		, ISNULL(PC.TopCollegeName, '') AS CommittedCollegeUniversity
		,STUFF((SELECT ', '
				+ OST.SeasonTeamName
			FROM 
				[dbo].[OrgSeasonTeam] OST WITH(NOLOCK)
			INNER JOIN
				[dbo].[OrgSeason] OS WITH (NOLOCK)
				ON OST.SeasonId = OS.SeasonId
			INNER JOIN 
				[dbo].[OrgSeasonTeamRoster] OSTR WITH(NOLOCK) 
				ON OSTR.SeasonTeamId = OST.SeasonTeamId
			INNER JOIN
				[dbo].[OrgPlayer] OP WITH (NOLOCK)
				ON OP.PlayerId = OSTR.PlayerId
			WHERE 
				OP.UserId = UI.UserId
				AND OP.OrganizationId  = @OrganizationId
				AND OS.IsActive = 1
				AND @CurDate > OS.SeasonEndDate
				AND OS.DeletedDate IS NULL
				AND OST.DeletedDate IS NULL
				AND OSTR.DeletedDate IS NULL
				AND OP.DeletedDate IS NULL
			ORDER BY OST.SeasonTeamName
				FOR XML PATH(''), root('MyString'), type 
					 ).value('/MyString[1]','varchar(max)'),1,1,'')	AS ProfessionalExperience
			, UP.PhoneNumber AS Phone
			,(CASE WHEN UP.Gender = 'M' THEN 'Male' WHEN UP.Gender = 'F' THEN 'Female' END) AS Gender
	FROM
		#TmpUsers T
	INNER JOIN
		[dbo].[UserInfo] UI WITH (NOLOCK)
		ON T.UserID = UI.UserId
	INNER JOIN
		[dbo].[UserProfile] UP WITH (NOLOCK)
		ON  UI.UserId = UP.UserId
	LEFT JOIN
		[dbo].[EditionCategory] EC WITH (NOLOCK)
		ON UI.EditionCategoryId = EC.EditionCategoryId
	LEFT JOIN
		PlayerCollegeChoice PC WITH (NOLOCK)
		ON PC.UserId = UI.UserId
		AND PC.SportsId = @OrgSportsId
		AND PC.IsCommitted = 1
	LEFT JOIN
		VWUserLatestBioMeasurement VLB
		ON VLB.UserId = UI.UserId
		AND VLB.BioCategory = 'weight'
	LEFT JOIN
		VWUserLatestBioMeasurement VLB1
		ON VLB1.UserId = UI.UserId
		AND VLB1.BioCategory = 'height'
	LEFT JOIN
		[dbo].[MeasurementUnit] MU WITH (NOLOCK)
		ON UP.WeightUnitId = MU.MeasurementId
	WHERE
		UI.DeletedDate IS NULL
		AND UP.DeletedDate IS NULL
	
	
	
	
END;