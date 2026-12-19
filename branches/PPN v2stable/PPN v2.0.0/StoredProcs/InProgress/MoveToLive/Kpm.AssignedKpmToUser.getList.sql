/*
Created by:      Manoj Kumar Shrestha
Created Date:    12-Dec-2017
Desc:            To Get Data From [dbo].[Kpm] , KpmDtl
Test: 
EXEC [dbo].[Kpm.AssignedKpmToUser.getList]
@OrganizationId = 0
,@UserId	= 335
,@RequestingUserId = null
*/

/*

Updated By: 
Change Log Date: 
Desc:
*/

ALTER PROCEDURE [dbo].[Kpm.AssignedKpmToUser.getList]
(
	@OrganizationId INT = 0
	,@UserId INT = ''
	,@RequestingUserId INT = NULL
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	CREATE TABLE #Tmp_UserAssignedKpm
	(
		KpmId 		INT
		,KpmName	VARCHAR(200)
		,KpmTypeName	VARCHAR(70)
		,LookUpName		VARCHAR(100)
	)
	
	IF ISNULL(@OrganizationId,0) = 0
	BEGIN
		INSERT INTO #Tmp_UserAssignedKpm
		(KpmId, KpmName, KpmTypeName,LookUpName)
		SELECT K.KpmId, K.KpmName, KT.KpmTypeName, KT.LookUpName
		FROM
			dbo.Kpm K
		INNER JOIN
			dbo.KpmType KT
			ON KT.KpmTypeId = K.KpmTypeId
		WHERE
			K.OwnerUserId = @UserId
			AND K.DeletedDate IS NULL;
			
		-- individual user is Assigned for kpm case
		INSERT INTO #Tmp_UserAssignedKpm
		(KpmId, KpmName, KpmTypeName,LookUpName)
		SELECT K.KpmId, K.KpmName, KT.KpmTypeName, KT.LookUpName
		FROM
			dbo.Kpm K
		INNER JOIN
			dbo.KpmDtl KD
			ON K.KpmId = KD.KpmId
		INNER JOIN
			dbo.KpmType KT
			ON KT.KpmTypeId = K.KpmTypeId
		WHERE
			KD.InviteeType = 'I'
			AND KD.InviteeCode = @UserId
			AND K.DeletedDate IS NULL
			
		-- Kpm assigned to Team case
		INSERT INTO #Tmp_UserAssignedKpm
		(KpmId, KpmName, KpmTypeName, LookUpName)
		SELECT K.KpmId, K.KpmName, KT.KpmTypeName, KT.LookUpName
		FROM
			dbo.Kpm K
		INNER JOIN
			dbo.KpmDtl KD
			ON K.KpmId = KD.KpmId
		INNER JOIN
			dbo.OrgSeasonTeamRoster OSTR
			ON KD.InviteeCode = OSTR.SeasonTeamId
		INNER JOIN
			dbo.OrgPlayer OP
			ON OP.PlayerId = OSTR.PlayerId
		INNER JOIN
			dbo.KpmType KT
			ON KT.KpmTypeId = K.KpmTypeId
		WHERE
			KD.InviteeType = 'T'
			AND OP.UserId = @UserId
			AND OSTR.DeletedDate IS NULL
			AND K.DeletedDate IS NULL
			
		-- Kpm assigned to Group case
		INSERT INTO #Tmp_UserAssignedKpm
		(KpmId, KpmName, KpmTypeName,LookUpName)
		SELECT K.KpmId, K.KpmName, KT.KpmTypeName, KT.LookUpName
		FROM
			dbo.Kpm K
		INNER JOIN
			dbo.KpmDtl KD
			ON K.KpmId = KD.KpmId
		INNER JOIN
			dbo.OrgGroup OG
			ON KD.InviteeCode = OG.OrgGroupId
		INNER JOIN
			dbo.OrgGroupMember OGM
			ON OGM.OrgGroupId = OG.OrgGroupId
		INNER JOIN
			dbo.KpmType KT
			ON KT.KpmTypeId = K.KpmTypeId
		WHERE
			KD.InviteeType = 'G'
			AND OGM.UserId = @UserId
			AND OGM.DeletedDate IS NULL
			AND K.DeletedDate IS NULL
	END;
	ELSE
	BEGIN
		-- individual user is Assigned for kpm case
		INSERT INTO #Tmp_UserAssignedKpm
		(KpmId, KpmName, KpmTypeName, LookUpName)
		SELECT K.KpmId, K.KpmName, KT.KpmTypeName, KT.LookUpName
		FROM
			dbo.Kpm K
		INNER JOIN
			dbo.KpmDtl KD
			ON K.KpmId = KD.KpmId
		INNER JOIN
			dbo.KpmType KT
			ON KT.KpmTypeId = K.KpmTypeId
		WHERE
			K.OwnerOrganizationId = @OrganizationId
			AND KD.InviteeType = 'I'
			AND KD.InviteeCode = @UserId
			AND K.DeletedDate IS NULL
			
		-- Kpm assigned to Team case
		INSERT INTO #Tmp_UserAssignedKpm
		(KpmId, KpmName, KpmTypeName, LookUpName)
		SELECT K.KpmId, K.KpmName, KT.KpmTypeName, KT.LookUpName
		FROM
			dbo.Kpm K
		INNER JOIN
			dbo.KpmDtl KD
			ON K.KpmId = KD.KpmId
		INNER JOIN
			dbo.OrgSeasonTeamRoster OSTR
			ON KD.InviteeCode = OSTR.SeasonTeamId
		INNER JOIN
			dbo.OrgPlayer OP
			ON OP.PlayerId = OSTR.PlayerId
		INNER JOIN
			dbo.KpmType KT
			ON KT.KpmTypeId = K.KpmTypeId
		WHERE
			K.OwnerOrganizationId = @OrganizationId
			AND KD.InviteeType = 'T'
			AND OP.UserId = @UserId
			AND OSTR.DeletedDate IS NULL
			AND K.DeletedDate IS NULL
			
		-- Kpm assigned to Group case
		INSERT INTO #Tmp_UserAssignedKpm
		(KpmId, KpmName, KpmTypeName, LookUpName)
		SELECT K.KpmId, K.KpmName, KT.KpmTypeName, KT.LookUpName
		FROM
			dbo.Kpm K
		INNER JOIN
			dbo.KpmDtl KD
			ON K.KpmId = KD.KpmId
		INNER JOIN
			dbo.OrgGroup OG
			ON KD.InviteeCode = OG.OrgGroupId
		INNER JOIN
			dbo.OrgGroupMember OGM
			ON OGM.OrgGroupId = OG.OrgGroupId
		INNER JOIN
			dbo.KpmType KT
			ON KT.KpmTypeId = K.KpmTypeId
		WHERE
			K.OwnerOrganizationId = @OrganizationId
			AND KD.InviteeType = 'G'
			AND OGM.UserId = @UserId
			AND OGM.DeletedDate IS NULL
			AND K.DeletedDate IS NULL
	END;
	
	SELECT DISTINCT KpmId, KpmName, KpmTypeName, LookUpName FROM #Tmp_UserAssignedKpm
	
	DROP TABLE #Tmp_UserAssignedKpm;
	
END;