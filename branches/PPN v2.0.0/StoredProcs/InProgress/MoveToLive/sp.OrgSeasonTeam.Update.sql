 
/*
Created by:      Prashant
Created Date:    2/6/2015
Desc:            Update Data to [dbo].[OrgSeasonTeam] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[sp.OrgSeasonTeam.Update]
@ActionType  = 'ADD'
,@SeasonTeamId = 115
,@SeasonYear = 2015
,@SeasonTeamName = 'ABC'
,@OrganizationId	= 0
	,@SportsId			 = 0
	,@PlayingCategoryId	 = NULL
	,@TeamTypeId		 = 1
	,@DivisionId		 = 0
	,@GoverningId		 = NULL
	,@Gender			 = 'M'
	,@CoachId			 = NULL
,@SeasonId = 2039
,@TeamColor='#000'
,@AllowCreateRoster = 1
,@RosterCreateDate = ''
,@RosterPhoto = ''
,@RosterStatus = 'N'
,@AllowToUseStat = 0
,@IsActive = 1
,@CreatedBy = 43
,@CreatedDate = NULL
,@UpdatedBy = 0
,@UpdatedDate = ''
,@DeletedBy = 0
,@DeletedDate = ''
,@ReturnPrimaryList = @ReturnPrimaryID OUTPUT
,@MsgType =	@MsgType OUTPUT
,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText, @ReturnPrimaryID 

*/

/*
Updated By: Manoj Kumar Shrestha	
Change Log Date: 22-Mar-2015
Desc: Changes according to the column added to the SeasonTeam,
Updated By: Manoj Kumar Shrestha	
Change Log Date: 23-Mar-2015
Desc:  Insert the multiple season team according to the no of replicationNo passed at the time of insert and update

Updated By: Manoj Kumar Shrestha
Change Log Date: 12-Mar-2019
Desc : CutoffMonth, CutoffDay added in table to calculate player age

Updated By: Manoj Kumar Shrestha
Change Log Date: 06-Jun-2019
Desc : CutoffMonth, CutoffDay Removed from parameter and cutoffDate added
*/

