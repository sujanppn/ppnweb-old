
/* THIS IS USED TO GET THE PLAYER LINE UP FOR THE BASEBALL POSITION (LIKE PITCHING, 'BATTING' ,'FIELDING')
Created by:      Manoj Kumar Shrestha
Created Date:    02-Dec-2015
Desc:            To GET Data ON [dbo].[GameRosterPlayerPosition] 
Test: 

Declare @MsgType VARCHAR(10), @MsgText VARCHAR(100)
EXEC [dbo].[GM.BaseBallLineup.get]
	@GameRosterId = 0
	,@LineupFor = 'PITCHING'
	,@RequestingUserId = null
	,@MsgType =	@MsgType OUTPUT
	,@MsgText =	@MsgText OUTPUT
Select @MsgType AS MsgType , @MsgText AS MsgText
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

create PROCEDURE [dbo].[GM.BaseBallLineup.get]
(
	@GameRosterId	BIGINT
	,@LineupFor VARCHAR(20)	= 'PITCHING'		-- 'PITCHING', 'BATTING', 'FIELDING'
	,@RequestingUserId	INT = NULL
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	IF @LineupFor = 'PITCHING'
	BEGIN
		-- SELECTING GAME ROSTER PLAYER OF POSITION ON 'SP', 'SRP', 'RP' ONLY
		
		SELECT 
			DISTINCT GRP.PlayerId, (UI.FirstName+' '+UI.LastName) AS PlayerName		
		FROM 
			[dbo].[GameRosterPlayer] GRP WITH (NOLOCK)
		INNER JOIN
			[dbo].[GameRosterplayerPosition] RPP WITH (NOLOCK)
			ON RPP.GameRosterPlayerId = GRP.GameRosterPlayerId
		INNER JOIN
			[dbo].[Position] P WITH (NOLOCK)
			ON RPP.PositionId = P.PositionId
		INNER JOIN
			[dbo].[OrgPlayer] OP WITH(NOLOCK)
			ON GRP.PlayerId = OP.PlayerId
		INNER JOIN
			[dbo].[UserInfo] UI WITH (NOLOCK)
			ON OP.UserId = UI.UserId
		WHERE 
			GRP.GameRosterId = @GameRosterId
			AND P.ShortName IN ('SP','SRP','RP')
			AND GRP.DeletedDate IS NULL
			AND RPP.DeletedDate IS NULL
			AND P.DeletedDate IS NULL
			AND OP.DeletedDate IS NULL
			AND UI.DeletedDate IS NULL;	
		
	END;
	
	IF @LineupFor = 'FIELDING'
	BEGIN
		-- SELECTING PLAYER FROM GameRosterPlayerPosition IN which position Priority = 1
		SELECT 
			GRP.PlayerId, (UI.FirstName+' '+UI.LastName) AS PlayerName		
		FROM 
			[dbo].[GameRosterPlayer] GRP WITH (NOLOCK)
		INNER JOIN
			[dbo].[GameRosterplayerPosition] RPP WITH (NOLOCK)
			ON RPP.GameRosterPlayerId = GRP.GameRosterPlayerId
		INNER JOIN
			[dbo].[OrgPlayer] OP WITH(NOLOCK)
			ON GRP.PlayerId = OP.PlayerId
		INNER JOIN
			[dbo].[UserInfo] UI WITH (NOLOCK)
			ON OP.UserId = UI.UserId
		WHERE 
			GRP.GameRosterId = @GameRosterId
			AND RPP.PositionPriority = 1
			AND GRP.DeletedDate IS NULL
			AND RPP.DeletedDate IS NULL
			AND OP.DeletedDate IS NULL
			AND UI.DeletedDate IS NULL;	
	END;
END;