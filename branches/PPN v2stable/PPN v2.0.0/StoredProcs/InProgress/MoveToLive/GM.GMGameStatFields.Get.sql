
/* THIS PROCEDURE IS USED TO GET THE LIST OF GAME Stat fields
Created by:      Manoj Kumar Shrestha
Created Date:    26-NOv-2015
Desc:            To Get Data From [dbo].[OrgStatType], [PPNStatType], 
Test: 

DECLARE @StatTypeJson VARCHAR(MAX)
EXEC [dbo].[GM.GMGameStatFields.Get]
@GameRosterId = 1957
,@RequestingUserId = 0
,@StatTypeJson = @StatTypeJson OUTPUT

SELECT @StatTypeJson AS StatTypeJson

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[GM.GMGameStatFields.Get]
(
	@GameRosterId BIGINT = 0
	,@RequestingUserId  INT
	, @StatTypeJson VARCHAR(MAX) OUTPUT
) AS 
BEGIN

	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @PlayingCategoryId INT, @OrganizationId INT;
	--DECLARE @StatTypeJson VARCHAR(MAX)
	
	--SELECTING PlayingCategory and OrganizationId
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

	PRINT @PlayingCategoryId
	PRINT @OrganizationId
		
	--====== Selecting Game stat Fields =======
	SET @StatTypeJson = '"StatType":['
	
	SELECT @StatTypeJson += STUFF((SELECT ', '+ '{"Id": '+ CAST(OST.OrgStatTypeId AS VARCHAR(10)) + ' ,'
			+'"Name":"'+ ST.StatTypeName + '",'
			+'"Shortname":"'+ ST.ShortName + '",'
			+'"GameStatistics":['
				+ STUFF((SELECT ', '+ '{"Id":'+  CAST(OSD.GameStatisticsId AS VARCHAR(10)) + ', '
				+ '"Name":"' + GS.StatName  + '",'
				+ '"Shortname":"' + GS.ShortName + '"}'
					FROM 
						[dbo].[OrgStatDetail] OSD WITH (NOLOCK)
					INNER JOIN
						[dbo].[GameStatistics] GS WITH (NOLOCK)
						ON OSD.GameStatisticsId = GS.GameStatisticsId
					WHERE
						OSD.OrgStatTypeId = OST.OrgStatTypeId
						AND OSD.IsActive = 1
						AND OSD.DeletedDate IS NULL
						AND GS.IsActive = 1
						AND GS.DeletedDate IS NULL
						FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),1,2,'') + ']}'
	FROM 
		[dbo].[OrgStatType] OST WITH (NOLOCK)
	INNER JOIN
		[dbo].[PPNStatType] ST WITH (NOLOCK)
		ON OST.StatTypeId = ST.StatTypeId
	WHERE
		OST.OrganizationId = @OrganizationId
		AND OST.PlayingCategoryId = @PlayingCategoryId
		AND OST.IsActive = 1
		AND OST.DeleteDDate IS NULL
		AND ST.IsActive = 1
		AND ST.DeletedDate IS NULL
	FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),1,2,'');	
	
	SET @StatTypeJson += ']';

	
	SET @StatTypeJson = '{' + @StatTypeJson + '}'
	
	--SELECT @StatTypeJson
	
	
END

