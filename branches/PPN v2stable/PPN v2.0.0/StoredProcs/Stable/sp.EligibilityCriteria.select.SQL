
/* THIS PROCEDURE IS USED TO select organization eligibility criteria
@Created By: Manoj Kumar Shrestha
Created Date: 04-FEB-2015 

Test: 

Exec  [dbo].[sp.EligibilityCriteria.select]
	@OrganizationId = 2
	,@RequestingUserId = NULL

*/
/*	
@Updated By :
Updated Date :
Changed Remarks :
*/

ALTER PROCEDURE [dbo].[sp.EligibilityCriteria.select]
(
	@OrganizationId	INT = 0
	,@RequestingUserId	INT = 0
)
AS

BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	SELECT 
			EC.[EligibilityCriteriaId]
			,EC.[EligibleCriteriaName]
			,EC.[DocumentTypeId]
	FROM 
		[dbo].[EligibilityCriteria] EC WITH(NOLOCK)
	INNER JOIN 
		[dbo].[OrgPlayerEligibilitySettings] OPES WITH(NOLOCK) 
		ON EC.EligibilityCriteriaId = OPES.EligibilityCriteriaId
	INNER JOIN 
		[dbo].[DocumentType] DT WITH(NOLOCK) 
		ON DT.DocumentTypeId = EC.DocumentTypeId
	WHERE 
		OPES.OrganizationId = @OrganizationId
		AND OPES.IsActive = 1
		AND EC.DeletedDate IS NULL
		AND OPES.DeletedDate IS NULL
		AND DT.DeletedDate IS NULL
		

END;
	