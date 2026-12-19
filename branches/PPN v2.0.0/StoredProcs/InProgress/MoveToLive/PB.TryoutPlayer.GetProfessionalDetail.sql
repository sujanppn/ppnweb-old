
/*THIS PROCEDURE IS USED TO GET THE PLAYER PROFESSIONAL INFORMATION
@Created By: Vivek Shrestha
Created Date: 7-JUL-20015
Test: 

	EXEC [dbo].[PB.TryoutPlayer.GetProfessionalDetail]
	@TryoutId	= 1925
	,@RequestingUserId = 323
	,@RootURL = 'http://localhost'
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[PB.TryoutPlayer.GetProfessionalDetail]
(
	@TryoutId INT
	,@RequestingUserId INT
	,@SportsId INT = NULL
	,@RootURL VARCHAR(MAX) = ''
)
AS
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @eventMetaId INT
	DECLARE @organizationId INT, @userId INT, @tryoutNumber INT
	DECLARE @programTypeCode VARCHAR(50) = ''
	DECLARE @completeFlag BIT = 0
	DECLARE @completedDate DATETIME = NULL
	DECLARE @useScore BIT = 0, @IsProgramSkipped BIT = 0
	DECLARE @eventOwnerId INT = NULL
	DECLARE @dueDate DATETIME = NULL
	
	Select @eventMetaId = T.EventMetaId, @userId = T.UserId, @tryoutNumber = T.TryoutNumber,
		@programTypeCode = ISNULL(EM.ProgramTypeCode,'')
		, @completeFlag = CASE WHEN ISNULL(T.CompletedDate, 0) = 0 THEN CAST(0 AS BIT) ELSE CAST(1 AS BIT) END
		, @completedDate = T.CompletedDate
		, @useScore = ISNULL(PT.UseScore, CAST(0 AS BIT))
		, @eventOwnerId = EM.OwnerUserID
		, @dueDate = EM.EndDate
		, @IsProgramSkipped = CAST(ISNULL(IsProgramSkipped,0) AS BIT)
		FROM Tryouts T 
			INNER JOIN 
		EventMeta EM ON EM.EventMetaId = T.EventMetaId
			INNER JOIN
		PBTemplate PT ON PT.PBTemplateId = EM.ProgramTemplateId
		where T.TryoutId = @TryoutId AND T.DeletedDate IS NULL AND EM.DeletedDate IS NULL
		
	IF @EventMetaId IS NULL
	BEGIN
		RETURN;
	END;
	
	/*-- IF SPORTS ID IS NOT SENT, TAKE SPORTS ID FROM EVENT TYPE OF THE TRYOUT
	Select @SportsId = ET.SportsId, @organizationId = OwnerOrganizationId from EventType ET 
			JOIN
		EventMeta EM ON EM.EventTypeId = ET.EventTypeId
		WHERE EM.EventMetaId = @eventMetaId
		AND EM.DeletedDate IS NULL
		AND ET.DeletedDate IS NULL*/
	
	-- IF SPORTS ID IS NOT SENT, TAKE SPORTS ID FROM EVENT TYPE OF THE TRYOUT
	Select @SportsId = OI.DefaultSportsId, @organizationId = EM.OwnerOrganizationId 
	FROM 
		[dbo].[EventMeta] EM WITH (NOLOCK)
	INNER JOIN
		[dbo].[OrganizationInfo] OI 
		ON EM.OwnerOrganizationId = OI.OrganizationId
	WHERE 
		EM.EventMetaId = @eventMetaId
		AND EM.DeletedDate IS NULL
		AND OI.DeletedDate IS NULL

	

	Declare @HasAccess BIT = 1

	EXEC [dbo].[sp.EventMeta.CheckPermission]
	@EventMetaId = @eventMetaId
	,@UserID = @RequestingUserId
	,@OwnerOrganizationId = @organizationId
	,@HasPermission  = @HasAccess OUTPUT

	IF(@HasAccess != 1 OR @HasAccess IS NULL) -- GIVE ACCESS TO REQUESTING PLAYER'S OWN EVALUATION
	BEGIN
		IF (@programTypeCode NOT IN ('','TRYOUT'))
			BEGIN
			IF ((Select UserId from Tryouts Where TryoutId = @TryoutId) = @RequestingUserId)
			BEGIN
				Set @HasAccess = 1
			END
		END
	END

	--Select @HasAccess AS HasPermission
	--SELECT * FROM MeasurementUnit WHERE MeasurementId = 'pound'
	IF (@HasAccess = 1)
	BEGIN
	--print CAST(@userId AS varchar);
	DECLARE @SeasonTeamId INT = [dbo].[Fn.PlayerLatestTeam.Organizationwise](@userId, @organizationId)
	Declare @currentDate DATETIME = GETUTCDATE()
	Declare @evaluationCoaches VARCHAR(500)
	SELECT @evaluationCoaches = STUFF(
	(
		SELECT ', ' + UI.FullName AS FULLName 
			FROM dbo.EventCoach EC
			INNER JOIN dbo.OrganizationCoach OC on OC.CoachId = EC.CoachId
			INNER JOIN dbo.VW_UserProfile UI on UI.UserId = OC.UserId
			WHERE EC.EventMetaId = @eventMetaId
			AND EC.DeletedDate IS NULL
			AND OC.DeletedDate IS NULL
			ORDER BY  UI.FullName
			FOR XML PATH(''), TYPE
		).value('.[1]','nvarchar(max)'), 1, 2, '')
	
	--=========================	
	DECLARE @PositionName VARCHAR(60), @PositionId INT;
	
	SELECT @PositionId = P.PositionId, @PositionName = P.PositionName
	FROM 
		[dbo].[TryoutContract] TC WITH (NOLOCK)
	INNER JOIN
		[dbo].[Position] P WITH (NOLOCK)
		ON TC.OfferedPositionId = P.PositionId
	WHERE 
		TC.TryoutId = @TryoutId
		AND TC.DeletedDate IS NULL
		AND P.DeletedDate IS NULL
		
	--=========================
	DECLARE @otherPositions VARCHAR(500) =STUFF(
	(
		SELECT ', ' + P.ShortName 
			FROM dbo.TryoutPosition TP
			INNER JOIN Position P ON TP.PositionId = P.PositionId
			INNER JOIN dbo.TryoutContract TC on TC.TryoutContractId = TP.TryoutContractId
			INNER JOIN dbo.Tryouts T on T.TryoutId = TC.TryoutId
			WHERE T.TryoutId = @TryoutId
			AND T.DeletedDate IS NULL
			AND TC.DeletedDate IS NULL
			AND TP.DeletedDate IS NULL
			AND P.DeletedDate IS NULL
			ORDER BY PositionName
			FOR XML PATH(''), TYPE
		).value('.[1]','nvarchar(max)'), 1, 2, '')
	--SELECT @evaluationCoaches
		SELECT
		@TryoutId as TryoutId,
		@IsProgramSkipped AS IsProgramSkipped,
		@tryoutNumber as TryoutNumber,
		@userId as UserId,
		UI.FullName AS FullName,
		CAST(UP.BirthDate AS DATETIME) AS BirthDate,
		[dbo].[Fn.UserAge](UI.UserId, @SportsId) AS Age,
		CASE WHEN UP.UserProfileImage IS NOT NULL THEN @RootURL+ UP.UserProfileImage ELSE '' END AS UserProfileImage,
		UP.Height / 12 AS HeightFeet,
		UP.Height % 12 AS HeightInch,
		(SELECT CASE WHEN (SELECT LookUpName FROM MeasurementUnit WHERE MeasurementId = UP.WeightUnitId) = 'kilogram' THEN CAST(ROUND( UP.Weight * 2.20462, 2) AS DECIMAL(6,2)) ELSE CAST(ROUND( UP.Weight, 2) AS DECIMAL(6,2)) END) AS Weight,
		UP.HighSchoolGraduation AS GraduationYear,
		'['+ ISNULL(SUBSTRING(
					(SELECT ',' 
								+ '{"Name":"'+ SDP.DominantPlaceName +'","Value":"'+ ISNULL(PDS_B.DominantType,'') +'"}'
					FROM 
						[dbo].[SportsDominantPlace] SDP WITH(NOLOCK)
					INNER JOIN 
						[dbo].[PlayerDominantSide] PDS_B WITH(NOLOCK) 
						ON PDS_B.DominantPlaceId = SDP.DominantPlaceId
						AND PDS_B.UserId = @userId
						AND PDS_B.DeletedDate Is NULL
					WHERE SDP.SportsId = @SportsId
						AND SDP.DeletedDate IS NULL
						
					FOR XML PATH(''), TYPE
		).value('.[1]','nvarchar(max)'),2,200000),'') +']' AS SportsDominants,
		
		OST.SeasonTeamName AS SeasonTeamName,
		ISNULL(@PositionName,(SELECT ISNULL(PositionName,'') FROM [dbo].Position WITH (NOLOCK) WHERE PositionId 
					= ([dbo].[Fn.SeasonTeam.GetPrimaryPosition] (UI.UserId, @SeasonTeamId)))) AS PositionName,
		'['+ ISNULL(SUBSTRING(
					(SELECT ',' + '{"Id":"'+  CAST ( AG.ActivityGroupId AS VARCHAR(10)) +'","Value":"'+ AG.ActivityGroupName +'"}'
					FROM 
						[dbo].[EventMeta] EM WITH(NOLOCK)
					INNER JOIN 
						[dbo].[PBTemplate] PT WITH(NOLOCK) ON PT.PBTemplateId = EM.ProgramTemplateId
					INNER JOIN
						[dbo].[PBTemplateActivityGroup] PAG WITH (NOLOCK)
						ON PAG.PBTemplateId = PT.PBTemplateId
					INNER JOIN
						[dbo].[ActivityGroup] AG ON AG.ActivityGroupId = PAG.ActivityGroupId
					WHERE 
						EM.EventMetaId = @EventMetaId
						AND EM.DeletedDate Is NULL
						AND EM.DeletedDate IS NULL
						AND PT.DeletedDate IS NULL
						AND PAG.DeletedDate IS NULL
						AND AG.DeletedDate IS NULL
					Order BY PAG.DisplayOrder
					FOR XML PATH(''), TYPE
		).value('.[1]','nvarchar(max)'),2,200000),'') +']' AS ActivityGroup,

		EM.EventTitle AS EventTitle,
		OI.OrganizationName,
		@useScore AS UseScore,
		@completeFlag AS IsEvaluationComplete,
		@completedDate AS CompletedDate,
		@evaluationCoaches AS EvaluationCoaches,
		@otherPositions AS OtherPositions,
		@dueDate as DueDate,
		@eventOwnerId as AssignedById,
		(Select EO.FullName + ' (' + EC.EditionCategoryName + ')' from VW_UserProfile EO JOIN EditionCategory EC ON EO.EditionCategoryId = EC.EditionCategoryId Where EO.UserId = @eventOwnerId) AS AssignedByName
		FROM VW_UserProfile UI WITH(NOLOCK)
				INNER JOIN
			UserProfile UP WITH(NOLOCK) ON UP.UserId = UI.UserId
				INNER JOIN
			EventMeta EM WITH(NOLOCK) ON EM.EventMetaId = @eventMetaId
				LEFT JOIN
			OrganizationInfo OI WITH(NOLOCK) ON OI.OrganizationId = EM.OwnerOrganizationId
				LEFT JOIN
			OrgSeasonTeam OST WITH(NOLOCK) ON OST.SeasonTeamId = @SeasonTeamId AND OST.DeletedDate IS NULL
		WHERE
			UI.UserId = @userId
			--AND OST.Rosterstatus ='A'
			AND UP.DeletedDate IS NULL
	END
END;

