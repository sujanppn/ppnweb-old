/* THIS PROCEDURE IS USED TO get Player availability for the game
Created by:      Manoj Kumar Shrestha
Created Date:    15-Sep-2017
Desc:            get data from [dbo].[OrgSeasonTeamRoster] , GameRoster, UserUnavailableNote
Test: 
EXEC [dbo].[sp.SeasonTeamPlayerAvailablePercentage]
	@SeasonTeamId	 = 111
	,@FromYear		= '2014'
	,@ToYear		= '2017'
	,@RequestingUserId	 = 0
	,@IsSystemRequest	 = 0



*/

/*
Updated By: s
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.SeasonTeamPlayerAvailablePercentage]
(
	@SeasonTeamId	INT = 0
	,@FromYear		INT = NULL
	,@ToYear		INT = NULL
	,@RequestingUserId	INT = 0
	,@IsSystemRequest	BIT = 0
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @SeasonTeamName VARCHAR(300), @OrganizationId INT
	
	IF @FromYear IS NOT NULL AND @ToYear IS NOT NULL
	BEGIN
		IF @FromYear > @ToYear
			RETURN;
	END;
	
	SELECT @OrganizationId = OrganizationId, @SeasonTeamName = SeasonTeamName FROM OrgSeasonTeam
	WHERE
		SeasonTeamId = @SeasonTeamId;
		
	SELECT OST.SeasonTeamId, YEAR(OS.SeasonStartDate) AS SeasonYear INTO #Tmp_SeasonTeam
	FROM
		OrgSeasonTeam OST
	INNER JOIN
		OrgSeason OS
		ON OS.SeasonId = OST.SeasonId
	WHERE
		OST.SeasonTeamName = @SeasonTeamName
		AND YEAR(OS.SeasonStartDate) BETWEEN ISNULL(@FromYear,YEAR(OS.SeasonStartDate)) AND ISNULL(@ToYear, YEAR(OS.SeasonStartDate))
	--AND SeasonYear BETWEEN ISNULL(@FromYear,SeasonYear) AND ISNULL(@ToYear, SeasonYear)
	
	--SELECT * FROM 	#Tmp_SeasonTeam
	--======
	-- SELECTING Team Roster Player
	SELECT T.SeasonYear, EM.StartDate,GR.GameRosterId, OST.PlayerId, OP.UserId
	, (CASE WHEN U.UserId IS NULL THEN 'Available' WHEN A.LookUpName = 'onloan' THEN 'Onloan' ELSE 'Unavailable' END) AS UserAvailability
	INTO #Tmp_RosterPlayer
	FROM 
		OrgSeasonTeamRoster OST
	INNER JOIN
		#Tmp_SeasonTeam T
		ON OST.SeasonTeamId = T.SeasonTeamId
	INNER JOIN
		OrgPlayer OP
		ON OP.PlayerId = OST.PlayerId
	INNER JOIN
		GameRoster GR
		ON GR.SeasonTeamId = OST.SeasonTeamId
	INNER JOIN
		EventMeta EM
		ON EM.EventMetaId = GR.GameRosterID	
	LEFT JOIN
		UserUnavailableNote U
		ON U.UserId = OP.UserId
		AND EM.StartDate BETWEEN U.FromDate AND DATEADD(DD,1,U.ToDate)	
	LEFT JOIN
		AvailableState A
		ON A.AvailableId = U.AvailableId
	WHERE 
		GR.GameRosterStatus = 'A'
		AND GR.DeletedDate IS NULL
		AND OST.DeletedDate IS NULL;
	

	SELECT 
	ROW_NUMBER() OVER (PARTITION BY A.SeasonYear ORDER BY A.StartDate) AS RowNumber
	,A.SeasonYear, A.StartDate, CAST (((AvailablePlayer* 1.0/TotalPlayer*1.0) * 100) AS NUMERIC(5,2)) AS AvailablePercent
	--INTO #Tmp_Avaiable
	FROM
	(SELECT SeasonYear, GameRosterId, StartDate, COUNT(*) TotalPlayer
	FROM 
		#Tmp_RosterPlayer
	GROUP BY SeasonYear, GameRosterId, StartDate) as A
	INNER JOIN
	(SELECT SeasonYear, GameRosterId, StartDate, COUNT(*) AvailablePlayer
	FROM 
		#Tmp_RosterPlayer
	WHERE
		UserAvailability = 'Available'
	GROUP BY SeasonYear, GameRosterId, StartDate) B
	ON A.GameRosterId = B.GameRosterId
		
	--select * from  #Tmp_Avaiable
	/*SELECT  GameRosterId,StartDate ,[Available], [OnLoan], [UnAvailable]
	FROM
		(SELECT GameRosterId,StartDate, UserAvailability
		FROM #Tmp_RosterPlayer) AS SourceTable
	PIVOT (COUNT(UserAvailability) FOR UserAvailability IN ([Available], [OnLoan], [UnAvailable])) AS PlayerCount*/
		
	--******************
	/*DECLARE @columns NVARCHAR(MAX), @sql NVARCHAR(MAX);
	SET @columns = N'';
	SELECT @columns += N', ' + QUOTENAME(ISNULL(SeasonYear,''))
	  FROM (SELECT SeasonYear FROM #Tmp_RosterPlayer AS p
	  GROUP BY SeasonYear) AS x;
	  
	 --select @Columns
	 
	SET @sql = N'
	SELECT GameRosterId, StartDate, ' + STUFF(@columns, 1, 2, '') + '
	FROM
	(
	  SELECT GameRosterId, StartDate,SeasonYear,AvailablePercent
	   FROM #Tmp_Avaiable
	) AS j
	PIVOT
	(
	  MAX(AvailablePercent) FOR SeasonYear IN ('
	  + STUFF(@columns, 1, 2, '')
	  + ')
	) AS p;';
	PRINT @sql;
	EXEC sp_executesql @sql;	*/
	
	
END;