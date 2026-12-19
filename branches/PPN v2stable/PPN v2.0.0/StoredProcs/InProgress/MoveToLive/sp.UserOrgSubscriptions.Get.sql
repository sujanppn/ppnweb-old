
/*
Created by:      Vivek Shrestha
Created Date:    1/14/2015
Desc:            To Get Organization List of the User (Player/Coach)
Test:

EXEC [dbo].[sp.UserOrgSubscriptions.Get]
@RequestingUserId = 3
,@SportsId = 0


EXEC [dbo].[sp.UserOrgSubscriptions.Get]
@Email = 'vivek.shr@mailinator.com'
,@SportsId = 0
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.UserOrgSubscriptions.Get]
(
	@SportsId		INT = NULL
	,@RequestingUserId	INT = 0
	,@Email VARCHAR(255) = ''
	,@RootURL VARCHAR(100) = 'https://api.ppnsports.com'
)
AS

BEGIN
	Set NOCOUNT ON;
	DECLARE @UserEditionCategory VARCHAR(30) = ''
	SELECT @UserEditionCategory = EC.EditionCategoryName FROM UserInfo UI 
		JOIN
	EditionCategory EC ON UI.EditionCategoryId = EC.EditionCategoryId
	WHERE 
		UI.UserId = @RequestingUserId 
		AND UI.DeletedDate IS NULL AND EC.DeletedDate IS NULL
	
	CREATE TABLE #Tmp_OrgSubscription
	(
		OrganizationId INT,
		OrganizationName VARCHAR(300),
		IsUnsubscribed BIT
		,OrgProfilePhoto VARCHAR(500)
	)
	IF (@UserEditionCategory = 'Player')
	BEGIN
		INSERT INTO #Tmp_OrgSubscription (OrganizationId, IsUnsubscribed, OrganizationName, OrgProfilePhoto)
		SELECT OP.OrganizationId, CASE WHEN EU.EmailUnsubscribedId IS NULL THEN CAST(0 AS BIT) ELSE CAST(1 AS BIT) END, OI.OrganizationName
			,(CASE WHEN ISNULL(OI.ProfilePhoto,'') = '' THEN '' ELSE @RootURL + OI.ProfilePhoto END)  
		from OrgPlayer OP
		INNER JOIN
		UserInfo UI ON UI.UserId = OP.UserId
		LEFT JOIN
		EmailUnsubscribed EU ON (EU.UserId = UI.UserId OR EU.Email = UI.UserEmail ) AND EU.OrganizationId = OP.OrganizationId AND EU.DeletedDate IS NULL
		LEFT JOIN
		OrganizationInfo OI ON OP.OrganizationId = OI.OrganizationId AND OI.DeletedDate IS NULL
		Where OP.UserId = @RequestingUserId
		AND (ISNULL(@SportsId,0) = 0 )
		AND UI.DeletedDate IS NULL
		AND OP.DeletedDate IS NULL
	END 
	ELSE IF (@UserEditionCategory = 'Coach')
	BEGIN
		INSERT INTO #Tmp_OrgSubscription (OrganizationId, IsUnsubscribed, OrganizationName, OrgProfilePhoto)
		SELECT OC.OrganizationId, CASE WHEN EU.EmailUnsubscribedId IS NULL THEN CAST(0 AS BIT) ELSE CAST(1 AS BIT) END, OI.OrganizationName
		,(CASE WHEN ISNULL(OI.ProfilePhoto,'') = '' THEN '' ELSE @RootURL + OI.ProfilePhoto END)  
		from OrganizationCoach OC
		INNER JOIN
		UserInfo UI ON UI.UserId = OC.UserId
		LEFT JOIN
		EmailUnsubscribed EU ON (EU.UserId = UI.UserId OR EU.Email = UI.UserEmail ) AND EU.OrganizationId = OC.OrganizationId AND EU.DeletedDate IS NULL
		LEFT JOIN
		OrganizationInfo OI ON OC.OrganizationId = OI.OrganizationId AND OI.DeletedDate IS NULL
		Where OC.UserId = @RequestingUserId
		AND (ISNULL(@SportsId,0) = 0 OR OC.SportsId = @SportsId)
		AND UI.DeletedDate IS NULL
		AND OC.DeletedDate IS NULL
	END
		INSERT INTO #Tmp_OrgSubscription (OrganizationId, IsUnsubscribed, OrganizationName, OrgProfilePhoto)
		Select Null, (Select CASE WHEN Count (*)> 0 THEN 1 ELSE 0 END from EmailUnsubscribed where (UserId = @RequestingUserId OR Email = @Email) AND OrganizationId IS NULL AND DeletedDate IS NULL), 'Peak Performance Network', ''

	SELECT * FROM #Tmp_OrgSubscription
END
