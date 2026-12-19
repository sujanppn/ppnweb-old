
/* THIS PROCEDURE IS USED TO GET THE LIST OF GAME Stat fields
Created by:      Manoj Kumar Shrestha
Created Date:    26-NOv-2015
Desc:            To Get Data From [dbo].[OrgStatType], [PPNStatType], 
Test: 

DECLARE @StatTypeJson VARCHAR(MAX)
EXEC [dbo].[GM.GMGameStatFields_PC.Get]
@GameStatFor = 'PITCHING'
,@OrganizationId = 8
,@RequestingUserId = 0
,@StatTypeJson = @StatTypeJson OUTPUT

SELECT @StatTypeJson AS StatTypeJson

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[GM.GMGameStatFields_PC.Get]
(
	@GameStatFor VARCHAR(20) 		-- 'PITCHING', 'FIELDING', 'BATTING'
	,@OrganizationId	INT = NULL
	--,@SeasonTeamId		INT
	,@RequestingUserId  INT
	, @StatTypeJson VARCHAR(MAX) OUTPUT
) AS 
BEGIN

	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @PlayingCategoryId INT --, @OrganizationId INT;
	DECLARE @SportsId INT, @ShortName VARCHAR(10);
	--DECLARE @StatTypeJson VARCHAR(MAX)
	
	/*--SELECTING PlayingCategory and OrganizationId
	SELECT @PlayingCategoryId = OST.PlayingCategoryId, @OrganizationId = OST.OrganizationId
	FROM 
		[dbo].[GameRoster] GR WITH (NOLOCK)
	INNER JOIN
		[dbo].[OrgSeasonTeam] OST WITH (NOLOCK)
		ON GR.SeasonTeamId = OST.SeasonTeamId 
	WHERE 
		GR.GameRosterId = @GameRosterId
		AND GR.DeletedDate IS NULL
		AND OST.DeletedDate IS NULL;
	*/
	
	-- SELECTING SPORTSId of Baseball
	Select @SportsId = SportsId 
	FROM 
		[dbo].[SportsType] WITH (NOLOCK) 
	WHERE DefSportsId = 'baseball'
	AND DeletedDate IS NULL;
	
	-- SELECTING PlayingCategory which is used as default settings for the organization
	SELECT @PlayingCategoryId = PlayingCategoryId
	FROM 
		[dbo].[PlayingCategory] WITH (NOLOCK)
		WHERE OrganizationId = @OrganizationId
		AND UseSettingsToAll = 1
		AND DeletedDate IS NULL;
	
	--PRINT @PlayingCategoryId
	--PRINT @OrganizationId
	
	IF @GameStatFor = 'PITCHING'
		SET @ShortName = 'Pitching';
		
	IF @GameStatFor = 'FIELDING'
		SET @ShortName = 'Fielding'
		
	IF @GameStatFor = 'BATTING'
		SET @ShortName = 'Bat'
		
	--====== Selecting Game stat Fields =======
	SET @StatTypeJson = '"GameStatistics":['
	
	SELECT @StatTypeJson += STUFF((SELECT ', '+ '{"Id":'+  CAST(OSD.GameStatisticsId AS VARCHAR(10)) + ', '
			+ '"Name":"' + GS.StatName  + '",'
			+ '"Shortname":"' + GS.ShortName + '"}'
	FROM 
		[dbo].[OrgStatDetail] OSD WITH (NOLOCK)
	INNER JOIN
		[dbo].[OrgStatType] OST WITH (NOLOCK)
		ON OSD.OrgStatTypeId = OST.OrgStatTypeId
	INNER JOIN
		[dbo].[PPNStatType] PST WITH (NOLOCK)
		ON OST.StatTypeId = PST.StatTypeId
	INNER JOIN
		[dbo].[GameStatistics] GS WITH (NOLOCK)
		ON OSD.GameStatisticsId = GS.GameStatisticsId
	WHERE
		PST.SportsId = @SportsId
		AND OST.PlayingCategoryId = @PlayingCategoryId
		AND PST.ShortName = @ShortName
		AND PST.IsActive = 1
		AND PST.DeletedDate IS NULL
		AND OST.IsActive = 1
		AND OST.DeletedDate IS NULL
		AND OSD.IsActive = 1
		AND OSD.DeletedDate IS NULL
		AND GS.IsActive = 1
		AND GS.DeletedDate IS NULL
		FOR XML PATH('')),1,2,'');
	
		
	SET @StatTypeJson += ']';

	
	SET @StatTypeJson = '{' + @StatTypeJson + '}'
	
	--SELECT @StatTypeJson
	
	
END



