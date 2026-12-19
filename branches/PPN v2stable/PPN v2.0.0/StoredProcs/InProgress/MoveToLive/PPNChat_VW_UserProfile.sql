USE [PPNChat]
GO

/****** Object:  View [dbo].[VW_UserProfile]    Script Date: 1/31/2018 4:27:23 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


ALTER VIEW [dbo].[VW_UserProfile]
AS
	SELECT 
		[UI].[UserId],
		UI.UserName,
		[FirstName],
		[LastName],
		(UPPER([UI].[LastName])+', '+CASE
									WHEN ISNULL([UI].[FirstName], '') = ''
									THEN ''
									ELSE UPPER(LEFT([UI].[FirstName], 1)) + RIGHT([UI].[FirstName], LEN([UI].[FirstName]) - 1)
									END) AS                          [FullName],
		  (ISNULL([UI].[FirstName], '')+' '+ISNULL([UI].[LastName], '')) AS [FullName1],
		  [UI].[UserEmail],
		  [UI].[EditionCategoryId],
		  [EC].[ShortName] AS	[EditionCategoryShortName],
		  [UP].[BirthDate],
		CASE WHEN [UserProfileImage] IS NOT NULL THEN [UserProfileImage] ELSE NULL END AS [UserProfileImage] 
	FROM 
		[DEV_June42015].[dbo].[UserInfo] AS [UI] WITH (NOLOCK)
	LEFT JOIN [DEV_June42015].[dbo].[EditionCategory] AS [EC] WITH (NOLock) ON [UI].[EditionCategoryId] = [EC].[EditionCategoryId]
	LEFT JOIN [DEV_June42015].[dbo].[UserProfile] AS [UP] WITH (NOLOCK) ON [UP].[UserId] = [UI].[UserId]
												AND [UP].[DeletedDate] IS NULL
	WHERE [UI].[DeletedDate] IS NULL				 


GO


