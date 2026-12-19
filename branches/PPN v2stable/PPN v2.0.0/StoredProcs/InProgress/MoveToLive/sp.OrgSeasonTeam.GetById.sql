/*

Created by:      Vivek Shrestha
Created Date:    2/5/2015
Desc:            To Get Data From [dbo].[OrgSeasonTeam] 
Test: 

EXEC [dbo].[sp.OrgSeasonTeam.GetById]
@SeasonTeamId = 75
*/

/*
Updated By: 	
Change Log Date: 
Desc:
*/

ALTER PROCEDURE [dbo].[sp.OrgSeasonTeam.GetById]
(
	@SeasonTeamId INT = 0
	
) AS 
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	SELECT OST.OrganizationId, OI.OrganizationName, SeasonTeamName, PC.PlayingCategoryName, ISNULL(OST.UpdatedBy, OST.CreatedBy) AS UpdatedBy 
	FROM 
		OrgSeasonTeam OST 
		JOIN OrganizationInfo OI ON OST.OrganizationId = OI.OrganizationId
		JOIN PlayingCategory PC ON OST.PlayingCategoryId = PC.PlayingCategoryId
	WHERE SeasonTeamId = @SeasonTeamId 
		AND OST.DeletedDate IS NULL
		AND OI.DeletedDate IS NULL
END


