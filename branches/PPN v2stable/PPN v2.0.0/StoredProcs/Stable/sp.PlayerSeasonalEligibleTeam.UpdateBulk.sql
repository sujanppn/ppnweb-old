/*
Created by:      Manoj Shrestha
Created Date:    28-Jan-2016
Desc:            Update Data to [dbo].[PlayerSeasonalEligibleTeam] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[sp.PlayerSeasonalEligibleTeam.Update]
@ActionType  = 'UPDATE'
,@SeasonalEligibleId = 0
,@PlayerId = 0
,@SeasonId = 0
,@EligibleSeasonTeamIds = <EligibleTeams>
							<EligibleTeam> <EligibleTeamId>3</EligibleTeamId></EligibleTeam>
							<EligibleTeam> <EligibleTeamId>5</EligibleTeamId></EligibleTeam>
						 </EligibleTeams>
,@RequestingUserId 
,@MsgType =	@MsgType OUTPUT
,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText, @ReturnPrimaryID 

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

CREATE PROCEDURE [dbo].[sp.PlayerSeasonalEligibleTeam.UpdateBulk]
(
	@PlayerId INT = 0
	,@SeasonId INT = 0
	,@EligibleSeasonTeamIds XML
	,@RequestingUserId	INT = NULL
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurDate DATETIME = GETUTCDATE();
	
	IF ISNULL(@SeasonId,0) =  0
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Season should not be null';
		RETURN;
	END;
	
	IF ISNULL(@PlayerId,0) =  0
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Player should not be null';
		RETURN;
	END;
	
	-- INSERTING XML DATA INTO TEMPORARY TABLE
	SELECT
		ROW_NUMBER() OVER(ORDER BY doc.col.value('EligibleTeamId[1]','int')) AS ID
		, @SeasonId AS SeasonId
		,@PlayerId As PlayerId
		,doc.col.value('EligibleTeamId[1]','int') EligibleTeamId
	INTO #Tmp_EligibleTeam
	FROM @EligibleSeasonTeamIds.nodes('/EligibleTeams/EligibleTeam') doc(col)
	
	BEGIN TRANSACTION EligibleTeam
	
	-- INSERTING ONLY NEW Eligible Teams FROM THE LIST
	INSERT INTO [dbo].[PlayerSeasonalEligibleTeam]
	(SeasonId, PlayerId, EligibleSeasonTeamId, CreatedBy, CreatedDate)
	SELECT SeasonId, PlayerId,EligibleSeasonTeamId, @RequestinguserId, @Curdate
	FROM 
		#Tmp_EligibleTeam T
	LEFT JOIN
		[dbo].[PlayerSeasonalEligibleTeam] PT WITH (NOLOCK)
		ON T.SeasonId = PT.SeasonId
		AND T.PlayerId = PT.PlayerId
		AND T.EligibleTeamId = PT.EligibleSeasonTeamId
		AND PT.DeletedDate IS NULL
	WHERE 
		PT.SeasonId IS NULL;
		
	-- DELETING PLAYER WHO ARE NOT IN TEMP TABLE
	UPDATE PT
	SET	PT.DeletedBy = @RequestingUserId
		,PT.DeletedDate = @CurDate
	FROM
		[dbo].[PlayerSeasonalEligibleTeam] PT
	LEFT JOIN
		#Tmp_EligibleTeam T
		ON T.SeasonId = PT.SeasonId
		AND T.PlayerId = PT.PlayerId
		AND T.EligibleTeamId = PT.EligibleSeasonTeamId
	WHERE 
		PT.DeletedDate IS NULL
		AND T.SeasonId IS NULL
		
	SET @MsgType = 'OK'
	SET @MsgText = 'Data Updated Successfully'
	
	COMMIT TRANSACTION SeasonPlayer; 
	
	DROP TABLE #Tmp_EligibleTeam;
	
END;

