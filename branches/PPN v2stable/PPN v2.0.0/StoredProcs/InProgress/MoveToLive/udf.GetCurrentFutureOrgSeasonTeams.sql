
-- =============================================
-- Author:		Abin
-- Create date: 8/31/2017
-- Description:	To get org current & future active season teams
/* 

 Select * from [dbo].[udf.GetCurrentFutureOrgSeasonTeams](2) 
 
 */
-- =============================================
CREATE FUNCTION [dbo].[udf.GetCurrentFutureOrgSeasonTeams] 
(	
	@OrganizationId INT = NULL
)
RETURNS TABLE 
AS
RETURN 
(
	SELECT SeasonId, SeasonName, SeasonStartDate, SeasonEndDate
	FROM 
		[dbo].[OrgSeason] WITH (NOLOCK)
	WHERE
		OrganizationId = @OrganizationId
		AND IsActive = 1
		AND GETUTCDATE() <= SeasonEndDate
		AND DeletedDate IS NULL
)
GO
