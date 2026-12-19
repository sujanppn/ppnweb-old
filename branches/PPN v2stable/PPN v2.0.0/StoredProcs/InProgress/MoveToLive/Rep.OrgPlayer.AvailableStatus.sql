/*
Created by:      Manoj Kumar Shrestha
Created Date:    06-Apr-2017
Desc:            To Get Data From [dbo].[OrgPlayer], UserUnavailableNote
Test: 

EXEC [dbo].[Rep.OrgPlayer.AvailableStatus]
@OrganizationId  = 2,
@IsInjuredOnly = 0,
@UserId = 1336 ,
@FromDate = '4/20/2017',
@ToDate = null,
@RequestingUserId = 1517,
@PageNumber	= 1,
@PageSize = 25,
@ShowAll = 0,
@OrgGroupId= 133,
@OrgSeasonTeamId = 0,
@SortBy = 'Age',
@SortOrder = 'asc'

*/

/*
Updated By: Abin
Change Log Date: 8/25/2017
Desc: @OrgSeasonTeamId filter added
*/

ALTER PROCEDURE [dbo].[Rep.OrgPlayer.AvailableStatus]
(@OrganizationId              INT=0,
 @IsInjuredOnly               BIT=0,
 @UserId					INT = 0,
 @FromDate                   DATE=NULL,
 @ToDate                     DATE=NULL,
 @RootURL            VARCHAR(300)='https://api.ppnsports.com',
 @TimeZoneIdentifier VARCHAR(200)='Central Standard Time',
 @RequestingUserId            INT=0,
 @PageNumber                  INT=1,
 @PageSize                    INT=20,
 @SortBy              VARCHAR(50)='',
 @SortOrder            VARCHAR(5)='',
 @ShowAll                     INT=1,
 @OrgGroupId		INT = NULL,
 @OrgSeasonTeamId             INT=NULL
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @CurDate  DATE=GETUTCDATE(),@SportsId  INT
	DECLARE @TotalRecords INT=0;

	IF @FromDate IS NULL AND @ToDate IS NULL
	BEGIN
		SET @ToDate=@CurDate;
		SET @FromDate=@CurDate;
	END;
	ELSE
	BEGIN
		IF @FromDate IS NULL AND @ToDate IS NOT NULL
		BEGIN
			SET @FromDate=@ToDate;
		END;
		ELSE
		BEGIN
			IF @FromDate IS NOT NULL AND @ToDate IS NULL
			BEGIN
				SET @ToDate=@FromDate;
			END;
			ELSE
			BEGIN
				IF @FromDate > @ToDate
				BEGIN
					RETURN;
				END
		   END;
		END
	END

	--if not Org_Admin, only select season teams with that coach
	DECLARE @IsOrgAdmin BIT=0
	IF([dbo].[Fn.AdminUserRole.check](@RequestingUserId, @OrganizationId, 'NAME') = 'Org_Admin')
	BEGIN
		SET @IsOrgAdmin=1;
	END;

	CREATE TABLE [#TMP_SeasonTeams]
	(
		[Id]           INT,
		Value VARCHAR(200)
	)

	IF(ISNULL(@IsOrgAdmin, 0) = 0)
	BEGIN
		INSERT INTO [#TMP_SeasonTeams]
		([Id],  Value)
		EXEC [dbo].[sp.OrgActiveSeasons.GetTeams]
			@OrganizationId=@OrganizationId,
			@SeasonId=0,
			@RequestingUserId=@RequestingUserId
	END;
	
	IF ISNULL(@OrgSeasonTeamId,0) <> 0
	BEGIN
		INSERT INTO [#TMP_SeasonTeams] ([Id])
		VALUES (@OrgSeasonTeamId);
	END;

	-- get the SportsId of Organization
	SELECT @SportsId=[DefaultSportsId]
	FROM [dbo].[OrganizationInfo] AS [OI] WITH (NOLOCK)
	WHERE [OrganizationId] = @OrganizationId;

	CREATE TABLE [#Tmp_UnavailableUser]
	(
		[RowNumber]                  INT,
		[UserId]                     INT,
		[UserFullName]      VARCHAR(200),
		[ProfileImage]      VARCHAR(600),
		[UserUnavailableId]          INT,
		[AvailableId]                INT,
		[AvailState]         VARCHAR(40),
		[UnavailableFrom]           DATE,
		[UnavailableTo]             DATE,
		[Remarks]           VARCHAR(500),
		[CreatedByName]     VARCHAR(200),
		[InjuredStatusName]  VARCHAR(70),
		[InjuredTypeName]    VARCHAR(70),
		[ColorCode]          VARCHAR(10),
		[Age]                        INT,
		[TeamName]          VARCHAR(200),
		[JerseyNumber]               INT
		,PlayerPosition		VARCHAR(100)
	);
	
	IF ISNULL(@UserId,0) <> 0
	BEGIN
		INSERT INTO [#Tmp_UnavailableUser]
	 SELECT ROW_NUMBER() OVER(ORDER BY [UUN].[FromDate] DESC,[UI].[FullName]) AS         [RowNumber],
		   [UI].[UserId],
		   ([UI].[FullName]) AS                                   [UserFullName],
		   (CASE
			   WHEN [UP].[UserProfileImage] IS NOT NULL
				   AND [UP].[UserProfileImage] <> ''
			   THEN @RootURL + [UP].[UserProfileImage]
			   ELSE ''
			END) AS                                               [ProfileImage],
		   ISNULL([UUN].[UserUnavailableId], 0) AS                [UserUnavailableId],
		   ISNULL([UUN].[AvailableId], 0) AS                      [AvailableId],
		   ISNULL([A].[AvailState], 'Available') AS               [AvailState],
		   [UUN].[FromDate] AS                                    [UnavailableFrom],
		   DATEADD(DAY, 1, [UUN].[ToDate]) AS                     [UnavailableTo],
		   [UUN].[Remarks],
		   ISNULL(
				(
				   SELECT([FullName])
				   FROM [VW_UserProfile]
				   WHERE [UserId] = [UUN].[CreatedBy]
				), '') AS                                        [CreatedByName],
		   ISNULL([I].[InjuryStatusName], '') AS                  [InjuredStatusName],
		   ISNULL([IT].[InjuryTypeName], '') AS                   [InjuredTypeName],
		   ISNULL(ISNULL([I].[Color], [A].[Color]), '#009900') AS [ColorCode],
		   ([dbo].[Fn.UserAge]([UI].[UserId], 0)) AS              [Age],
		   ISNULL(
				(
				   SELECT [SeasonTeamName]
				   FROM [OrgSeasonTeam]
				   WHERE [SeasonTeamId] = [VPLT].[SeasonTeamId]
				), '') AS                                        [TeamName],
		   [VPLT].[JerseyNumber] AS                               [JerseyNumber]
		   , (SELECT TOP 1 P.PositionName
				FROM 
					[dbo].[OrgSeasonTeamRosterPlayerPosition] PP WITH(NOLOCK)
				INNER JOIN 
					[dbo].[Position] P WITH(NOLOCK) 
					ON PP.PositionId = P.PositionId
				WHERE  PP.TeamRosterId =  VPLT.TeamRosterId
				AND PP.PlayerId= OP.PlayerId
				AND PP.DeletedDate IS NULL
				AND P.DeletedDate IS NULL
				ORDER BY PP.PositionPriority ASC) AS PlayerPosition
	 FROM [dbo].[OrgPlayer] AS [OP] WITH (NOLOCK)
	 INNER JOIN [dbo].[VW_UserProfile] AS [UI] WITH (NOLOCK) ON [UI].[UserId] = [OP].[UserId]
	 INNER JOIN [dbo].[UserProfile] AS [UP] WITH (NOLOCK) ON [UI].[UserId] = [UP].[UserId]
	 LEFT JOIN [VWPlayerLatestTeam] AS [VPLT] ON [VPLT].[PlayerId] = [OP].[PlayerId]
										AND [VPLT].[DeletedDate] IS NULL
	 LEFT JOIN [dbo].[UserUnavailableNote] AS [UUN] WITH (NOLOCK) ON [OP].[UserId] = [UUN].[UserId]
														AND ISNULL([UUN].[SportsId], @SportsId) = @SportsId
														AND ISNULL([UUN].[OrganizationId], @OrganizationId) = @OrganizationId
														AND ([UUN].[FromDate] BETWEEN @FromDate AND @ToDate
															OR [UUN].[ToDate] BETWEEN @FromDate AND @ToDate
															OR @FromDate BETWEEN [UUN].[FromDate] AND [UUN].[ToDate]
															OR @ToDate BETWEEN [UUN].[FromDate] AND [UUN].[ToDate])
	 LEFT JOIN [dbo].[AvailableState] AS [A] WITH (NOLOCK) ON [A].[AvailableId] = [UUN].[AvailableId]
	 LEFT JOIN [dbo].[InjuryStatus] AS [I] WITH (NOLOCK) ON [I].[InjuryStatusId] = [UUN].[InjuryStatusId]
	 LEFT JOIN [dbo].[InjuryType] AS [IT] WITH (NOLOCK) ON [IT].[InjuryTypeId] = [UUN].[InjuryTypeId]
	 WHERE [OP].[OrganizationId] = @OrganizationId
		AND UI.UserId = @UserId
		  AND [OP].[DeletedDate] IS NULL
		 
	END;
	ELSE
	BEGIN
	IF  ISNULL(@OrgGroupId,0) = 0
	BEGIN
		IF ISNULL(@OrgSeasonTeamId, 0) = 0
		BEGIN
		--Injured PLAYER OF ORGANIZATION
			IF @IsInjuredOnly = 1
			BEGIN
			-- unavailable Users
				INSERT INTO [#Tmp_UnavailableUser]
					 SELECT ROW_NUMBER() OVER(ORDER BY(CASE
													WHEN @FromDate = @ToDate
													THEN ''
													ELSE [UUN].[FromDate]
												END) DESC,
												[UI].[FullName]) AS [RowNumber],
						   [UI].[UserId],
						   ([UI].[FullName]) AS                          [UserFullName],
						   (CASE
							   WHEN [UP].[UserProfileImage] IS NOT NULL
								   AND [UP].[UserProfileImage] <> ''
							   THEN @RootURL + [UP].[UserProfileImage]
							   ELSE ''
							END) AS                                      [ProfileImage],
						   ISNULL([UUN].[UserUnavailableId], 0) AS       [UserUnavailableId],
						   ISNULL([UUN].[AvailableId], 0) AS             [AvailableId],
						   ISNULL([A].[AvailState], 'Available') AS      [AvailState],
						   [UUN].[FromDate] AS                           [UnavailableFrom],
						   DATEADD(DAY, 1, [UUN].[ToDate]) AS            [UnavailableTo],
						   [UUN].[Remarks],
						   ISNULL(
								(
								   SELECT([FullName])
								   FROM [VW_UserProfile]
								   WHERE [UserId] = [UUN].[CreatedBy]
								), '') AS                               [CreatedByName],
						   ISNULL([I].[InjuryStatusName], '') AS         [InjuredStatusName],
						   ISNULL([IT].[InjuryTypeName], '') AS          [InjuredTypeName],
						   [I].[Color] AS                                [ColorCode],
						   ([dbo].[Fn.UserAge]([UI].[UserId], 0)) AS     [Age],
						   ISNULL(
								(
								   SELECT [SeasonTeamName]
								   FROM [OrgSeasonTeam]
								   WHERE [SeasonTeamId] = [VPLT].[SeasonTeamId]
								), '') AS                               [TeamName],
						   [VPLT].[JerseyNumber] AS                      [JerseyNumber]
						   , (SELECT TOP 1 P.PositionName
								FROM 
									[dbo].[OrgSeasonTeamRosterPlayerPosition] PP WITH(NOLOCK)
								INNER JOIN 
									[dbo].[Position] P WITH(NOLOCK) 
									ON PP.PositionId = P.PositionId
								WHERE  PP.TeamRosterId =  VPLT.TeamRosterId
								AND PP.PlayerId= OP.PlayerId
								AND PP.DeletedDate IS NULL
								AND P.DeletedDate IS NULL
								ORDER BY PP.PositionPriority ASC) AS PlayerPosition
					 FROM [dbo].[OrgPlayer] AS [OP] WITH (NOLOCK)
					 INNER JOIN [dbo].[VW_UserProfile] AS [UI] WITH (NOLOCK) ON [UI].[UserId] = [OP].[UserId]
					 INNER JOIN [dbo].[UserProfile] AS [UP] WITH (NOLOCK) ON [UI].[UserId] = [UP].[UserId]
					 INNER JOIN [dbo].[UserUnavailableNote] AS [UUN] WITH (NOLOCK) ON [OP].[UserId] = [UUN].[UserId]
					 INNER JOIN [dbo].[AvailableState] AS [A] WITH (NOLOCK) ON [A].[AvailableId] = [UUN].[AvailableId]
					 INNER JOIN [dbo].[InjuryStatus] AS [I] WITH (NOLOCK) ON [I].[InjuryStatusId] = [UUN].[InjuryStatusId]
					 INNER JOIN [dbo].[InjuryType] AS [IT] WITH (NOLOCK) ON [IT].[InjuryTypeId] = [UUN].[InjuryTypeId]
					 LEFT JOIN [VWPlayerLatestTeam] AS [VPLT] ON [VPLT].[PlayerId] = [OP].[PlayerId]
														AND [VPLT].[DeletedDate] IS NULL
					 WHERE [OP].[OrganizationId] = @OrganizationId
						  AND [OP].[DeletedDate] IS NULL
						  AND ISNULL([UUN].[SportsId], @SportsId) = @SportsId
						  AND ISNULL([UUN].[OrganizationId], @OrganizationId) = @OrganizationId
						  AND ([UUN].[FromDate] BETWEEN @FromDate AND @ToDate
							  OR [UUN].[ToDate] BETWEEN @FromDate AND @ToDate
							  OR @FromDate BETWEEN [UUN].[FromDate] AND [UUN].[ToDate]
							  OR @ToDate BETWEEN [UUN].[FromDate] AND [UUN].[ToDate])
						  /*AND (ISNULL(@OrgSeasonTeamId, 0) = 0
							  OR (ISNULL(@OrgSeasonTeamId, 0) <> 0
								 AND [VPLT].[SeasonTeamId] = @OrgSeasonTeamId))*/
						  AND (@IsOrgAdmin = 1
							  OR (@IsOrgAdmin = 0
								 AND [VPLT].[SeasonTeamId] IN
								(
									SELECT [Id]
									FROM [#TMP_SeasonTeams]
								)))
			END
			ELSE
			BEGIN
-- unavailable Users
				INSERT INTO [#Tmp_UnavailableUser]
					 SELECT ROW_NUMBER() OVER(ORDER BY [UUN].[FromDate] DESC,
												[UI].[FullName]) AS         [RowNumber],
						   [UI].[UserId],
						   ([UI].[FullName]) AS                                   [UserFullName],
						   (CASE
							   WHEN [UP].[UserProfileImage] IS NOT NULL
								   AND [UP].[UserProfileImage] <> ''
							   THEN @RootURL + [UP].[UserProfileImage]
							   ELSE ''
							END) AS                                               [ProfileImage],
						   ISNULL([UUN].[UserUnavailableId], 0) AS                [UserUnavailableId],
						   ISNULL([UUN].[AvailableId], 0) AS                      [AvailableId],
						   ISNULL([A].[AvailState], 'Available') AS               [AvailState],
						   [UUN].[FromDate] AS                                    [UnavailableFrom],
						   DATEADD(DAY, 1, [UUN].[ToDate]) AS                     [UnavailableTo],
						   [UUN].[Remarks],
						   ISNULL(
								(
								   SELECT([FullName])
								   FROM [VW_UserProfile]
								   WHERE [UserId] = [UUN].[CreatedBy]
								), '') AS                                        [CreatedByName],
						   ISNULL([I].[InjuryStatusName], '') AS                  [InjuredStatusName],
						   ISNULL([IT].[InjuryTypeName], '') AS                   [InjuredTypeName],
						   ISNULL(ISNULL([I].[Color], [A].[Color]), '#009900') AS [ColorCode],
						   ([dbo].[Fn.UserAge]([UI].[UserId], 0)) AS              [Age],
						   ISNULL(
								(
								   SELECT [SeasonTeamName]
								   FROM [OrgSeasonTeam]
								   WHERE [SeasonTeamId] = [VPLT].[SeasonTeamId]
								), '') AS                                        [TeamName],
						   [VPLT].[JerseyNumber] AS                               [JerseyNumber]
						   , (SELECT TOP 1 P.PositionName
								FROM 
									[dbo].[OrgSeasonTeamRosterPlayerPosition] PP WITH(NOLOCK)
								INNER JOIN 
									[dbo].[Position] P WITH(NOLOCK) 
									ON PP.PositionId = P.PositionId
								WHERE  PP.TeamRosterId =  VPLT.TeamRosterId
								AND PP.PlayerId= OP.PlayerId
								AND PP.DeletedDate IS NULL
								AND P.DeletedDate IS NULL
								ORDER BY PP.PositionPriority ASC) AS PlayerPosition
					 FROM [dbo].[OrgPlayer] AS [OP] WITH (NOLOCK)
					 INNER JOIN [dbo].[VW_UserProfile] AS [UI] WITH (NOLOCK) ON [UI].[UserId] = [OP].[UserId]
					 INNER JOIN [dbo].[UserProfile] AS [UP] WITH (NOLOCK) ON [UI].[UserId] = [UP].[UserId]
					 LEFT JOIN [VWPlayerLatestTeam] AS [VPLT] ON [VPLT].[PlayerId] = [OP].[PlayerId]
														AND [VPLT].[DeletedDate] IS NULL
					 LEFT JOIN [dbo].[UserUnavailableNote] AS [UUN] WITH (NOLOCK) ON [OP].[UserId] = [UUN].[UserId]
																		AND ISNULL([UUN].[SportsId], @SportsId) = @SportsId
																		AND ISNULL([UUN].[OrganizationId], @OrganizationId) = @OrganizationId
																		AND ([UUN].[FromDate] BETWEEN @FromDate AND @ToDate
																			OR [UUN].[ToDate] BETWEEN @FromDate AND @ToDate
																			OR @FromDate BETWEEN [UUN].[FromDate] AND [UUN].[ToDate]
																			OR @ToDate BETWEEN [UUN].[FromDate] AND [UUN].[ToDate])
					 LEFT JOIN [dbo].[AvailableState] AS [A] WITH (NOLOCK) ON [A].[AvailableId] = [UUN].[AvailableId]
					 LEFT JOIN [dbo].[InjuryStatus] AS [I] WITH (NOLOCK) ON [I].[InjuryStatusId] = [UUN].[InjuryStatusId]
					 LEFT JOIN [dbo].[InjuryType] AS [IT] WITH (NOLOCK) ON [IT].[InjuryTypeId] = [UUN].[InjuryTypeId]
					 WHERE [OP].[OrganizationId] = @OrganizationId
						  AND [OP].[DeletedDate] IS NULL
						 /* AND (ISNULL(@OrgSeasonTeamId, 0) = 0
							  OR (ISNULL(@OrgSeasonTeamId, 0) <> 0
								 AND [VPLT].[SeasonTeamId] = @OrgSeasonTeamId))*/
						  AND (@IsOrgAdmin = 1
							  OR (@IsOrgAdmin = 0
								 AND [VPLT].[SeasonTeamId] IN
								(
									SELECT [Id]
									FROM [#TMP_SeasonTeams]
								)))
			END;
		END;
		ELSE
		BEGIN
--Injured PLAYER OF ORGANIZATION
			IF @IsInjuredOnly = 1
			BEGIN
-- unavailable Users
				INSERT INTO [#Tmp_UnavailableUser]
					 SELECT ROW_NUMBER() OVER(ORDER BY(CASE
													WHEN @FromDate = @ToDate
													THEN ''
													ELSE [UUN].[FromDate]
												END) DESC,
												[UI].[FullName]) AS [RowNumber],
						   [UI].[UserId],
						   ([UI].[FullName]) AS                          [UserFullName],
						   (CASE
							   WHEN [UP].[UserProfileImage] IS NOT NULL
								   AND [UP].[UserProfileImage] <> ''
							   THEN @RootURL + [UP].[UserProfileImage]
							   ELSE ''
							END) AS                                      [ProfileImage],
						   ISNULL([UUN].[UserUnavailableId], 0) AS       [UserUnavailableId],
						   ISNULL([UUN].[AvailableId], 0) AS             [AvailableId],
						   ISNULL([A].[AvailState], 'Available') AS      [AvailState],
						   [UUN].[FromDate] AS                           [UnavailableFrom],
						   DATEADD(DAY, 1, [UUN].[ToDate]) AS            [UnavailableTo],
						   [UUN].[Remarks],
						   ISNULL(
								(
								   SELECT([FullName])
								   FROM [VW_UserProfile]
								   WHERE [UserId] = [UUN].[CreatedBy]
								), '') AS                               [CreatedByName],
						   ISNULL([I].[InjuryStatusName], '') AS         [InjuredStatusName],
						   ISNULL([IT].[InjuryTypeName], '') AS          [InjuredTypeName],
						   [I].[Color] AS                                [ColorCode],
						   ([dbo].[Fn.UserAge]([UI].[UserId], 0)) AS     [Age],
						   ISNULL(
								(
								   SELECT [SeasonTeamName]
								   FROM [OrgSeasonTeam]
								   WHERE [SeasonTeamId] = [VPLT].[SeasonTeamId]
								), '') AS                               [TeamName],
						   [VPLT].[JerseyNumber] AS                      [JerseyNumber]
						   , (SELECT TOP 1 P.PositionName
								FROM 
									[dbo].[OrgSeasonTeamRosterPlayerPosition] PP WITH(NOLOCK)
								INNER JOIN 
									[dbo].[Position] P WITH(NOLOCK) 
									ON PP.PositionId = P.PositionId
								WHERE  PP.TeamRosterId =  VPLT.TeamRosterId
								AND PP.PlayerId= OP.PlayerId
								AND PP.DeletedDate IS NULL
								AND P.DeletedDate IS NULL
								ORDER BY PP.PositionPriority ASC) AS PlayerPosition
					 FROM [dbo].[OrgPlayer] AS [OP] WITH (NOLOCK)
					 INNER JOIN [dbo].[VW_UserProfile] AS [UI] WITH (NOLOCK) ON [UI].[UserId] = [OP].[UserId]
					 INNER JOIN [dbo].[UserProfile] AS [UP] WITH (NOLOCK) ON [UI].[UserId] = [UP].[UserId]
					 INNER JOIN [dbo].[UserUnavailableNote] AS [UUN] WITH (NOLOCK) ON [OP].[UserId] = [UUN].[UserId]
					 INNER JOIN [dbo].[AvailableState] AS [A] WITH (NOLOCK) ON [A].[AvailableId] = [UUN].[AvailableId]
					 INNER JOIN [dbo].[InjuryStatus] AS [I] WITH (NOLOCK) ON [I].[InjuryStatusId] = [UUN].[InjuryStatusId]
					 INNER JOIN [dbo].[InjuryType] AS [IT] WITH (NOLOCK) ON [IT].[InjuryTypeId] = [UUN].[InjuryTypeId]
					 INNER JOIN [OrgSeasonTeamRoster] AS [VPLT] ON [VPLT].[PlayerId] = [OP].[PlayerId]
														  AND [VPLT].[DeletedDate] IS NULL
					 WHERE [OP].[OrganizationId] = @OrganizationId
							 AND [VPLT].[SeasonTeamId] = @OrgSeasonTeamId
						  AND [OP].[DeletedDate] IS NULL
						  AND ISNULL([UUN].[SportsId], @SportsId) = @SportsId
						  AND ISNULL([UUN].[OrganizationId], @OrganizationId) = @OrganizationId
						  AND ([UUN].[FromDate] BETWEEN @FromDate AND @ToDate
							  OR [UUN].[ToDate] BETWEEN @FromDate AND @ToDate
							  OR @FromDate BETWEEN [UUN].[FromDate] AND [UUN].[ToDate]
							  OR @ToDate BETWEEN [UUN].[FromDate] AND [UUN].[ToDate])
							
						 /* AND (ISNULL(@OrgSeasonTeamId, 0) = 0
							  OR (ISNULL(@OrgSeasonTeamId, 0) <> 0
								 AND [VPLT].[SeasonTeamId] = @OrgSeasonTeamId))
						  AND (@IsOrgAdmin = 1
							  OR (@IsOrgAdmin = 0
								 AND [VPLT].[SeasonTeamId] IN
								(
									SELECT [Id]
									FROM [#TMP_SeasonTeams]
								)))*/
			END;
			ELSE
			BEGIN
-- unavailable Users
				INSERT INTO [#Tmp_UnavailableUser]
					 SELECT ROW_NUMBER() OVER(ORDER BY [UUN].[FromDate] DESC,
												[UI].[FullName]) AS         [RowNumber],
						   [UI].[UserId],
						   ([UI].[FullName]) AS                                   [UserFullName],
						   (CASE
							   WHEN [UP].[UserProfileImage] IS NOT NULL
								   AND [UP].[UserProfileImage] <> ''
							   THEN @RootURL + [UP].[UserProfileImage]
							   ELSE ''
							END) AS                                               [ProfileImage],
						   ISNULL([UUN].[UserUnavailableId], 0) AS                [UserUnavailableId],
						   ISNULL([UUN].[AvailableId], 0) AS                      [AvailableId],
						   ISNULL([A].[AvailState], 'Available') AS               [AvailState],
						   [UUN].[FromDate] AS                                    [UnavailableFrom],
						   DATEADD(DAY, 1, [UUN].[ToDate]) AS                     [UnavailableTo],
						   [UUN].[Remarks],
						   ISNULL(
								(
								   SELECT([FullName])
								   FROM [VW_UserProfile]
								   WHERE [UserId] = [UUN].[CreatedBy]
								), '') AS                                        [CreatedByName],
						   ISNULL([I].[InjuryStatusName], '') AS                  [InjuredStatusName],
						   ISNULL([IT].[InjuryTypeName], '') AS                   [InjuredTypeName],
						   ISNULL(ISNULL([I].[Color], [A].[Color]), '#009900') AS [ColorCode],
						   ([dbo].[Fn.UserAge]([UI].[UserId], 0)) AS              [Age],
						   ISNULL(
								(
								   SELECT [SeasonTeamName]
								   FROM [OrgSeasonTeam]
								   WHERE [SeasonTeamId] = [VPLT].[SeasonTeamId]
								), '') AS                                        [TeamName],
						   [VPLT].[JerseyNumber] AS                               [JerseyNumber]
						   , (SELECT TOP 1 P.PositionName
								FROM 
									[dbo].[OrgSeasonTeamRosterPlayerPosition] PP WITH(NOLOCK)
								INNER JOIN 
									[dbo].[Position] P WITH(NOLOCK) 
									ON PP.PositionId = P.PositionId
								WHERE  PP.TeamRosterId =  VPLT.TeamRosterId
								AND PP.PlayerId= OP.PlayerId
								AND PP.DeletedDate IS NULL
								AND P.DeletedDate IS NULL
								ORDER BY PP.PositionPriority ASC) AS PlayerPosition
					 FROM [dbo].[OrgPlayer] AS [OP] WITH (NOLOCK)
					 INNER JOIN [dbo].[VW_UserProfile] AS [UI] WITH (NOLOCK) ON [UI].[UserId] = [OP].[UserId]
					 INNER JOIN [dbo].[UserProfile] AS [UP] WITH (NOLOCK) ON [UI].[UserId] = [UP].[UserId]
					 INNER JOIN [OrgSeasonTeamRoster] AS [VPLT] ON [VPLT].[PlayerId] = [OP].[PlayerId]
														  AND [VPLT].[DeletedDate] IS NULL
					 LEFT JOIN [dbo].[UserUnavailableNote] AS [UUN] WITH (NOLOCK) ON [OP].[UserId] = [UUN].[UserId]
																		AND ISNULL([UUN].[SportsId], @SportsId) = @SportsId
																		AND ISNULL([UUN].[OrganizationId], @OrganizationId) = @OrganizationId
																		AND ([UUN].[FromDate] BETWEEN @FromDate AND @ToDate
																			OR [UUN].[ToDate] BETWEEN @FromDate AND @ToDate
																			OR @FromDate BETWEEN [UUN].[FromDate] AND [UUN].[ToDate]
																			OR @ToDate BETWEEN [UUN].[FromDate] AND [UUN].[ToDate])
					 LEFT JOIN [dbo].[AvailableState] AS [A] WITH (NOLOCK) ON [A].[AvailableId] = [UUN].[AvailableId]
					 LEFT JOIN [dbo].[InjuryStatus] AS [I] WITH (NOLOCK) ON [I].[InjuryStatusId] = [UUN].[InjuryStatusId]
					 LEFT JOIN [dbo].[InjuryType] AS [IT] WITH (NOLOCK) ON [IT].[InjuryTypeId] = [UUN].[InjuryTypeId]
					 WHERE [OP].[OrganizationId] = @OrganizationId
							 AND [VPLT].[SeasonTeamId] = @OrgSeasonTeamId
						  AND [OP].[DeletedDate] IS NULL
						  /*AND (ISNULL(@OrgSeasonTeamId, 0) = 0
							  OR (ISNULL(@OrgSeasonTeamId, 0) <> 0
								 AND [VPLT].[SeasonTeamId] = @OrgSeasonTeamId))
						  AND (@IsOrgAdmin = 1
							  OR (@IsOrgAdmin = 0
								 AND [VPLT].[SeasonTeamId] IN
								(
									SELECT [Id]
									FROM [#TMP_SeasonTeams]
								)))*/
			END;
		END;
	END;
	ELSE  -- FOR GROUP MEMBERS
	BEGIN
		-- @OrgSeasonTeamId REPRESENTS OrgGroupId
		
			--Injured PLAYER OF ORGANIZATION
			IF @IsInjuredOnly = 1
			BEGIN
			-- unavailable Users
				INSERT INTO [#Tmp_UnavailableUser]
					 SELECT ROW_NUMBER() OVER(ORDER BY(CASE
													WHEN @FromDate = @ToDate
													THEN ''
													ELSE [UUN].[FromDate]
												END) DESC,
												[UI].[FullName]) AS [RowNumber],
						   [UI].[UserId],
						   ([UI].[FullName]) AS                          [UserFullName],
						   (CASE
							   WHEN [UP].[UserProfileImage] IS NOT NULL
								   AND [UP].[UserProfileImage] <> ''
							   THEN @RootURL + [UP].[UserProfileImage]
							   ELSE ''
							END) AS                                      [ProfileImage],
						   ISNULL([UUN].[UserUnavailableId], 0) AS       [UserUnavailableId],
						   ISNULL([UUN].[AvailableId], 0) AS             [AvailableId],
						   ISNULL([A].[AvailState], 'Available') AS      [AvailState],
						   [UUN].[FromDate] AS                           [UnavailableFrom],
						   DATEADD(DAY, 1, [UUN].[ToDate]) AS            [UnavailableTo],
						   [UUN].[Remarks],
						   ISNULL(
								(
								   SELECT([FullName])
								   FROM [VW_UserProfile]
								   WHERE [UserId] = [UUN].[CreatedBy]
								), '') AS                               [CreatedByName],
						   ISNULL([I].[InjuryStatusName], '') AS         [InjuredStatusName],
						   ISNULL([IT].[InjuryTypeName], '') AS          [InjuredTypeName],
						   [I].[Color] AS                                [ColorCode],
						   ([dbo].[Fn.UserAge]([UI].[UserId], 0)) AS     [Age],
						   OG.NAME AS [TeamName],
						   NULL AS                      [JerseyNumber]
						   , NULL AS PlayerPosition
					 FROM [dbo].[OrgGroup] AS [OG] WITH (NOLOCK)
					INNER JOIN
						dbo.OrgGroupMember OGM
						ON OG.OrgGroupId = OGM.OrgGroupId
					 INNER JOIN [dbo].[VW_UserProfile] AS [UI] WITH (NOLOCK) ON [UI].[UserId] = [OGM].[UserId]
					 INNER JOIN [dbo].[UserProfile] AS [UP] WITH (NOLOCK) ON [UI].[UserId] = [UP].[UserId]
					 INNER JOIN [dbo].[UserUnavailableNote] AS [UUN] WITH (NOLOCK) ON [OGM].[UserId] = [UUN].[UserId]
					 INNER JOIN [dbo].[AvailableState] AS [A] WITH (NOLOCK) ON [A].[AvailableId] = [UUN].[AvailableId]
					 INNER JOIN [dbo].[InjuryStatus] AS [I] WITH (NOLOCK) ON [I].[InjuryStatusId] = [UUN].[InjuryStatusId]
					 INNER JOIN [dbo].[InjuryType] AS [IT] WITH (NOLOCK) ON [IT].[InjuryTypeId] = [UUN].[InjuryTypeId]
					 WHERE [OG].[OrganizationId] = @OrganizationId
						    AND ISNULL([UUN].[SportsId], @SportsId) = @SportsId
						  AND ISNULL([UUN].[OrganizationId], @OrganizationId) = @OrganizationId
						  AND ([UUN].[FromDate] BETWEEN @FromDate AND @ToDate
							  OR [UUN].[ToDate] BETWEEN @FromDate AND @ToDate
							  OR @FromDate BETWEEN [UUN].[FromDate] AND [UUN].[ToDate]
							  OR @ToDate BETWEEN [UUN].[FromDate] AND [UUN].[ToDate])
						  AND OG.OrgGroupId = @OrgGroupId					  
						  
						  AND (@IsOrgAdmin = 1
							  OR (@IsOrgAdmin = 0
								 AND OGM.UserId IN (SELECT UserId FROM OrgGroupMember OGM1 WHERE OGM1.OrgGroupId = @OrgGroupId	
								)))
						AND [OG].[DeletedDate] IS NULL
						AND [OGM].[DeletedDate] IS NULL
			END;
			ELSE
			BEGIN
-- unavailable Users
				INSERT INTO [#Tmp_UnavailableUser]
					 SELECT ROW_NUMBER() OVER(ORDER BY [UUN].[FromDate] DESC,
												[UI].[FullName]) AS         [RowNumber],
						   [UI].[UserId],
						   ([UI].[FullName]) AS                                   [UserFullName],
						   (CASE
							   WHEN [UP].[UserProfileImage] IS NOT NULL
								   AND [UP].[UserProfileImage] <> ''
							   THEN @RootURL + [UP].[UserProfileImage]
							   ELSE ''
							END) AS                                               [ProfileImage],
						   ISNULL([UUN].[UserUnavailableId], 0) AS                [UserUnavailableId],
						   ISNULL([UUN].[AvailableId], 0) AS                      [AvailableId],
						   ISNULL([A].[AvailState], 'Available') AS               [AvailState],
						   [UUN].[FromDate] AS                                    [UnavailableFrom],
						   DATEADD(DAY, 1, [UUN].[ToDate]) AS                     [UnavailableTo],
						   [UUN].[Remarks],
						   ISNULL(
								(
								   SELECT([FullName])
								   FROM [VW_UserProfile]
								   WHERE [UserId] = [UUN].[CreatedBy]
								), '') AS                                        [CreatedByName],
						   ISNULL([I].[InjuryStatusName], '') AS                  [InjuredStatusName],
						   ISNULL([IT].[InjuryTypeName], '') AS                   [InjuredTypeName],
						   ISNULL(ISNULL([I].[Color], [A].[Color]), '#009900') AS [ColorCode],
						   ([dbo].[Fn.UserAge]([UI].[UserId], 0)) AS              [Age],
						   OG.Name as[TeamName],
						   NULL AS [JerseyNumber]
						   , NULL AS PlayerPosition
					 FROM [dbo].[OrgGroup] AS [OG] WITH (NOLOCK)
					 INNER JOIN
						dbo.OrgGroupMember OGM
						ON OG.OrgGroupId = OGM.OrgGroupId
					 INNER JOIN [dbo].[VW_UserProfile] AS [UI] WITH (NOLOCK) ON [UI].[UserId] = [OGM].[UserId]
					 INNER JOIN [dbo].[UserProfile] AS [UP] WITH (NOLOCK) ON [UI].[UserId] = [UP].[UserId]
					LEFT JOIN [dbo].[UserUnavailableNote] AS [UUN] WITH (NOLOCK) ON [OGM].[UserId] = [UUN].[UserId]
																		AND ISNULL([UUN].[SportsId], @SportsId) = @SportsId
																		AND ISNULL([UUN].[OrganizationId], @OrganizationId) = @OrganizationId
																		AND ([UUN].[FromDate] BETWEEN @FromDate AND @ToDate
																			OR [UUN].[ToDate] BETWEEN @FromDate AND @ToDate
																			OR @FromDate BETWEEN [UUN].[FromDate] AND [UUN].[ToDate]
																			OR @ToDate BETWEEN [UUN].[FromDate] AND [UUN].[ToDate])
					 LEFT JOIN [dbo].[AvailableState] AS [A] WITH (NOLOCK) ON [A].[AvailableId] = [UUN].[AvailableId]
					 LEFT JOIN [dbo].[InjuryStatus] AS [I] WITH (NOLOCK) ON [I].[InjuryStatusId] = [UUN].[InjuryStatusId]
					 LEFT JOIN [dbo].[InjuryType] AS [IT] WITH (NOLOCK) ON [IT].[InjuryTypeId] = [UUN].[InjuryTypeId]
					 WHERE [OG].[OrganizationId] = @OrganizationId						 
						  AND OG.OrgGroupId = @OrgGroupId						 
						  AND (@IsOrgAdmin = 1
							  OR (@IsOrgAdmin = 0
								 AND OGM.UserId IN (SELECT UserId FROM OrgGroupMember OGM1 WHERE OGM1.OrgGroupId = @OrgGroupId	
								)))
						AND [OG].[DeletedDate] IS NULL
						AND [OGM].[DeletedDate] IS NULL
			END;
		
	END;
	END;

	SELECT @TotalRecords=COUNT(1)
		FROM [#Tmp_UnavailableUser]

	IF @ShowAll = 1
	BEGIN
		SET @PageSize=@TotalRecords
		SET @PageNumber=1
	END

-- Finally Bind Pagination Info
	SELECT *
	FROM [#Tmp_UnavailableUser]
	ORDER BY CASE
				WHEN @SortBy = ''
				THEN [UserFullName]
			END ASC,
			CASE
				WHEN @SortBy = 'UserFullName'
					AND @SortOrder = 'asc'
				THEN [UserFullName]
				END ASC,
			CASE
				WHEN @SortBy = 'UserFullName'
					AND @SortOrder = 'desc'
				THEN [UserFullName]
				END DESC,
			CASE
				WHEN @SortBy = 'AvailState'
					AND @SortOrder = 'asc'
				THEN [AvailState]
						END ASC,
			CASE
				WHEN @SortBy = 'AvailState'
					AND @SortOrder = 'desc'
				THEN [AvailState]
						END DESC,
			CASE
				WHEN @SortBy = 'InjuredStatusName'
					AND @SortOrder = 'asc'
				THEN [InjuredStatusName]
							END ASC,
			CASE
				WHEN @SortBy = 'InjuredStatusName'
					AND @SortOrder = 'desc'
				THEN [InjuredStatusName]
								END DESC,
			CASE
				WHEN @SortBy = 'InjuredTypeName'
					AND @SortOrder = 'asc'
				THEN [InjuredTypeName]
									END ASC,
			CASE
				WHEN @SortBy = 'InjuredTypeName'
					AND @SortOrder = 'desc'
				THEN [InjuredTypeName]
										END DESC,
			CASE
				WHEN @SortBy = 'UnavailableFrom'
					AND @SortOrder = 'asc'
				THEN [UnavailableFrom]
										END ASC,
			CASE
				WHEN @SortBy = 'UnavailableFrom'
					AND @SortOrder = 'desc'
				THEN [UnavailableFrom]
											END DESC,
			CASE
				WHEN @SortBy = 'UnavailableTo'
					AND @SortOrder = 'asc'
				THEN [UnavailableTo]
												END ASC,
			CASE
				WHEN @SortBy = 'UnavailableTo'
					AND @SortOrder = 'desc'
				THEN [UnavailableTo]
													END DESC,
			CASE
				WHEN @SortBy = 'CreatedByName'
					AND @SortOrder = 'asc'
				THEN [CreatedByName]
														END ASC,
			CASE
				WHEN @SortBy = 'CreatedByName'
					AND @SortOrder = 'desc'
				THEN [CreatedByName]
														END DESC,
			CASE
				WHEN @SortBy = 'Remarks'
					AND @SortOrder = 'asc'
				THEN [Remarks]
															END ASC,
			CASE
				WHEN @SortBy = 'Remarks'
					AND @SortOrder = 'desc'
				THEN [Remarks]
																END DESC
	OFFSET @PageSize * (@PageNumber - 1) ROWS FETCH NEXT @PageSize ROWS ONLY OPTION(RECOMPILE);

-- Finally Bind Pagination Info
--SELECT @TotalRecords = COUNT(1) FROM #Tmp_UnavailableUser
	IF(ISNULL(@ShowAll, 0) <> 1)
	BEGIN
		SELECT @PageNumber AS                                                    [PageNumber],
			@PageSize AS                                                      [PageSize],
			@TotalRecords AS                                                  [TotalRecords],
			CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS [TotalPages]
	END

--DROP TABLE #Tmp_AvailabilityList;
	DROP TABLE [#Tmp_UnavailableUser];
	IF OBJECT_ID('tempdb..#TMP_SeasonTeams') IS NOT NULL
	BEGIN
		DROP TABLE [#TMP_SeasonTeams]
	END
END
