

/*
Created by:      Vivek Shrestha
Created Date:    4/23/2015
Desc:            To Get Data From [dbo].[PlayerStatType] 
Test:

Declare @LookupJson NVARCHAR(MAX) 

EXEC [dbo].[sp.PlayerStatType.Get]
@OrganizationId = 0
,@SportsId = 1
,@UserId = 31
,@LookupJson = @LookupJson OUTPUT

Select @LookupJson

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.PlayerStatType.Get]
(
	@OrganizationId INT
	,@SportsId INT
	,@UserId INT
	,@LookupJson NVARCHAR(MAX) = NULL OUTPUT
	
) AS 
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	Declare @CurrentDate DateTime = (Select GETUTCDATE())
	DECLARE @SeasonTeamId INT;
	Declare @allowedToUse BIT = 0
	Declare @isDisabled BIT = 0
	Exec [dbo].[sp.UserCurrentSeason.Get]
		@OrganizationId = @OrganizationId
		,@UserId = @UserId
		,@CurDateTime = @CurrentDate
		,@SportsId = @SportsId
		,@RequestingUserId = NULL
		,@SeasonTeamId = @SeasonTeamId OUTPUT

	print 'SeasonTeam: ' + Cast( ISNULL(@SeasonTeamId, 0) AS varchar)
	IF  @SeasonTeamId IS NOT NULL
	BEGIN
		Declare @playingCategoryId INT = (Select PlayingCategoryId from OrgSeasonTeam where SeasonTeamId = @SeasonTeamId)
		
		Declare @orgSettings NVarchar(MAX)

		Declare @MsgType Varchar(10), @MsgText Varchar(100), @IsOverridden BIT

		Exec [dbo].[sp.PlayingCategory.IsOverridden]
			@PlayingCategoryId = @playingCategoryId
			,@UserId = @UserId
			,@MsgType = @MsgType OUTPUT
			,@MsgText = @MsgText OUTPUT
			,@IsOverridden = @IsOverridden OUTPUT

		--Select @MsgType, @MsgText, @IsOverridden
		IF @MsgType = 'OK' AND @IsOverridden = 1
		BEGIN
			Select @playingCategoryId = PlayingCategoryId From PlayingCategory where OrganizationId = @OrganizationId AND PlayingCategoryName = @MsgText AND DeletedDate IS NULL
			--Print 'PlayingCategoryId is ' + Cast(@playingCategoryId as VARCHAR) 
		END

		Set @allowedToUse = (Select AllowToUseStat from OrgSeasonTeam Where SeasonTeamId = @SeasonTeamId AND DeletedDate IS NULL)
		IF Exists(Select 1 from DisabledStatToPlayer DSTT JOIN OrgPlayer OP ON DSTT.PlayerId = OP.PlayerId AND DSTT.OrganizationId = OP.OrganizationId where DSTT.OrganizationId = @OrganizationId 
		AND OP.UserId = @UserId and OP.DeletedDate IS NULL and DSTT.DeletedDate IS NULL)

		BEGIN
			Set @isDisabled = 1
		END
	END

	If (@SeasonTeamId IS NOT NULL AND @allowedToUse = 1 AND @isDisabled != 1)
	BEGIN
		Set @LookupJson = '{"AllowToUse":true,"IsTurnedOff":false,"PlayerSettings":[], "OrgSettings":'
		EXEC [dbo].[sp.OrgStatType.Get]
			@PlayingCategoryId = @playingCategoryId
			,@UserId = @UserId
			,@LookupJson = @orgSettings OUTPUT

			Set @LookupJson += @orgSettings
		Set @LookupJson += '}'
	END
	ELSE IF (@SeasonTeamId IS NOT NULL AND @isDisabled = 1)
	BEGIN
		Set @LookupJson = '{"AllowToUse":false,"IsTurnedOff":true,"PlayerSettings":[], "OrgSettings":[]}'
	END
	ELSE IF (@SeasonTeamId IS NULL OR (@SeasonTeamId IS NOT NULL AND @allowedToUse = 0 AND @isDisabled != 1))
	BEGIN
		--Declare @SportsId INT = (Select SportsId from SportsType Where SportsId = @SportsId AND DeletedDate IS NULL)
			Select PST.StatTypeId, PST.StatTypeName, PST.DisplayOrder AS PSTDisplayOrder,
			GS.GameStatisticsId, GS.StatName, 
			OST.PlayerStatTypeId, OST.IsActive
			--,OSD.PlayerStatDetailId
			INTO #PlayerStatistics
		from PPNStatType PST
			LEFT JOIN
		GameStatistics GS 
			ON PST.StatTypeId = GS.StatTypeId AND PST.SportsId = @SportsId AND PST.DeletedDate IS NULL AND GS.DeletedDate IS NULL
			LEFT JOIN
		PlayerStatType OST ON PST.StatTypeId = OST.StatTypeId AND PST.SportsId = OST.SportsId AND OST.DeletedDate IS NULL AND OST.UserId = @UserId

		Select  Distinct ROW_NUMBER() OVER(ORDER BY StatTypeId ASC) AS RowNumber, 
				StatTypeId, StatTypeName, PSTDisplayOrder, IsActive, PlayerStatTypeId
			Into #GameStats  
			from #PlayerStatistics Group By 
				StatTypeId, StatTypeName, PSTDisplayOrder, IsActive, PlayerStatTypeId

		--Select * from #GameStats
		Select Distinct OSD.PlayerStatDetailId, OSD.PlayerStatTypeId, OSD.GameStatisticsId, GS.StatName 
			Into #Tmp_StatDetails 
			from PlayerStatDetail OSD 
				JOIN 
			#GameStats T on OSD.PlayerStatTypeId = T.PlayerStatTypeId AND OSD.DeletedDate IS NULL
				JOIN
			GameStatistics GS ON GS.GameStatisticsId = OSD.GameStatisticsId AND GS.DeletedDate IS NULL 
			Group By OSD.PlayerStatDetailId, OSD.PlayerStatTypeId, OSD.GameStatisticsId,GS.StatName

		--Select * from #Tmp_StatDetails
		Set @LookupJson = '{"AllowToUse":false,"IsTurnedOff":false,"OrgSettings":[], "PlayerSettings":['
		Declare @Count INT = 1
		Declare @PlayerStatTypeId INT = NULL
		While (@Count <= (Select Count(*) from #GameStats))
		BEGIN
			IF (@Count != 1)
			BEGIN
				Set @LookupJson += ','
			END
			--print 'Count value: ' + Cast(@Count as Varchar(10))
			Set @PlayerStatTypeId = (Select PlayerStatTypeId from #GameStats where RowNumber = @Count)
			Declare @Ids Varchar(100) = (SELECT Stuff((
								SELECT ', ' + CAST( ISNULL(GameStatisticsId, 0) AS Varchar(10))
								FROM #Tmp_StatDetails Where PlayerStatTypeId = @PlayerStatTypeId
								FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'
								), 1, 2, ''))
			--print 'Ids : ' + @Ids
			Set @LookupJson += ISNULL((Select '{"StatTypeId":' + CAST( StatTypeId AS Varchar(10)) +
									',"StatTypeName":"' + ISNULL(StatTypeName,'') +
									'","DisplayOrder":' + CAST(PSTDisplayOrder AS Varchar(10)) +
									',"IsActive":' + IIF(ISNULL(IsActive,0) = 1,'true','false') +
									',"PlayerStatTypeId":' + CAST( ISNULL(PlayerStatTypeId, 0) AS Varchar(10))  +
									',"PlayerStatDetailIds":[' + ISNULL(@Ids,'') 
														+ ']' +
									',"GameStatistics":'
								From #GameStats where RowNumber = @Count ),'')
				--Select  '{"StatTypeId":"' + CAST( StatTypeId AS Varchar(10)) from #GameStats where RowNumber = 1 
			--print 'LookupJson: ' + @LookupJson
			Declare @StatsDropdown NVARCHAR(MAX) = '['
			Set @StatsDropdown += ISNULL(SUBSTRING(
						(SELECT ','		
									+ '{"Id":' +  CAST( TS.GameStatisticsId AS VARCHAR(10)) 
									+ ',"Value":' + '"' + ISNULL(TS.StatName,'')
									+ '","IsChecked":' + IIF(ISNULL(TSD.PlayerStatDetailId,0) = 0,'false','true')
									+ '}'
						FROM
							#PlayerStatistics TS WITH(NOLOCK)
								LEFT JOIN
							#Tmp_StatDetails TSD ON TS.GameStatisticsId = TSD.GameStatisticsId
						WHERE 
					
							TS.StatTypeId = (Select StatTypeId from #GameStats where RowNumber = @Count)
						ORDER BY TS.GameStatisticsId
						FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),2,20000),'');
			Set @StatsDropdown += ']'
			Set @LookupJson += @StatsDropdown + '}'
			Set @Count = @Count + 1
		END
		Set @LookupJson += ']}'
	END
	
END




