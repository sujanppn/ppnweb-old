
/* At very first time it gets data from 'DefaultGameRoster.getdetailsByID' and from next time it gets data from 'GameRoster.GetDetailsByID'

Created by:      Manoj Kumar Shrestha
Created Date:    25-Aug-2015
Desc:            To Get Data From [dbo].[sp.GameRoster.GetDetails] 

Test: 
EXEC [dbo].[sp.GameRoster.GetDetails]
@GameRosterId = 1228,
@RootURL = 'http://localhost:81',
@UserId=3,
@OrderList  = 'APPROVE'


*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.GameRoster.GetDetails]
(
	@GameRosterId BIGINT
	,@RootURL VARCHAR(200) = ''
	,@OrderList VARCHAR(20) = 'ALL'
	,@UserId INT
) AS 

BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	-- IF GAME ROSTER IS NEW , -- get data from Season team roster 
	IF EXISTS (SELECT 1 FROM [dbo].[GameRoster] WHERE GameRosterId = @GameRosterId AND GameRosterStatus = 'N' AND DeletedDate IS NULL)
	BEGIN
		EXEC [dbo].[sp.DefaultGameRoster.GetDetailsByID]
		@GameRosterId = @GameRosterId
		,@RootURL = @RootURL
		,@UserId = @UserId 
	END;
	-- ELSE GET OWN GAME ROSTER
	ELSE 
	BEGIN
		EXEC [dbo].[sp.GameRoster.GetDetailsByID]
		@GameRosterId = @GameRosterId
		,@RootURL  = @RootURL
		,@OrderList  = @OrderList
		,@UserId = @UserId
	END;

END;
