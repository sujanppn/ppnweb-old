
-- =============================================
-- Author:		Amrit Nepal
-- Create date: August 25, 2019
-- Description:	Remove bulk players from any particular season
-- =============================================
ALTER PROCEDURE  [dbo].[sp.SeasonPlayer.RemoveBulk]
(
	@SeasonId INT = 0
	,@PlayerIds XML
	,@RequestingUserId INT = NULL
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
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


	-- remove if player already exists
	UPDATE SP
	SET	SP.DeletedBy = @RequestingUserId
		,SP.DeletedDate = @CurDate
		,SP.IsActive = 0
	FROM
		[dbo].[SeasonPlayer] SP
	INNER JOIN
		#Tmp_Players T
		ON T.SeasonId = SP.SeasonId
		AND T.PlayerId = SP.PlayerId
	WHERE 
		SP.SeasonId = @SeasonId
		
	SET @MsgType = 'OK'
	SET @MsgText = 'Data Updated Successfully'
	
	COMMIT TRANSACTION SeasonPlayer; 
	
	DROP TABLE #Tmp_Players;
END
