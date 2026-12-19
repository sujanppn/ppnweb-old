
/* This procedure is used to get kmp of Biometrics only.
Created by:      Manoj Kumar Shrestha
Created Date:    25-Dec-2015
Desc:            To Get Data From [dbo].[KpmCategory], [dbo].[BioCategory] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)

EXEC [dbo].[Kpm.BiometricsKpm]
@KpmId = 1
,@KpmYear = 2017
,@UserId = 335
,@RequestingUserId = 3
,@MsgType =	@MsgType OUTPUT
,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[Kpm.BiometricsKpm]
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
	
	DECLARE @OwnerOrganizationId INT, @OwnerUserId INT, @KpmTypeId INT, @BioCategoryId INT
	
	-- 
	SELECT @OwnerOrganizationId = OwnerOrganizationId, @OwnerUserId = OwnerUserId
		,@KpmTypeId = KpmTypeId, @BioCategoryId = KpmOf
	FROM 
		[dbo].[Kpm] WITH (NOLOCK)
	WHERE
		KpmId = @KpmId
		AND DeletedDate IS NULL;
		
		
	-- KpmType should be biometrics
	IF EXISTS (SELECT 1 FROM [dbo].[KpmType] WITH (NOLOCK) 
					WHERE KpmTypeId = @KpmTypeId
					AND LookupName = 'biometrics'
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
			/*IF @UserId <> @RequestinguserId
			BEGIN
				SET @MsgType = 'ERROR'
				SET @MsgText = 'You do not have permission'
				RETURN
			END;*/
			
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
		
		--=== selecting player's Biometrics Measurement
		SELECT (UI.FullName) AS PlayerName, BC.CategoryName AS BioCategoryName
			,BMD.MeasurementValue AS MeasuredValue, ISNULL(MU.MeasurementId,MU1.MeasurementId) AS MeasurementUnitId
			,ISNULL(MU.UnitName,MU1.UnitName) AS UnitName, BM.MeasurementDate AS MeasuredDate
		FROM
			[dbo].[BioMeasurement] BM WITH (NOLOCK)
		INNER JOIN
			[dbo].[BioMeasurementDetails] BMD WITH (NOLOCK)
			ON BM.BioMeasurementId = BMD.BioMeasurementId
		INNER JOIN
			[dbo].[VW_UserProfile] UI WITH (NOLOCK)
			ON BM.UserId = UI.UserId
		INNER JOIN
			[dbo].[BioCategory] BC WITH (NOLOCK)
			ON BMD.BioCategoryId = BC.BioCategoryId
		LEFT JOIN
			[dbo].[MeasurementUnit] MU WITH (NOLOCK)
			ON BMD.MeasurementUnitId = MU.MeasurementId
			AND MU.DeletedDate IS NULL
		LEFT JOIN
			[dbo].[MeasurementUnit] MU1 WITH (NOLOCK)
			ON BC.DefaultMeasurementUnitId = MU1.MeasurementId
			AND MU1.DeletedDate IS NULL
		WHERE
			BMD.BioCategoryId = @BioCategoryId
			AND BM.UserId = @UserId
			AND YEAR(BM.MeasurementDate) = (CASE WHEN ISNULL(@KpmYear,0) = 0 THEN YEAR(BM.MeasurementDate) ELSE @KpmYear END)
			AND MONTH(BM.MeasurementDate) = (CASE WHEN ISNULL(@KpmMonth,0) = 0 THEN Month(BM.MeasurementDate) ELSE @KpmMonth END)
			AND BMD.MeasurementValue IS NOT NULL
			AND BM.DeletedDate 	IS NULL
			AND BC.DeletedDate IS NULL
		ORDER BY BM.MeasurementDate
	END;
	
	ELSE
		SELECT (UI.FullName) AS PlayerName, BC.CategoryName AS BioCategoryName
			,BMD.MeasurementValue AS MeasuredValue, MU.MeasurementId AS MeasurementUnitId
			,MU.UnitName AS UnitName, BM.MeasurementDate AS MeasuredDate
		FROM
			[dbo].[BioMeasurement] BM WITH (NOLOCK)
		INNER JOIN
			[dbo].[BioMeasurementDetails] BMD WITH (NOLOCK)
			ON BM.BioMeasurementId = BMD.BioMeasurementId
		INNER JOIN
			[dbo].[VW_UserProfile] UI WITH (NOLOCK)
			ON BM.UserId = UI.UserId
		INNER JOIN
			[dbo].[BioCategory] BC WITH (NOLOCK)
			ON BMD.BioCategoryId = BC.BioCategoryId
		LEFT JOIN
			[dbo].[MeasurementUnit] MU WITH (NOLOCK)
			ON BMD.MeasurementUnitId = MU.MeasurementId
			AND MU.DeletedDate IS NULL
		WHERE 
			1 = 0
	
	SET @MsgType = 'OK'
	SET @MsgText = 'OK'
END;

