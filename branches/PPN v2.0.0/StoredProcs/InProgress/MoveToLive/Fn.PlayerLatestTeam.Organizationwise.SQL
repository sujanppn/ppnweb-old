/* THIS FUNCTION IS USED GET PLAYER'S LATEST SEASONTEAM
@Created By: Manoj Kumar Shrestha
Created Date: 02-Jul-2015 

Test: 

SELECT [dbo].[Fn.PlayerLatestTeam.Organizationwise] (326,3) LatestSeasonTeam;

*/
/*	
@Updated By :
Updated Date :
Changed Remarks :
*/
ALTER FUNCTION [dbo].[Fn.PlayerLatestTeam.Organizationwise]
(
	@UserId INT
	,@OrganizationId INT
)
RETURNS INT
AS
BEGIN
	DECLARE @SeasonTeamId INT, @PlayerId INT;
	
	-- IF USER IS ORGANIZATION'S PREVIOUS PLAYER
	IF EXISTS (SELECT 1 FROM 
							[dbo].[OrgSeasonTeamRoster] OSTR WITH (NOLOCK)
						INNER JOIN 
							[dbo].[OrgPlayer] OP WITH (NOLOCK)
							ON OSTR.PlayerId = OP.PlayerId
						WHERE OP.UserId = @UserId
						AND OP.OrganizationId = @OrganizationId)
	BEGIN
		SELECT @PlayerId = PlayerId 
		FROM 
			[dbo].[OrgPlayer] WITH (NOLOCK)
		WHERE OrganizationId = @OrganizationId
		AND UserId = @UserId;
		
		SET @SeasonTeamId = (SELECT TOP 1 OSTR.SeasonTeamId
							FROM 
								OrgSeasonTeamRoster OSTR WITH (NOLOCK)
							INNER JOIN
								OrgSeasonTeam OST WITH (NOLOCK)
								ON OSTR.SeasonTeamId = OST.SeasonTeamId
							INNER JOIN
								OrgSeason OS WITH (NOLOCK)
								ON OST.SeasonId = OS. SeasonId
							where OSTR.PlayerId = @PlayerId
							AND OSTR.DeletedDate IS NULL
							AND OS.Deleteddate IS NULL
							AND OS.SeasonState = 'CURRENT'
							ORDER BY OSTR.UpdatedDate DESC, OSTR.CreatedDate DESC

							/*AND  CAST(OST.SeasonYear AS VARCHAR(10)) + RIGHT('0'+(CAST(OS.SeasonStartMonth AS VARCHAR(10))),2) = 
								(SELECT MAX(CAST(OST.SeasonYear AS VARCHAR(10)) + RIGHT('0'+(CAST(OS.SeasonStartMonth AS VARCHAR(10))),2))
									FROM 
										OrgSeasonTeamRoster OSTR WITH (NOLOCK)
									INNER JOIN
										OrgSeasonTeam OST WITH (NOLOCK)
										ON OSTR.SeasonTeamId = OST.SeasonTeamId
									INNER JOIN
										OrgSeason OS WITH (NOLOCK)
										ON OST.SeasonId = OS. SeasonId
									where OSTR.PlayerId = @PlayerId
									AND OSTR.DeletedDate IS NULL)*/)
 
	
	END;
	
	RETURN (@SeasonTeamId);
	

END;

