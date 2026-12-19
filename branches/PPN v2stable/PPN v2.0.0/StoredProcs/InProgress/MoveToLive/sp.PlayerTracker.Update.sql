
--select * from OrgSeasonTeamRoster where seasonteamid = 1059

/* THIS PROCEDURE IS USED FOR PLAYER TRACKER (UPDATE ELIGIBLE TEAM , PLAYER POSITION AND PLAYER STATUS)
@Created By: Manoj Kumar Shrestha
Created Date: 04-Feb-2016

Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)
Exec  [dbo].[sp.PlayerTracker.Update]
	@SeasonId = 52 
	,@PlayerId = 1030
	--,@JerseyNumber = 7
	,@EligibleTeam = '<EligibleTeams> 
					<EligibleTeam> <EligibleTeamId> 6 </EligibleTeamId> </EligibleTeam>
					<EligibleTeam> <EligibleTeamId> 7 </EligibleTeamId> </EligibleTeam>
					</EligibleTeams> '
	,@PreferredPosition = '<PreferredPositions> 
					<PreferredPosition> <PositionId> 1 </PositionId> </PreferredPosition>
					<PreferredPosition> <PositionId> 2 </PositionId> </PreferredPosition>
					</PreferredPositions> '
	,@HitterType = '<HitterTypes> 
					<HitterType> <HitterTypeId> 1 </HitterTypeId> </HitterType>
					<HitterType> <HitterTypeId> 2 </HitterTypeId> </HitterType>
					</HitterTypes> '
	,@RequestingUserId = NULL
	,@MsgType = @MsgType OUTPUT
	,@MsgText = @MsgText OUTPUT
	
SELECT @MsgType, @MsgText
	

*/
/*	
@Updated By : 
Updated Date : 
Changed Remarks : 
*/
ALTER PROCEDURE [dbo].[sp.PlayerTracker.Update]
(
	@SeasonId		INT = 0
	,@PlayerId			INT =NULL
	--, JerseyNumber 	INT
	,@EligibleTeam		XMl
	,@PreferredPosition XML
	,@HitterType		XML
	,@MaxAgeGroupId 	INT = NULL
	,@RequestingUserId	INT = NULL
	,@MsgType				VARCHAR(10) =	NULL OUTPUT
	,@MsgText				VARCHAR(200) =	NULL OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @OrganizationId INT,  @SportsId INT, @UserId INT;
	
	DECLARE @CurrentDate DATETIME = GETUTCDATE();
	
	IF ISNULL(@SeasonId,0) = 0 
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Season should not be null';
		RETURN;
	END;
		
	IF ISNULL(@PlayerId,0) = 0
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Player should not be null';
		RETURN;
	END;
	
	IF EXISTS (SELECT 1 FROM [dbo].[OrgPlayer] OP WITH (NOLOCK)
				INNER JOIN
					VWOrgUserLatestStatus VUL
					ON OP.OrganizationId = VUL.OrganizationId
					AND OP.UserId = VUL.UserId
				LEFT JOIN 
					ContractStatus CS 
					ON VUL.UserStatusId = CS.StatusId 
					AND CS.DeletedDate IS NULL
				WHERE OP.PlayerId = @PlayerId AND OP.DeletedDate IS NULL 
				AND CS.LookupName = 'releasedUserstatus'
				--AND @CurDate BETWEEN VLS.EffectiveDate AND EffectiveToDate
				)
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Player is Released';
		RETURN;
	END;
	
	-- SELECTING SPORTS TYPE 	
	SELECT @OrganizationId = O.OrganizationId, @SportsId = O.DefaultSportsId
	FROM 
		[dbo].[OrgSeason] OS WITH (NOLOCK)
	INNER JOIN
		[dbo].[OrganizationInfo] O WITH (NOLOCK)
		ON OS.OrganizationId = O.OrganizationId
	WHERE
		OS.SeasonId = @SeasonId
		AND O.DeletedDate IS NULL
		AND OS.DeletedDate IS NULL;
	
	IF @SportsId IS NULL
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Please check the sport type of organization'
		RETURN
	END;
	
	IF NOT EXISTS (SELECT 1 FROM [dbo].[SeasonPlayer] WITH (NOLOCK)
					WHERE SeasonId = @SeasonId
					AND PlayerId = @PlayerId
					AND IsActive = 1
					AND DeletedDate IS NULL)
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Player not exists in Season'
		RETURN	
	END;
	
	--selecting Userid
	SELECT @UserId = UserId 
	FROM [dbo].[OrgPlayer]
	WHERE 
		PlayerId = @PlayerId
		AND DeletedDate IS NULL
		
	IF @UserId IS NULL
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Player is not valid one'
		RETURN	
	END;
		
	-- INSERTING XML DATA INTO TEMPORARY TABLE	
	-- Eligible Teams
	SELECT
		ROW_NUMBER() OVER(ORDER BY doc.col.value('EligibleTeamId[1]','int')) AS ID
		, @PlayerId AS PlayerId
		, @SeasonId As SeasonId
		,doc.col.value('EligibleTeamId[1]','int') EligibleTeamId
	INTO #TmpEligibleTeam
	FROM @EligibleTeam.nodes('/EligibleTeams/EligibleTeam') doc(col)

	-- PreferredPosition
	SELECT
		ROW_NUMBER() OVER(ORDER BY doc.col.value('PositionId[1]','int')) AS ID
		, @PlayerId AS PlayerId
		, @OrganizationId AS OrganizationId
		,doc.col.value('PositionId[1]','int') PositionId
	INTO #TmpPreferredPosition
	FROM @PreferredPosition.nodes('/PreferredPositions/PreferredPosition') doc(col)

	-- Preferred Hitter Type
	SELECT
		ROW_NUMBER() OVER(ORDER BY doc.col.value('HitterTypeId[1]','int')) AS ID
		, @PlayerId AS PlayerId
		, @OrganizationId AS OrganizationId
		,doc.col.value('HitterTypeId[1]','int') HitterTypeId
	INTO #TmpHitterType
	FROM @HitterType.nodes('/HitterTypes/HitterType') doc(col)
	
	
	BEGIN TRANSACTION PLAYER
	
		--================ FOR ELIGIBLE TEAM ----==========================
		BEGIN TRY
			UPDATE
				PET
			SET 
				PET.DeletedDate = @CurrentDate
				,PET.DeletedBy = @RequestingUserId
			FROM 
				[dbo].[PlayerSeasonalEligibleTeam] PET
			LEFT JOIN 
				#TmpEligibleTeam T
				ON PET.EligibleSeasonTeamId = T.EligibleTeamId
				AND PET.PlayerId = T.PlayerId
				AND PET.SeasonId = T.SeasonId
			WHERE
				PET.PlayerId = @PlayerId
				AND PET.SeasonId = @SeasonId
				AND PET.DeletedDate IS NULL
				AND T.EligibleTeamId IS NULL;
		END TRY
		
		BEGIN CATCH
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Error in updating Eligible Team'
			ROLLBACK TRANSACTION PLAYER
			RETURN
		END CATCH 
		
	

		-- UPDATING JerseyNumber 
		/*BEGIN TRY		
			UPDATE 
				OSTR
			SET
				OSTR.JerseyNumber = @JerseyNumber
			FROM 
				[dbo].[OrgSeasonTeamRoster] OSTR WITH (NOLOCK)
			INNER JOIN
				[dbo].[OrgSeasonTeam] OST WITH (NOLOCK)
				ON OSTR.SeasonTeamId = OST.SeasonTeamId
			WHERE
				OST.SeasonId = @SeasonId
				AND OSTR.PlayerId = @PlayerId
				AND OST.DeletedDate IS NULL
				AND OSTR.DeletedDate IS NULL;
		END TRY
			
		BEGIN CATCH
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Error in updating jersey number'
			ROLLBACK TRANSACTION PLAYER
			RETURN
		END CATCH*/
		--================ INSERT ELIGIBLE TEAM =====================
		BEGIN TRY
			
			INSERT INTO [dbo].[PlayerSeasonalEligibleTeam]
			(PlayerId, SeasonId, EligibleSeasonTeamId, CreatedBy, CreatedDate)			
			SELECT @PlayerId, @SeasonId, EligibleTeamId, @RequestingUserId, @CurrentDate
			FROM
				#TmpEligibleTeam
				WHERE EligibleTeamId NOT IN ( SELECT EligibleSeasonTeamId FROM [dbo].[PlayerSeasonalEligibleTeam] WITH (NOLOCK)
											WHERE SeasonId = @SeasonId
											AND PlayerId = @PlayerId
											AND DeletedDate IS NULL);
		END TRY
		
		BEGIN CATCH
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Error in player seasonal eligible team'
			SELECT 
				ERROR_NUMBER() AS ErrorNumber
				,ERROR_MESSAGE() AS ErrorMessage;
			ROLLBACK TRANSACTION PLAYER
			RETURN
		END CATCH
		
		--=================== FOR PREFERRED POSITION ====================
		BEGIN TRY			
			UPDATE
				OPP
			SET 
				OPP.DeletedDate = @CurrentDate
				,OPP.DeletedBy = @RequestingUserId
			FROM 
				[dbo].[OrgPlayerPosition] OPP
			LEFT JOIN 
				#TmpPreferredPosition T
				ON OPP.PlayerId = T.PlayerId
				AND OPP.PositionId = T.PositionId
			WHERE
				OPP.PlayerId = @PlayerId
				AND OPP.DeletedDate IS NULL
				AND T.PositionId IS NULL;
		END TRY
		
		BEGIN CATCH
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Error in Updating organization player position'
			ROLLBACK TRANSACTION PLAYER
			RETURN
		END CATCH
			
		--====================== INSERT PREFERRED POSITION ========================
		BEGIN TRY			
			INSERT INTO [dbo].[OrgPlayerPosition]
			(OrganizationId,PlayerId, PositionId, IsActive, CreatedBy, CreatedDate)			
			SELECT @OrganizationId, @PlayerId, PositionId, 1, @RequestingUserId, @CurrentDate
			FROM
				#TmpPreferredPosition
				WHERE PositionId NOT IN ( SELECT PositionId FROM [dbo].[OrgPlayerPosition] WITH (NOLOCK)
											WHERE 
												PlayerId = @PlayerId
												AND DeletedDate IS NULL);	
		END TRY
		
		BEGIN CATCH
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Error in Inserting organization player position'
			ROLLBACK TRANSACTION PLAYER
			RETURN
		END CATCH

		--================ FOR HITTER TYPE ========================
		BEGIN TRY
			UPDATE
				OPH
			SET 
				OPH.DeletedDate = @CurrentDate
				,OPH.DeletedBy = @RequestingUserId
			FROM 
				[dbo].[OrgPlayerHitter] OPH
			LEFT JOIN 
				#TmpHitterType T
				ON OPH.PlayerId = T.PlayerId
				AND OPH.HitterTypeId = T.HitterTypeId
			WHERE
				OPH.PlayerId = @PlayerId
				AND OPH.DeletedDate IS NULL;
		END TRY
		
		BEGIN CATCH
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Error in Updating organization player HitterType'
			ROLLBACK TRANSACTION PLAYER
			RETURN
		END CATCH
		
		--========================= INSERT HITTER TYPE =============================
		BEGIN TRY
			INSERT INTO [dbo].[OrgPlayerHitter]
			(OrganizationId, PlayerId, HitterTypeId, IsActive, CreatedBy, CreatedDate)
			
			SELECT @OrganizationId,@PlayerId,HitterTypeid, 1, @RequestingUserId, @CurrentDate
			FROM
				#TmpHitterType
				WHERE HitterTypeid NOT IN ( SELECT HitterTypeid FROM [dbo].[OrgPlayerHitter] WITH (NOLOCK)
											WHERE 
												PlayerId = @PlayerId
												AND DeletedDate IS NULL);	
		END TRY
		
		BEGIN CATCH
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Error in Inserting organization player HitterType'
			ROLLBACK TRANSACTION PLAYER
			RETURN
		END CATCH
		
		
		-- updating player max age eligibility for season
		IF NOT EXISTS (SELECT 1 FROM [dbo].[SeasonPlayer] WITH (NOLOCK)
					WHERE 
						SeasonId = @SeasonId
						AND PlayerId = @PlayerId
						AND MaxAgeGroupId = @MaxAgeGroupId)
		BEGIN
			BEGIN TRY
				UPDATE [dbo].[SeasonPlayer]
				SET 
					MaxAgeGroupId = @MaxAgeGroupId
				WHERE
					SeasonId = @SeasonId
					AND PlayerId = @PlayerId;
			END TRY
			BEGIN CATCH
				SET @MsgType = 'ERROR'
				SET @MsgText = 'Error in updating max age group of season player'
				ROLLBACK TRANSACTION PLAYER
				RETURN
			END CATCH
		END;
			
		
		
		SET @MsgType = 'OK'
		SET @MsgText = 'Data Updated Successfully'
		COMMIT TRANSACTION PLAYER
		
	DROP TABLE #TmpHitterType
	DROP TABLE #TmpPreferredPosition
	DROP TABLE #TmpEligibleTeam
END;
-- END OF PROCEDURE



