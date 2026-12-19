/*HH score card Not completed UserList
@Created By: Manoj Kumar Shrestha
Created Date: 30-Jan-2019
Test: 

EXEC [dbo].[sp.HitterHandicap.NotCompleted.UserList]
	@EventMetaId		 = 736018
	,@RequestingUserId = null

*/

/*
Updated By:
Change Log Date: 
Desc: 
*/
ALTER PROCEDURE [dbo].[sp.HitterHandicap.NotCompleted.UserList]
(
	@EventMetaId			BIGINT = NULL
	,@RequestingUserId		INT = NULL
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @OrganizationId INT, @CurDate DATETIME = GETUTCDATE();
	
	
	-- 
	SELECT @OrganizationId = OwnerOrganizationId
	FROM
		EventMeta
	WHERE
		EventMetaId = @EventMetaId;
		
	-- HitterHandicap score not completed user list
	SELECT
		HS.RetakeId, HS.UserId --,HR.RetakeNo, UI.FullName
	INTO #Tbl_UncompleteUser
	FROM
		HitterHandicapStatus HS
	INNER JOIN
		VW_UserProfile UI
		ON UI.UserId = HS.UserId
	INNER JOIN	
		InviteesAttendance IA
		ON IA.EventMetaId = HS.EventMetaId
		AND IA.UserId = HS.UserId
	LEFT JOIN
		HitterHandiCapRetake HR
		ON HR.RetakeId = HS.RetakeId
	LEFT JOIN
		VWTerminatedUser VTU
		ON UI.UserId = VTU.UserId
		AND VTU.OrganizationId = @OrganizationId		
	WHERE
		HS.EventMetaId = @EventMetaId
		AND HS.IsCompleted = 0
		AND (IA.IsSignuped = 1 OR IA.AcceptEvent = 1)
		AND VTU.OrgUserStatusId IS NULL
		AND IA.DeletedDate IS NULL;
		
	--======== 
	SELECT T.RetakeId, T.UserId, HHR.HitterRound, HHR.SerialNo
	INTO #Tbl_UncompleteUserRound
	FROM
		#Tbl_UncompleteUser T
	CROSS JOIN
		HitterHandicapRound HHR
	
	--======= inserting '0' value for uncompleted User's HitterHandicap
	INSERT INTO HitterHandicap
	(EventMetaId, UserId, HitterRound, SerialNo, Score, RetakeId, CreatedDate, CreatedBy)
	SELECT @EventMetaId, T.UserId, T.HitterRound, T.SerialNo, 0, T.RetakeId, @CurDate, @RequestingUserId
	FROM
		#Tbl_UncompleteUserRound T
	LEFT JOIN
		HitterHandicap HH
		ON HH.UserId = T.UserId
		AND HH.HitterRound = T.HitterRound
		AND HH.SerialNo = T.SerialNo
		AND ISNULL(HH.RetakeId,0) = ISNULL(T.RetakeId,0)
		AND HH.EventMetaId = @EventMetaId
	WHERE
		HH.HitterHandicapId IS NULL;
		
	--========== to update HitterHandicapStatus as completed =========
	DECLARE @Iscompleted BIT ;
	
	IF EXISTS (SELECT 1 FROM
					HitterHandicapStatus HS
				INNER JOIN
					#Tbl_UncompleteUser T
					ON  T.UserId = HS.UserId
					AND ISNULL(T.ReTakeId,0) = ISNULL(HS.ReTakeId,0)
				WHERE
					HS.EventMetaId = @EventMetaId)
	BEGIN
		UPDATE HS SET HS.Iscompleted = 1
		FROM 
			HitterHandicapStatus HS
		INNER JOIN
			#Tbl_UncompleteUser T
			ON  T.UserId = HS.UserId
			AND ISNULL(T.ReTakeId,0) = ISNULL(HS.ReTakeId,0)
		WHERE
			HS.EventMetaId = @EventMetaId
			
	END;
	ELSE 
	BEGIN
		INSERT INTO HitterHandicapStatus
		(EventMetaId, UserId, ReTakeId, Iscompleted)
		SELECT @EventMetaId, UserId, ReTakeId, 1 FROM #Tbl_UncompleteUser;
	END;
	
	
	DROP TABLE #Tbl_UncompleteUser;
	DROP TABLE #Tbl_UncompleteUserRound;
		
		
END;