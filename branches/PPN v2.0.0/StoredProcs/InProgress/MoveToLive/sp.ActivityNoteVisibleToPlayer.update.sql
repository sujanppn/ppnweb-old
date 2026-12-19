
/* Coach comment ON PLAYER'S strength, weakness, ActionPlan visible to player is flag in ON
Created by:      Manoj Kumar Shrestha
Created Date:    03-Apr-2018
Desc:            Get Data from [dbo].[PlayerActivityGroupNote] 
Test: DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)

	EXEC [dbo].[sp.ActivityNoteVisibleToPlayer.update]
	@EventMetaId	 = 2235,
	@TryoutIds		 = ''
	@ForAllFlag		 = 1,
	@RequestingUserId = NULL,

--SELECT @MsgType, @MsgText 

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

CREATE PROCEDURE [dbo].[sp.ActivityNoteVisibleToPlayer.update]
(
	@EventMetaId	BIGINT = 0,
	@TryoutIds		VARCHAR(MAX) = '',
	@ForAllFlag		BIT = 0,
	@RequestingUserId	INT = NULL
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	IF @ForAllFlag = 1
	BEGIN
		UPDATE PN
		SET 
			PN.NoteVisibleToPlayer = 1
		FROM 
			dbo.PlayerActivityGroupNote AS PN
		INNER JOIN
			dbo.Tryouts T
			ON T.TryoutId = PN.TryoutId
		WHERE
			T.EventMetaId = @EventMetaId
			AND T.DeletedDate IS NULL
			AND PN.DeletedDate IS NULL
			
	END;
	ELSE  -- INDIVIDUAL PLAYER SELECTED
	BEGIN
	
		SELECT items AS TryoutId
		INTO #Tmp_TryoutIds
		FROM [dbo].[SplitBy](@TryoutIds, ',');
		
		-- set falg on
		UPDATE
			PN
		SET
			PN.NoteVisibleToPlayer = 1
		FROM 
			dbo.PlayerActivityGroupNote AS PN
		INNER JOIN
			#Tmp_TryoutIds T
			ON T.TryoutId = PN.TryoutId;
		
		-- set flag OFF
		UPDATE
			PN
		SET
			PN.NoteVisibleToPlayer = 0
		FROM 
			dbo.PlayerActivityGroupNote AS PN
		LEFT JOIN
			#Tmp_TryoutIds T
			ON T.TryoutId = PN.TryoutId
		WHERE
			T.TryoutId IS NULL;
	END;

END;
