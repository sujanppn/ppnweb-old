
/* THIS PROCEDURE IS USED FOR Organization Active, Inactive and Terminated Player Counts.
@Created By: Vivek Shrestha
Created Date: 29-Jul-2016 

Test: 
Select * from ContractStatus

Exec  [dbo].[sp.OrgPlayer.ContractStatusWiseCount]
	@OrgId	= 2
	,@RequestingUserId = NULL

*/
/*	
@Updated By : 
Updated Date : 
Changed Remarks : 
*/

ALTER PROCEDURE [dbo].[sp.OrgPlayer.ContractStatusWiseCount]
(
	@OrgId		INT
	,@RequestingUserId	INT = NULL
)
AS
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurDateTime DATETIME = GETUTCDATE();
	
	IF ISNULL(@OrgId,0) = 0 
	BEGIN
		RETURN;
	END;
	
	/*SELECT 
		CS.StatusName,
		CS.LookupName AS StatusLookUpName,
		Count(UI.UserId) AS Total
	FROM 
		[dbo].[ContractStatus] CS WITH (NOLOCK)
	LEFT JOIN	
		[dbo].[VWOrgUserlatestStatus] US
		ON  US.UserStatusId = CS.StatusId
		AND US.EffectiveDate IS NOT NULL
		AND US.OrganizationId = @OrgId
	LEFT JOIN
		[dbo].[OrgPlayer] P	WITH (NOLOCK)
		ON P.OrganizationId = US.OrganizationId
		AND P.OrganizationId = @OrgId
		AND P.UserId = US.UserId
		AND P.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[UserInfo] UI WITH (NOLOCK)
		ON UI.UserId = P.UserId
		AND UI.DeletedDate IS NULL
	WHERE 
		CS.UseFor = 'userstatus' 
		AND CS.DeletedDate IS NULL		
	Group By CS.StatusName, CS.LookupName
	ORDER BY CS.StatusName*/
	
	
	SELECT 
		CS.StatusName,
		CS.LookupName AS StatusLookUpName,
		Count(US.UserId) AS Total
	FROM
		[dbo].[ContractStatus] CS WITH (NOLOCK) 
	LEFT JOIN
		(SELECT OUS.OrganizationId, OUS.UserId, OUS.UserStatusId 
			FROM
			[dbo].[VWOrgUserlatestStatus] OUS WITH (NOLOCK)
		INNER JOIN
			UserInfo UI
			ON UI.UserId = OUS.UserId
		INNER JOIN
			dbo.EditionCategory EC
			ON UI.EditionCategoryId = EC.EditionCategoryId
		INNER JOIN
			dbo.OrgPlayer OP
			ON OP.OrganizationId = OUS.OrganizationId
			AND OP.UserId = OUS.UserId
		WHERE
			OUS.OrganizationId = @OrgId
			AND EC.ShortName ='PL'
			AND @CurDateTime BETWEEN OUS.EffectiveDate AND ISNULL(OUS.EffectiveToDate,@CurDateTime)
			AND OP.DeletedDate IS NULL) US
		ON  US.UserStatusId = CS.StatusId
	WHERE 
		CS.UseFor = 'userstatus' 
		AND CS.DeletedDate IS NULL		
	Group By CS.StatusName, CS.LookupName
	ORDER BY CS.StatusName
	
END; 



