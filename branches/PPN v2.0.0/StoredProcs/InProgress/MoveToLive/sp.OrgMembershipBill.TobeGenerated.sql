

/*THIS PROCEDURE IS USED TO List MembershipRegistration bill to be generated
@Created By: Manoj Kumar Shrestha
Created Date: 03-Mar-2017
Test: 

EXEC  [dbo].[sp.OrgMembershipBill.TobeGenerated] 

*/

/*
Updated By: 
Change Log Date: 1st Sept, 2017
Desc: Expire Date Modified to  DATEADD(DAY,-1,MR.EffectiveToDate) from   DATEADD(MONTH,-1,MR.EffectiveToDate)

desc: do not generate bill for terminated player

Updated By: Manoj Kumar Shrestha
Change Log Date: 30-Jan-2019
Desc: IF Organization has license with the 'Player Membership' package then only bill will be generate
*/


ALTER PROCEDURE [dbo].[sp.OrgMembershipBill.TobeGenerated]
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @CurDateTime DATETIME = GETUTCDATE(),@CurDate DATE = GETUTCDATE();
	
	CREATE TABLE #TmpNextBillToGenerate(Id INT);
	-- select the Membership registration which bill to be generated
	-- checked next month bill is already generated or not
	-- checked membership registration is expired or not
	INSERT INTO #TmpNextBillToGenerate (Id)
	SELECT MR.OrgMembershipRegistrationId AS Id
	FROM
		OrgMembershipRegistration  MR WITH (NOLOCK)
	INNER JOIN
		OrgLicense OL
		ON MR.OrganizationId = OL.OrganizationId
	INNER JOIN	
		OrgLicensePackage OLP
		ON OLP.OrgLicenseId = OL.OrgLicenseId
	INNER JOIN
		PPNPackage PP
		ON PP.PPNPackageId = OLP.PPNPackageId
		AND PP.LookupName = 'playermembership'
	LEFT JOIN
		VWLatestOrgMembershipBill OMB WITH (NOLOCK)
		ON OMB.OrgMembershipRegistrationId = MR.OrgMembershipRegistrationId
	LEFT JOIN
		VWTerminatedUser VU
		ON VU.OrganizationId = MR.OrganizationId
		AND VU.UserId = MR.UserId
	WHERE 
		@CurDate BETWEEN MR.EffectiveDate AND 
			(CASE WHEN MR.CancelFrom IS NOT NULL THEN DATEADD(MONTH,-1,MR.CancelFrom)
				WHEN MR.AutoCancelMembership = 1 THEN DATEADD(MONTH,-1,MR.EffectiveToDate)
				 ELSE @CurDate END)
		AND OL.CancelledDate IS NULL 
		AND VU.OrgUserStatusId IS NULL  -- (Generate bill for not terminated User)
		AND @CurDate >= (CASE WHEN MR.GenerateNextBillOn IS NULL THEN  DATEADD(DD,-5,OMB.ToDate) ELSE  DATEADD(DD,-5,MR.GenerateNextBillOn) END)
		AND @CurDate <= (CASE WHEN MR.GenerateNextBillOn IS NULL THEN OMB.ToDate ELSE  MR.GenerateNextBillOn END)
		AND ISNULL(MR.IsSuspended,0) = 0
		
	SELECT * FROM #TmpNextBillToGenerate;
	
	DROP TABLE #TmpNextBillToGenerate;
	
END;
	