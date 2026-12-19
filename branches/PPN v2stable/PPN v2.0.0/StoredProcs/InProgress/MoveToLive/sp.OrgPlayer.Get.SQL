
/* THIS PROCEDURE IS USED FOR Organization PLAYER TRACKER
@Created By: Manoj Kumar Shrestha
Created Date: 01-Feb-2016 
+' AND LOWER(ISNULL((UI.FirstName + UI.LastName),UI.FirstName)) 
			LIKE ''%''+ LOWER('+(CASE WHEN  ISNULL(@PlayerName,'') = '' THEN 'ISNULL((UI.FirstName + UI.LastName),UI.FirstName)' ELSE  '''' +REPLACE(@PlayerName,' ','''') + '''' END) +')  +''%''
			LIKE ''%''+ LOWER('+''''+ @PlayerName+'''' +')  +''%''
Test: 

Exec  [dbo].[sp.OrgPlayer.Get]
	@OrgId	= 2
	,@PlayerName = ''
	,@RootURL = 'http://localhost'
	,@RequestingUserId = NULL
	,@PageNumber = 1
	,@PageSize = 1
	,@ShowDeleted = 0
	,@ShowAll = 1
	,@NonSeasonPlayerOnly = 1
	,@UserStatuses = 'activeUserstatus,inactiveUserstatus,releasedUserstatus',
	@Field='LastLogin',
	@Dir='ASC'

*/
/*	
@Updated By : Suraj R. Shrestha
Updated Date : 13th Sept, 2017
Changed Remarks : Added LastLogin Date
*/

