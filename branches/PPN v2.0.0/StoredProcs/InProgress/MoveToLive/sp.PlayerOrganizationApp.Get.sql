
/*
-- Author:		Amrit Nepal
-- Create date: 10 December 2019
-- Description:	To get Devices & Apps of Player - It gets only those links which are enabled to be shared from Parent Org
-- If player is in Child Org C1, but parent org of C1 i.e P1 has shared the link then player will be able to view that link

Test:
	EXEC  [dbo].[sp.PlayerOrganizationApp.Get]
	@UserId = 335

*/

ALTER PROCEDURE  [dbo].[sp.PlayerOrganizationApp.Get]
	@UserId INT
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;
	
	-- Get all Active Organizations of Player and inserting into #Tmp_PlayerAllOrgs
	SELECT 
		O.OrganizationId  AS Id,
		(CASE WHEN O.ParentId IS NULL THEN 1 ELSE 0 END) AS ISPARENT
	INTO #Tmp_PlayerAllOrgs
	FROM 
		[dbo].[OrganizationInfo] O WITH(NOLOCK)
	INNER JOIN 
		[dbo].[OrgPlayer] OP WITH(NOLOCK) 
		ON OP.OrganizationId = O.OrganizationId
	INNER  JOIN
		VWOrgUserLatestStatus VUL
		ON OP.OrganizationId = VUL.OrganizationId
		AND OP.UserId = VUL.UserId
	INNER JOIN 
		ContractStatus CS 
		ON VUL.UserStatusId = CS.StatusId 
		AND CS.DeletedDate IS NULL
	WHERE 
		O.DeletedDate IS NULL
		AND OP.DeletedDate IS NULL
		AND OP.UserId = @UserId
		AND CS.LookupName = 'activeUserstatus'

	-- Checking Parent Organizations of those child org in which player is active i.e child org from  #Tmp_PlayerAllOrgs
	INSERT INTO #Tmp_PlayerAllOrgs SELECT ParentId AS Id, 1  FROM OrganizationInfo WHERE OrganizationId IN (SELECT ID FROM #Tmp_PlayerAllOrgs WHERE ISPARENT = 0)

;WITH TMP_TBL AS
	(
	SELECT
	(ROW_NUMBER() OVER(ORDER BY O.[Name]))  AS RowNumber
	,O.OrganizationAppId
	FROM
	[dbo].[OrganizationApp] O WITH(NOLOCK)
	WHERE 
		O.OrganizationId IN (SELECT DISTINCT Id FROM #Tmp_PlayerAllOrgs)
		AND DisplayInChildOrg = 1
	)
	SELECT
		RowNumber
		,ISNULL(O.[OrganizationAppId],0) AS OrganizationAppId
		,ISNULL(O.[Name],'') AS Name
		,ISNULL(O.[URL],'') AS URL
		,ISNULL(O.[ImageURL],'') AS ImageURL
		,ISNULL(O.[OrganizationId],0) AS OrganizationId
		,ISNULL(O.[DisplayInChildOrg],0) AS DisplayInChildOrg
	INTO #TBL_OrganizationAppPlayer
	FROM 
	TMP_TBL T
	 INNER JOIN 
	[dbo].[OrganizationApp] O  WITH(NOLOCK) ON O.OrganizationAppId = T.OrganizationAppId

	 SELECT * FROM #TBL_OrganizationAppPlayer ORDER BY RowNumber;
	 DROP TABLE #TBL_OrganizationAppPlayer
	 DROP TABLE #Tmp_PlayerAllOrgs;
END
