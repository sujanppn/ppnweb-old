

SET QUOTED_IDENTIFIER ON
GO
ALTER VIEW [dbo].[VWPlayerInfo]
AS
(
    SELECT [UI].[UserId],
		 [UI].[FullName],
		 [UP].[BirthDate],
		 [UP].[HighSchoolGraduation] AS [GraduationYear],
		 [OI].[OrganizationId],
		 [OI].[OrganizationName],
		 [SP].[SeasonId],
		 [OI].[DefaultSportsId],
		 [OP].[PlayerId]
    FROM [dbo].[OrgPlayer] AS [OP] WITH (NOLOCK)
    INNER JOIN [dbo].[OrganizationInfo] AS [OI] WITH (NOLOCK) ON [OP].[OrganizationId] = [OI].[OrganizationId]
    INNER JOIN [dbo].[VW_UserProfile] AS [UI] WITH (NOLOCK) ON [OP].[UserId] = [UI].[UserId]
    INNER JOIN [dbo].[UserProfile] AS [UP] WITH (NOLOCK) ON [UI].[UserId] = [UP].[UserId]
    INNER JOIN [VWOrgUserLatestStatus] AS [VUL] ON [OP].[OrganizationId] = [VUL].[OrganizationId]
										 AND [OP].[UserId] = [VUL].[UserId]
    INNER JOIN [ContractStatus] AS [CS] WITH (NOLOCK) ON [VUL].[UserStatusId] = [CS].[StatusId]
											  AND [CS].[DeletedDate] IS NULL
    LEFT JOIN [dbo].[SeasonPlayer] AS [SP] WITH (NOLOCK) ON [OP].[PlayerId] = [SP].[PlayerId]
												AND [SP].[DeletedDate] IS NULL
												AND [SP].[IsActive] = 1
    WHERE [OP].[DeletedDate] IS NULL
		AND [CS].[LookupName] = 'activeUserstatus'
    GROUP BY [OI].[OrganizationId],
		   [OI].[OrganizationName],
		   [SP].[SeasonId],
		   [OP].[PlayerId],
		   [UI].[UserId],
		   [UI].FullName,
		   [UP].[BirthDate],
		   [UP].[HighSchoolGraduation],
		   [OI].[DefaultSportsId]
)

GO


