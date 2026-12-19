

ALTER VIEW [dbo].[VW_UserProfile]
AS
	SELECT [UI].[UserId],
		  [FirstName],
		  [LastName],
		  (UPPER([UI].[LastName])+', '+CASE
									WHEN ISNULL([UI].[FirstName], '') = ''
									THEN ''
									ELSE UPPER(LEFT([UI].[FirstName], 1)) + SUBSTRING([FirstName],2, LEN([FirstName]) )
									END) AS                          [FullName],
		  (ISNULL([UI].[FirstName], '')+' '+ISNULL([UI].[LastName], '')) AS [FullName1],
		  [UI].[UserEmail],
		  [UI].[EditionCategoryId],
		  [EC].[ShortName] AS                                               [EditionCategoryShortName],
		  [UP].[BirthDate],
		  [UP].[UserProfileImage],
		  [UP].[SportsId],
		  [UP].[Height],
		  [UP].[Weight],
		  [UP].[WeightUnitId],
		  [UP].[PhoneNumber],
		  [UP].[CellNumber],
		  [UP].[HighSchoolGraduation],
		  [UI].[CreatedDate],
		  [UI].[LastLogin]
		  ,ui.EmailVerified
	FROM [dbo].[UserInfo] AS [UI] WITH (NOLOCK)
	LEFT JOIN [EditionCategory] AS [EC] WITH (NOLock) ON [UI].[EditionCategoryId] = [EC].[EditionCategoryId]
	LEFT JOIN [dbo].[UserProfile] AS [UP] WITH (NOLOCK) ON [UP].[UserId] = [UI].[UserId]
												AND [UP].[DeletedDate] IS NULL
	WHERE [UI].[DeletedDate] IS NULL



GO


