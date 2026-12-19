

/*THIS PROCEDURE IS USED TO GET Players with their multiple position
-- Position first check in orgPlayerPosition if not found then PlayerPosition
@Created By: Manoj Kumar Shrestha
Created Date: 14-Sep-2016
Test: 
EXEC [dbo].[sp.OrgPlayerwithPosition]
	@OrganizationId  = 2
	,@RequestingUserId  = 335
	
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.OrgPlayerwithPosition]
(
	@OrganizationId INT = 0
	,@RequestingUserId INT = 0
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	-- First priority to orgPlayerPosition (to select Player Position)
	SELECT OP.PlayerId, OPP.PositionId, P.ShortName, P.PositionName
	INTO #Tmp_PlayerPosition
	FROM
		[dbo].[OrgPlayerPosition] OPP WITH (NOLOCK)
	INNER JOIN
		[dbo].[OrgPlayer] OP WITH (NOLOCK)
		ON OPP.PlayerId = OP.PlayerId
	INNER JOIN
		[dbo].[Position] P WITH (NOLOCK)
		ON OPP.PositionId = P.PositionId
	WHERE
		OP.OrganizationId = @OrganizationId
		AND OP.DeletedDate IS NULL
		AND OPP.DeletedDate IS NULL
		AND P.DeletedDate IS NULL;
		
	
	--=== select from Player preferred Position
	INSERT INTO #Tmp_PlayerPosition
	(PlayerId, PositionId, ShortName, PositionName)
	SELECT  OP.PlayerId, PP.PositionId, P.ShortName, P.PositionName
	FROM
		[dbo].[OrgPlayer] OP WITH (NOLOCK)
	INNER JOIN
		[dbo].[OrganizationInfo] OI WITH (NOLOCK)
		ON OI.OrganizationId = OP.OrganizationId
	LEFT JOIN
		[dbo].[PlayerPosition] PP WITH (NOLOCK)
		ON OP.UserId = PP.UserId
		AND PP.SportsId = OI.DefaultSportsId
		AND PP.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[Position] P WITH (NOLOCK)
		ON PP.PositionId = P.PositionId
		AND P.DeletedDate IS NULL
	WHERE
		OP.OrganizationId = @OrganizationId
		AND OP.PlayerId NOT IN (SELECT PlayerId FROM #Tmp_PlayerPosition);
		
	SELECT * FROM #Tmp_PlayerPosition;
	
	DROP TABLE #Tmp_PlayerPosition;	

END;