
/*
Created by:      Manoj Kumar Shrestha
Created Date:    18-Dec-2017
Desc:            To Get Data From [dbo].[Kpm] 
Test: 
EXEC [dbo].[Kpm.OrganizationKpm.GetDetail]
@KpmId = 39
,@RequestingUserId = null
*/

/*

Updated By:
Change Log Date: 
Desc: 
*/

CREATE PROCEDURE [dbo].[Kpm.OrganizationKpm.GetDetail]
(
	@KpmId INT = 0
	,@RequestingUserId INT = NULL
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	
	
	SELECT 
		ISNULL(K.[KpmId],0) AS KpmId
		,ISNULL(K.[KpmName],'') AS KpmName
		,ISNULL(KT.LookUpName, '') AS KpmTypeLookUpName
		,ISNULL(K.[OwnerOrganizationId],0) AS OwnerOrganizationId
		,ISNULL(K.[OwnerUserId],0) AS OwnerUserId
		,ISNULL(K.[SportsId],0) AS SportsId
		,ISNULL(K.[KpmTypeId],0) AS KpmTypeId
		,ISNULL(KT.KpmTypeName,'') AS KpmTypeName
		,ISNULL(K.[KpmSubTypeId],0) AS KpmSubTypeId
		,(CASE WHEN KT.LookupName In('exercise','drill') THEN ISNULL(PAC.ActivityCategoryName,'')
			WHEN KT.LookUpName = 'stats' THEN ISNULL(ST.StatTypeName,'')
			ELSE '' END) as KpmSubTypeName
		,ISNULL(K.[KpmOf],0) AS KpmOf
		,(CASE WHEN KT.LookupName In('exercise','drill') THEN ISNULL(PA.ActivityName,'')
			WHEN KT.LookUpName = 'stats' THEN ISNULL(GS.StatName,'')
			WHEN KT.LookUpName = 'biometrics' THEN ISNULL(BC.CategoryName,'')
			ELSE '' END) as KpmOfName
		,ISNULL(K.[IsActive],1) AS IsActive		
	INTO #TBL_Kpm
	FROM
		Kpm K
	INNER JOIN
		[dbo].[KpmType] KT WITH (NOLOCK)
		ON K.KpmTypeId = KT.KpmTypeId
	LEFT JOIN
		[dbo].[PBActivityCategory] PAC WITH (NOLOCK)
		ON K.KpmSubTypeId = PAC.PBActivityCategoryId
		AND PAC.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[PPNStatType] ST WITH (NOLOCK)
		ON K.KpmSubTypeId = ST.StatTypeId
		AND ST.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[PBActivity] PA WITH (NOLOCK)
		ON K.KpmOf = PA.PBActivityId
		AND PA.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[GameStatistics] GS WITH (NOLOCK)
		ON K.KpmOf = GS.GameStatisticsId
		AND GS.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[BioCategory] BC WITH (NOLOCK)
		ON K.KpmOf = BC.BioCategoryId
		AND BC.DeletedDate IS NULL
	WHERE
		K.KpmId = @KpmId 
		AND K.DeletedDate IS NULL;
		
	SELECT 
		KD.InviteeType
		,KD.InviteeCode
		,(CASE WHEN KD.InviteeType = 'I' THEN
			(SELECT FullName FROM dbo.VW_UserProfile U WHERE U.UserId = KD.InviteeCode)
			WHEN KD.InviteeType = 'T' THEN
			(SELECT SeasonTeamName FROM dbo.OrgSeasonTeam T WHERE T.SeasonTeamId = KD.InviteeCode)		
			WHEN KD.InviteeType = 'G' THEN
			(SELECT Name FROM dbo.OrgGroup G WHERE G.OrgGroupId = KD.InviteeCode)	
			END) AS FullName
	FROM
		KpmDtl AS KD
	WHERE
		KD.KpmId = @KpmId
	
	

	
END
