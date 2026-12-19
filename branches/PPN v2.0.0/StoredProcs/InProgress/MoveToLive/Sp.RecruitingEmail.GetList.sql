

/* This procedure is used to Get recruiting email List
Created by:      Manoj Kumar Shrestha
Created Date:    04-Nov-2016
Desc:            Update Data to [dbo].[RecruitingEmail] 
Test:

EXEC	[dbo].[Sp.RecruitingEmail.GetList]
	@OrganizationId = 2
	,@RequestingUserId	= 3
	,@TimeZoneIdentifier = 345
	,@PageNumber = 1
	,@PageSize = 20
	,@ShowAll = 0
	
*/
/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[Sp.RecruitingEmail.GetList]
(
	@OrganizationId		INT = 0
	,@RequestingUserId INT = 0
	,@TimeZoneIdentifier NVARCHAR(100) = 'Central Standard Time'
	,@PageNumber INT = 1
	,@PageSize INT = 20
	,@ShowAll INT = 0
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @TotalRecords INT
	
	SET @TimeZoneIdentifier = [TSqlToolbox].[DateTimeUtil].[Fn.CheckTimeZone](@TimeZoneIdentifier);
	
	
	
	SELECT 
		ROW_NUMBER() OVER(ORDER BY RE.SendDate DESC) AS RowNumber
		,RE.RecruitingEmailId
		,RE.EmailSubject AS EmailSubject
		,[dbo].[fn_RemoveHTMLFromText] (RE.EmailText) AS EmailText
		, RE.SendBy AS SendBy
		, (UI.FirstName + ' ' + UI.LastName) AS SendByName
		, [TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,SendDate) AS SendDate
		, RE.ToCoachIds AS ToCoachIds
		, ( SELECT STUFF((SELECT ',' + RC.CoachName
			FROM
				(SELECT Items FROM  dbo.SplitBy(RE.ToCoachIds,',')) T
			INNER JOIN
				[dbo].[RecruitingCoach] RC WITH (NOLOCK)
				ON T.Items = RC.RecruitingCoachId
			FOR XML PATH ('')),1,1,'')
			) AS ToCoachNames
		INTO #TmpEmail			
	FROM
		[dbo].[RecruitingEmail] RE  WITH (NOLOCK)
	LEFT JOIN
		[dbo].[UserInfo] UI WITH (NOLOCK)
		ON RE.SendBy = UI.UserId
	WHERE
		OrganizationId = @OrganizationId;
		
	SELECT * FROM #TmpEmail
	WHERE 
	(@ShowAll = 1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
	AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	ORDER BY RowNumber
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #TmpEmail

	-- ONLY WHEN SHOW ALL IS 0
	IF @ShowAll <> 1 
	BEGIN
		SELECT
		@PageNumber AS PageNumber
		,@PageSize AS PageSize
		,@TotalRecords AS TotalRecords
		,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END;
	
	
END;