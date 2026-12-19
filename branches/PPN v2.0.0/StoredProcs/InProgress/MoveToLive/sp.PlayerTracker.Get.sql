
/* THIS PROCEDURE IS USED FOR PLAYER TRACKER
@Created By: Manoj Kumar Shrestha
Created Date: 08-APR-2015 

Test: 

Exec  [dbo].[sp.PlayerTracker.Get]
	@OrgId	= 2
	,@SeasonId = 1140
	,@SeasonTeamId = -1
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
	,@IsOrgMemberOnly	BIT = 0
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

	DECLARE @SportsId INT, @CurDate DATE = GETUTCDATE();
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
	
	IF @SeasonTeamId = -1
		SET @SeasonTeamId = 0;
	
	-- CREATING Temporary Table
	CREATE TABLE #Tmp_PlayerRoster
	(RowNumber INT IDENTITY, UserId INT, PlayerId INT, PlayerName VARCHAR(400), SeasonTeams VARCHAR(MAX)
	, EligibleTeams VARCHAR(MAX), UserStatusId INT,UserStatusLookUp VARCHAR(400)
	, UserStatus VARCHAR(400), ContractStatusId INT, ContractStatusLookUp VARCHAR(400), ContractStatus VARCHAR(400), Evaluation NUMERIC(9,4) 
	, Gender VARCHAR(2), BirthDate DATETIME, NotesCount INT
	, GraduationYear SMALLINT, PreferredPosition VARCHAR(MAX), HitterType VARCHAR(MAX), LicenseTypeId INT, LicenseType 	VARCHAR(400)
	, PPNStatusId INT, PPNStatus	VARCHAR(400), UserProfileImage VARCHAR(400), MaxAgeGroupId INT, MaxAgeGroupName VARCHAR(400)
	, NumberofDocShared INT,PlayerRank INT, HasProfileImage BIT , HasProfileVideo BIT
	,OrgMembershipFeeCategoryId INT, MembershipFeeCategoryName VARCHAR(400), MembershipFeeCategoryShortName VARCHAR(400)
	,/*MembershipTypeId INT, MembershipTypeName VARCHAR(60),*/ MembershipFeeAmount NUMERIC(12,2), IsOrgMember BIT,OrgMembershipRegistrationId INT);

	-- IF SEASON TEAM IS CHOOSEN
	IF ISNULL(@SeasonTeamId,0) > 0
	BEGIN
		--Inserting Basic Info in Temp Table
		INSERT INTO #Tmp_PlayerRoster
			(UserId, PlayerId, PlayerName, UserStatusId, UserStatusLookUp, UserStatus,ContractStatusId, ContractStatusLookUp, ContractStatus, Evaluation, Gender, BirthDate, NotesCount
			,GraduationYear, /*LicenseTypeId, LicenseType
			, PPNStatusId, PPNStatus,*/ UserProfileImage, MaxAgeGroupId, MaxAgeGroupName
			,PlayerRank, HasProfileImage, HasProfileVideo
			,OrgMembershipFeeCategoryId,MembershipFeeCategoryName,MembershipFeeCategoryShortName
			/*,MembershipTypeId, MembershipTypeName*/, MembershipFeeAmount , IsOrgMember,OrgMembershipRegistrationId )
		SELECT 
			UI.UserId AS UserId
			,P.PlayerId As PlayerId
			,(UI.FullName) AS PlayerName
			,US.UserStatusId AS UserStatusId
			,CS.LookupName AS UserStatusLookUp
			,CS.StatusName As UserStatus
			,PLC.ContractStatusId AS ContractStatusId
			,CS_A.LookupName AS ContractStatusLookUp
			,CS_A.StatusName As ContractStatus
			,VLE.AverageScore AS Evaluation
			,UP.Gender As Gender
			,UP.BirthDate AS BirthDate
			,(SELECT COUNT(*) FROM VWPlayerNotes where PlayerId = P.PlayerId) 	AS NotesCount
			,UP.HighSchoolGraduation AS GraduationYear 
			/*,PPN.EditionId AS LicenseTypeId
			,PPN.EditionType As LicenseType
			,M.MemberStatusId AS PPNStatusId
			,M.StatusName	AS PPNStatus*/
			,(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage
			,SP.MaxAgeGroupId AS MaxAgeGroupId
			,AG.GroupName AS MaxAgeGroupName
			,P.PlayerRank AS PlayerRank
			,CAST((CASE WHEN (SELECT COUNT(*) FROM UserLibrary ULI WHERE ULI.UserId = UI.UserId
				AND ULI.ShowInProfile = 1
				AND ULI.FileType = 'I'
				AND ULI.SportsId = CAST(@SportsId  AS VARCHAR(10))) > 0 THEN 1 ELSE 0 END) AS BIT) AS HasProfileImage 
			,CAST((CASE WHEN (SELECT COUNT(*) FROM UserLibrary ULV WHERE ULV.UserId = UI.UserId
				AND ULV.ShowInProfile = 1
				AND ULV.FileType = 'V'
				AND ULV.SportsId =  CAST(@SportsId  AS VARCHAR(10))) > 0 THEN 1 ELSE 0 END) AS BIT) AS HasProfileVideo	
			, ISNULL(OMFC.OrgMembershipFeeCategoryId,0) AS OrgMembershipFeeCategoryId
			,ISNULL(OMFC.FeeCategory, '') AS MembershipFeeCategoryName
			,ISNULL(OMFC.ShortName,'') AS MembershipFeeCategoryShortName
			/*,ISNULL(MT.MembershipTypeId,0) AS MembershipTypeId
			,ISNULL(MT.MembershipTypeName,'') AS MembershipTypeName*/
			,ISNULL(OMR.TotalAmt,0) AS MembershipFeeAmount
			,CAST((CASE WHEN OMR.OrgMembershipRegistrationId IS NULL THEN 0 ELSE 1 END) AS BIT) AS IsOrgMember
			,OMR.OrgMembershipRegistrationId AS OrgMembershipRegistrationId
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
			[dbo].[VW_UserProfile] UI WITH (NOLOCK)
			ON UI.UserId = P.UserId
		INNER JOIN
			[dbo].[UserProfile] UP WITH (NOLOCK)
			ON UP.UserId = UI.UserId
		INNER JOIN	
			[dbo].[VWOrgUserlatestStatus] US
			ON P.OrganizationId = US.OrganizationId
			AND P.UserId = US.UserId			
		INNER JOIN
			[dbo].[ContractStatus] CS WITH (NOLOCK)
			ON US.UserStatusId = CS.StatusId
		LEFT JOIN
			[dbo].[AgeGroup] AG WITH (NOLOCK)
			ON SP.MaxAgeGroupId = AG.GroupId
			AND AG.DeletedDate IS NULL
		LEFT JOIN	
			VWLatestEval VLE  -- TO GET LATEST EVALUATION
			ON P.Organizationid = VLE.OrganizationId
			AND P.UserId = VLE.UserId
		
		LEFT JOIN	
			[dbo].[VWOrgPlayerlatestcontractStatus] PLC
			ON P.OrganizationId = PLC.OrganizationId
			AND P.UserId = PLC.UserId
		LEFT JOIN
			[dbo].[ContractStatus] CS_A WITH (NOLOCK)
			ON PLC.ContractStatusId = CS_A.StatusId
			AND CS_A.DeletedDate IS NULL
		LEFT JOIN
			OrgMembershipRegistration OMR WITH (NOLOCK)
			ON OMR.OrganizationId = P.OrganizationId
			AND OMR.UserId = P.UserId
			AND @CurDate BETWEEN OMR.EffectiveDate AND
				(CASE WHEN OMR.AutoCancelMembership = 1 THEN OMR.EffectiveToDate
				WHEN OMR.CancelFrom IS NOT NULL THEN OMR.CancelFrom ELSE @CurDate END)
		LEFT JOIN
			OrgMembershipFeeCategory OMFC WITH (NOLOCK)
			ON OMFC.OrgMembershipFeeCategoryId = OMR.OrgMembershipFeeCategoryId
		LEFT JOIN
			MembershipType MT WITH (NOLOCK)
			ON MT.MembershipTypeId = OMR.MembershipTypeId
		WHERE 
			OSTR.SeasonTeamId = CASE WHEN ISNULL(@SeasonTeamId,0) = 0 THEN OSTR.[SeasonTeamId] ELSE @SeasonTeamId END
			AND OSTR.PlayerId = CASE WHEN ISNULL(@PlayerId,0) = 0 THEN OSTR.[PlayerId] ELSE @PlayerId END
			AND (LOWER(UI.FullName) 
				LIKE '%'+ LOWER(CASE WHEN @PlayerName IS NULL THEN UI.fullName ELSE REPLACE(@PlayerName,' ','')END)  +'%'
				OR LOWER(UI.LastName + ' ' + UI.FirstName) 
				LIKE '%'+ LOWER(CASE WHEN @PlayerName IS NULL THEN UI.LastName + ' ' + UI.FirstName ELSE REPLACE(@PlayerName,' ','')END)  +'%'
				OR LOWER(UI.FullName1) 
				LIKE '%'+ LOWER(CASE WHEN @PlayerName IS NULL THEN UI.fullName1 ELSE REPLACE(@PlayerName,' ','')END)  +'%')
			AND CS.LookupName = 'activeUserstatus'
			--AND @CurDate BETWEEN VLS.EffectiveDate AND EffectiveToDate
			AND SP.IsActive = 1
			AND OSTR.DeletedDate IS NULL
			AND SP.DeletedDate IS NULL
			AND ST.DeletedDate IS NULL
			AND P.DeletedDate IS NULL
			/*AND ISNULL(PCS.ContractStatusId,0) NOT IN (Select StatusId from
			ContractStatus where UseFor ='Contract' AND StatusName in('Expired','Rejected','Released'))*/
		--ORDER BY STR.PlayerId;
	END;
	ELSE -- SESONSON TEAM ID IS NULL BUT ORGANIZATION ID IS NOT NULL
	BEGIN
		--Inserting Basic Info in Temp Table
		INSERT INTO #Tmp_PlayerRoster
			(UserId, PlayerId, PlayerName, UserStatusId, UserStatusLookUp, UserStatus,ContractStatusId, ContractStatusLookUp, ContractStatus, Evaluation, Gender, BirthDate, NotesCount
			,GraduationYear,/* LicenseTypeId, LicenseType
			, PPNStatusId, PPNStatus,*/ UserProfileImage, MaxAgeGroupId, MaxAgeGroupName
			,PlayerRank, HasProfileImage, HasProfileVideo
			,OrgMembershipFeeCategoryId,MembershipFeeCategoryName,MembershipFeeCategoryShortName
			/*,MembershipTypeId, MembershipTypeName*/, MembershipFeeAmount, IsOrgMember,OrgMembershipRegistrationId )
		SELECT 
			UI.UserId AS UserId
			,P.PlayerId As PlayerId
			,UI.FullName AS PlayerName
			,US.UserStatusId AS UserStatusId
			,CS.LookupName AS UserStatusLookUp
			,CS.StatusName As UserStatus
			,PLC.ContractStatusId AS ContractStatusId
			,CS_A.LookupName AS ContractStatusLookUp
			,CS_A.StatusName As ContractStatus
			, VLE.AverageScore AS Evaluation
			,UP.Gender As Gender
			,UP.BirthDate AS BirthDate
			,(SELECT COUNT(*) FROM VWPlayerNotes where PlayerId = P.PlayerId) AS NotesCount
			,UP.HighSchoolGraduation AS GraduationYear 
			/*,PPN.EditionId AS LicenseTypeId
			,PPN.EditionType As LicenseType
			,M.MemberStatusId AS PPNStatusId
			,M.StatusName	AS PPNStatus*/
			,(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage
			,SP.MaxAgeGroupId AS MaxAgeGroupId
			,AG.GroupName AS MaxAgeGroupName
			,P.PlayerRank AS PlayerRank
			,CAST((CASE WHEN (SELECT COUNT(*) FROM UserLibrary ULI WHERE ULI.UserId = UI.UserId
				AND ULI.ShowInProfile = 1
				AND ULI.FileType = 'I'
				AND ULI.SportsId = CAST(@SportsId  AS VARCHAR(10))) > 0 THEN 1 ELSE 0 END) AS BIT) AS HasProfileImage 
			,CAST((CASE WHEN (SELECT COUNT(*) FROM UserLibrary ULV WHERE ULV.UserId = UI.UserId
				AND ULV.ShowInProfile = 1
				AND ULV.FileType = 'V'
				AND ULV.SportsId =  CAST(@SportsId  AS VARCHAR(10))) > 0 THEN 1 ELSE 0 END) AS BIT) AS HasProfileVideo	
			, ISNULL(OMFC.OrgMembershipFeeCategoryId,0) AS OrgMembershipFeeCategoryId
			,ISNULL(OMFC.FeeCategory, '') AS MembershipFeeCategoryName
			,ISNULL(OMFC.ShortName,'') AS MembershipFeeCategoryShortName
			/*,ISNULL(MT.MembershipTypeId,0) AS MembershipTypeId
			,ISNULL(MT.MembershipTypeName,'') AS MembershipTypeName*/
			,ISNULL(OMR.TotalAmt,0) AS MembershipFeeAmount
			,CAST((CASE WHEN OMR.OrgMembershipRegistrationId IS NULL THEN 0 ELSE 1 END) AS BIT) AS IsOrgMember
			,OMR.OrgMembershipRegistrationId AS OrgMembershipRegistrationId
		FROM 
			[dbo].[OrgPlayer] P	WITH (NOLOCK)
		INNER JOIN
			[dbo].[SeasonPlayer] SP WITH (NOLOCK)
			ON P.PlayerId = SP.PlayerId
		INNER JOIN
			[dbo].[VW_UserProfile] UI WITH (NOLOCK)
			ON UI.UserId = P.UserId
		INNER JOIN
			[dbo].[UserProfile] UP WITH (NOLOCK)
			ON UP.UserId = UI.UserId
		INNER JOIN	
			[dbo].[VWOrgUserlatestStatus] US
			ON P.OrganizationId = US.OrganizationId
			AND P.UserId = US.UserId
		INNER JOIN
			[dbo].[ContractStatus] CS WITH (NOLOCK)
			ON US.UserStatusId = CS.StatusId
		
		LEFT JOIN	
			VWLatestEval VLE  -- TO GET LATEST EVALUATION
			ON P.Organizationid = VLE.OrganizationId
			AND P.UserId = VLE.UserId
		LEFT JOIN
			[dbo].[AgeGroup] AG WITH (NOLOCK)
			ON SP.MaxAgeGroupId = AG.GroupId
			AND AG.DeletedDate IS NULL
		
		LEFT JOIN	
			[dbo].[VWOrgPlayerlatestcontractStatus] PLC
			ON P.OrganizationId = PLC.OrganizationId
			AND P.UserId = PLC.UserId
		LEFT JOIN
			[dbo].[ContractStatus] CS_A WITH (NOLOCK)
			ON PLC.ContractStatusId = CS_A.StatusId
			AND CS_A.DeletedDate IS NULL
		LEFT JOIN
			OrgMembershipRegistration OMR WITH (NOLOCK)
			ON OMR.OrganizationId = P.OrganizationId
			AND OMR.UserId = P.UserId
			AND @CurDate BETWEEN OMR.EffectiveDate AND 
				(CASE WHEN OMR.AutoCancelMembership = 1 THEN OMR.EffectiveToDate
				WHEN OMR.CancelFrom IS NOT NULL THEN OMR.CancelFrom ELSE @CurDate END)
		LEFT JOIN
			OrgMembershipFeeCategory OMFC WITH (NOLOCK)
			ON OMFC.OrgMembershipFeeCategoryId = OMR.OrgMembershipFeeCategoryId
		LEFT JOIN
			MembershipType MT WITH (NOLOCK)
			ON MT.MembershipTypeId = OMR.MembershipTypeId
		WHERE 
			SP.SeasonId = CASE WHEN ISNULL(@SeasonId,0) = 0 THEN SP.[SeasonId] ELSE @SeasonId END
			AND P.PlayerId = CASE WHEN ISNULL(@PlayerId,0) = 0 THEN P.[PlayerId] ELSE @PlayerId END
			AND (LOWER(UI.FullName) 
				LIKE '%'+ LOWER(CASE WHEN @PlayerName IS NULL THEN UI.fullName ELSE REPLACE(@PlayerName,' ','')END)  +'%'
				OR LOWER(UI.LastName + ' ' + UI.FirstName) 
				LIKE '%'+ LOWER(CASE WHEN @PlayerName IS NULL THEN UI.LastName + ' ' + UI.FirstName ELSE REPLACE(@PlayerName,' ','')END)  +'%'
				OR LOWER(UI.FullName1) 
				LIKE '%'+ LOWER(CASE WHEN @PlayerName IS NULL THEN UI.fullName1 ELSE REPLACE(@PlayerName,' ','')END)  +'%')
			AND CS.LookupName = 'activeUserstatus'
			--AND @CurDate BETWEEN VLS.EffectiveDate AND EffectiveToDate
			AND SP.IsActive = 1
			AND SP.DeletedDate IS NULL
			AND CS.DeletedDate IS NULL
			AND P.DeletedDate IS NULL
			/*AND ISNULL(PCS.ContractStatusId,0) NOT IN (Select StatusId from
			ContractStatus where UseFor ='Contract' AND StatusName in('Expired','Rejected','Released'))*/
	END;
	
	--======= UPDATING SeasonTeams ========
	UPDATE
		T
	SET 
		SeasonTeams = '['+ ISNULL(SeasonTeamsJSON,'') +']'
	FROM 
		#Tmp_PlayerRoster T
	LEFT JOIN
		(SELECT 
			OSTR_B.PlayerId
			,SeasonTeamsJSON =
				STUFF((SELECT ', '+'{"SeasonTeamId":'+''+CAST(ISNULL(OSTR_A.SeasonTeamId,0) AS VARCHAR(10))
							+ ',' + '"SeasonTeamName":' + '"'+ ISNULL(ST.SeasonTeamName,'') +  '"'
							+ ',' + '"JerseyNumber":' + '"'+ ISNULL(OSTR_A.JerseyNumber,'') +  '"}'
						FROM 
							[dbo].[OrgSeasonTeamRoster] OSTR_A WITH (NOLOCK)
						INNER JOIN
							[dbo].[OrgSeasonTeam] ST WITH (NOLOCK)
							ON OSTR_A.SeasonTeamId = ST.SeasonTeamId
						INNER JOIN
							#Tmp_PlayerRoster P
							ON OSTR_A.PlayerId = P.PlayerId
						WHERE 
							OSTR_A.PlayerId = OSTR_B.PlayerId
							AND ST.SeasonTeamId = (CASE WHEN ISNULL(@SeasonTeamId,0) = 0 THEN ST.SeasonTeamId ELSE @SeasonTeamId END)
							AND ST.SeasonId=@SeasonId
							AND OSTR_A.DeletedDate IS NULL
							AND ST.DeletedDate IS NULL
						FOR XML PATH (''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),1,2,'')
		FROM 
			[dbo].[OrgSeasonTeamRoster] OSTR_B WITH (NOLOCK)
		INNER JOIN
			#Tmp_PlayerRoster P_B
			ON OSTR_B.PlayerId = P_B.PlayerId
		WHERE 
			OSTR_B.DeletedDate IS NULL
		GROUP BY 
			OSTR_B.PlayerId) E
		ON T.PlayerId = E.PlayerId		
		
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
				STUFF((SELECT ', '+'{"SeasonTeamId":'+''+CAST(PET_A.EligibleSeasonTeamId AS VARCHAR(10))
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
							AND PET_A.SeasonId=@SeasonId
							AND PET_A.DeletedDate IS NULL
							AND ST.DeletedDate IS NULL
						FOR XML PATH (''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),1,2,'')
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
					FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'), 1, 2, '')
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
			STUFF((SELECT ', ' + '{"PositionId":' + '' + CAST(PP_B.PositionId AS VARCHAR(10)) 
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
				  FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'), 1, 2, '')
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
			STUFF((SELECT ', ' + '{"HitterTypeId":' + '' + CAST(OPH.HitterTypeId AS VARCHAR(10)) 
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
					FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'), 1, 2, '')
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
			STUFF((SELECT ', ' + '{"HitterTypeId":' + '' + CAST(PH_B.HitterTypeId AS VARCHAR(10)) 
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
				  FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'), 1, 2, '')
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
		
	UPDATE 
		T
	SET
		T.NumberOfDocShared = ISNULL(VU.NumberOfDocShared,0)
	FROM
		#Tmp_PlayerRoster T
	LEFT JOIN
		VWUserDocSharedCnt VU
		ON T.UserId = VU.UserId
		AND	VU.OrganizationId = @OrgId
	
	-- CREATING Temporary Table
	CREATE TABLE #Tmp_PlayerRoster1
	(RowNumber INT IDENTITY, UserId INT, PlayerId INT, PlayerName VARCHAR(400), SeasonTeams VARCHAR(MAX)
	, EligibleTeams VARCHAR(MAX),  UserStatusId INT,UserStatusLookUp VARCHAR(400)
	, UserStatus VARCHAR(400), ContractStatusId INT, ContractStatusLookUp VARCHAR(400), ContractStatus VARCHAR(400), Evaluation NUMERIC(9,4), Gender VARCHAR(2), BirthDate DATETIME, NotesCount INT
	, GraduationYear SMALLINT, PreferredPosition VARCHAR(MAX), HitterType VARCHAR(MAX), LicenseTypeId INT, LicenseType 	VARCHAR(400)
	 ,PPNStatusId INT, PPNStatus	VARCHAR(400), UserProfileImage VARCHAR(400), MaxAgeGroupId INT, MaxAgeGroupName VARCHAR(400)
	 ,NumberOfDocShared INT,PlayerRank INT, HasProfileImage BIT, HasProfileVideo BIT
	 ,OrgMembershipFeeCategoryId INT, MembershipFeeCategoryName VARCHAR(400), MembershipFeeCategoryShortName VARCHAR(400)
	/*,MembershipTypeId INT, MembershipTypeName VARCHAR(60)*/, MembershipFeeAmount NUMERIC(12,2), IsOrgMember BIT, OrgMembershipRegistrationId INT);
	
	DECLARE @SQL NVARCHAR(MAX) = N'INSERT INTO #Tmp_PlayerRoster1
								(UserId, PlayerId, PlayerName, SeasonTeams, EligibleTeams, UserStatusId, UserStatusLookUp, UserStatus,ContractStatusId, ContractStatusLookUp, ContractStatus, Evaluation,Gender, BirthDate,NotesCount , GraduationYear, PreferredPosition, HitterType, LicenseTypeId, LicenseType, PPNStatusId
								, PPNStatus, UserProfileImage,MaxAgeGroupId,MaxAgeGroupName,NumberOfDocShared
								,PlayerRank, HasProfileImage, HasProfileVideo
								,OrgMembershipFeeCategoryId,MembershipFeeCategoryName,MembershipFeeCategoryShortName
								, MembershipFeeAmount, IsOrgMember, OrgMembershipRegistrationId)
							SELECT UserId, PlayerId, PlayerName, SeasonTeams, EligibleTeams, UserStatusId, UserStatusLookUp, UserStatus,ContractStatusId, ContractStatusLookUp, ContractStatus, Evaluation ,Gender, BirthDate,NotesCount, GraduationYear, PreferredPosition, HitterType, LicenseTypeId, LicenseType, PPNStatusId
							, PPNStatus, UserProfileImage,MaxAgeGroupId,MaxAgeGroupName,NumberOfDocShared
							,PlayerRank, HasProfileImage, HasProfileVideo
							,OrgMembershipFeeCategoryId,MembershipFeeCategoryName,MembershipFeeCategoryShortName
							, MembershipFeeAmount, IsOrgMember,OrgMembershipRegistrationId
							FROM #Tmp_PlayerRoster ' + 'WHERE  IsOrgMember = ' + (CASE WHEN @IsOrgMemberOnly = 1 THEN '1' ELSE 'IsOrgMember' END)
							+ ' ORDER BY '+ (CASE WHEN ISNULL(@Field,'') = '' THEN 'PlayerName' ELSE @Field END) + ' '+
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