ALTER PROCEDURE [dbo].[sp.OrgSeasonTeam.Update]
(
	@ActionType VARCHAR(10)
	,@SeasonTeamId INT = 0
	--,@SeasonYear SMALLINT = NULL
	,@SeasonTeamName VARCHAR(100) = NULL
	,@OrganizationId	INT = NULL
	,@SportsId			INT = NULL
	,@PlayingCategoryId	INT = NULL
	,@TeamTypeId		INT = NULL
	,@DivisionId		INT = NULL
	,@GoverningId		INT = NULL
	,@Gender			VARCHAR(2) = NULL
	,@CoachId			INT = NULL
	,@SeasonId INT = NULL
	,@League VARCHAR(250) = null
	,@TeamColor VARCHAR(10) = NULL
	,@AllowCreateRoster BIT = 1
	,@RosterCreateDate DATE = NULL
	,@RosterPhoto VARCHAR(300) = NULL
	,@RosterStatus CHAR(1) = ''
	,@AllowToUseStat BIT =NULL --= 0
	--,@CutoffMonth	INT = NULL
	--,@CutoffDay		INT = NULL
	,@CutOffDate	DATE = NULL
	--,@DefaultFormation VARCHAR(50) = NULL
	,@IsActive BIT =NULL-- = 1
	,@CreatedBy INT = NULL
	,@CreatedDate DATETIME = NULL
	,@UpdatedBy INT = NULL
	,@UpdatedDate DATETIME = NULL
	,@DeletedBy INT = NULL
	,@DeletedDate DATETIME = NULL
	,@ReplicateNo	INT = 0
	,@SponsorListXML xml = null
	,@ReturnPrimaryList	VARCHAR(200) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(300) =	NULL OUTPUT
) AS 
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @ReplicateCnt INT = 0,@UptoAge INT;
	DECLARE @TmpSeasonTeam AS TABLE (SeasonTeamId INT);
	DECLARE @OrganizationSeasonTeamCode VARCHAR(8) = ''
	DECLARE @Sports INT;

	--SET @SportsId = 1
	
	IF ISNULL(@SeasonTeamId,0) <> 0  AND ISNULL(@OrganizationId,0) = 0
	BEGIN
		SELECT @OrganizationId = OrganizationId
		FROM
			[dbo].[OrgSeasonTeam] WITH (NOLOCK)
		WHERE
			SeasonTeamId = @SeasonTeamId
			AND DeletedDate IS NULL;
	END;

	IF ISNULL(@SportsId,0) = 0
		SELECT @Sports = DefaultSportsId FROM [dbo].[OrganizationInfo] WITH (NOLOCK)
			WHERE OrganizationId = @OrganizationId;
	ELSE
		SET @Sports = @SportsId;

	-- Check if orglicense if teamlicense and check if numberofteamlicense quota is used by total created teams of user
	DECLARE @IsTeamLicenseOrg BIT = 0,  @OrgLicenseIdOfOrg INT;
	SELECT @IsTeamLicenseOrg = IsTeamLicense, @OrgLicenseIdOfOrg = OrgLicenseId FROM OrgLicense WHERE OrganizationId = @OrganizationId

	IF (@IsTeamLicenseOrg = 1 AND @SeasonTeamId = 0)
	BEGIN
		DECLARE @CurrentNumberOfTeamsOfOrg INT = 0, @NumberOfTeamLicenseOfOrg INT = 0
		
		SET @CurrentNumberOfTeamsOfOrg  = (SELECT COUNT(*) FROM OrgSeasonTeam WHERE OrganizationId = @OrganizationId AND DeletedDate IS NULL)
		SET @NumberOfTeamLicenseOfOrg = (SELECT SUM(NumberOfTeamLicense) FROM TeamLicenseDetails WHERE OrgLicenseId = @OrgLicenseIdOfOrg)

		IF @NumberOfTeamLicenseOfOrg = @CurrentNumberOfTeamsOfOrg
		BEGIN
			SET @ReturnPrimaryList = ''
			SET @MsgType='ERROR'
			SET @MsgText='Organization already has ' + CAST(@NumberOfTeamLicenseOfOrg AS VARCHAR(10)) + ' teams from total ' + CAST(@NumberOfTeamLicenseOfOrg AS VARCHAR(10)) + ' Team License. To add more teams, please upgrade team license.'
			RETURN;
		END
	END

	IF (
		(@ActionType <> 'ADD')
		AND NOT EXISTS (SELECT 1 FROM [dbo].[OrgSeasonTeam] WITH(NOLOCK) WHERE [SeasonTeamId] = @SeasonTeamId)
	)
	BEGIN
		SET @ReturnPrimaryList = ''
		SET @MsgType='ERROR'
		SET @MsgText='Record does not exist.'
		RETURN;
	END

	IF @PlayingCategoryId <= 0
		SET @PlayingCategoryId = NULL
	IF @TeamTypeId = 0
		SET @TeamTypeId = NULL
	IF @DivisionId = 0
		SET @DivisionId = NULL
	IF @GoverningId = 0
		SET @GoverningId = NULL
		
	IF @PlayingCategoryId > 0 
		AND NOT EXISTS (SELECT 1 FROM [dbo].[PlayingCategory] WITH (NOLOCK) 
					WHERE OrganizationId = @OrganizationId 
					AND PlayingCategoryId = @PlayingCategoryId
					AND DeletedDate IS NULL)
	BEGIN
		SET @ReturnPrimaryList = '';
		SET @MsgType='ERROR'
		SET @MsgText='Playing Category not valid for organization selected'
		RETURN;	
	END;
	
								
	
	IF (@ActionType <> 'DELETE')
	BEGIN
		IF (@ActionType = 'ADD')
		BEGIN

			SET @ReplicateCnt = 0;

			
			
			WHILE @ReplicateCnt <= @ReplicateNo 
			BEGIN
				
				SET @OrganizationSeasonTeamCode  = [dbo].[FnGenerateOrgCode]('OrgSeasonTeam')

				INSERT INTO [dbo].[OrgSeasonTeam]
				(
					[SeasonTeamName]
					,[League]
					,[TeamColor]
					,[OrganizationId]
					,[SportsId]
					,[PlayingCategoryId]
					,[TeamTypeId]
					,[DivisionId]
					,[GoverningId]
					,[Gender]
					,[CoachId]
					,[SeasonId]
					,[TeamCode]
					,[AllowCreateRoster]
					,[RosterCreateDate]
					,[RosterPhoto]
					,[RosterStatus]
					,[AllowToUseStat]
					--,CutoffMonth
					--,CutoffDay
					,CutOffDate
					,[IsActive]
					,[CreatedBy]
					,[CreatedDate]
				)
				OUTPUT inserted.SeasonTeamId INTO @TmpSeasonTeam (SeasonTeamId)
				VALUES
				(
					@SeasonTeamName
					,@League
					,@TeamColor
					,@OrganizationId	
					,@Sports			
					,@PlayingCategoryId
					,@TeamTypeId		
					,@DivisionId		
					,@GoverningId		
					,@Gender			
					,@CoachId
					,@SeasonId
					,@OrganizationSeasonTeamCode
					,@AllowCreateRoster
					,@RosterCreateDate
					,@RosterPhoto
					,'N'
					,@AllowToUseStat
					--,@CutoffMonth
					--,@CutoffDay
					,@CutoffDate
					,1
					,@CreatedBy
					,@CreatedDate
					
				)
				
				SET @ReplicateCnt = @ReplicateCnt + 1;
				
			END;  -- END OF WHILE LOOP
			
			SET @ReturnPrimaryList += ',' +(SELECT TOP (1) CAST (SeasonTeamId AS VARCHAR(10)) FROM @TmpSeasonTeam ORDER BY SeasonTeamId desc);
			SET @ReturnPrimaryList = STUFF(@ReturnPrimaryList, 1, 1,'');
			SET @MsgType='OK'
			SET @MsgText='Data added successfully.'

		END

		ELSE IF (@ActionType = 'UPDATE')
		BEGIN
		
			-- check the age level
			SELECT @UptoAge = A.UptoAge
			FROM 
				[dbo].[PlayingCategory] PC WITH (NOLOCK)
			INNER JOIN
				[dbo].[AgeGroup] A WITH (NOLOCK)
				ON PC.AgeGroupId = A.GroupId
			WHERE 
				PC.PlayingCategoryId = @PlayingCategoryId;
				
			IF @UptoAge IS NULL
				SET @UptoAge = 100;
			
			IF @CutOffDate IS NULL 
			BEGIN
				IF EXISTS (SELECT 1 
							FROM 
								[dbo].[OrgPlayer] OP WITH(NOLOCK)
							INNER JOIN
								[dbo].[OrgSeasonTeamRoster] OSTR WITH (NOLOCK)
								ON OSTR.PlayerId = OP.PlayerId
							INNER JOIN
								[dbo].[OrganizationInfo] OI WITH (NOLOCK)
								ON OI.OrganizationId = OP.OrganizationId
							INNER JOIN
								[dbo].[VW_UserProfile] UI WITH(NOLOCK) 
								ON UI.UserId = OP.UserId
							INNER JOIN 
								[dbo].[UserProfile] UP WITH(NOLOCK) 
								ON UP.UserId = OP.UserId
							LEFT JOIN 
								VWTerminatedUser VTU
								ON OP.OrganizationId = VTU.OrganizationId
								AND OP.UserId = VTU.UserId
							WHERE 
								 OSTR.SeasonTeamId = @SeasonTeamId
								AND OP.DeletedDate IS NULL
								AND OSTR.DeletedDate IS NULL
								AND VTU.OrgUserStatusId IS NULL
								AND UP.DeletedDate IS NULL
								AND [dbo].[Fn.UserAge](OP.UserId, OI.DefaultSportsId) > @UptoAge)
				BEGIN
					SET @ReturnPrimaryList = '';
					SET @MsgType='ERROR'
					SET @MsgText='Roster contains player with age above playing category. Please check the player age before changing ''playing category or cut off date''.'
					RETURN;	
				END;
			END;
			ELSE
			BEGIN
				IF EXISTS (SELECT 1 
							FROM 
								[dbo].[OrgPlayer] OP WITH(NOLOCK)
							INNER JOIN
								[dbo].[OrgSeasonTeamRoster] OSTR WITH (NOLOCK)
								ON OSTR.PlayerId = OP.PlayerId
							INNER JOIN
								[dbo].[OrganizationInfo] OI WITH (NOLOCK)
								ON OI.OrganizationId = OP.OrganizationId
							INNER JOIN
								[dbo].[VW_UserProfile] UI WITH(NOLOCK) 
								ON UI.UserId = OP.UserId
							INNER JOIN 
								[dbo].[UserProfile] UP WITH(NOLOCK) 
								ON UP.UserId = OP.UserId
							LEFT JOIN 
								VWTerminatedUser VTU
								ON OP.OrganizationId = VTU.OrganizationId
								AND OP.UserId = VTU.UserId
							WHERE 
								OSTR.SeasonTeamId = @SeasonTeamId
								AND UI.BirthDate < @CutOffDate
								AND OP.DeletedDate IS NULL
								AND OSTR.DeletedDate IS NULL
								AND VTU.OrgUserStatusId IS NULL
								AND UP.DeletedDate IS NULL
								)
				BEGIN
					SET @ReturnPrimaryList = '';
					SET @MsgType='ERROR'
					SET @MsgText='Roster contains player with DOB earlier than season team cutoffdate.'
					RETURN;	
				END;
			END;
				
			UPDATE [dbo].[OrgSeasonTeam]
			SET
				[SeasonTeamName] = CASE WHEN ISNULL(@SeasonTeamName,'') = '' THEN [SeasonTeamName] ELSE @SeasonTeamName END
				,[League] =@League
				,[OrganizationId] = CASE WHEN ISNULL(@OrganizationId,'') = '' THEN [OrganizationId] ELSE @OrganizationId END	
				,[SportsId]	= CASE WHEN ISNULL(@SportsId,0) = 0 THEN [SportsId] ELSE @Sports END		
				,[PlayingCategoryId] = CASE WHEN ISNULL(@PlayingCategoryId,'') = '' THEN [PlayingCategoryId] ELSE @PlayingCategoryId END
				,[TeamTypeId] = CASE WHEN ISNULL(@TeamTypeId,'') = '' THEN [TeamTypeId] ELSE @TeamTypeId END		
				,[DivisionId] = CASE WHEN ISNULL(@DivisionId,'') = '' THEN [DivisionId] ELSE @DivisionId END	 	
				,[GoverningId] = CASE WHEN ISNULL(@GoverningId,'') = '' THEN [GoverningId] ELSE @GoverningId END		
				,[Gender] = CASE WHEN ISNULL(@Gender,'') = '' THEN [Gender] ELSE @Gender END			
				,[CoachId] = CASE WHEN ISNULL(@CoachId,'') = '' THEN [CoachId] ELSE @CoachId END
				,[SeasonId] = CASE WHEN ISNULL(@SeasonId,0) = 0 THEN [SeasonId] ELSE @SeasonId END
				,[AllowCreateRoster] = CASE WHEN ISNULL(@AllowCreateRoster,1) = 1 THEN [AllowCreateRoster] ELSE @AllowCreateRoster END
				,[RosterCreateDate] = CASE WHEN @RosterCreateDate IS NULL THEN [RosterCreateDate] ELSE @RosterCreateDate END
				,[RosterPhoto] = CASE WHEN ISNULL(@RosterPhoto,'') = '' THEN [RosterPhoto] ELSE @RosterPhoto END
				,[RosterStatus] = CASE WHEN ISNULL(@RosterStatus,'') = '' THEN [RosterStatus] ELSE @RosterStatus END
				,[TeamColor] = CASE WHEN ISNULL(@TeamColor,'') = '' THEN [TeamColor] ELSE @TeamColor END
				,[IsActive] = CASE WHEN ISNULL(@IsActive,3) = 3 THEN [IsActive] ELSE @IsActive END
				,[AllowToUseStat] = CASE WHEN ISNULL(@AllowToUseStat,3) = 3 THEN [AllowToUseStat] ELSE @AllowToUseStat END
				--,CutoffMonth = @CutoffMonth
				--,CutoffDay = @CutoffDay
				,CutOffDate = @CutOffDate
				,[UpdatedBy] = CASE WHEN ISNULL(@UpdatedBy,0) = 0 THEN [UpdatedBy] ELSE @UpdatedBy END
				,[UpdatedDate] = CASE WHEN @UpdatedDate IS NULL THEN [UpdatedDate] ELSE @UpdatedDate END
				
			WHERE SeasonTeamId = @SeasonTeamId;
			
			--========= UPDATED ON 25-MAR-2015 ======== BEGIN =======
			-- SEASON TEAM SPONSOR UPDATE
			--Initialize XML Pointer
			DECLARE @XmlPtr AS INT
			--EXECUTE sp_xml_preparedocument @XmlPtr OUTPUT, @SponsorListXML

			CREATE TABLE #TMPSponsorList(ID INT IDENTITY(1,1), SponsorId INT)
			
			-- Insert Valid Season Team To List
			INSERT INTO #TMPSponsorList(SponsorId)
			SELECT
				doc.col.value('.', 'int') SponsorId
			FROM @SponsorListXML.nodes('/Sponsors/Sponsor') doc(col)
			INNER JOIN 
				[dbo].[OrgSponsor] OS WITH(NOLOCK) ON (OS.OrgSponsorId= doc.col.value('.', 'int'))
			WHERE 
				OS.DeletedDate IS NULL
			/*SELECT 
				
				X.SponsorId
				  FROM
			OPENXML (@XmlPtr, '/Sponsors/Sponsor', 2) WITH
			(
				SponsorId INT '.'
			) X
			INNER JOIN 
				[dbo].[OrgSponsor] OS WITH(NOLOCK) ON (OS.OrgSponsorId= X.SponsorId)
			WHERE 
				OS.DeletedDate IS NULL
			EXECUTE sp_xml_removedocument @XmlPtr;*/
			
			
			
			/*WHILE EXISTS(SELECT 1 FROM #TMPSponsorList WHERE ID > @Row_Id) AND (ISNULL(@MsgType,'') <> 'ERROR')
			BEGIN
				SELECT TOP 1
					@Row_Id = Id
					, @SponsorId = SponsorId*/
					
			INSERT INTO [dbo].[SeasonTeamSponsor] 
			(SeasonTeamId, OrgSponsorId, IsActive, CreatedBy, CreatedDate)
			SELECT @SeasonTeamId, T.SponsorId, 1, @UpdatedBy, @UpdatedDate
			FROM #TMPSponsorList AS T
				WHERE T.SponsorId NOT IN (SELECT OrgSponsorId FROM [dbo].[SeasonTeamSponsor] AS ST
											WHERE  ST.SeasonTeamId = @SeasonTeamId
											AND ST.DeletedDate IS NULL);
			
			Update [dbo].[SeasonTeamSponsor]
				SET DeletedDate = GetDate()
			WHERE SeasonTeamId = @SeasonTeamId
			AND DeletedDate IS NULL
			AND OrgSponsorId NOT IN (SELECT SponsorId FROM #TMPSponsorList);

			--========= UPDATED ON 25-MAR-2015 ======== END =======
			
			SET @ReplicateCnt = 1;
			
			WHILE @ReplicateCnt <= @ReplicateNo 
			BEGIN
				
				SET @OrganizationSeasonTeamCode  = [dbo].[FnGenerateOrgCode]('OrgSeasonTeam')

				INSERT INTO [dbo].[OrgSeasonTeam]
				(
					[SeasonTeamName]
					,[TeamColor]
					,[OrganizationId]
					,[SportsId]
					,[PlayingCategoryId]
					,[TeamTypeId]
					,[DivisionId]
					,[GoverningId]
					,[Gender]
					,[CoachId]
					,[SeasonId]
					,[TeamCode]
					,[AllowCreateRoster]
					,[RosterCreateDate]
					,[RosterPhoto]
					,[RosterStatus]
					,[AllowToUseStat]
					--,CutoffMonth
					--,CutoffDay
					,CutOffDate
					,[IsActive]
					,[CreatedBy]
					,[CreatedDate]
				)
				OUTPUT inserted.SeasonTeamId INTO @TmpSeasonTeam (SeasonTeamId)
				VALUES
				(
					@SeasonTeamName
					,@TeamColor
					,@OrganizationId	
					,@SportsId			
					,@PlayingCategoryId
					,@TeamTypeId		
					,@DivisionId		
					,@GoverningId		
					,@Gender			
					,@CoachId
					,@SeasonId
					,@OrganizationSeasonTeamCode
					,@AllowCreateRoster
					,@RosterCreateDate
					,@RosterPhoto
					,'N'
					,@AllowToUseStat
					--,@CutoffMonth
					--,@CutoffDay
					,@CutOffDate
					,1
					,@UpdatedBy
					,@UpdatedDate						
				)
				
				SET @ReplicateCnt = @ReplicateCnt + 1;
				
			END;  -- END OF WHILE LOOP

			SET @ReturnPrimaryList += CONVERT(VARCHAR(200),@@IDENTITY)+',';
			SET @ReturnPrimaryList += (SELECT TOP (1) CAST (SeasonTeamId AS VARCHAR(10)) FROM @TmpSeasonTeam ORDER BY SeasonTeamId desc);
			SET @MsgType='OK'
			SET @MsgText='Data edited successfully.'
		END

		/*IF (ISNULL(@MsgType,'') <> 'ERROR')
			BEGIN
				SELECT 1
			END*/
	END
	ELSE
	BEGIN
		UPDATE [dbo].[OrgSeasonTeam]
		SET 
			[IsActive] = 0
			,[DeletedDate] = @DeletedDate
			,[DeletedBy] = @DeletedBy
		WHERE SeasonTeamId = @SeasonTeamId

		SET @ReturnPrimaryList = CONVERT(VARCHAR(200),@SeasonTeamId)
		SET @MsgType='OK'
		SET @MsgText='Data deleted successfully.'
	END

	SET @ReturnPrimaryList = ISNULL(@ReturnPrimaryList,'NULL');

	--SELECT @ReturnPrimaryList RETURNLIST
END





