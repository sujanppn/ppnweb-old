/*
-- Author:		Amrit Nepal
-- Create date: 2019-09-11
-- Description:	To get Default SportsId of particular organization

Update: Get Organization name as well
Updated Date: 2019-11-21

Test:
	EXEC [dbo].[sp.GetSportsIdofOrg]
	@OrgId= 2
	,@SportsId= null
	,@OrganizationName = null
*/

ALTER PROCEDURE [dbo].[sp.GetSportsIdofOrg]
(
	@OrgId INT,
	@SportsId INT = NULL OUTPUT,
	@OrganizationName NVARCHAR(MAX) = NULL OUTPUT

)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	SET NOCOUNT ON;

	SET @SportsId = (SELECT DefaultSportsId FROM OrganizationInfo WHERE OrganizationId=@OrgId)
	SET @OrganizationName = (SELECT OrganizationName FROM OrganizationInfo WHERE OrganizationId=@OrgId)

	SELECT @SportsId AS SportsId, @OrganizationName AS OrganizationName

END
