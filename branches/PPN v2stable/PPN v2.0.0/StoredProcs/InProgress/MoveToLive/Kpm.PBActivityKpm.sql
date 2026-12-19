
/* This procedure is used to get kmp of Biometrics only.
Created by:      Vivek Shrestha
Created Date:    25-May-2016
Desc:            To Get Data From [dbo].[KpmCategory], [dbo].[BioCategory] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)

EXEC [dbo].[Kpm.PBActivityKpm]
 @KpmId = 18
,@KpmYear = 0
,@UserId = 335
,@RequestingUserId = 335
,@MsgType =	@MsgType OUTPUT
,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[Kpm.PBActivityKpm]
(
	@KpmId	INT = 0
	,@UserId		INT = 0
	,@KpmYear		INT = 0
	,@KpmMonth		INT = 0
	,@RequestinguserId INT = 0
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
	
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @OwnerOrganizationId INT, @OwnerUserId INT, @KpmTypeId INT, @PBActivityId INT
	
	-- 
	SELECT @OwnerOrganizationId = OwnerOrganizationId, @OwnerUserId = OwnerUserId
		,@KpmTypeId = KpmTypeId, @PBActivityId = KpmOf
	FROM 
		[dbo].[Kpm] WITH (NOLOCK)
	WHERE
		KpmId = @KpmId
		AND DeletedDate IS NULL;
		
		
	-- KpmType should be Activity (Exercise or Drill)
	IF EXISTS (SELECT 1 FROM [dbo].[KpmType] WITH (NOLOCK) 
					WHERE KpmTypeId = @KpmTypeId
					AND LookupName in ('exercise','drill')
					AND DeletedDate IS NULL)
	BEGIN
	
		-- IF KPM IS SET BY PLAYER THEN ONLY OWNER CAN SEE HIS/HER KPM CHART
		IF @OwnerOrganizationId IS NULL
		BEGIN
			IF @UserId <> @OwnerUserId
			BEGIN
				SET @MsgType = 'ERROR'
				SET @MsgText = 'This is Private Kpm category'
				RETURN
			END;
		END;
		
		-- KPM IS SET BY ORGANIZATION AND USER IS NOT A PLAYER OF THAT ORGANIZATION
		IF @OwnerOrganizationId IS NOT NULL 
			AND @UserId NOT IN (SELECT UserId FROM [dbo].[OrgPlayer] WITH (NOLOCK) 
				WHERE OrganizationId = @OwnerOrganizationId 
				AND DeletedDate IS NULL)
		BEGIN
			SET @MsgType = 'ERROR'
			SET @MsgText = 'User is not member of your organization'
			RETURN;
		END;
		
		SELECT (SELECT FullName FROM VW_UserProfile WHERE UserId = @UserId) AS PlayerName, PBA.ActivityName
			,MU1.MeasurementId AS MeasurementUnitId1, MU2.MeasurementId AS MeasurementUnitId2, MU3.MeasurementId AS MeasurementUnitId3
			,MT1.MeasurementName AS MeasurementTypeName1, MT2.MeasurementName AS MeasurementTypeName2, MT3.MeasurementName AS MeasurementTypeName3
			,MU1.ShortName AS UnitName1, MU2.ShortName AS UnitName2, MU3.ShortName AS UnitName3,ISNULL(PBA.DefaultRankingMeasurement,1) AS DefaultRankingMeasurement
		FROM PBActivity PBA
		LEFT JOIN
			[dbo].[MeasurementUnit] MU1 WITH (NOLOCK)
			ON PBA.MeasurementUnitId = MU1.MeasurementId
			AND MU1.DeletedDate IS NULL
		LEFT JOIN
			[dbo].[MeasurementUnit] MU2 WITH (NOLOCK)
			ON PBA.MeasurementUnitId2 = MU2.MeasurementId
			AND MU2.DeletedDate IS NULL
		LEFT JOIN
			[dbo].[MeasurementUnit] MU3 WITH (NOLOCK)
			ON PBA.MeasurementUnitId3 = MU3.MeasurementId
			AND MU3.DeletedDate IS NULL
		LEFT JOIN
			[dbo].[MeasurementType] MT1 WITH (NOLOCK)
			ON PBA.MeasurementTypeId = MT1.TypeId
			AND MT1.DeletedDate IS NULL
		LEFT JOIN
			[dbo].[MeasurementType] MT2 WITH (NOLOCK)
			ON PBA.MeasurementTypeId2 = MT2.TypeId
			AND MT2.DeletedDate IS NULL
		LEFT JOIN
			[dbo].[MeasurementType] MT3 WITH (NOLOCK)
			ON PBA.MeasurementTypeId3 = MT3.TypeId
			AND MT3.DeletedDate IS NULL
		WHERE PBA.PBActivityId = @PBActivityId

		--Declare @UsesSet BIT = ISNULL((Select UseSet) ,(Select UseSet from PBActivity Where PBActivityId = @PBActivityId))
		--=== selecting Player's Activity Measurement
		SELECT PAM.PlayerActivityMeasurementId, PBTA.PBTemplateActivityId
			,PAM.MeasuredValue AS MeasuredValue1, PAM.MeasuredValue2 AS MeasuredValue2, PAM.MeasuredValue3 AS MeasuredValue3
			,1 AS Reps, ISNULL(PAM.UpdatedDate, PAM.CreatedDate) AS MeasuredDate,ISNULL(PBA.DefaultRankingMeasurement,1) AS DefaultRankingMeasurement
		INTO #Tmp_ActivityMeasurements
		FROM
			[dbo].[Tryouts] T WITH (NOLOCK)
		INNER JOIN
			[dbo].[EventMeta] EM WITH (NOLOCK)
			ON T.EventMetaId = EM.EventMetaId
		INNER JOIN
			[dbo].[UserInfo] UI WITH (NOLOCK)
			ON T.UserId = UI.UserId
		INNER JOIN
			[dbo].[PlayerActivityMeasurement] PAM WITH (NOLOCK)
			ON T.TryoutId = PAM.TryoutId
		INNER JOIN
			[dbo].[PBTemplateActivity] PBTA WITH (NOLOCK)
			ON PBTA.PBTemplateActivityId = PAM.PBTemplateActivityId
		INNER JOIN
			[dbo].[PBActivity] PBA WITH (NOLOCK)
			ON PBA.PBActivityId = PBTA.PBActivityId
		WHERE
			PBA.PBActivityId = @PBActivityId
			AND T.UserId = @UserId
			--AND (EM.OwnerOrganizationId = @OwnerOrganizationId OR ((ISNULL(@OwnerOrganizationId, 0) = 0  OR EM.OwnerOrganizationId IS NULL) AND @OwnerUserId = @UserId))
			AND (PBTA.UseSet = 0 OR PBTA.UseSet IS NULL)
			AND YEAR(ISNULL(PAM.UpdatedDate, PAM.CreatedDate)) = (CASE WHEN ISNULL(@KpmYear,0) = 0 THEN YEAR(ISNULL(PAM.UpdatedDate, PAM.CreatedDate)) ELSE @KpmYear END)
			AND MONTH(ISNULL(PAM.UpdatedDate, PAM.CreatedDate)) = (CASE WHEN ISNULL(@KpmMonth,0) = 0 THEN Month(ISNULL(PAM.UpdatedDate, PAM.CreatedDate)) ELSE @KpmMonth END)
			AND 0 < (CASE WHEN ISNULL(PBA.DefaultRankingMeasurement,1) = 1 THEN ISNULL(PAM.MeasuredValue,0)
						WHEN ISNULL(PBA.DefaultRankingMeasurement,1) = 2 THEN ISNULL(PAM.MeasuredValue2,0)
						WHEN ISNULL(PBA.DefaultRankingMeasurement,1) = 3 THEN ISNULL(PAM.MeasuredValue3,0) END)
			AND T.DeletedDate IS NULL
			AND EM.DeletedDate IS NULL
			AND PAM.DeletedDate IS NULL
			AND PBTA.DeletedDate IS NULL
			AND UI.DeletedDate IS NULL
			
		--ORDER BY ISNULL(PAM.UpdatedDate, PAM.CreatedDate)
		

		INSERT INTO #Tmp_ActivityMeasurements (PlayerActivityMeasurementId, PBTemplateActivityId, MeasuredValue1, MeasuredValue2, MeasuredValue3,
			Reps, MeasuredDate,DefaultRankingMeasurement
		)
		SELECT PAS.PlayerActivitySetId AS PlayerActivityMeasurementId, PBTA.PBTemplateActivityId
			,PAS.MeasuredValue AS MeasuredValue1, PAS.MeasuredValue2 AS MeasuredValue2, PAS.MeasuredValue3 AS MeasuredValue3
			,PAS.Reps, ISNULL(PAS.UpdatedDate, PAS.CreatedDate) AS MeasuredDate, ISNULL(PBA.DefaultRankingMeasurement,1)
		FROM
			[dbo].[Tryouts] T WITH (NOLOCK)
		INNER JOIN
			[dbo].[EventMeta] EM WITH (NOLOCK)
			ON T.EventMetaId = EM.EventMetaId
		INNER JOIN
			[dbo].[UserInfo] UI WITH (NOLOCK)
			ON T.UserId = UI.UserId
		INNER JOIN
			[dbo].[PlayerActivitySet] PAS WITH (NOLOCK)
			ON T.TryoutId = PAS.TryoutId
		INNER JOIN
			[dbo].[PBTemplateActivity] PBTA WITH (NOLOCK)
			ON PBTA.PBTemplateActivityId = PAS.PBTemplateActivityId
		INNER JOIN
			[dbo].[PBActivity] PBA WITH (NOLOCK)
			ON PBA.PBActivityId = PBTA.PBActivityId
		WHERE
			PBA.PBActivityId = @PBActivityId
			AND T.UserId = @UserId
			--AND (EM.OwnerOrganizationId = @OwnerOrganizationId OR ((ISNULL(@OwnerOrganizationId, 0) = 0  OR EM.OwnerOrganizationId IS NULL) AND @OwnerUserId = @UserId))
			AND PBTA.UseSet = 1
			AND YEAR(ISNULL(PAS.UpdatedDate, PAS.CreatedDate)) = (CASE WHEN ISNULL(@KpmYear,0) = 0 THEN YEAR(ISNULL(PAS.UpdatedDate, PAS.CreatedDate)) ELSE @KpmYear END)
			AND MONTH(ISNULL(PAS.UpdatedDate, PAS.CreatedDate)) = (CASE WHEN ISNULL(@KpmMonth,0) = 0 THEN Month(ISNULL(PAS.UpdatedDate, PAS.CreatedDate)) ELSE @KpmMonth END)
			AND 0 < (CASE WHEN ISNULL(PBA.DefaultRankingMeasurement,1) = 1 THEN ISNULL(PAS.MeasuredValue,0)
						WHEN ISNULL(PBA.DefaultRankingMeasurement,1) = 2 THEN ISNULL(PAS.MeasuredValue2,0)
						WHEN ISNULL(PBA.DefaultRankingMeasurement,1) = 3 THEN ISNULL(PAS.MeasuredValue3,0) END)
			AND T.DeletedDate IS NULL
			AND EM.DeletedDate IS NULL
			AND PAS.DeletedDate IS NULL
			AND PBTA.DeletedDate IS NULL
			AND UI.DeletedDate IS NULL
		--GROUP BY UI.FirstName, UI.LastName, PAS.PlayerActivitySetId, T.TryoutId, PBTA.PBTemplateActivityId, PBA.ActivityName
		--	,MU1.MeasurementId, MU2.MeasurementId, MU3.MeasurementId 
		--	,MU1.UnitName, MU2.UnitName, MU3.UnitName
		
		-- select from Player Actitity daily log
		INSERT INTO #Tmp_ActivityMeasurements (PlayerActivityMeasurementId, PBTemplateActivityId, MeasuredValue1, MeasuredValue2, MeasuredValue3, Reps, MeasuredDate,DefaultRankingMeasurement)
		SELECT PDA.Id AS PlayerActivityMeasurementId, PDA.PBActivityId AS PBTemplateActivityId
			,PDA.MeasuredValue1 AS MeasuredValue1, PDA.MeasuredValue2 AS MeasuredValue2, PDA.MeasuredValue3 AS MeasuredValue3
			,1 AS Reps, PDA.[DATE] AS MeasuredDate, ISNULL(PA.DefaultRankingMeasurement,1)
		FROM
			dbo.PlayerDailyActivityLog PDA
		INNER JOIN
			dbo.PBActivity PA
			ON PA.PBActivityId = PDA.PBActivityId
		WHERE
			PDA.PBActivityId = @PBActivityId
			AND PDA.UserId = @UserId
			AND YEAR(PDA.[DATE]) = (CASE WHEN ISNULL(@KpmYear,0) = 0 THEN YEAR(PDA.[DATE]) ELSE @KpmYear END)
			AND MONTH(PDA.[DATE]) = (CASE WHEN ISNULL(@KpmMonth,0) = 0 THEN MONTH(PDA.[DATE]) ELSE @KpmMonth END)
			AND 0 < (CASE WHEN ISNULL(PA.DefaultRankingMeasurement,1) = 1 THEN ISNULL(PDA.MeasuredValue1,0)
						WHEN ISNULL(PA.DefaultRankingMeasurement,1) = 2 THEN ISNULL(PDA.MeasuredValue2,0)
						WHEN ISNULL(PA.DefaultRankingMeasurement,1) = 3 THEN ISNULL(PDA.MeasuredValue3,0) END)
			AND PA.DeletedDate IS NULL
			
		Select * FROM #Tmp_ActivityMeasurements ORDER BY MeasuredDate DESC

		SET @MsgType = 'OK'
		SET @MsgText = ''
	END; 
END;

