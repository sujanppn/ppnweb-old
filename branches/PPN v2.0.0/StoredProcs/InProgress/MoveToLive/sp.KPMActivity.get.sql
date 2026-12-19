
/* This procedure is used to get list of activity for the KPM
Created by:      Manoj Kumar Shrestha
Created Date:    24-May-2016
Desc:            Get data from  [dbo].[PBActivity] 
Test: 
	EXEC  [dbo].[sp.ActivityListForKPM.get]
	@RequestingUserId	= 335
	,@OrganizationId	= 0
	,@SportsId			= 1
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

CREATE PROCEDURE [dbo].[sp.ActivityListForKPM.get]
(
	@RequestingUserId		INT
	,@OrganizationId		INT
	,@SportsId				INT
	,@PageNumber INT = 1
	,@ShowDeleted SMALLINT = 0
	,@PageSize INT = 20
	,@ShowAll INT = 0
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @TotalRecords INT = 0;
	
	CREATE TABLE #Tmp_Activity
	(
		RowNumber INT IDENTITY
		,PBActivityId INT
		,ActivityName VARCHAR(200)
	);
	
	-- For Player
	IF EXISTS (SELECT 1 FROM UserInfo where UserId = @RequestingUserId 
				AND EditionCategoryId = (SELECT EditionCategoryId FROM [dbo].[EditionCategory] WHERE ShortName = 'PL' )
				AND DeletedDate IS NULL)
	BEGIN
		-- selecting own created activity only
		INSERT INTO #Tmp_Activity (PBActivityId, ActivityName)
		SELECT PA.PBActivityId, PA.ActivityName		
		FROM 
			[dbo].[PBActivity] PA WITH (NOLOCK)
		WHERE
			PA.CreatedBy = @RequestingUserId
			AND PA.SecurityType = 'PR'
			AND PA.UseinKPM = 1
			
		-- SELECT Activity (invited through Event to Player)
		INSERT INTO #Tmp_Activity (PBActivityId, ActivityName)
		SELECT DISTINCT PA.PBActivityId, PA.ActivityName		
		FROM 
			[dbo].[PBActivity] PA WITH (NOLOCK)
		INNER JOIN
			[dbo].[PBTemplateActivity] PTA WITH (NOLOCK)
			ON PA.PBActivityId = PTA.PBActivityId
		INNER JOIN
			[dbo].[PBTemplateActivityGroup] PTAG WITH (NOLOCK)
			ON PTA.PBTemplateActivityGroupId = PTAG.PBTemplateActivityGroupId
		INNER JOIN
			[dbo].[EventMeta] EM WITH (NOLOCK)
			ON PTAG.PBTemplateId = EM.ProgramTemplateId
		INNER JOIN
			[dbo].[InviteesAttendance] IA WITH (NOLOCK)
			ON EM.EventMetaId = IA.EventMetaId
		INNER JOIN
			[dbo].[OrganizationInfo] OI WITH (NOLOCK)
			ON EM.OwnerOrganizationId = OI.OrganizationId
		WHERE
			PA.SecurityType <> 'PR'
			AND IA.UserId = @RequestingUserId
			AND OI.DefaultSportsId = @SportsId
			AND PA.UseinKPM = 1
			AND PA.AllowPlayerToUseinKPM = 1
			AND PTA.DeletedDate IS NULL
			AND PTAG.DeletedDate IS NULL
			AND EM.DeletedDate IS NULL
			AND IA.DeletedDate IS NULL
	
		-- SELECT Activity from (TRYOUT)
		INSERT INTO #Tmp_Activity (PBActivityId, ActivityName)
		SELECT DISTINCT PA.PBActivityId, PA.ActivityName		
		FROM 
			[dbo].[PBActivity] PA WITH (NOLOCK)
		INNER JOIN
			[dbo].[PBTemplateActivity] PTA WITH (NOLOCK)
			ON PA.PBActivityId = PTA.PBActivityId
		INNER JOIN
			[dbo].[PBTemplateActivityGroup] PTAG WITH (NOLOCK)
			ON PTA.PBTemplateActivityGroupId = PTAG.PBTemplateActivityGroupId
		INNER JOIN
			[dbo].[EventMeta] EM WITH (NOLOCK)
			ON PTAG.PBTemplateId = EM.ProgramTemplateId
		INNER JOIN
			[dbo].[Tryouts] T WITH (NOLOCK)
			ON EM.EventMetaId = T.EventMetaId
		INNER JOIN
			[dbo].[OrganizationInfo] OI WITH (NOLOCK)
			ON EM.OwnerOrganizationId = OI.OrganizationId
		LEFT JOIN 
			#Tmp_Activity TA
			ON TA.PBActivityId = PA.PBActivityId
		WHERE
			PA.SecurityType <> 'PR'
			AND T.UserId = @RequestingUserId
			AND OI.DefaultSportsId = @SportsId
			AND PA.UseinKPM = 1
			AND PA.AllowPlayerToUseinKPM = 1
			AND TA.PBActivityId IS NULL
			AND PTA.DeletedDate IS NULL
			AND PTAG.DeletedDate IS NULL
			AND EM.DeletedDate IS NULL
			AND T.DeletedDate IS NULL
	END;
	
	--==== FOR COACH
	IF EXISTS (SELECT 1 FROM UserInfo where UserId = @RequestingUserId 
				AND EditionCategoryId = (SELECT EditionCategoryId FROM [dbo].[EditionCategory] WHERE ShortName = 'CO' )
				AND DeletedDate IS NULL)
	BEGIN
		-- SELECT Activity owned by organization s/he is connected
		INSERT INTO #Tmp_Activity (PBActivityId, ActivityName)
		SELECT DISTINCT PA.PBActivityId, PA.ActivityName		
		FROM 
			[dbo].[PBActivity] PA WITH (NOLOCK)
		INNER JOIN
			[dbo].[PBTemplateActivity] PTA WITH (NOLOCK)
			ON PA.PBActivityId = PTA.PBActivityId
		INNER JOIN
			[dbo].[PBTemplateActivityGroup] PTAG WITH (NOLOCK)
			ON PTA.PBTemplateActivityGroupId = PTAG.PBTemplateActivityGroupId
		INNER JOIN
			[dbo].[EventMeta] EM WITH (NOLOCK)
			ON PTAG.PBTemplateId = EM.ProgramTemplateId
		INNER JOIN
			[dbo].[OrganizationCOach] OC WITH (NOLOCK)
			ON EM.OwnerOrganizationId = OC.OrganizationId
		LEFT JOIN
			VWTerminatedUser VTU
			ON OC.OrganizationId = VTU.OrganizationId
			AND OC.UserId = VTU.UserId
		WHERE
			PA.SecurityType <> 'PR'
			AND EM.OwnerOrganizationId = @OrganizationId
			AND OC.UserId = @RequestingUserId
			AND PA.UseinKPM = 1
			AND VTU.OrguserStatusId IS NULL
			AND PTA.DeletedDate IS NULL
			AND PTAG.DeletedDate IS NULL
			AND EM.DeletedDate IS NULL
	
	END;
	
	SELECT 
		*
	FROM 
		#Tmp_Activity
	WHERE 
	 (@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
	 AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	 
	SELECT @TotalRecords = COUNT(1) FROM #Tmp_Activity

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