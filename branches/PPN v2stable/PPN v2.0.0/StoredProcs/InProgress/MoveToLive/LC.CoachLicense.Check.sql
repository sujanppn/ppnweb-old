
/* THIS PROCEDURE IS USED TO check User License
Created by:      Manoj Kumar Shrestha
Created Date:    25-Jul-2016
Desc:            get data from [dbo].[OrgLicense] ,
Test: 
EXEC [dbo].[LC.CoachLicense.Check]
	@OrganizationId = 2
	,@RequestingUserId	 = 0


*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[LC.CoachLicense.Check]
(
	@OrganizationId	INT = 0
	,@RequestingUserId	INT = 0
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @CurDate DATE = CAST(GETUTCDATE() AS DATE);
	DECLARE @TotalRecords INT = 0;
	DECLARE @UserType VARCHAR(4);
	
	-- CHECK USER IS COACH OR PLAYER
	SELECT @UserType = EC.ShortName
	FROM
		[dbo].[UserInfo] UI WITH (NOLOCK)
	INNER JOIN
		[dbo].[EditionCategory] EC WITH (NOLOCK)
		ON UI.EditionCategoryId = EC.EditionCategoryId
	WHERE
		UI.UserId = @RequestingUserId
		AND UI.DeletedDate IS NULL;
	
	
	--========== For Coach ==========
	IF @UserType = 'CO'
	BEGIN
		IF ISNULL(@OrganizationId,0) <> 0
		BEGIN
			SELECT OL.OrgLicenseId, OL.OrganizationId, OL.LicenseTypeId,LT.LicenseTypeName
				,OL.NumberOfPlayers, OL.IsPaymentUsingPPN, OL.IsDirectDeposit, OL.PaymentFrequency, OL.HasIntroductoryPlan
				,OL.IsTrialUsed
			FROM
				OrgLicense OL 
			INNER JOIN
				[dbo].[LicenseType] LT WITH (NOLOCK)
				ON OL.LicenseTypeid = LT.LicenseTypeId
			WHERE 
				OL.IsActive = 1
					
		END;
	END;
	

END;
	