/* This procedure is used to get the list of game roster to be approved
Created by:      Manoj Kumar Shrestha
Created Date:   15-Oct-2015
Desc:            To Get Data From [dbo].[GameRoster] 
Test: 

DECLARE @GameRosters VARCHAR(MAX)
EXEC [dbo].[sp.GameRosterApproval.Get]
@OrganizationId = 2,
@SeasonId = 51,
@RootURL = 'http://localhost',
@RequestingUserId=2,
@GameRosters =@GameRosters OUTPUT

SELECT @GameRosters


*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.GameRosterApproval.Get]
(
	@OrganizationId		INT
	,@RequestingUserId	INT
	,@SeasonId			INT
	,@RootURL VARCHAR(200) = ''
	,@GameRosters VARCHAR(MAX) OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @List VARCHAR(MAX)
	
	SELECT 
		@List = COALESCE(@List + ',', '') + CAST(GR.GameRosterId AS VARCHAR) 		
	FROM 
		[dbo].[GameRoster] GR WITH (NOLOCK)
	INNER JOIN
		[dbo].[EventMeta] EM WITH (NOLOCK)
		ON GR.GameRosterId = EM.EventMetaId
	INNER JOIN
		[dbo].[OrgSeasonTeam] ST WITH (NOLOCK)
		ON GR.SeasonTeamId = ST.SeasonTeamId
	WHERE
		ST.OrganizationId = @OrganizationId
		AND EM.SeasonId = @SeasonId
		AND GR.DeletedDate IS NULL
		AND GR.GameRosterStatus IN ('P')
			
	SET @GameRosters = @List;
END ;
-- END OF PROCEDURE


