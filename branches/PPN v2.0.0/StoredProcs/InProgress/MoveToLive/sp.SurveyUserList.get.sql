
/* THIS PROCEDURE IS USED TO LIST THE UserList of the Survey
Created by:      Manoj Kumar Shrestha
Created Date:    06-APR-2016
Desc:            To Get Data From [dbo].[EventMeta], [Survey], [UserSurvey]
Test: 

EXEC [dbo].[sp.SurveyUserList.get]
	@EventMetaId 	= 817663
	,@SurveyId 	 = 5036
	,@PageNumber  = 1
	,@ShowDeleted  = 0
	,@PageSize  = 100
	,@ShowAll  = 0

*/

/*
Updated By:
Change Log Date:  15-Sep-2017
Desc: 

*/

ALTER PROCEDURE [dbo].[sp.SurveyUserList.get]
(
	@EventMetaId 	BIGINT = 0
	,@SurveyId 		INT = 0
	,@RootUrl VARCHAR(200) = ''
	,@RequestingUserId INT = NULL
	,@Field 	VARCHAR(40)=''
	,@Dir		VARCHAR(5)=''
	,@PageNumber INT = 1
	,@ShowDeleted SMALLINT = 0
	,@PageSize INT = 1
	,@ShowAll INT = 1
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @TotalRecords INT = 0;
	
	IF ISNULL(@EventMetaId,0) = 0 OR ISNULL(@SurveyId,0) = 0
	BEGIN
		RETURN(1);
	END;
	
	IF NOT EXISTS (SELECT 1 FROM EventMeta WHERE EventMetaId = @EventMetaId AND SurveyId = @SurveyId)
	BEGIN
		RETURN(1);
	END;

	DECLARE @IsSignUpRequired BIT;
	
	--========== SELECTING USERS TO BE INVOLVED IN SURVEY
	SELECT @IsSignUpRequired = IsSignUpRequired, @SurveyId = SurveyId
	FROM
		[dbo].[EventMeta] WITH (NOLOCK)
	WHERE 
		EventMetaId = @EventMetaId;
		
	CREATE TABLE #Tmp_Users (Id INT)		
	
	IF @IsSignUpRequired = 1 
	BEGIN
		INSERT INTO #Tmp_Users (Id)
		SELECT IA.UserId AS Id
		FROM
			[dbo].[InviteesAttendance] IA WITH (NOLOCK)
		INNER JOIN
			[dbo].[UserInfo] UI WITH (NOLOCK)
			ON UI.UserId = IA.UserId
		INNER JOIN
			[dbo].[EditionCategory] EC WITH (NOLOCK)
			ON EC.EditionCategoryid = UI.EditionCategoryId
		WHERE
			IA.EventMetaId = @EventMetaId
			AND EC.ShortName = 'PL'
			AND IA.DeletedDate IS NULL;
		
	END;
	ELSE
	BEGIN
		INSERT INTO #Tmp_Users (Id)
		SELECT OP.UserId AS Id
		FROM
			EventInvitees EI WITH (NOLOCK)
		INNER JOIN
			OrgPlayer OP WITH (NOLOCK)
			ON OP.PlayerId = EI.InviteeCode
		WHERE
			EI.EventMetaId = @EventMetaId
			AND EI.InviteeType = 'P'			
			AND EI.DeletedDate IS NULL
		UNION
		SELECT OP.UserId AS Id
		FROM
			EventInvitees EI WITH (NOLOCK)
		INNER JOIN
			OrgSeasonTeamRoster OST WITH (NOLOCK)
			ON OST.SeasonTeamId = EI.InviteeCode
		INNER JOIN
			OrgPlayer OP WITH (NOLOCK)
			ON OP.PlayerId = OST.PlayerId
		WHERE
			EI.EventMetaId = @EventMetaId
			AND EI.InviteeType = 'T'			
			AND OST.DeletedDate IS NULL
			AND EI.DeletedDate IS NULL
		UNION  -- group invitees case
		SELECT OP.UserId AS Id
		FROM
			EventInvitees EI WITH (NOLOCK)
		INNER JOIN
			OrgGroup OG WITH (NOLOCK)
			ON OG.OrgGroupId = EI.InviteeCode
		INNER JOIN
			OrgGroupMember OGM WITH (NOLOCK)
			ON OGM.OrgGroupId = OG.OrgGroupId
		INNER JOIN
			OrgPlayer OP WITH (NOLOCK)
			ON OP.OrganizationId = OG.OrganizationId
			AND OP.UserId = OGM.UserId
		WHERE
			EI.EventMetaId = @EventMetaId
			AND EI.InviteeType = 'G'			
			AND OGM.DeletedDate IS NULL
			AND EI.DeletedDate IS NULL
		UNION -- Team Event Case
		SELECT OP.UserId AS Id
		FROM
			EventMeta E WITH (NOLOCK)
		INNER JOIN
			OrgSeasonTeamRoster OST WITH (NOLOCK)
			ON OST.SeasonTeamId = E.SeasonTeamId
		INNER JOIN
			OrgPlayer OP WITH (NOLOCK)
			ON OP.PlayerId = OST.PlayerId
		WHERE
			E.EventMetaId = @EventMetaId
			AND E.IsTeamEvent = 1			
			AND OST.DeletedDate IS NULL
			AND E.DeletedDate IS NULL
		UNION
		SELECT IA.UserId AS Id
		FROM
			[dbo].[InviteesAttendance] IA WITH (NOLOCK)
		INNER JOIN
			[dbo].[UserInfo] UI WITH (NOLOCK)
			ON UI.UserId = IA.UserId
		INNER JOIN
			[dbo].[EditionCategory] EC WITH (NOLOCK)
			ON EC.EditionCategoryid = UI.EditionCategoryId
		WHERE
			IA.EventMetaId = @EventMetaId
			AND EC.ShortName = 'PL'
			AND IA.DeletedDate IS NULL;		
	END;

	-- If coach takes survey of players (no invitees case), then get UserId of those users whose survey was done by coach but are not in Invitees and EventAttendance
	INSERT INTO #Tmp_Users (Id)
		SELECT US.UserId
		FROM
			[dbo].[UserSurvey] US WITH (NOLOCK)
		WHERE
			US.EventMetaId = @EventMetaId
			AND US.SurveyId = @SurveyId
			AND US.UserId NOT IN (SELECT Id FROM #Tmp_Users)
	
	SELECT
		ISNULL(US.UserSurveyId,0) AS UserSurveyId
		,UI.UserId	AS UserId
		,(UI.FullName) AS UserFullName
		, (CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' 
				THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage 
		,(CASE WHEN IA.IsSurveySkipped = 1 THEN 'Skipped' WHEN (SELECT  COUNT(*) FROM [dbo].[UserSurveyAns] WHERE UserSurveyId = US.UserSurveyId) = 0 THEN 'Not Started' ELSE 'Completed' END) AS SurveyStatus
		--, (CASE WHEN US.IsSubmitted = 1 THEN 'Completed' WHEN IA.IsSurveySkipped = 1 THEN 'Skipped' ELSE 'Not Started' END) AS SurveyStatus
		,ISNULL(US.IsSubmitted,0) AS IsSubmitted
		,ISNULL(US.CreatedDate,US.UpdatedDate) AS SubmittedDate
	INTO #Tmp_SurveyUserList
	FROM
		#Tmp_Users T
	INNER JOIN
		[dbo].[VW_UserProfile] UI WITH (NOLOCK)
		ON T.Id = UI.UserId
	INNER JOIN
		[dbo].[UserProfile] UP WITH (NOLOCK)
		ON UI.UserId = UP.UserId
	LEFT JOIN
		InviteesAttendance IA 
		ON IA.UserId = T.Id
		AND IA.EventMetaId = @EventMetaId
		AND IA.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[UserSurvey] US WITH (NOLOCK)
		ON US.UserId = T.Id
		AND US.EventMetaId = @EventMetaId
		AND US.SurveyId = @SurveyId
		AND US.DeletedDate IS NULL
	/*LEFT JOIN
		(SELECT UserSurveyId, COUNT(*) AS CNT FROM [dbo].[UserSurveyAns] WITH (NOLOCK)
			GROUP BY UserSurveyId) USA
		ON US.UserSurveyId = USA.UserSurveyId
		
		
	LEFT JOIN
		(SELECT US1.UserId, US1.IsSubmitted, US1.CreatedDate , US1.UpdatedDate, US1.EventMetaId,US1.UserSurveyId
		 FROM
			[dbo].[UserSurvey] US1 WITH (NOLOCK)		
		INNER JOIN
			[dbo].[UserSurveyAns] USA WITH (NOLOCK)
			ON US1.UserSurveyId = USA.UserSurveyId
		WHERE
			US1.EventMetaId = @EventMetaId
			GROUP BY US1.UserId, US1.IsSubmitted, US1.CreatedDate , ISNULL(US1.UpdatedDate,''), US1.EventMetaId,US1.UserSurveyId) US
		ON US.UserId = T.UserId*/
	
	
		
	--==========
	SELECT * INTO #Tmp_SurveyUserList1 FROM #Tmp_SurveyUserList WHERE 1 = 0;
	
	ALTER TABLE #Tmp_SurveyUserList1 ADD RowNumber INT IDENTITY;
	
	
	DECLARE @SQL NVARCHAR(MAX) = N'INSERT INTO #Tmp_SurveyUserList1
									SELECT *
									FROM #Tmp_SurveyUserList ORDER BY '
									+(CASE WHEN ISNULL(@Field,'') = '' THEN 'UserFullName' ELSE @Field END) + ' '+
										(CASE WHEN ISNULL(@Dir,'') = '' THEN 'ASC' ELSE @Dir END)

	--print @sql
									
	EXECUTE sp_executeSQL      -- Dynamic T-SQL
            @SQL		
	
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #Tmp_SurveyUserList1;
	
	
	--PAGINATION AS PER GIVEN PARAMETER
	SELECT * FROM #Tmp_SurveyUserList1
	WHERE (@ShowAll= 1 OR (RowNumber > ((@PageNumber - 1) * @PageSize))) 
		AND (@ShowAll = 1 OR ( RowNumber <= (@PageNumber * @PageSize)));

	IF (ISNULL(@ShowAll,0) <> 1)
	BEGIN
		 SELECT
			 @PageNumber AS PageNumber
			 ,@PageSize AS PageSize
			 ,@TotalRecords AS TotalRecords
			 ,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END

	DROP TABLE #Tmp_SurveyUserList;
	DROP TABLE #Tmp_SurveyUserList1;

END;