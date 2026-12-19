
/* This procedure is used to get kmp of Stats only.
Created by:      Vivek Shrestha
Created Date:    31-May-2016
Desc:            To Get Data From Player Stats (Sports wise)
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)

EXEC [dbo].[Kpm.BaseballStatsKpm]
@KpmId = 8
,@KpmYear = 0
,@KpmMonth = 0
,@UserId = 335
,@RequestingUserId = 335
,@MsgType =	@MsgType OUTPUT
,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText

Select * from GMBaseballPlayerStat WHere BaseballPlayerStatId = 5
Select * from GMBaseballPlayerStat WHere PlayerId = 320
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[Kpm.BaseballStatsKpm]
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
	
	DECLARE @OwnerOrganizationId INT, @OwnerUserId INT, @KpmTypeId INT, @GameStatisticsId INT
	
	-- 
	SELECT @OwnerOrganizationId = OwnerOrganizationId, @OwnerUserId = OwnerUserId
		,@KpmTypeId = KpmTypeId, @GameStatisticsId = KpmOf
	FROM 
		[dbo].[Kpm] WITH (NOLOCK)
	WHERE
		KpmId = @KpmId
		AND DeletedDate IS NULL;
	print 1
	-- KpmType should be Stats
	IF EXISTS (SELECT 1 FROM [dbo].[KpmType] WITH (NOLOCK) 
					WHERE KpmTypeId = @KpmTypeId
					AND LookupName = 'stats'
					AND DeletedDate IS NULL)
	BEGIN
		print 2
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

		print 3
		DECLARE @mappedColumnName VARCHAR(50) = '', @statName VARCHAR(50) = ''
		SELECT @statName = GS.StatName, @mappedColumnName = GS.MappedColumnName
		FROM GameStatistics GS 
		WHERE GS.GameStatisticsId = @GameStatisticsId

		SELECT (SELECT FullName FROM VW_UserProfile WHERE UserId = @UserId) AS PlayerName, @statName AS StatName, @mappedColumnName AS MappedColumnName

		CREATE TABLE #Tmp_StatMeasurements
		(
			BaseballPlayerStatId INT, 
			StatValue INT,
			MeasuredDate DATETIME
		)

		Declare @sql VARCHAR(MAX) = '
		INSERT INTO #Tmp_StatMeasurements(BaseballPlayerStatId, StatValue, MeasuredDate)
		SELECT BPS.BaseballPlayerStatId, BPS.' + @mappedColumnName + ' AS StatValue
			, ISNULL(BPS.UpdatedDate, BPS.CreatedDate) AS MeasuredDate
		FROM
			[dbo].[GameRoster] GR WITH (NOLOCK)
		INNER JOIN
			[dbo].[GMBaseballPlayerStat] BPS WITH (NOLOCK)
			ON BPS.GameRosterId = GR.GameRosterId
		INNER JOIN
			[dbo].[OrgPlayer] OP WITH (NOLOCK)
			ON OP.PlayerId = BPS.PlayerId
		WHERE
			OP.UserId = ' + CAST(@UserId AS VARCHAR(10)) + '
			AND YEAR(ISNULL(BPS.UpdatedDate, BPS.CreatedDate)) = (CASE WHEN ISNULL(' + CAST(@KpmYear AS VARCHAR(10)) + ',0) = 0 THEN YEAR(ISNULL(BPS.UpdatedDate, BPS.CreatedDate)) ELSE ' + CAST(@KpmYear AS VARCHAR(10)) + ' END)
			AND MONTH(ISNULL(BPS.UpdatedDate, BPS.CreatedDate)) = (CASE WHEN ISNULL(' + CAST(@KpmMonth AS VARCHAR(10)) + ',0) = 0 THEN Month(ISNULL(BPS.UpdatedDate, BPS.CreatedDate)) ELSE ' + CAST(@KpmMonth AS VARCHAR(10)) + ' END)
			AND GR.DeletedDate IS NULL
			AND BPS.DeletedDate IS NULL
			AND OP.DeletedDate IS NULL'

		PRINT @SQL;
		EXEC sp_sqlexec @sql

		Select * from #Tmp_StatMeasurements

		SET @MsgType = 'OK'
		SET @MsgText = ''
	END
	ELSE
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Kpm not found.'
	END
END;