ALTER PROCEDURE [dbo].[sp.OrgPlayer.Get]
(
	@OrgId		INT = 0
	,@PlayerId			INT =NULL
	,@PlayerName		VARCHAR(100) = NULL
	,@RootURL 			VARCHAR(200) = ''
	,@RequestingUserId	INT = NULL
	,@PageNumber		INT = 1
	,@ShowDeleted		SMALLINT = 0
	,@PageSize			INT = 20
	,@ShowAll			INT = 1
	,@Field				VARCHAR(50) = NULL
	,@Dir				VARCHAR(6) = NULL
	,@NonSeasonPlayerOnly	BIT = 0
	,@IsOrgMemberOnly	BIT = 0
	,@UserStatuses		VARCHAR(60)= NULL 
	
)
AS
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @OrganizationId INT,  @SportsId INT, @OrgTimezone varchar(100);
	DECLARE @TotalRecords INT = 0;
	DECLARE @CurDate DATE = GETUTCDATE(), @CurDateTime DATETIME = GETUTCDATE();

	IF ISNULL(@UserStatuses,'') = ''
	   SET @UserStatuses = 'activeUserStatus,trial30daysUserstatus'
	
	IF ISNULL(@OrgId,0) = 0 
	BEGIN
		RETURN;
	END;
	
	-- single quote replaced with double single quote to work fine in dynamic SQL
	SET @PlayerName = REPLACE(@PlayerName, '''','''''');
		
	IF ISNULL(@OrgId,0) <> 0 
	BEGIN
		SET @OrganizationId = @OrgId;
		SELECT @SportsId = OI.DefaultSportsId, @OrgTimezone = OI.TimeZone FROM [dbo].[OrganizationInfo] as OI
			WHERE OI.OrganizationId = @OrgId
			AND OI.DeletedDate IS NULL;
	END;
		
	CREATE TABLE #Tmp_OrgPlayerInfo
	(RowNumber INT ,TotalCount INT, UserId INT, PlayerId INT, PlayerName VARCHAR(150), LastLogin datetime, Email VARCHAR(150),PhoneNumber VARCHAR(100), UserStatusId INT,UserStatusLookUp VARCHAR(100)
	, UserStatus VARCHAR(100), ContractStatusId INT, ContractStatusLookUp VARCHAR(100), ContractStatus VARCHAR(100)
	, Evaluation NUMERIC(9,2), Gender VARCHAR(1), BirthDate DATE,Age INT, NotesCount INT, GraduationYear SMALLINT
	, PreferredPosition VARCHAR(MAX), HitterType VARCHAR(MAX),  UserProfileImage VARCHAR(300), AssociateSeasons VARCHAR(1000),NumberofDocShared INT,PlayerRank INT, HasProfileImage BIT, OrgMembershipRegistrationId INT
	, HasProfileVideo BIT, IsOrgMember BIT, IsOrgMembershipBillPaid BIT, PendingOrgMembershipBillId INT
	,OrgMembershipFeeCategoryId INT, MembershipFeeCategoryName VARCHAR(300), MembershipFeeCategoryShortName VARCHAR(100)
	,MembershipFeeAmount NUMERIC(12,2), SeasonTeams VARCHAR(MAX), ProfileUpdateOnUtc DATETIME);
	
	CREATE TABLE #Tmp_OrgPlayerInfo1
	(RowNumber1 INT IDENTITY, RowNumber INT ,TotalCount INT, UserId INT, PlayerId INT, PlayerName VARCHAR(150), LastLogin datetime, Email VARCHAR(150),PhoneNumber VARCHAR(100), UserStatusId INT,UserStatusLookUp VARCHAR(100)
	, UserStatus VARCHAR(100), ContractStatusId INT, ContractStatusLookUp VARCHAR(100), ContractStatus VARCHAR(100)
	, Evaluation NUMERIC(9,2), Gender VARCHAR(1), BirthDate DATE,Age INT, NotesCount INT, GraduationYear SMALLINT
	, PreferredPosition VARCHAR(MAX), HitterType VARCHAR(MAX), UserProfileImage VARCHAR(300), AssociateSeasons VARCHAR(1000),NumberofDocShared INT,PlayerRank INT, HasProfileImage BIT, OrgMembershipRegistrationId INT
	, HasProfileVideo BIT, IsOrgMember BIT, IsOrgMembershipBillPaid BIT, PendingOrgMembershipBillId INT
	,OrgMembershipFeeCategoryId INT, MembershipFeeCategoryName VARCHAR(300), MembershipFeeCategoryShortName VARCHAR(100)
	,MembershipFeeAmount NUMERIC(12,2), SeasonTeams VARCHAR(MAX), ProfileUpdateOnUtc DATETIME);
	
	Select items AS UserStatus Into #Tmp_SelectedUserStatuses From SplitBy(@UserStatuses, ',')
	

	--ROW_NUMBER() OVER (ORDER BY '+ ISNULL(@Field,'UI.UserId') +' '+ ISNULL(@Dir,'ASC') +') RowNumber
	
	--Inserting Basic Info in Temp Table
	DECLARE @SQL VARCHAR(MAX) = 'WITH CTE AS 
	(SELECT	ROW_NUMBER() OVER (ORDER BY '+ 		
			(CASE
		 WHEN @Field = 'PlayerName'
		 THEN 'UI.FullName'
		 WHEN @Field = 'Gender'
		 THEN 'UP.Gender'
		 WHEN @Field = 'BirthDate'
		 THEN 'UP.BirthDate' --END) ,
		 WHEN @Field = 'GraduationYear'
		 THEN 'UP.HighSchoolGraduation' --END) ,
		 WHEN @Field = 'Evaluation'
		 THEN 'VLE.AverageScore' --END) ,
		 WHEN @Field = 'UserStatus'
		 THEN 'CS.StatusName' --END) ,
		 WHEN @Field = 'PlayerRank'
		 THEN 'ISNULL(P.PlayerRank,200)' --END) ,			
		 WHEN @Field = 'ContractStatus'
		 THEN 'CS_A.StatusName'
		 WHEN @Field = 'LastLogin'
		 THEN 'UI.LastLogin'
		 ELSE 'UI.FullName'
		 END)
				+' '+ ISNULL(@Dir,'ASC') +'
			) AS RowNumber			
		,COUNT(1) OVER () AS TotalCount
		,UI.UserId AS UserId
		,P.PlayerId As PlayerId
		,UI.FullName AS PlayerName
		,UI.LastLogin
		,UI.UserEmail AS Email
		,UP.PhoneNumber AS PhoneNumber
		,US.UserStatusId AS UserStatusId
		,CS.LookupName AS UserStatusLookUp
		,CS.StatusName As UserStatus
		,PLC.ContractStatusId AS ContractStatusId
		,CS_A.LookupName AS ContractStatusLookUp
		,CS_A.StatusName As ContractStatus
		,VLE.AverageScore AS Evaluation
		,UP.Gender As Gender
		,UP.BirthDate AS BirthDate
		,[dbo].[Fn.UserAge] (UI.UserId,P.SportsId) AS Age
		,(SELECT COUNT(*) FROM VWPlayerNotes where PlayerId = P.PlayerId)  AS NotesCount
		,UP.HighSchoolGraduation AS GraduationYear 
		,P.PlayerRank AS PlayerRank
		,(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '''' THEN '''+@RootURL + '''+UP.[UserProfileImage] ELSE '''' END) AS UserProfileImage
		,CAST((CASE WHEN (SELECT COUNT(*) FROM UserLibrary ULI WHERE ULI.UserId = UI.UserId
			AND ULI.ShowInProfile = 1	AND ULI.FileType = ''I''
			AND ULI.SportsId = ' + CAST(@SportsId  AS VARCHAR(10))+ ') > 0 THEN 1 ELSE 0 END) AS BIT) AS HasProfileImage 
		,OMR.OrgMembershipRegistrationId
		,CAST((CASE WHEN (SELECT COUNT(*) FROM UserLibrary ULV WHERE ULV.UserId = UI.UserId
			AND ULV.ShowInProfile = 1	AND ULV.FileType = ''V''
			AND ULV.SportsId = ' + CAST(@SportsId  AS VARCHAR(10))+ ') > 0 THEN 1 ELSE 0 END) AS BIT) AS HasProfileVideo
		,CAST((CASE WHEN OMR.OrgMembershipRegistrationId IS NULL THEN 0 ELSE 1 END) AS BIT) AS IsOrgMember
		,CAST((CASE WHEN pay.PlayerId IS NULL THEN 0 ELSE 1 END) AS BIT) AS IsOrgMembershipBillPaid
		,Bill.OrgMembershipBillId AS PendingOrgMembershipBillId
		, ISNULL(OMFC.OrgMembershipFeeCategoryId,0) AS OrgMembershipFeeCategoryId
		,ISNULL(OMFC.FeeCategory, '''') AS MembershipFeeCategoryName
		,ISNULL(OMFC.ShortName,'''') AS MembershipFeeCategoryShortName
		,ISNULL(OMR.TotalAmt,0) AS MembershipFeeAmount
		,ISNULL(UP.UpdatedDate,UP.CreatedDate) AS ProfileUpdateOnUtc 
	FROM 
		[dbo].[VW_UserProfile] UI WITH (NOLOCK)
	INNER JOIN
		[dbo].[UserProfile] UP WITH (NOLOCK)
		ON UP.UserId = UI.UserId
	INNER JOIN
		[dbo].[OrgPlayer] P	WITH (NOLOCK)
		ON UI.UserId = P.UserId		
	INNER JOIN	
		[dbo].[VWOrgUserlatestStatus] US
		ON P.OrganizationId = US.OrganizationId
		AND P.UserId = US.UserId
		AND US.EffectiveDate IS NOT NULL
	INNER JOIN
		[dbo].[ContractStatus] CS WITH (NOLOCK)
		ON US.UserStatusId = CS.StatusId
		AND CS.DeletedDate IS NULL
	INNER JOIN
		dbo.EditionCategory EC
		ON UI.EditionCategoryId = EC.EditionCategoryId
	INNER JOIN
		#Tmp_SelectedUserStatuses T
		ON CS.LookupName = T.UserStatus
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
			VWCurOrgMembershipRegistration OMR WITH (NOLOCK)
			ON OMR.OrganizationId = P.OrganizationId
			AND OMR.UserId = P.UserId
	LEFT JOIN
		OrgMembershipFeeCategory OMFC WITH (NOLOCK)
		ON OMFC.OrgMembershipFeeCategoryId = OMR.OrgMembershipFeeCategoryId
	LEFT JOIN
	(SELECT OP.PlayerId, OMP.PaidAmount
		FROM
			OrgMembershipPayment OMP 
		INNER JOIN
			OrgMembershipBill OMB
			ON OMB.OrgMembershipBillId = OMP.OrgMembershipBillId
		INNER JOIN
			VWCurOrgMembershipRegistration MR
			ON MR.OrgMembershipRegistrationId  = OMB.OrgMembershipRegistrationId
		INNER JOIN
			OrgPlayer OP
			ON OP.OrganizationId = MR.OrganizationId
			AND OP.UserId = MR.UserId
		WHERE
			CAST(GETUTCDATE() AS DATE) BETWEEN OMB.FromDate AND OMB.ToDate
			AND MR.OrganizationId = '+ CAST((CASE WHEN ISNULL(@OrgId,0) = 0 THEN  'MR.[OrganizationId]' ELSE  @OrgId  END) AS VARCHAR(10))
			+'AND OP.PlayerId = '+ (CASE WHEN ISNULL(@PlayerId,0) = 0 THEN 'OP.PlayerId' ELSE  CAST(@PlayerId AS VARCHAR(10)) END) +'
	) AS pay
	ON pay.PlayerId = P.PlayerId
	LEFT JOIN
	(SELECT  TOP 1 OP.PlayerId, OMB.OrgMembershipBillId
		FROM
			OrgMembershipBill OMB
		INNER JOIN 
			VWCurOrgMembershipRegistration MR
			ON MR.OrgMembershipRegistrationId  = OMB.OrgMembershipRegistrationId
		INNER JOIN
			OrgPlayer OP
			ON OP.OrganizationId = MR.OrganizationId
			AND OP.UserId = MR.UserId
		LEFT JOIN
			OrgMembershipPayment OMP 
			ON OMB.OrgMembershipBillId = OMP.OrgMembershipBillId
		WHERE
			(CAST(GETUTCDATE() AS DATE) BETWEEN OMB.FromDate AND OMB.ToDate OR CAST(GETUTCDATE() AS DATE) < OMB.FromDate)
			AND OMP.OrgMembershipPaymentId IS NULL
			AND MR.OrganizationId = '+ CAST((CASE WHEN ISNULL(@OrgId,0) = 0 THEN  'MR.[OrganizationId]' ELSE  @OrgId  END) AS VARCHAR(10))
			+'AND OP.PlayerId = '+ (CASE WHEN ISNULL(@PlayerId,0) = 0 THEN 'OP.PlayerId' ELSE  CAST(@PlayerId AS VARCHAR(10)) END) 
			+' ORDER BY OMB.OrgMembershipBillId DESC
	) AS BILL
	ON BILL.PlayerId = P.PlayerId
	WHERE 
		P.OrganizationId = '+ CAST((CASE WHEN ISNULL(@OrgId,0) = 0 THEN  'P.[OrganizationId]' ELSE  @OrgId  END) AS VARCHAR(10))
		+' AND P.PlayerId = '+ (CASE WHEN ISNULL(@PlayerId,0) = 0 THEN 'P.PlayerId' ELSE  CAST(@PlayerId AS VARCHAR(10)) END) 
		+' AND EC.ShortName =''PL'' '
		+' AND ( LOWER(UI.FullName) 
		LIKE ''%''+ LOWER('+(CASE WHEN  ISNULL(@PlayerName,'') = '' THEN 'LOWER(UI.FullName)' ELSE  '''' + @PlayerName + '''' END) +')  +''%'' '	
		+ ' OR LOWER(UI.FullName1) 
		LIKE ''%''+ LOWER('+(CASE WHEN  ISNULL(@PlayerName,'') = '' THEN 'LOWER(UI.FullName1)' ELSE  '''' + @PlayerName + '''' END) +')  +''%'' '
		+ ' OR LOWER(UI.LastName + '' '' + UI.FirstName) 
		LIKE ''%''+ LOWER('+(CASE WHEN  ISNULL(@PlayerName,'') = '' THEN 'LOWER(UI.LastName + '' '' + UI.FirstName)' ELSE  '''' + @PlayerName + '''' END) +')  +''%'' '
		+ ' OR LOWER(UI.UserEmail) 
		LIKE ''%''+ LOWER('+(CASE WHEN  ISNULL(@PlayerName,'') = '' THEN 'LOWER(UI.UserEmail)' ELSE  '''' + @PlayerName + '''' END) +')  +''%'')
		AND P.DeletedDate IS NULL
	)
	SELECT RowNumber, TotalCount,UserId, PlayerId, PlayerName,TSQLToolBox.DateTimeUtil.UDF_ConvertUtcToLocalByTimezoneIdentifier( '''+ @OrgTimeZone + ''', LastLogin),Email,PhoneNumber, UserStatusId, UserStatusLookUp, UserStatus,ContractStatusId
		, ContractStatusLookUp, ContractStatus, Evaluation ,Gender, BirthDate, Age, NotesCount, GraduationYear,  UserProfileImage, PlayerRank,HasProfileImage,OrgMembershipRegistrationId, HasProfileVideo, IsOrgMember
		,IsOrgMembershipBillPaid , PendingOrgMembershipBillId 
	,OrgMembershipFeeCategoryId , MembershipFeeCategoryName, MembershipFeeCategoryShortName
	,MembershipFeeAmount,ProfileUpdateOnUtc
		FROM CTE'
	
	/*WHERE 
		(' + CAST(@ShowAll AS VARCHAR) +' =1 OR (RowNumber > (('+ CAST(@PageNumber AS VARCHAR(4)) +'-1) * '+CAST(@PageSize AS VARCHAR(4))+')))
		AND  (('+ CAST(@ShowAll AS VARCHAR) +' = 1 OR RowNumber <= (('+CAST(@PageNumber AS VARCHAR(4))+'-1) * '+CAST(@PageSize AS VARCHAR(4))+') + '+CAST(@PageSize AS VARCHAR(4))+'))
	ORDER BY RowNumber';*/

	--SELECT @Sql as SQLQuery
	--EXECUTE sp_executeSQL      -- Dynamic T-SQL
    --      @SQL 
	
	 
	--return;
			
		INSERT  #Tmp_OrgPlayerInfo(RowNumber, TotalCount,UserId, PlayerId, PlayerName, LastLogin, Email,PhoneNumber, UserStatusId, UserStatusLookUp, UserStatus,ContractStatusId
		, ContractStatusLookUp, ContractStatus, Evaluation ,Gender, BirthDate,Age, NotesCount, GraduationYear,  UserProfileImage, PlayerRank,HasProfileImage,OrgMembershipRegistrationId, HasProfileVideo,IsOrgMember, IsOrgMembershipBillPaid
		,PendingOrgMembershipBillId,OrgMembershipFeeCategoryId,MembershipFeeCategoryName,MembershipFeeCategoryShortName
		, MembershipFeeAmount,ProfileUpdateOnUtc )
		EXEC (@SQL)
	--select * from #Tmp_OrgPlayerInfo;
	
	-- UPDATING Player's associate seasons (current and future)
	UPDATE 
		T
	SET 
		AssociateSeasons = CSV.SeasonName
	FROM #Tmp_OrgPlayerInfo T
	LEFT JOIN 
		(		
		SELECT 
			TP_A.PlayerId
			,SeasonName = 
			STUFF((SELECT ', ' + ISNULL(OS.SeasonName,'')
					FROM 
						#Tmp_OrgPlayerInfo TP						
					INNER JOIN 
						[dbo].[SeasonPlayer] SP WITH(NOLOCK)
						ON TP.PlayerId = SP.PlayerId
					INNER JOIN
						[dbo].[OrgSeason] OS WITH (NOLOCK)
						ON SP.SeasonId = OS.SeasonId
					WHERE
						SP.IsActive = 1
						AND OS.SeasonEndDate > @CurDate
						AND TP.PlayerId = TP_A.PlayerId
						AND SP.DeletedDate IS NULL
						AND OS.DeletedDate IS NULL						
				  FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'), 1, 2, '')
		FROM 
			#Tmp_OrgPlayerInfo TP_A			
		) CSV
	ON T.PlayerId = CSV.PlayerId
	
	
	IF @NonSeasonPlayerOnly = 1 AND  @IsOrgMemberOnly = 1 
	BEGIN
		INSERT INTO #Tmp_OrgPlayerInfo1 (RowNumber, TotalCount,UserId, PlayerId, PlayerName,LastLogin,Email,PhoneNumber, UserStatusId, UserStatusLookUp, UserStatus,ContractStatusId
		, ContractStatusLookUp, ContractStatus, Evaluation ,Gender, BirthDate,Age, NotesCount, GraduationYear,  UserProfileImage, PlayerRank,HasProfileImage,OrgMembershipRegistrationId, HasProfileVideo,IsOrgMember, IsOrgMembershipBillPaid
		,PendingOrgMembershipBillId,OrgMembershipFeeCategoryId,MembershipFeeCategoryName,MembershipFeeCategoryShortName
		, MembershipFeeAmount,AssociateSeasons,ProfileUpdateOnUtc )
		SELECT RowNumber, TotalCount,UserId, PlayerId, PlayerName,LastLogin,Email,PhoneNumber, UserStatusId, UserStatusLookUp, UserStatus,ContractStatusId
		, ContractStatusLookUp, ContractStatus, Evaluation ,Gender, BirthDate,Age, NotesCount, GraduationYear,  UserProfileImage, PlayerRank,HasProfileImage,OrgMembershipRegistrationId, HasProfileVideo,IsOrgMember, IsOrgMembershipBillPaid
		,PendingOrgMembershipBillId,OrgMembershipFeeCategoryId,MembershipFeeCategoryName,MembershipFeeCategoryShortName
		, MembershipFeeAmount,AssociateSeasons,ProfileUpdateOnUtc  FROM #Tmp_OrgPlayerInfo 
		WHERE AssociateSeasons IS NULL
		AND ISNULL(IsOrgMember,0) = 1
		ORDER BY RowNumber;
		
				
	END;
	ELSE IF @IsOrgMemberOnly = 1 AND @NonSeasonPlayerOnly = 0
	BEGIN
		INSERT INTO #Tmp_OrgPlayerInfo1 (RowNumber, TotalCount,UserId, PlayerId, PlayerName,LastLogin,Email,PhoneNumber, UserStatusId, UserStatusLookUp, UserStatus,ContractStatusId
		, ContractStatusLookUp, ContractStatus, Evaluation ,Gender, BirthDate,Age, NotesCount, GraduationYear,  UserProfileImage, PlayerRank,HasProfileImage,OrgMembershipRegistrationId, HasProfileVideo,IsOrgMember, IsOrgMembershipBillPaid
		,PendingOrgMembershipBillId,OrgMembershipFeeCategoryId,MembershipFeeCategoryName,MembershipFeeCategoryShortName
		, MembershipFeeAmount,AssociateSeasons,ProfileUpdateOnUtc )
		SELECT RowNumber, TotalCount,UserId, PlayerId, PlayerName,LastLogin,Email,PhoneNumber, UserStatusId, UserStatusLookUp, UserStatus,ContractStatusId
		, ContractStatusLookUp, ContractStatus, Evaluation ,Gender, BirthDate,Age, NotesCount, GraduationYear,  UserProfileImage, PlayerRank,HasProfileImage,OrgMembershipRegistrationId, HasProfileVideo,IsOrgMember, IsOrgMembershipBillPaid
		,PendingOrgMembershipBillId,OrgMembershipFeeCategoryId,MembershipFeeCategoryName,MembershipFeeCategoryShortName
		, MembershipFeeAmount,AssociateSeasons,ProfileUpdateOnUtc  FROM #Tmp_OrgPlayerInfo 
		WHERE ISNULL(IsOrgMember,0) = 1
		ORDER BY RowNumber;
		
		
	END;
	ELSE IF @NonSeasonPlayerOnly = 1 AND  @IsOrgMemberOnly = 0
	BEGIN
		INSERT INTO #Tmp_OrgPlayerInfo1 (RowNumber, TotalCount,UserId, PlayerId, PlayerName,LastLogin,Email,PhoneNumber, UserStatusId, UserStatusLookUp, UserStatus,ContractStatusId
		, ContractStatusLookUp, ContractStatus, Evaluation ,Gender, BirthDate,Age, NotesCount, GraduationYear,  UserProfileImage, PlayerRank,HasProfileImage,OrgMembershipRegistrationId, HasProfileVideo,IsOrgMember, IsOrgMembershipBillPaid
		,PendingOrgMembershipBillId,OrgMembershipFeeCategoryId,MembershipFeeCategoryName,MembershipFeeCategoryShortName
		, MembershipFeeAmount,AssociateSeasons,ProfileUpdateOnUtc )
		SELECT RowNumber, TotalCount,UserId, PlayerId, PlayerName,LastLogin,Email,PhoneNumber, UserStatusId, UserStatusLookUp, UserStatus,ContractStatusId
		, ContractStatusLookUp, ContractStatus, Evaluation ,Gender, BirthDate,Age, NotesCount, GraduationYear,  UserProfileImage, PlayerRank,HasProfileImage,OrgMembershipRegistrationId, HasProfileVideo,IsOrgMember, IsOrgMembershipBillPaid
		,PendingOrgMembershipBillId,OrgMembershipFeeCategoryId,MembershipFeeCategoryName,MembershipFeeCategoryShortName
		, MembershipFeeAmount,AssociateSeasons,ProfileUpdateOnUtc  FROM #Tmp_OrgPlayerInfo 
		WHERE AssociateSeasons IS NULL
		ORDER BY RowNumber;
			
	END;
	ELSE
	BEGIN
		INSERT INTO #Tmp_OrgPlayerInfo1 (RowNumber, TotalCount,UserId, PlayerId, PlayerName,LastLogin,Email,PhoneNumber, UserStatusId, UserStatusLookUp, UserStatus,ContractStatusId
		, ContractStatusLookUp, ContractStatus, Evaluation ,Gender, BirthDate,Age, NotesCount, GraduationYear,  UserProfileImage, PlayerRank,HasProfileImage,OrgMembershipRegistrationId, HasProfileVideo,IsOrgMember, IsOrgMembershipBillPaid
		,PendingOrgMembershipBillId,OrgMembershipFeeCategoryId,MembershipFeeCategoryName,MembershipFeeCategoryShortName
		, MembershipFeeAmount,AssociateSeasons,ProfileUpdateOnUtc )
		SELECT RowNumber, TotalCount,UserId, PlayerId, PlayerName,LastLogin,Email,PhoneNumber, UserStatusId, UserStatusLookUp, UserStatus,ContractStatusId
		, ContractStatusLookUp, ContractStatus, Evaluation ,Gender, BirthDate,Age, NotesCount, GraduationYear,  UserProfileImage, PlayerRank,HasProfileImage,OrgMembershipRegistrationId, HasProfileVideo,IsOrgMember, IsOrgMembershipBillPaid
		,PendingOrgMembershipBillId,OrgMembershipFeeCategoryId,MembershipFeeCategoryName,MembershipFeeCategoryShortName
		, MembershipFeeAmount,AssociateSeasons,ProfileUpdateOnUtc  FROM #Tmp_OrgPlayerInfo
		ORDER BY RowNumber
	END;
	
	
	--======= UPDATING SeasonTeams ========
	UPDATE
		T
	SET 
		SeasonTeams = ISNULL(SeasonTeamsJSON,'') 
	FROM 
		#Tmp_OrgPlayerInfo1 T
	LEFT JOIN
		(SELECT 
			OSTR_B.PlayerId
			,SeasonTeamsJSON =
				STUFF((SELECT ', '+  ISNULL(ST.SeasonTeamName,'') 
						FROM 
							[dbo].[OrgSeasonTeamRoster] OSTR_A WITH (NOLOCK)
						INNER JOIN
							[dbo].[OrgSeasonTeam] ST WITH (NOLOCK)
							ON OSTR_A.SeasonTeamId = ST.SeasonTeamId
						INNER JOIN
							[dbo].[OrgSeason] OS WITH (NOLOCK)
							ON ST.SeasonId = OS.SeasonId
						INNER JOIN
							#Tmp_OrgPlayerInfo1 P
							ON OSTR_A.PlayerId = P.PlayerId
						WHERE 
							OSTR_A.PlayerId = OSTR_B.PlayerId
							AND OS.SeasonEndDate > @CurDate 
							AND OSTR_A.DeletedDate IS NULL
							AND OS.DeletedDate IS NULL	
							AND ST.DeletedDate IS NULL
						FOR XML PATH (''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),1,2,'')
		FROM 
			[dbo].[OrgSeasonTeamRoster] OSTR_B WITH (NOLOCK)
		INNER JOIN
			#Tmp_OrgPlayerInfo1 P_B
			ON OSTR_B.PlayerId = P_B.PlayerId
		WHERE 
			OSTR_B.DeletedDate IS NULL
		GROUP BY 
			OSTR_B.PlayerId) E
		ON T.PlayerId = E.PlayerId	

	UPDATE #Tmp_OrgPlayerInfo1
	SET
		PreferredPosition = '[]'
		,HitterType = '[]'
		
	UPDATE 
		T
	SET
		T.NumberOfDocShared = ISNULL(VU.NumberOfDocShared,0)
	FROM
		#Tmp_OrgPlayerInfo1 T
	LEFT JOIN
		VWUserDocSharedCnt VU
		ON T.UserId = VU.UserId
		AND	VU.OrganizationId = @OrgId;
	
	--=========== paging =========
	SELECT * FROM #Tmp_OrgPlayerInfo1
	WHERE 
		(@ShowAll =1 OR (RowNumber1 > ((@PageNumber-1) * @PageSize)))
		AND  ((@ShowAll = 1 OR RowNumber1 <=((@PageNumber-1) * @PageSize) +@PageSize));
		
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #Tmp_OrgPlayerInfo1
	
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