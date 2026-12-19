
/* Get the Game Stat LookUp (get the game stat which we have saved the data in the sports wise playerstat table)
@Created By: Manoj Kumar Shrestha
Created Date: 29-Dec-2017

Test: 

EXEC [dbo].[sp.LeaderBoard.GameStatLookup] 
	@OrganizationId	 = 2 
	,@SportsId		 = 0
	,@RequestingUserId	 = 0
*/

/*	
@Updated By :
Updated Date :
Changed Remarks :
*/

ALTER PROCEDURE [dbo].[sp.LeaderBoard.GameStatLookup]
(
	@OrganizationId	INT = 0 
	,@SportsId		INT = 0
	,@RequestingUserId	INT = 0
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	IF ISNULL(@SportsId,0) = 0
	BEGIN
		SELECT @SportsId = DefaultSportsId
		FROM
			dbo.OrganizationInfo 
		WHERE
			OrganizationId = @OrganizationId;
	END;
	
	SELECT G.GameStatisticsId, G.StatName, G.MappedColumnName 
	FROM 
		GameStatistics  G
	INNER JOIN 
		PPNStatType P
		ON G.StatTypeId = P.StatTypeId
	WHERE 
		P.sportsId = @SportsId
		AND G.MappedColumnName IS NOT NULL
	ORDER BY 
		G.StatName;	
	
END;
