
/* List Of Organization KPM
Created by:      Manoj Kumar Shrestha
Created Date:    15-Dec-2017
Desc:            To Get Data From [dbo].[Kpm] 
Test: 
EXEC [dbo].[Kpm.OrganizationKpm.GetList]
@OrganizationId = 2
,@RequestingUserId = null
,@PageNumber = 1
,@PageSize = 2
,@ShowAll = 1
*/

/*
Updated By:
Change Log Date: 
Desc: 
*/

ALTER PROCEDURE [dbo].[Kpm.OrganizationKpm.GetList]
(
	@OrganizationId INT = 0
	,@RequestingUserId INT = NULL
	,@PageNumber INT = 1
	,@PageSize INT = 20
	,@ShowAll INT = 0
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @TotalRecords INT;
	
	SELECT 
		ROW_NUMBER() OVER(ORDER BY KpmName) AS RowNumber
		,K.KpmId AS KpmId
		,K.KpmName AS KpmName
		,K.KpmTypeId AS  KpmTypeId
		,KT.KpmTypeName AS KpmTypeName
		,KT.LookUpName AS KpmTypeLookUpName
		,ISNULL(K.[KpmOf],0) AS KpmOf
		,(CASE WHEN KT.LookupName In('exercise','drill') THEN ISNULL(PA.ActivityName,'')
			WHEN KT.LookUpName = 'stats' THEN ISNULL(GS.StatName,'')
			WHEN KT.LookUpName = 'biometrics' THEN ISNULL(BC.CategoryName,'')
			ELSE '' END) as KpmOfName
		,STUFF((SELECT ',' + (CASE WHEN KD1.InviteeType = 'I' THEN
							(SELECT FullName1 FROM dbo.VW_UserProfile U WHERE U.UserId = KD1.InviteeCode)
							WHEN KD1.InviteeType = 'T' THEN
							STUFF((SELECT ',' + U.FullName1 FROM dbo.OrgSeasonTeamRoster OSTR 
								INNER JOIN OrgPlayer OP
									ON OP.PlayerId = OSTR.PlayerId
								INNER JOIN dbo.VW_UserProfile U
									ON U.UserId = OP.UserId
								WHERE OSTR.SeasonTeamId = KD1.InviteeCode
									AND OSTR.DeletedDate IS NULL
								FOR XML PATH(''), root('MyString'), type 						
								 ).value('/MyString[1]','varchar(max)'), 1, 1, '')
							WHEN KD1.InviteeType = 'G' THEN
							STUFF((SELECT ',' + U.FullName1  FROM dbo.OrgGroupMember G
								INNER JOIN dbo.VW_UserProfile U
									ON U.UserId = G.UserId
								WHERE G.OrgGroupId = KD1.InviteeCode
									AND G.DeletedDate IS NULL
								FOR XML PATH(''), root('MyString'), type 						
								 ).value('/MyString[1]','varchar(max)'), 1, 1, '')
							END)
						FROM
							KpmDtl KD1
						WHERE 
							KD1.KpmId = K.KpmId
						FOR XML PATH(''), root('MyString'), type 						
								 ).value('/MyString[1]','varchar(max)'), 1, 1, '') AS AssignedPlayer
	INTO #TBL_Kpm
	FROM
		dbo.Kpm K
	INNER JOIN
		[dbo].[KpmType] KT WITH (NOLOCK)
		ON K.KpmTypeId = KT.KpmTypeId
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
		K.OwnerOrganizationId = @OrganizationId
		AND K.DeletedDate IS NULL;
		
    
	SELECT KpmId,KpmName,KpmTypeId,KpmTypeName,KpmTypeLookUpName,KpmOf, KpmOfName, 
		(CASE WHEN CHARINDEX(',', AssignedPlayer, CHARINDEX(',', AssignedPlayer) + 1) = 0 THEN AssignedPlayer
		ELSE SUBSTRING(AssignedPlayer, 1, CHARINDEX(',', AssignedPlayer, CHARINDEX(',', AssignedPlayer)+1 )) + '...'  END) AS AssignedPlayer
	FROM #TBL_Kpm
	WHERE 
		(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
		AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize));
		
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #TBL_Kpm

	IF (ISNULL(@ShowAll,0) <> 1)
	BEGIN
		 SELECT
			 @PageNumber AS PageNumber
			 ,@PageSize AS PageSize
			 ,@TotalRecords AS TotalRecords
			 ,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END
	
	DROP TABLE #TBL_Kpm;
	
END
