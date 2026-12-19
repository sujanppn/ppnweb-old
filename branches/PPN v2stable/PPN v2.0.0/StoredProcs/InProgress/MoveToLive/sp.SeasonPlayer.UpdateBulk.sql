

/* This procedure will bulk update the Players in Season
Created by:      Manoj Sherstha
Created Date:    28-Jan-2016
Desc:            Update Data to [dbo].[SeasonPlayer] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)

EXEC [dbo].[sp.SeasonPlayer.UpdateBulk]
@SeasonId = 0
,@PlayerIds = <Players> 
				<Player> <PlayerId>4</PlayerId> </Players>
				<Player> <PlayerId>4</PlayerId> </Players>
			  </Players>
,@RequestingUserId = Null
,@MsgType =	@MsgType OUTPUT
,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.SeasonPlayer.UpdateBulk]
(
	@SeasonId INT = 0
	,@PlayerIds XML
	,@RequestingUserId INT = NULL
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
	
	-- INSERTING XML DATA INTO TEMPORARY TABLE
	SELECT
		ROW_NUMBER() OVER(ORDER BY doc.col.value('PlayerId[1]','int')) AS ID
		, @SeasonId AS SeasonId
		,doc.col.value('PlayerId[1]','int') PlayerId
	INTO #Tmp_Players
	FROM @PlayerIds.nodes('/Players/Player') doc(col)
	
	BEGIN TRANSACTION SeasonPlayer


	-- update if player already exists
	UPDATE SP
	SET	SP.DeletedBy = NULL
		,SP.DeletedDate = NULL
		,SP.IsActive = 1
	FROM
		[dbo].[SeasonPlayer] SP
	INNER JOIN
		#Tmp_Players T
		ON T.SeasonId = SP.SeasonId
		AND T.PlayerId = SP.PlayerId
	WHERE 
		SP.SeasonId = @SeasonId
	
	-- INSERTING ONLY NEW PLAYER FROM THE LIST
	INSERT INTO [dbo].[SeasonPlayer]
	(SeasonId, PlayerId, CreatedBy, CreatedDate, IsActive)
	SELECT T.SeasonId, T.PlayerId, @RequestinguserId, @Curdate, 1
	FROM 
		#Tmp_Players T
	LEFT JOIN
		[dbo].[SeasonPlayer] SP WITH (NOLOCK)
		ON T.SeasonId = SP.SeasonId
		AND T.PlayerId = SP.PlayerId
		AND SP.SeasonId = @SeasonId
	WHERE 
		SP.SeasonId IS NULL;

	
		
	-- DELETING PLAYER WHO ARE NOT IN TEMP TABLE
	/*UPDATE SP
	SET	SP.DeletedBy = @RequestingUserId
		,SP.DeletedDate = @CurDate
	FROM
		[dbo].[SeasonPlayer] SP
	LEFT JOIN
		#Tmp_Players T
		ON T.SeasonId = SP.SeasonId
		AND T.PlayerId = SP.PlayerId
	WHERE 
		SP.SeasonId = @SeasonId
		AND SP.DeletedDate IS NULL
		AND T.SeasonId IS NULL*/
		
	SET @MsgType = 'OK'
	SET @MsgText = 'Data Updated Successfully'
	
	COMMIT TRANSACTION SeasonPlayer; 
	
	DROP TABLE #Tmp_Players;
END;
	
