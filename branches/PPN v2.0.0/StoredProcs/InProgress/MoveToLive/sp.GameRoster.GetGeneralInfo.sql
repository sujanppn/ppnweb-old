/* THIS PROCEDURE IS USED TO FETCH THE GAME ROSTER GENERAL INFORMATION FOR NOTIFICATION AND OTHER GENERAL PURPOSE
@Created By: Vivek Shrestha
Created Date: 5-Aug-2015

Test: 
EXEC [dbo].[sp.GameRoster.GetGeneralInfo]
	@GameRosterId = 2292
	,@RequestingUserId = 3
	
@Updated By :
Updated Date :
Changed Remarks :
*/
CREATE PROCEDURE [dbo].[sp.GameRoster.GetGeneralInfo]
(
	@GameRosterId		BIGINT = 0
	,@RequestingUserId	INT
)
AS 

BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	SELECT
		GR.GameRosterId
		,EM.OwnerOrganizationId
		,OI.OrganizationName
			
	FROM 
		[dbo].[GameRoster] GR WITH(NOLOCK)
	INNER JOIN	
		[dbo].[EventMeta] EM WITH(NOLOCK) ON GR.GameRosterId = EM.EventMetaId
	INNER JOIN
		[dbo].[OrganizationInfo] OI ON EM.OwnerOrganizationId = OI.OrganizationId

	
	WHERE
		GR.GameRosterId = @GameRosterId
		AND EM.DeletedDate IS NULL
		AND OI.DeletedDate IS NULL
		aND GR.DeletedDate Is NULL
	
		
END;



