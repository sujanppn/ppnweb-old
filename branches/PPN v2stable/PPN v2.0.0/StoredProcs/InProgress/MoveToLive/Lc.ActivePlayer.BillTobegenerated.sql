
/*THIS PROCEDURE IS USED TO List OrgLicense for Player Activation which are ready to generate bill for the period
*** bill is generated after month period is finished
@Created By: Manoj Kumar Shrestha
Created Date: 19-Aug-2016
Test: 
EXEC  [dbo].[Lc.PlayerLicense.TobeRenewed] 
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/


ALTER PROCEDURE [dbo].[Lc.ActivePlayer.BillTobegenerated]
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @CurDateTime DATETIME = GETUTCDATE();
	
	
	/*SELECT OrgLicenseId, 'ActivePlayer' AS ForPurpose
	FROM
		[dbo].[OrgLicenseMonthlyperiod] WITH (NOLOCK)
	WHERE
		ISNULL(IsBillGenerated,0) = 0
		AND @CurDateTime BETWEEN DATEADD(DD,-1,EffectiveToDate) AND EffectiveToDate;*/

	SELECT MP.OrgLicenseId, 'ActivePlayer' AS ForPurpose
	FROM
		[dbo].[OrgLicenseMonthlyperiod] MP WITH (NOLOCK)
	INNER JOIN
		[dbo].[OrgLicenseDtl] OL WITH (NOLOCK)
		ON MP.OrgLicenseDtlId = OL.OrgLicenseDtlId
	WHERE
		ISNULL(MP.IsBillGenerated,0) = 0
		AND ISNULL(OL.IsUsedAsTrial,0) = 0
		AND @CurDateTime BETWEEN DATEADD(mi,1,MP.EffectiveToDate) AND DATEADD(DD,7,MP.EffectiveToDate); 
		
	 

	
	
		

END;