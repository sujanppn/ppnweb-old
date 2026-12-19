/*THIS PROCEDURE IS USED TO LIST THE PLAYER WHO ARE INVITED FOR TRYOUT
@Created By: Manoj Kumar Shrestha
Created Date: 1-JUL-2015
Test: 

	EXEC [dbo].[sp.TryoutPlayer.Get_V2]
	@EventMetaId	= 4294
	,@RequestingUserId = 3
	,@SportsId	= 1
	,@SearchText = NULL
	,@PositionIdList = NULL
	,@Field = ''
	,@Direction = ''
	,@RootUrl = 'http://localhost'
	,@PageNumber  = 1
	,@ShowDeleted  = 0
	,@PageSize  = 100
	,@ShowAll  = 1
	,@AllInvitees = 0
	,@TryoutAttendOnly = 0
	
*/

/*
Updated By: Manoj Kumar Shrestha
Change Log Date: 23-May-2016 
Desc: @TryoutAttendOnly parameter added: to get Attend user in list
*/

ALTER PROCEDURE [dbo].[sp.TryoutPlayer.Get_V2]
(
	@EventMetaId	BIGINT
	,@RequestingUserId INT
	,@SportsId		INT = NULL
	,@SearchText VARCHAR(200) = '' -- Search by FirstName or LastName
	,@PositionIdList VARCHAR(200)
	,@AllInvitees	BIT	= 0			--========== '1' for invitees in tryout with status pending and joined , '0' for joined invitees only
	,@PlayerAgeFrom SMALLINT = NULL
	,@PlayerAgeTo 	SMALLINT = NULL
	,@GraduationFrom SMALLINT = NULL
	,@GraduationTo 	 SMALLINT = NULL
	,@Field				VARCHAR(50) = NULL
	,@Direction			VARCHAR(6) = NULL
	,@RootUrl VARCHAR(200) = ''
	,@TryoutAttendOnly	BIT = 0
	,@PageNumber INT = 1
	,@ShowDeleted SMALLINT = 0
	,@PageSize INT = 1
	,@ShowAll INT = 1
)
AS
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @OwnerOrganizationId INT, @MaxRowNumber INT;
	DECLARE @TotalRecords INT = 0,@IsSignUpRequired INT;	
	
	IF NOT EXISTS (SELECT 1 FROM [dbo].[EventMeta] EM WITH (NOLOCK)
						INNER JOIN 
							[dbo].[ProgramType] PT WITH (NOLOCK)
							ON EM.ProgramTypeCode = PT.ProgramTypeCode
						WHERE 
							EM.EventMetaId = @EventMetaId
							AND PT.IsEvaluationRequired = 1)
		BEGIN
			RETURN;
		END;
		
	IF @GraduationFrom IS NULL AND @GraduationTo IS NOT NULL 
	BEGIN
		SET @GraduationFrom  = @GraduationTo;
	END;
	ELSE IF @GraduationFrom IS NOT NULL AND @GraduationTo IS  NULL 
	BEGIN
		SET @GraduationTo  = @GraduationFrom;
	END;
	
	IF @PlayerAgeFrom IS NULL AND @PlayerAgeTo IS NOT NULL 
	BEGIN
		SET @PlayerAgeFrom  = @PlayerAgeTo;
	END;
	ELSE IF @PlayerAgeFrom IS NOT NULL AND @PlayerAgeTo IS NULL 
	BEGIN
		SET @PlayerAgeTo = @PlayerAgeFrom;
	END;
	
	
	-- SELECTING OWNER USER OF EVENT
	SELECT OwnerUserId AS UserId
	INTO #TmpUser
	FROM 
		[dbo].[EventMeta] WITH (NOLOCK)
	WHERE EventMetaId = @EventMetaId
	AND DeletedDate IS NULL;
	
	-- SELECTING ASSIGNED COACH OF EVENT
	INSERT INTO #TmpUser (UserId)
	SELECT OC.UserId
	FROM
		[dbo].[EventCoach] EC WITH (NOLOCK)
	INNER JOIN
		[dbo].[OrganizationCoach] OC WITH (NOLOCK)
		ON EC.CoachId = OC.CoachId
	WHERE 
		EC.EventMetaId = @EventMetaId
		AND EC.DeletedDate IS NULL
		AND OC.DeletedDate IS NULL;
		
	-- SELECTING OwnerOrganization
	SELECT @OwnerOrganizationId = OwnerOrganizationId
	FROM 
		[dbo].[EventMeta] WITH (NOLOCK)
	WHERE EventMetaId = @EventMetaId
	AND DeletedDate IS NULL;
	
	Declare @IsPlayer BIT = 0
	-- SELECTING ADMIN AND REGIONAL COACH OF THE EVENT CREATED ORGANIZATION
	IF @OwnerOrganizationId IS NOT NULL
	BEGIN
		INSERT INTO #TmpUser (UserId)
		SELECT OUR.UserId
		FROM 
			[dbo].[OrganizationUserRoles] OUR WITH (NOLOCK)
		INNER JOIN
			[dbo].[UserRole] UR WITH (NOLOCK)
			ON OUR.UserRoleId = UR.UserRoleId
		WHERE 
			OUR.OrganizationId = @OwnerOrganizationId
			AND UR.RoleName IN ('Org_Admin','Org_Executive')
			AND OUR.DeletedDate IS NULL
			AND UR.DeletedDate IS NULL;
	END

	DECLARE @UserEditionCategory VARCHAR(30) = ''
	SELECT @UserEditionCategory = EC.EditionCategoryName FROM UserInfo UI 
		JOIN
	EditionCategory EC ON UI.EditionCategoryId = EC.EditionCategoryId
	WHERE 
		UI.UserId = @RequestingUserId 
		AND UI.DeletedDate IS NULL AND EC.DeletedDate IS NULL
	IF @UserEditionCategory = 'Player'
	BEGIN
		SET @IsPlayer = 1
		INSERT INTO #TmpUser (UserId)
		VALUES (@RequestingUserId)
	END
		
	-- CHECKING FOR Requesting User Permission
	IF @RequestingUserId IN ( SELECT UserId FROM #TmpUser)
		BEGIN
			-- CHECKING FOR SPORTS TYPE
			IF	@SportsId IS NULL
			BEGIN
				Select @SportsId = OI.DefaultSportsId from EventMeta EM WITH (NOLOCK)
				INNER JOIN 
					OrganizationInfo OI WITH (NOLOCK) 
					ON OI.OrganizationId  = EM.OwnerOrganizationId
				Where EventMetaId = @EventMetaId 
					AND EM.DeletedDate IS NULL 
					AND OI.DeletedDate IS NULL
			END
			
			SELECT @IsSignUpRequired = IsSignUpRequired
			FROM
				[dbo].[EventMeta] WITH (NOLOCK)
			WHERE
				EventMetaId = @EventMetaId 

			PRINT @IsSignUpRequired
			
			Select CAST(Items as int) as PositionId into #TmpPosition from [dbo].SplitBy(@PositionIdList, ',');
			
			CREATE TABLE #TmpTryoutPlayer (RowNumber INT,TryOutId INT, UserId INT, FullName VARCHAR(300), TryOutNumber INT
			, JerseyNumber VARCHAR(3), Age INT
			, GraduationYear INT,PositionId INT, PositionName VARCHAR(60),LatestPositionId INT, LatestPositionName VARCHAR(60),OtherPosition VARCHAR(MAX), SeasonTeamName VARCHAR(100), InviteStatus VARCHAR(1),
			 PlayingCategoryName VARCHAR(60), Ratings NUMERIC(9,2), ContractStatusName VARCHAR(60), HasAttended BIT, UserProfileImage VARCHAR(1000));
			
			CREATE TABLE #TmpTryoutPlayerSorted (RowNumber INT IDENTITY,  TryOutId INT, UserId INT, FullName VARCHAR(300), TryOutNumber INT
			, JerseyNumber VARCHAR(3), Age INT
			, GraduationYear INT, PositionId INT,PositionName VARCHAR(60),LatestPositionId INT, LatestPositionName VARCHAR(60),OtherPosition VARCHAR(MAX), SeasonTeamName VARCHAR(100), InviteStatus VARCHAR(1),
			 PlayingCategoryName VARCHAR(60), Ratings NUMERIC(9,2), ContractStatusName VARCHAR(60), HasAttended BIT,UserProfileImage VARCHAR(1000));
			 
			 SET @SearchText = ISNULL(@SearchText,'');
			
			IF @IsSignUpRequired = 1
			BEGIN
				INSERT INTO #TmpTryoutPlayer(RowNumber, TryoutId, UserId, FullName, TryOutNumber, JerseyNumber, Age, GraduationYear,PositionId,PositionName,LatestPositionId,LatestPositionName,OtherPosition
				,SeasonTeamName, InviteStatus, PlayingCategoryName, Ratings, ContractStatusName, HasAttended, UserProfileImage)
				SELECT 
					(ROW_NUMBER() OVER (ORDER BY UI.UserId)) AS RowNumber
					, T.TryoutId AS TryOutId
					, UI.UserId AS UserId
					,UI.FullName As FullName
					, T.TryoutNumber AS TryOutNumber
					, (SELECT PJ.JerseyNumber FROM VWPlayerJersey PJ INNER JOIN OrgPlayer OP ON OP.PlayerId = PJ.PlayerId
						WHERE OP.UserId = UI.UserId AND OP.OrganizationId = EM.OwnerOrganizationId) AS JerseyNumber
					,[dbo].[Fn.UserAge] (UI.UserId,@SportsId) AS Age
					, UP.HighSchoolGraduation AS GraduationYear
					, (CASE WHEN TC.OfferedPositionId IS NULL THEN 
						(SELECT PositionId FROM PlayerPosition PD 
							WHERE PD.UserId = UI.UserId 
							AND PD.SportsId = OI.DefaultSportsId 
							AND PD.DisplayOrder = 1
							AND PD.DeletedDate IS NULL) 
						ELSE TC.OfferedPositionId END) AS PositionId
					,(CASE WHEN TC.OfferedPositionId IS NULL THEN  
						(SELECT ShortName FROM [dbo].Position P1 WITH (NOLOCK)
							INNER JOIN PlayerPosition PD 
							ON PD.PositionId = P1.PositionId 
							WHERE PD.UserId = UI.UserId 
							AND PD.SportsId = OI.DefaultSportsId
							AND PD.DisplayOrder = 1
							AND PD.DeletedDate IS NULL) 
						ELSE (SELECT ShortName FROM [dbo].Position WITH (NOLOCK) 
						WHERE PositionId = TC.OfferedPositionId) END) AS PositionName
					, [dbo].[Fn.SeasonTeam.GetPrimaryPosition] (UI.UserId, ([dbo].[Fn.PlayerLatestTeam.Organizationwise] (UI.UserId, EM.OwnerOrganizationId))) AS LatestPositionId
					,(SELECT ShortName FROM [dbo].Position WITH (NOLOCK) WHERE PositionId 
						= ([dbo].[Fn.SeasonTeam.GetPrimaryPosition] (UI.UserId, ([dbo].[Fn.PlayerLatestTeam.Organizationwise] (UI.UserId, EM.OwnerOrganizationId))))) AS LatestPositionName
					,ISNULL((SELECT STUFF((SELECT ', ' 
							 + P.ShortName 
						FROM 
							TryoutPosition TP
						INNER JOIN
							Position P
							ON P.PositionId = TP.PositionId
						WHERE
							TP.TryoutContractId = TC.TryoutContractId
							AND TP.DeletedDate IS NULL
						FOR XML PATH ('') , root('MyString'), type 
								 ).value('/MyString[1]','varchar(max)'),1,2,'')),'')  AS OtherPosition	
					
					/*, (CASE WHEN CS.StatusId IS NULL THEN ([dbo].[Fn.PlayerLatestTeam.Organizationwise] (UI.UserId, EM.OwnerOrganizationId))
						ELSE NULL END)AS SeasonTeamId*/
					/*, (CASE WHEN CS.StatusId IS NULL THEN  (Select SeasonTeamName FROM [dbo].[OrgSeasonTeam] WITH (NOLOCK) WHERE SeasonTeamId 
							= ([dbo].[Fn.PlayerLatestTeam.Organizationwise] (UI.UserId, EM.OwnerOrganizationId)))
						ELSE NULL END )As SeasonTeamName*/
					,(Select SeasonTeamName FROM [dbo].[OrgSeasonTeam] WITH (NOLOCK) WHERE SeasonTeamId 
							= ([dbo].[Fn.PlayerLatestTeam.Organizationwise] (UI.UserId, EM.OwnerOrganizationId))) AS SeasonTeamName
					, T.InviteStatus AS InviteStatus
					/*, (CASE WHEN CS.StatusId IS NULL THEN (Select PlayingCategoryId FROM [dbo].[OrgSeaonTeam] WITH (NOLOCK) WHERE SeasonTeamId 
							= ([dbo].[Fn.PlayerLatestTeam.Organizationwise] (UI.UserId, EM.OwnerOrganization)))
						ELSE NULL END )AS PlayingCategoryId */
					, (Select PlayingCategoryName FROM [dbo].[OrgSeasonTeam] O WITH (NOLOCK)
						INNER JOIN [dbo].[PlayingCategory] PC WITH (NOLOCK)
							ON O.PlayingCategoryId = PC.PlayingCategoryId  WHERE SeasonTeamId 
							= ([dbo].[Fn.PlayerLatestTeam.Organizationwise] (UI.UserId, EM.OwnerOrganizationId))) AS PlayingCategoryName
					, T.AverageScore AS Ratings
					--, CS.StatusId AS ContractStatusId
					, CS.StatusName AS ContractStatusName
					, ISNULL(IA.AttendanceFlag, 0) AS HasAttended
					,ISNULL((CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END),'') AS UserProfileImage
				FROM 
					[dbo].[TryOuts] T WITH (NOLOCK)
				INNER JOIN
					[dbo].[EventMeta] EM WITH (NOLOCK)
					ON T.EventMetaId = EM.EventMetaId
				INNER JOIN
					dbo.OrganizationInfo OI
					ON OI.OrganizationId = EM.OwnerOrganizationId
				INNER JOIN
					[dbo].[VW_UserProfile] UI WITH (NOLOCK)
					ON T.UserId = UI.UserId
				LEFT JOIN 
					[dbo].[UserProfile] UP WITH (NOLOCK)
					ON UI.UserId = UP.UserId
				LEFT JOIN
					[dbo].[TryoutContract] TC WITH (NOLOCK)
					ON T.TryoutId = TC.TryoutId
				LEFT JOIN
					(SELECT StatusId, StatusName FROM [dbo].[ContractStatus] WITH (NOLOCK)
						WHERE UseFor = 'evaluation') CS
					ON TC.ContractStatusId = CS.StatusId
				LEFT JOIN InviteesAttendance IA WITH (NOLOCK) 
					ON T.UserId = IA.UserID AND T.EventMetaId = IA.EventMetaId AND IA.DeletedDate IS NULL
				WHERE 
					T.EventMetaId = @EventMetaId
					AND ISNULL(IA.AttendanceFlag,0) = (CASE WHEN (@TryoutAttendonly = 1 AND EM.CheckAttendance = 1) THEN 1 ELSE ISNULL(IA.AttendanceFlag,0) END)
					AND UI.EditionCategoryShortName = 'PL'
					AND (@IsPlayer = 0 OR T.UserId = @RequestingUserId)
					AND T.InviteStatus = (CASE WHEN @TryoutAttendonly = 1 THEN 'J' ELSE (CASE WHEN ISNULL(@AllInvitees,0) = 0 THEN 'J' ELSE T.InviteStatus END) END)
					AND (UI.FirstName LIKE '%' + @SearchText + '%' OR UI.LastName LIKE '%' + @SearchText + '%' OR T.TryoutNumber LIKE '%' + @SearchText + '%')
					AND ISNULL(UP.HighSchoolGraduation,0) BETWEEN ISNULL(@GraduationFrom,ISNULL(UP.HighSchoolGraduation,0) ) 
							AND ISNULL(@GraduationTo,ISNULL(UP.HighSchoolGraduation,0) )
					--AND (ISNULL(@PositionId, 0) = 0 OR TC.OfferedPositionId = @PositionId)
					AND T.DeletedDate IS NULL;
			END;
			ELSE
			BEGIN
				PRINT 'ELSE'
				INSERT INTO #TmpTryoutPlayer(RowNumber, TryoutId, UserId, FullName, TryOutNumber, JerseyNumber, Age, GraduationYear,PositionId,PositionName,LatestPositionId,LatestPositionName,OtherPosition
				,SeasonTeamName, InviteStatus, PlayingCategoryName, Ratings, ContractStatusName, HasAttended, UserProfileImage)
				SELECT 
					(ROW_NUMBER() OVER (ORDER BY UI.UserId)) AS RowNumber
					, T.TryoutId AS TryOutId
					, UI.UserId AS UserId
					,UI.FullName As FullName
					, T.TryoutNumber AS TryOutNumber
					, (SELECT PJ.JerseyNumber FROM VWPlayerJersey PJ INNER JOIN OrgPlayer OP ON OP.PlayerId = PJ.PlayerId
						WHERE OP.UserId = UI.UserId AND OP.OrganizationId = EM.OwnerOrganizationId) AS JerseyNumber
					,[dbo].[Fn.UserAge] (UI.UserId,@SportsId) AS Age
					, UP.HighSchoolGraduation AS GraduationYear
					, (CASE WHEN TC.OfferedPositionId IS NULL THEN 
						(SELECT PositionId FROM PlayerPosition PD 
							WHERE PD.UserId = UI.UserId 
							AND PD.SportsId = OI.DefaultSportsId 
							AND PD.DisplayOrder = 1
							AND PD.DeletedDate IS NULL) 
						ELSE TC.OfferedPositionId END) AS PositionId
					,(CASE WHEN TC.OfferedPositionId IS NULL THEN  
						(SELECT ShortName FROM [dbo].Position P1 WITH (NOLOCK)
							INNER JOIN PlayerPosition PD 
							ON PD.PositionId = P1.PositionId 
							WHERE PD.UserId = UI.UserId 
							AND PD.SportsId = OI.DefaultSportsId
							AND PD.DisplayOrder = 1
							AND PD.DeletedDate IS NULL) 
						ELSE (SELECT ShortName FROM [dbo].Position WITH (NOLOCK) 
						WHERE PositionId = TC.OfferedPositionId) END) AS PositionName
					, [dbo].[Fn.SeasonTeam.GetPrimaryPosition] 
						(UI.UserId, ([dbo].[Fn.PlayerLatestTeam.Organizationwise] (UI.UserId, EM.OwnerOrganizationId))) 
							AS LatestPositionId
					,(SELECT ShortName FROM [dbo].Position WITH (NOLOCK) 
						WHERE PositionId 
						= ([dbo].[Fn.SeasonTeam.GetPrimaryPosition] (UI.UserId, ([dbo].[Fn.PlayerLatestTeam.Organizationwise] (UI.UserId, EM.OwnerOrganizationId))))) AS LatestPositionName
					, ISNULL((SELECT STUFF((SELECT ', ' 
							+ P.ShortName 
						FROM 
							TryoutPosition TP
						INNER JOIN
							Position P
							ON P.PositionId = TP.PositionId
						WHERE
							TP.TryoutContractId = TC.TryoutContractId
							AND TP.DeletedDate IS NULL
						FOR XML PATH ('') , root('MyString'), type 
								 ).value('/MyString[1]','varchar(max)'),1,2,'')),'')  AS OtherPosition
					/*, (CASE WHEN CS.StatusId IS NULL THEN ([dbo].[Fn.PlayerLatestTeam.Organizationwise] (UI.UserId, EM.OwnerOrganizationId))
						ELSE NULL END)AS SeasonTeamId*/
					/*, (CASE WHEN CS.StatusId IS NULL THEN  (Select SeasonTeamName FROM [dbo].[OrgSeasonTeam] WITH (NOLOCK) WHERE SeasonTeamId 
							= ([dbo].[Fn.PlayerLatestTeam.Organizationwise] (UI.UserId, EM.OwnerOrganizationId)))
						ELSE NULL END )As SeasonTeamName*/
					,(Select SeasonTeamName FROM [dbo].[OrgSeasonTeam] WITH (NOLOCK) WHERE SeasonTeamId 
							= ([dbo].[Fn.PlayerLatestTeam.Organizationwise] (UI.UserId, EM.OwnerOrganizationId))) AS SeasonTeamName
					, T.InviteStatus AS InviteStatus
					/*, (CASE WHEN CS.StatusId IS NULL THEN (Select PlayingCategoryId FROM [dbo].[OrgSeaonTeam] WITH (NOLOCK) WHERE SeasonTeamId 
							= ([dbo].[Fn.PlayerLatestTeam.Organizationwise] (UI.UserId, EM.OwnerOrganization)))
						ELSE NULL END )AS PlayingCategoryId */
					,(Select PlayingCategoryName FROM [dbo].[OrgSeasonTeam] O WITH (NOLOCK)
						INNER JOIN [dbo].[PlayingCategory] PC WITH (NOLOCK)
							ON O.PlayingCategoryId = PC.PlayingCategoryId  WHERE SeasonTeamId 
							= ([dbo].[Fn.PlayerLatestTeam.Organizationwise] (UI.UserId, EM.OwnerOrganizationId))) AS PlayingCategoryName
					, T.AverageScore AS Ratings
					--, CS.StatusId AS ContractStatusId
					, CS.StatusName AS ContractStatusName
					, ISNULL(IA.AttendanceFlag, 0) AS HasAttended
					,ISNULL((CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END),'') AS UserProfileImage
				FROM 
					[dbo].[TryOuts] T WITH (NOLOCK)
				INNER JOIN
					[dbo].[EventMeta] EM WITH (NOLOCK)
					ON T.EventMetaId = EM.EventMetaId
				INNER JOIN
					dbo.OrganizationInfo OI
					ON OI.OrganizationId = EM.OwnerOrganizationId
				INNER JOIN
					[dbo].[VW_UserProfile] UI WITH (NOLOCK)
					ON T.UserId = UI.UserId
				LEFT JOIN 
					[dbo].[UserProfile] UP WITH (NOLOCK)
					ON UI.UserId = UP.UserId
				LEFT JOIN
					[dbo].[TryoutContract] TC WITH (NOLOCK)
					ON T.TryoutId = TC.TryoutId
				LEFT JOIN
					(SELECT StatusId, StatusName FROM [dbo].[ContractStatus] WITH (NOLOCK)
						WHERE UseFor = 'evaluation') CS
					ON TC.ContractStatusId = CS.StatusId
				LEFT JOIN InviteesAttendance IA WITH (NOLOCK) 
					ON T.UserId = IA.UserID AND T.EventMetaId = IA.EventMetaId AND IA.DeletedDate IS NULL
				WHERE 
					T.EventMetaId = @EventMetaId
					AND (@IsPlayer = 0 OR T.UserId = @RequestingUserId)
					AND UI.EditionCategoryShortName = 'PL'
					AND T.InviteStatus = (CASE WHEN @TryoutAttendonly = 1 THEN 'J' ELSE (CASE WHEN ISNULL(@AllInvitees,0) = 0 THEN 'J' ELSE T.InviteStatus END) END)
					AND (UI.FirstName LIKE '%' + @SearchText + '%' OR UI.LastName LIKE '%' + @SearchText + '%' OR T.TryoutNumber LIKE '%' + @SearchText + '%')
					AND ISNULL(UP.HighSchoolGraduation,0) BETWEEN ISNULL(@GraduationFrom,ISNULL(UP.HighSchoolGraduation,0)) 
						AND ISNULL(@GraduationTo,ISNULL(UP.HighSchoolGraduation,0))
					--AND (ISNULL(@PositionId, 0) = 0 OR TC.OfferedPositionId = @PositionId)
					AND T.DeletedDate IS NULL;
			END;

			--SELECT * FROM #TmpTryoutPlayer;
			--SELECT * FROM #TmpPosition
			--SELECT COUNT(*) FROM #TmpPosition
			
			DECLARE @SQL NVARCHAR(MAX) = N'INSERT INTO #TmpTryoutPlayerSorted
									(TryoutId, UserId, FullName, TryOutNumber, JerseyNumber, Age, GraduationYear,PositionId, PositionName
									,LatestPositionId,LatestPositionName,OtherPosition,SeasonTeamName,InviteStatus, PlayingCategoryName, Ratings, ContractStatusName, HasAttended,UserProfileImage)
									SELECT TryoutId, UserId, FullName, TryOutNumber, JerseyNumber, Age, GraduationYear,PositionId, PositionName,LatestPositionId,LatestPositionName,OtherPosition
									,SeasonTeamName,InviteStatus, PlayingCategoryName, Ratings, ContractStatusName, HasAttended , UserProfileImage 
									FROM #TmpTryoutPlayer  WHERE ISNULL(PositionId,0) IN ('
									+ (CASE WHEN (SELECT COUNT(*) FROM #TmpPosition) = 0 THEN 'ISNULL(PositionId,0)'  ELSE 
									'(select ISNULL(PositionId,0) FROM #TmpPosition)' END ) + ' ) '
									
									+ N' AND ISNULL(Age,0) BETWEEN (CASE WHEN ' + CAST(ISNULL(@PlayerAgeFrom,0) AS VARCHAR(4)) 
										+ ' = 0 THEN ISNULL(Age,0) ELSE ' +  CAST(ISNULL(@PlayerAgeFrom,0) AS VARCHAR(4)) + ' END) '
										+ ' AND (CASE WHEN '
										+  CAST(ISNULL(@PlayerAgeTo,0) AS VARCHAR(4)) + ' = 0 THEN ISNULL(Age,0) ELSE '
										+ CAST(ISNULL(@PlayerAgeTo,0) AS VARCHAR(4)) + ' END) ' 
									+N' ORDER BY  '
									+ (CASE WHEN ISNULL(@Field,'') = '' THEN 'RowNumber' ELSE @Field END) + ' '+
									(CASE WHEN ISNULL(@Direction,'') = '' THEN 'ASC' ELSE @Direction END) 
									
			--SELECT @sql
			EXECUTE sp_executeSQL  @SQL    -- Dynamic T-SQL
				
			SELECT * FROM #TmpTryoutPlayerSorted
			WHERE 
			 (@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
			 AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))

			 -- Finally Bind Pagination Info
			SELECT @TotalRecords = COUNT(1) FROM #TmpTryoutPlayerSorted

			IF (ISNULL(@ShowAll,0) <> 1)
				BEGIN
					 SELECT
						 @PageNumber AS PageNumber
						 ,@PageSize AS PageSize
						 ,@TotalRecords AS TotalRecords
						 ,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
				END

			DROP TABLE #TmpTryoutPlayer;
			DROP TABLE #TmpTryoutPlayerSorted;
		
		END;
		-- Requesting User Permission check END
END;