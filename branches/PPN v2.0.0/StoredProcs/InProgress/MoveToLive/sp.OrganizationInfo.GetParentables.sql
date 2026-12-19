/*
Created by: Vivek
Created Date:3 Aug 2016
Desc: To Get data from Organization Info

Test: 

EXEC [dbo].[sp.OrganizationInfo.GetParentables]
	@OrganizationId = 26

*/

/*
Updated By: 
Change Log Date: 
Desc:
*/


ALTER PROCEDURE [dbo].[sp.OrganizationInfo.GetParentables]
(
	@OrganizationId	INT

)AS
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	CREATE TABLE #Tmp_Parentables
	(
		OrganizationId INT
	)

	CREATE TABLE #Tmp_Parents
	(
		OrganizationId INT
	)
	CREATE TABLE #Tmp_Childs
	(
		OrganizationId INT
	)

	DECLARE @mainParentOrgId INT = 0
	IF EXISTS(SELECT 1 FROM OrganizationInfo Where OrganizationId = @OrganizationId and ParentId IS NULL AND DeletedDate IS NULL)
	BEGIN
		PRINT 1
	END
	ELSE
	BEGIN
		-- Getting all related parent organizations into #Tmp_Parents to find main parent organization.
		INSERT INTO #Tmp_Parents (OrganizationId)
		EXEC [sp.OrganizationInfo.GetParentOrgs] @OrganizationId = @OrganizationId
		
		-- Get main parent organizationId from #Tmp_Parents
		Select @mainParentOrgId =OrganizationId from OrganizationInfo Where OrganizationId in (Select OrganizationId from #Tmp_Parents) and ParentId IS NULL AND DeletedDate IS NULL
		
		-- Insert all child organization of the main parent organization. This inserts all the organizations of the main organization into #Tmp_Parentables
		INSERT INTO #Tmp_Parentables
		EXEC [sp.OrganizationInfo.GetChildOrgs] @OrganizationId = @mainParentOrgId
		-- Also insert main organizationId into #Tmp_Parentables
		INSERT INTO #Tmp_Parentables
		SELECT @mainParentOrgId

		-- Insert all child organization of the given organization
		Insert Into #Tmp_Childs
		EXEC [sp.OrganizationInfo.GetChildOrgs] @OrganizationId = @OrganizationId
		Insert into #Tmp_Childs (OrganizationId)
		Select @OrganizationId

		-- Remove all child organizations of the given organization from the #Tmp_Parentables
		DELETE from #Tmp_Parentables WHERE OrganizationId IN (SELECT OrganizationId FROM #Tmp_Childs)
	END
	
	--Select List of organization with name from #Tmp_Parentables
	SELECT P.OrganizationId AS Id, OI.OrganizationName AS Value FROM #Tmp_Parentables P JOIN OrganizationInfo OI ON P.OrganizationId = OI.OrganizationId
	DROP TABLE #Tmp_Parents
	DROP TABLE #Tmp_Childs
	DROP TABLE #Tmp_Parentables
END;



