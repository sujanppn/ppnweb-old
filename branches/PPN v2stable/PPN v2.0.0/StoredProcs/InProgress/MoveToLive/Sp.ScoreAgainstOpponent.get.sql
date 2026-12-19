
/*
Created by:      Manoj Kumar Shresth
Created Date:    16-Jan-2018
Desc:            
Test: 

EXEC [dbo].[Sp.ScoreAgainstOpponent.get]
	@Year 	= 2017
	,@OrganizationId	 = 444
	,@PlayingCategoryId	 = 115
	,@SeasonTeamId      = NULL
	,@RequestingUserId = 0



*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[Sp.ScoreAgainstOpponent.get]
(
	@Year 		INT 
	,@OrganizationId	INT = 0
	,@PlayingCategoryId	INT = 0
	,@SeasonTeamId     INT = NULL
	,@RequestingUserId INT
	,@RootURL VARCHAR(100) = 'https://api.ppnsports.com'
	,@TimeZoneIdentifier NVARCHAR(100) = 'Central Standard Time'
	,@OverrideByEventTimeZone BIT = 0
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	
	SELECT 
		GR.GameRosterId
		,GR.Rostername
		,OST.SeasonTeamId
		,GS.TeamScore
		,GS.OpponentTeamName
		,GS.OpponentScore
		,GS.IsHomeGame
		,EM.EventTimeZone AS EventTimeZone
		,(CASE WHEN (@OverrideByEventTimeZone = 1) THEN 
			[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (EM.EventTimeZone,EM.[StartDate] )
			ELSE 
			[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (ISNULL(@TimeZoneIdentifier,EM.EventTimeZone) ,EM.[StartDate] )  END) AS GameDate
		,(CASE WHEN ISNULL(OST.RosterPhoto,'') <> '' THEN @RootURL + OST.RosterPhoto ELSE '' END) AS TeamLogo
	FROM
		dbo.OrgSeasonTeam AS OST
	INNER JOIN
		dbo.GameRoster AS GR
		ON GR.SeasonTeamid = OST.SeasonTeamId
	INNER JOIN
		dbo.EventMeta EM
		ON EM.EventMetaId = GR.GameRosterId
	LEFT JOIN
		dbo.GMGameStat AS GS
		ON GR.GamerosterId = GS.GameRosterId	
	WHERE
		OST.OrganizationId = @OrganizationId
		AND YEAR((CASE WHEN (@OverrideByEventTimeZone = 1) THEN 
			[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (EM.EventTimeZone,EM.[StartDate] )
			ELSE 
			[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (ISNULL(@TimeZoneIdentifier,EM.EventTimeZone) ,EM.[StartDate] )  END)) = @Year
		AND OST.PlayingCategoryId = (CASE WHEN @PlayingCategoryId IS NULL THEN  OST.PlayingCategoryId ELSE @PlayingCategoryId END)
		--AND OST.RosterStatus = 'A'
		--AND GR.GameRosterStatus = 'A'
		AND OST.DeletedDate IS NULL
		AND GR.DeletedDate IS NULL
		AND GS.DeletedDate IS NULL
	ORDER BY
		EM.StartDate
		
 END;
 
