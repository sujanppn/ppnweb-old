
/* This procedure is used to get list of activity for the KPM
-- Activity should be assigned First to Event
Created by:      Manoj Kumar Shrestha
Created Date:    24-May-2016
Desc:            Get data from  [dbo].[PBActivity] 
Test: 
	EXEC  [dbo].[sp.ActivityListForKPM.get]
	@RequestingUserId	= 1185
	,@UserId			= 1185
	,@OrganizationId	= 0
	,@SportsId			= 1
*/

/*
Updated By: Manoj Kumar Shrestha
Change Log Date: 13-Dec-2017
Desc: Coach self created Activity, Attached to Event is selected
*/

ALTER PROCEDURE [dbo].[sp.ActivityListForKPM.get]
(
	@RequestingUserId		INT
	,@OrganizationId		INT
	,@UserId				INT		-- required if parent want to query
	,@SportsId				INT
	,@PageNumber 	INT = 1
	,@ShowDeleted 	SMALLINT = 0
	,@PageSize 		INT = 20
	,@ShowAll 		INT = 0
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @TotalRecords INT = 0;
	DECLARE @IsParent BIT = 0
	
	-- check requesting User is parent of given user or not
	EXEC [dbo].[sp.IsParent.check]
	 @UserId  = @UserId
	,@RequestingUserId = @RequestingUserId
	,@IsParent = @IsParent OUTPUT
	
	CREATE TABLE #Tmp_Activity
	(
		RowNumber INT IDENTITY
		,PBActivityId INT
		,ActivityName VARCHAR(200)
		,PBActivityTypeId INT
		,ActivityTypeLookUp VARCHAR(60)
	);
	
	-- For Player
	IF EXISTS (SELECT 1 FROM UserInfo where UserId = @UserId 
				AND EditionCategoryId = (SELECT EditionCategoryId FROM [dbo].[EditionCategory] WHERE ShortName = 'PL' )
				AND DeletedDate IS NULL)
		AND (@IsParent = 1 OR @RequestingUserId = @UserId)
	BEGIN
		-- selecting own created activity only
		INSERT INTO #Tmp_Activity (PBActivityId, ActivityName,PBActivityTypeId, ActivityTypeLookUp )
		SELECT PA.PBActivityId, PA.ActivityName, PAT.PBActivityTypeId, PAT.LookupName AS ActivityTypeLookUp
		FROM 
			[dbo].[PBActivity] PA WITH (NOLOCK)
		INNER JOIN
			[dbo].[PBActivityType] PAT WITH (NOLOCK)
			ON PAT.PBActivityTypeId = PA.PBActivityTypeId
		WHERE
			PA.CreatedBy IN(@RequestingUserId,@UserId)
			AND PA.SecurityType = 'PR'
			AND PA.UseinKPM = 1
			
		-- SELECT Activity AllowPlayerToUseinKPM
		INSERT INTO #Tmp_Activity (PBActivityId, ActivityName,PBActivityTypeId, ActivityTypeLookUp)
		SELECT DISTINCT PA.PBActivityId, PA.ActivityName, PAT.PBActivityTypeId, PAT.LookupName AS ActivityTypeLookUp		
		FROM 
			[dbo].[PBActivity] PA WITH (NOLOCK)
		INNER JOIN
			[dbo].[PBActivityType] PAT WITH (NOLOCK)
			ON PAT.PBActivityTypeId = PA.PBActivityTypeId
		INNER JOIN
			[dbo].[OrganizationInfo] OI WITH (NOLOCK)
			ON PA.OrganizationId = OI.OrganizationId
		WHERE
			PA.SecurityType = 'OR'
			AND OI.DefaultSportsId = @SportsId
			--AND (CASE WHEN SP.SportsId IS NULL THEN @SportsId ELSE SP.SportsId END) = @SportsId
			AND PA.UseinKPM = 1
			AND PA.AllowPlayerToUseinKPM = 1
			AND PA.DeletedDate IS NULL
			
			
		-- SELECT Activity (invited through Event to Player)
		INSERT INTO #Tmp_Activity (PBActivityId, ActivityName,PBActivityTypeId, ActivityTypeLookUp)
		SELECT DISTINCT PA.PBActivityId, PA.ActivityName, PAT.PBActivityTypeId, PAT.LookupName AS ActivityTypeLookUp		
		FROM 
			[dbo].[PBActivity] PA WITH (NOLOCK)
		INNER JOIN
			[dbo].[PBActivityType] PAT WITH (NOLOCK)
			ON PAT.PBActivityTypeId = PA.PBActivityTypeId
		INNER JOIN
			[dbo].[PBTemplateActivity] PTA WITH (NOLOCK)
			ON PA.PBActivityId = PTA.PBActivityId
		INNER JOIN
			[dbo].[PBTemplateActivitySection] PAS WITH (NOLOCK)
			ON PAS.PBTemplateActivitySectionId = PTA.PBTemplateActivitySectionId
		INNER JOIN
			[dbo].[PBTemplateActivityGroup] PTAG WITH (NOLOCK)
			ON PAS.PBTemplateActivityGroupId = PTAG.PBTemplateActivityGroupId
		INNER JOIN
			[dbo].[EventMeta] EM WITH (NOLOCK)
			ON PTAG.PBTemplateId = EM.ProgramTemplateId
		INNER JOIN
			[dbo].[InviteesAttendance] IA WITH (NOLOCK)
			ON EM.EventMetaId = IA.EventMetaId
		INNER JOIN
			[dbo].[OrganizationInfo] OI WITH (NOLOCK)
			ON EM.OwnerOrganizationId = OI.OrganizationId
		/*LEFT JOIN
			[dbo].[PBActivitySports] SP
			ON SP.PBActivityId = PA.PBActivityId*/
		WHERE
			PA.SecurityType <> 'PR'
			AND IA.UserId = @UserId
			AND OI.DefaultSportsId = @SportsId
			--AND (CASE WHEN SP.SportsId IS NULL THEN @SportsId ELSE SP.SportsId END) = @SportsId
			AND PA.UseinKPM = 1
			AND PA.AllowPlayerToUseinKPM = 1
			AND PA.DeletedDate IS NULL
			AND PTA.DeletedDate IS NULL
			AND PTAG.DeletedDate IS NULL
			AND EM.DeletedDate IS NULL
			AND IA.DeletedDate IS NULL
	
		-- SELECT Activity from (TRYOUT)
		INSERT INTO #Tmp_Activity (PBActivityId, ActivityName,PBActivityTypeId, ActivityTypeLookUp)
		SELECT DISTINCT PA.PBActivityId, PA.ActivityName, PAT.PBActivityTypeId, PAT.LookupName AS ActivityTypeLookUp		
		FROM 
			[dbo].[PBActivity] PA WITH (NOLOCK)
		INNER JOIN
			[dbo].[PBActivityType] PAT WITH (NOLOCK)
			ON PAT.PBActivityTypeId = PA.PBActivityTypeId
		INNER JOIN
			[dbo].[PBTemplateActivity] PTA WITH (NOLOCK)
			ON PA.PBActivityId = PTA.PBActivityId
		INNER JOIN
			[dbo].[PBTemplateActivitySection] PAS WITH (NOLOCK)
			ON PAS.PBTemplateActivitySectionId = PTA.PBTemplateActivitySectionId
		INNER JOIN
			[dbo].[PBTemplateActivityGroup] PTAG WITH (NOLOCK)
			ON PAS.PBTemplateActivityGroupId = PTAG.PBTemplateActivityGroupId
		INNER JOIN
			[dbo].[EventMeta] EM WITH (NOLOCK)
			ON PTAG.PBTemplateId = EM.ProgramTemplateId
		INNER JOIN
			[dbo].[Tryouts] T WITH (NOLOCK)
			ON EM.EventMetaId = T.EventMetaId
		INNER JOIN
			[dbo].[OrganizationInfo] OI WITH (NOLOCK)
			ON EM.OwnerOrganizationId = OI.OrganizationId
		/*LEFT JOIN
			[dbo].[PBActivitySports] SP
			ON SP.PBActivityId = PA.PBActivityId*/
		LEFT JOIN 
			#Tmp_Activity TA
			ON TA.PBActivityId = PA.PBActivityId
		WHERE
			PA.SecurityType <> 'PR'
			AND T.UserId = @UserId
			AND OI.DefaultSportsId = @SportsId
			--AND (CASE WHEN SP.SportsId IS NULL THEN @SportsId ELSE SP.SportsId END) = @SportsId
			AND PA.UseinKPM = 1
			AND PA.AllowPlayerToUseinKPM = 1
			AND PA.DeletedDate IS NULL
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
		INSERT INTO #Tmp_Activity (PBActivityId, ActivityName,PBActivityTypeId, ActivityTypeLookUp)
		SELECT DISTINCT PA.PBActivityId, PA.ActivityName, PAT.PBActivityTypeId, PAT.LookupName AS ActivityTypeLookUp		
		FROM 
			[dbo].[PBActivity] PA WITH (NOLOCK)
		INNER JOIN
			[dbo].[PBActivityType] PAT WITH (NOLOCK)
			ON PAT.PBActivityTypeId = PA.PBActivityTypeId
		INNER JOIN
			[dbo].[PBTemplateActivity] PTA WITH (NOLOCK)
			ON PA.PBActivityId = PTA.PBActivityId
		INNER JOIN
			[dbo].[PBTemplateActivitySection] PAS WITH (NOLOCK)
			ON PAS.PBTemplateActivitySectionId = PTA.PBTemplateActivitySectionId
		INNER JOIN
			[dbo].[PBTemplateActivityGroup] PTAG WITH (NOLOCK)
			ON PAS.PBTemplateActivityGroupId = PTAG.PBTemplateActivityGroupId
		INNER JOIN
			[dbo].[EventMeta] EM WITH (NOLOCK)
			ON PTAG.PBTemplateId = EM.ProgramTemplateId
		INNER JOIN
			[dbo].[OrganizationCOach] OC WITH (NOLOCK)
			ON EM.OwnerOrganizationId = OC.OrganizationId
		INNER JOIN
			VWOrgUserLatestStatus VLS	
			ON OC.OrganizationId = VLS.OrganizationId
			AND OC.UserId = VLS.UserId
		INNER JOIN
			[dbo].[ContractStatus] CS WITH (NOLOCK)
			ON VLS.UserStatusId = CS.StatusId
		WHERE
			PA.SecurityType <> 'PR'
			AND EM.OwnerOrganizationId = @OrganizationId
			AND OC.UserId = @RequestingUserId
			AND PA.UseinKPM = 1
			AND CS.LookupName = 'activeUserstatus'
			AND PA.DeletedDate IS NULL
			--AND @CurDate BETWEEN VLS.EffectiveDate AND EffectiveToDate
			AND PTA.DeletedDate IS NULL
			AND PTAG.DeletedDate IS NULL
			AND EM.DeletedDate IS NULL
			
		-- SELECT Activity SELF CREATED BY COACH
		INSERT INTO #Tmp_Activity (PBActivityId, ActivityName,PBActivityTypeId, ActivityTypeLookUp)
		SELECT DISTINCT PA.PBActivityId, PA.ActivityName, PAT.PBActivityTypeId, PAT.LookupName AS ActivityTypeLookUp		
		FROM 
			[dbo].[PBActivity] PA WITH (NOLOCK)
		INNER JOIN
			[dbo].[PBActivityType] PAT WITH (NOLOCK)
			ON PAT.PBActivityTypeId = PA.PBActivityTypeId
		INNER JOIN
			[dbo].[PBTemplateActivity] PTA WITH (NOLOCK)
			ON PA.PBActivityId = PTA.PBActivityId
		INNER JOIN
			[dbo].[PBTemplateActivitySection] PAS WITH (NOLOCK)
			ON PAS.PBTemplateActivitySectionId = PTA.PBTemplateActivitySectionId
		INNER JOIN
			[dbo].[PBTemplateActivityGroup] PTAG WITH (NOLOCK)
			ON PAS.PBTemplateActivityGroupId = PTAG.PBTemplateActivityGroupId
		INNER JOIN
			[dbo].[EventMeta] EM WITH (NOLOCK)
			ON PTAG.PBTemplateId = EM.ProgramTemplateId
		INNER JOIN
			[dbo].[OrganizationCOach] OC WITH (NOLOCK)
			ON EM.OwnerOrganizationId = OC.OrganizationId
		INNER JOIN
			VWOrgUserLatestStatus VLS	
			ON OC.OrganizationId = VLS.OrganizationId
			AND OC.UserId = VLS.UserId
		INNER JOIN
			[dbo].[ContractStatus] CS WITH (NOLOCK)
			ON VLS.UserStatusId = CS.StatusId
		WHERE
			 EM.OwnerOrganizationId = @OrganizationId
			AND OC.UserId = @RequestingUserId
			AND PA.CreatedBy = @RequestingUserId
			AND PA.UseinKPM = 1
			AND CS.LookupName = 'activeUserstatus'
			AND PA.DeletedDate IS NULL
			--AND @CurDate BETWEEN VLS.EffectiveDate AND EffectiveToDate
			AND PTA.DeletedDate IS NULL
			AND PTAG.DeletedDate IS NULL
			AND EM.DeletedDate IS NULL
	
	END;
	
	-- get the System type Activity and allow to use in kpm
	INSERT INTO #Tmp_Activity (PBActivityId, ActivityName, PBActivityTypeId, ActivityTypeLookUp)
	SELECT DISTINCT PA.PBActivityId, PA.ActivityName, PAT.PBActivityTypeId, PAT.LookupName AS ActivityTypeLookUp		
	FROM 
		[dbo].[PBActivity] PA WITH (NOLOCK)
	INNER JOIN
		[dbo].[PBActivityType] PAT WITH (NOLOCK)
		ON PAT.PBActivityTypeId = PA.PBActivityTypeId
	WHERE 
		PA.SecurityType = 'SY'
		AND PA.UseinKPM = 1
		AND PA.DeletedDate IS NULL
	
	SELECT 
		*
	FROM 
		#Tmp_Activity
	WHERE 
	 (@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
	 AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	 ORDER BY ActivityName
	 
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