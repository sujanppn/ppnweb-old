/*
Created by: Vivek Shrestha
Created on: 3rd Aug 2016
DESC: GET ALL THE CHILD ORGANIZATIONS IN THE ORG HIERARCHY
TEST: 

EXEC [dbo].[sp.OrganizationInfo.GetChildOrgs]
@OrganizationId	= 21

*/

ALTER PROCEDURE [dbo].[sp.OrganizationInfo.GetChildOrgs]
(
	@OrganizationId	INT
)
AS 
BEGIN
	SET NOCOUNT ON;
	WITH Hierarchy(ChildId, ChildName, ParentId)
	AS
	(
		SELECT OrganizationId, OrganizationName, ParentId
			FROM OrganizationInfo AS Parent
			WHERE
				ParentId = @OrganizationId
		UNION ALL
		SELECT Child.OrganizationId, Child.OrganizationName, Child.ParentId
			FROM OrganizationInfo AS Child
			INNER JOIN Hierarchy AS NextGeneration ON NextGeneration.ChildId = Child.ParentId 
	)
	SELECT DISTINCT ChildId AS OrganizationId
		FROM Hierarchy
		Where ChildId <> @OrganizationId
		OPTION(MAXRECURSION 100)
END