

/*
Created by:      Vivek Shrestha
Created Date:    3/23/2015
Desc:            To Get Data From [dbo].[EventTicker] 
Test: 
EXEC [dbo].[sp.EventTicker.Get]
@UserId = 318
,@Organizationid = 0
,@PageNumber = 1
,@PageSize = 2
,@ShowDeleted = 0
,@ShowAll = 1
,@UserTimeZone = '-300'
--,@ValidUpto = '5/27/2015 3:45:45 PM'
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.EventTicker.Get]
(
	@UserId INT
	,@OrganizationId INT = 0
	,@SeasonTeamId INT = 0
	,@ValidUpto DATETIME = NULL
	,@UserTimeZone NVARCHAR(300) = 'Central Standard Time'
	,@PageNumber INT = 1
	,@ShowDeleted SMALLINT = 0
	,@PageSize INT = 20
	,@ShowAll INT = 0
) AS 
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;


	DECLARE @TotalRecords INT = 0;

	DECLARE	@EditionCat VARCHAR(5) = (Select E.ShortName from UserInfo U join EditionCategory E on U.EditionCategoryId = E.EditionCategoryId where U.UserId =  @UserId)

	IF OBJECT_ID('tempdb..#UserOrganization') IS NOT NULL 
		DROP TABLE #UserOrganization
	CREATE TABLE #UserOrganization
	(
		OrganizationId INT
	)
	Print @EditionCat
	IF @EditionCat = 'PL'
		INSERT INTO #UserOrganization(OrganizationId) 
			Select OP.OrganizationId from OrgPlayer OP 
			LEFT JOIN
				VWTerminatedUser VTU
				ON OP.OrganizationId = VTU.OrganizationId
				AND OP.UserId = VTU.UserId
			where OP.UserId = @UserId  
			AND VTU.OrgUserStatusId IS NULL
			AND OP.DeletedDate IS NULL
	
	----Select * from #UserOrganization
	IF @EditionCat = 'CO'
		INSERT INTO #UserOrganization(OrganizationId) 
			Select OC.OrganizationId from OrganizationCoach OC
			LEFT JOIN
				VWTerminatedUser VTU
				ON OC.OrganizationId = VTU.OrganizationId
				AND OC.UserId = VTU.UserId
			where OC.UserId = @UserId
			AND VTU.OrgUserStatusId IS NULL
			AND OC.DeletedDate IS NULL

	--IF (@OrganizationId != 0 OR @OrganizationId IS NOT NULL)
	BEGIN
		SET @UserTimeZone = [TSqlToolbox].[DateTimeUtil].[Fn.CheckTimeZone](@UserTimeZone);
		SET @ValidUpto =  [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (@UserTimeZone,@ValidUpto );

		WITH TMP_TBL AS
		(
		SELECT
		(ROW_NUMBER() OVER(ORDER BY E.[EventTickerId]))  AS RowNumber
		,E.EventTickerId
		FROM
		[dbo].[EventTicker] E WITH(NOLOCK)
		INNER JOIN
			#UserOrganization T
			ON E.OrganizationId = T.OrganizationId
		WHERE 
			E.OrganizationId = (CASE WHEN ISNULL(@OrganizationId,0) = 0 THEN E.OrganizationId ELSE @OrganizationId END)
			AND (ISNULL(@SeasonTeamId,0) = 0 OR E.SeasonTeamId = @SeasonTeamId)
			AND (ISNULL(@ValidUpto,0) = 0 OR E.ValidUpto > @ValidUpto)
			AND E.IsActive = 1
		
			AND (E.DeletedDate IS NULL OR (@ShowDeleted = 1))
		)


		SELECT
			RowNumber
			,ISNULL(E.[EventTickerId],0) AS EventTickerId
			,ISNULL(E.[OrganizationId],0) AS OrganizationId
			,ISNULL(E.[SeasonTeamId],0) AS SeasonTeamId
			,ISNULL(E.[TickerData],'') AS TickerData
			,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@UserTimeZone,E.[StartDate] ) AS StartDate
			,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@UserTimeZone,E.[ValidUpto] ) AS ValidUpto
			--,ISNULL(CONVERT(VARCHAR(10),E.[StartDate],1),'') AS StartDate
			--,ISNULL(CONVERT(VARCHAR(10),E.[ValidUpto],1),'') AS ValidUpto
			,ISNULL(E.[IsActive],1) AS IsActive
			,ISNULL(E.[CreatedBy],0) AS CreatedBy
			,ISNULL(CONVERT(VARCHAR(10),E.[CreatedDate],1),'') AS CreatedDate
			,ISNULL(E.[UpdatedBy],0) AS UpdatedBy
			,ISNULL(CONVERT(VARCHAR(10),E.[UpdatedDate],1),'') AS UpdatedDate
			,ISNULL(E.[DeletedBy],0) AS DeletedBy
			,ISNULL(CONVERT(VARCHAR(10),E.[DeletedDate],1),'') AS DeletedDate
	
		INTO #TBL_EventTicker
		FROM 
			TMP_TBL T
		INNER JOIN
			[dbo].[EventTicker] E  WITH(NOLOCK) ON E.EventTickerId = T.EventTickerId
			Order By E.StartDate desc
	END

	 SELECT * FROM #TBL_EventTicker
	 WHERE 
	 (@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
	 AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	 -- Finally Bind Pagination Info
	 SELECT @TotalRecords = COUNT(1) FROM #TBL_EventTicker

	 SELECT
	 @PageNumber AS PageNumber
	 ,@PageSize AS PageSize
	 ,@TotalRecords AS TotalRecords
	 ,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages


	 DROP TABLE  #TBL_EventTicker;
END




