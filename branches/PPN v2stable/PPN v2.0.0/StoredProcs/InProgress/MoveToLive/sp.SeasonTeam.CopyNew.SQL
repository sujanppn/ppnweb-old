
--select * from OrgSeasonTeam

--SELECT * FROM [dbo].[OrgSeasonTeam]
-- WHERE SeasonId = 2039 
-- AND SeasonYear = 2015 
-- AND OrganizationId = @Row_OrganizationId AND DeletedDate IS NULL

/*
Created By: Prashant
Created On: 3/23/2015
Desc: Copy Previous season team 

DECLARE @MsgType VARCHAR(10) = '', @MsgText VARCHAR(100) = '', @ReturnList VARCHAR(1000) = ''

EXEC [dbo].[sp.SeasonTeam.CopyNew]
@SeasonTeamXML = '<SeasonTeams><SeasonTeam>21</SeasonTeam><SeasonTeam>10</SeasonTeam><SeasonTeam>20</SeasonTeam></SeasonTeams>'  -- Old seasonTeams
,@SeasonId = 52   -- New Season
,@UserId  = 3
,@CopyTeamMembers = 1
,@MsgType = @MsgType OUTPUT
,@MsgText = @MsgText OUTPUT
,@SeasonTeamList = @ReturnList OUTPUT

SELECT @MsgType, @MsgText, @ReturnList

*/
/*
Updated By: 
Updated On: 06-Nov-2017
Desc: Approved taam filter removed
*/
ALTER PROCEDURE [dbo].[sp.SeasonTeam.CopyNew]
(
		@SeasonTeamXML XML = ''
		,@UserId INT
		,@SeasonId INT
		,@CopyTeamMembers	BIT = 0
	--	,@SeasonYear INT
		,@MsgType VARCHAR(10) = NULL OUTPUT
		,@MsgText VARCHAR(100) = NULL OUTPUT
		,@SeasonTeamList VARCHAR(1000) = NULL OUTPUT
)
AS
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @CurrentDate DATETIME = GETUTCDATE()
	
	SET @MsgType = 'OK'
	SET @MsgText = 'OK'
	SET @SeasonTeamList = ''

	IF NOT EXISTS (SELECT 1 FROM [dbo].[OrgSeason] WHERE SeasonId = @SeasonId AND DeletedDate IS NULL)
		BEGIN
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Season does not exists.'
			SET @SeasonTeamList = ''

			RETURN;
		END
	
	--Initialize XML Pointer
	DECLARE @XmlPtr AS INT

	--EXECUTE sp_xml_preparedocument @XmlPtr OUTPUT, @SeasonTeamXML

	CREATE TABLE #TMPSeasonTeamList(ID INT IDENTITY(1,1), SeasonTeamId INT)
	INSERT INTO #TMPSeasonTeamList(SeasonTeamId)
		SELECT
		dbo.col.value('.','INT')SeasonTeamId
		FROM @SeasonTeamXML.nodes('/SeasonTeams/SeasonTeam') dbo(col)
		INNER JOIN 
		[dbo].[OrgSeasonTeam] OST WITH(NOLOCK) ON (OST.SeasonTeamId= dbo.col.value('.','INT') )
	WHERE 
		OST.DeletedDate IS NULL
		--AND OST.Rosterstatus ='A'

	select * from #TMPSeasonTeamList

	
	-- Insert Valid Season Team To List
	/*INSERT INTO #TMPSeasonTeamList(SeasonTeamId)
	SELECT 
		
		X.SeasonTeamId
		  FROM
	OPENXML (@XmlPtr, '/SeasonTeams/SeasonTeam', 2) WITH
	(
		SeasonTeamId INT '.'
	) X
	INNER JOIN 
		[dbo].[OrgSeasonTeam] OST WITH(NOLOCK) ON (OST.SeasonTeamId= X.SeasonTeamId)
	WHERE 
		OST.DeletedDate IS NULL
	EXECUTE sp_xml_removedocument @XmlPtr*/



	--SELECT * FROM #TMPSeasonTeamList
	
	-- Declare Variables 
	DECLARE @Row_Id INT = 0
	DECLARE @Row_SeasonTeamId INT = 0
	DECLARE @Row_SeasonTeamName VARCHAR(100) = ''
	--DECLARE @Row_TeamName VARCHAR(60) = ''
	--DECLARE @Row_TeamMail VARCHAR(100) = ''
	--DECLARE @Row_TeamPhone VARCHAR(20) = ''

	DECLARE @Row_OrganizationId INT = 0
	DECLARE @Row_SportsId INT = 0
	DECLARE @Row_PlayingCategoryId INT = 0
	DECLARE @Row_TeamTypeId INT = 0
	DECLARE @Row_DivisionId INT  = 0
	DECLARE @Row_GoverningId INT = 0
	DECLARE @Row_Gender VARCHAR(1)
	DECLARE @Row_CoachId INT = 0

	DECLARE @Row_TeamColor VARCHAR(10) = ''
	DECLARE @Row_AllowCreateRoster BIT = 1
	DECLARE @Row_RosterPhoto VARCHAR(300) = ''
	DECLARE @Row_IsActive BIT = 1
	DECLARE @Row_ReturnPrimary VARCHAR(10) = '', @Row_AllowToUseStat BIT,@Row_CutoffMonth INT, @Row_CutoffDay INT; 

	WHILE EXISTS(SELECT 1 FROM #TMPSeasonTeamList WHERE ID > @Row_ID) AND (ISNULL(@MsgType,'') <> 'ERROR')
	BEGIN
	 
		SELECT TOP 1
			@Row_Id = T.ID
			,@Row_SeasonTeamId  = T.SeasonTeamId
			,@Row_SeasonTeamName = OST.SeasonTeamName

			,@Row_OrganizationId = OST.OrganizationId
			,@Row_SportsId  = OST.SportsId
			,@Row_PlayingCategoryId  = OST.PlayingCategoryId
			,@Row_TeamTypeId  = OST.TeamTypeId
			,@Row_DivisionId  = OST.DivisionId
			,@Row_GoverningId  = OST.GoverningId
			,@Row_Gender  = OST.Gender
			,@Row_CoachId  = OST.CoachId
			--,@Row_TeamName = OST.TeamName
			--,@Row_TeamMail = OST.TeamMail
			--,@Row_TeamPhone = OST.TeamPhone
			,@Row_TeamColor = OST.TeamColor
			,@Row_AllowCreateRoster = OST.AllowCreateRoster
			,@Row_RosterPhoto =  OST.RosterPhoto
			,@Row_IsActive = OST.IsActive
			,@Row_ReturnPrimary = ''
			,@Row_AllowToUseStat = OST.AllowToUseStat
			,@Row_CutoffMonth = OST.CutoffMonth
			,@Row_CutoffDay = OST.CutoffDay
		FROM #TMPSeasonTeamList T
		INNER JOIN 
			[dbo].[OrgSeasonTeam] OST WITH(NOLOCK) ON OST.SeasonTeamId = T.SeasonTeamId
		WHERE T.ID > @Row_Id
		ORDER BY T.ID
		
		
		--select @SeasonId, @Row_OrganizationId
				
		--IF EXISTS (SELECT 1 FROM [dbo].[OrgSeasonTeam] WHERE SeasonId = @SeasonId AND  OrganizationId = @Row_OrganizationId AND DeletedDate IS NULL)
			/*BEGIN
				--select 'select * 
				--from [dbo].[OrgSeasonTeam] 
				--WHERE SeasonId = '+CAST(@SeasonId AS VARCHAR(10))+' 
				--AND SeasonYear = '+CAST(@SeasonYear AS VARCHAR(10))+' 
				--AND OrganizationId = '+CAST(@Row_OrganizationId AS VARCHAR(10))+' 
				--AND DeletedDate IS NULL'
				CONTINUE;
			END*/
	

		
		EXEC [dbo].[sp.OrgSeasonTeam.Update]
			@ActionType = 'ADD'
			,@SeasonTeamId = 0
			,@SeasonTeamName = @Row_SeasonTeamName
			,@SeasonId = @SeasonId
			--,@TeamName = @Row_TeamName
			--,@OrgTeamId = @Row_OrgTeamId
			--,@TeamMail = @Row_TeamMail
			--,@TeamPhone = @Row_TeamPhone
			,@OrganizationId = @Row_OrganizationId
			,@SportsId = @Row_SportsId
			,@PlayingCategoryId = @Row_PlayingCategoryId
			,@TeamTypeId = @Row_TeamTypeId
			,@DivisionId = @Row_DivisionId
			,@GoverningId = @Row_GoverningId
			,@Gender = @Row_Gender
			,@CoachId = @Row_CoachId
			,@TeamColor = @Row_TeamColor
			,@AllowCreateRoster = @Row_AllowCreateRoster
			,@RosterCreateDate = @CurrentDate
			,@RosterPhoto = @Row_RosterPhoto
			,@RosterStatus = 'N'
			,@AllowToUseStat = @Row_AllowToUseStat
			,@CutoffMonth	= @Row_CutoffMonth
			,@CutoffDay	= @Row_CutoffDay
			,@IsActive = @Row_IsActive
			,@CreatedBy = @UserId
			,@CreatedDate = @CurrentDate
			,@ReturnPrimaryList = @Row_ReturnPrimary OUTPUT
			,@MsgType = @MsgType OUTPUT
			,@MsgText = @MsgText OUTPUT
	
			
			
		--====== insert player into SeasonPlayer table ==========
		/*INSERT INTO [dbo].[SeasonPlayer]
			(SeasonId, PlayerId, CreatedBy, CreatedDate, IsActive)
		SELECT @SeasonId, PlayerId, @UserId, @Currentdate, 1
		FROM 
			dbo.OrgSeasonTeamRoster
		WHERE 
			SeasonTeamId = @Row_SeasonTeamId*/
			
		/*MERGE
			dbo.SeasonPlayer SP
		USING
			dbo.OrgSeasonTeamRoster OSTR
			ON SP.PlayerId = OSTR.PlayerId
			AND SP.SeasonId = @SeasonId
			AND OSTR.SeasonTEamId = @Row_SeasonTeamId
		WHEN NOT MATCHED BY TARGET AND OSTR.SeasonTeamId = @Row_SeasonTeamId THEN
			INSERT (SeasonId, PlayerId, CreatedBy, CreatedDate, IsActive)
			VALUES (@SeasonId, OSTR.PlayerId, @UserId, @Currentdate, 1);*/
			
		-- Insert into season Player
		-- ALL Player from Old season Team  to the New Season SeasonPlayer
		-- but if Player is already exists in new season SeasonPlayer than do not insert him/her
		INSERT INTO [dbo].[SeasonPlayer]
			(SeasonId, PlayerId, CreatedBy, CreatedDate, IsActive)
		SELECT @SeasonId, OSTR.PlayerId, @UserId, @Currentdate, 1
		FROM 
			dbo.OrgSeasonTeamRoster OSTR
		INNER JOIN
			dbo.OrgSeasonTeam OST
			ON OST.SeasonTeamId = OSTR.SeasonTeamId
		LEFT JOIN
			dbo.SeasonPlayer SP
			ON SP.PlayerId = OSTR.PlayerId
			AND SP.SeasonId = @SeasonId
		WHERE 
			OSTR.SeasonTeamId = @Row_SeasonTeamId
			--AND OST.SeasonId = @SeasonId
			AND SP.SeasonPlayerId IS NULL
			
		
		
--SELECT 		@Row_ReturnPrimary 
		
		--======== Team member copy is allowed ======
		IF @CopyTeamMembers = 1 
		BEGIN
			INSERT INTO dbo.OrgSeasonTeamRoster
			(SeasonTeamId, PlayerId, JerseyNumber, PlayerStatus, AvailableNextSeason, AvailableId, UnavailableNote, IsActive , CreatedBy, CreatedDate)
			SELECT 
			CAST(@Row_ReturnPrimary AS INT), PlayerId, JerseyNumber, PlayerStatus, AvailableNextSeason, AvailableId, UnavailableNote, IsActive , @UserId, @CurrentDate
			FROM
				dbo.OrgSeasonTeamRoster 
			WHERE
				SeasonTeamId = @Row_SeasonTeamId
				AND DeletedDate IS NULL;
				
			INSERT INTO dbo.OrgSeasonTeamRosterPlayerPosition
			(TeamRosterId, PlayerId, PositionId, PositionPriority, IsActive, CreatedBy, CreatedDate)
			SELECT OST1.TeamRosterId, ORPP.PlayerId, ORPP.PositionId, ORPP.PositionPriority, ORPP.IsActive, @UserId, @CurrentDate
			FROM
				OrgSeasonTeamRosterPlayerPosition ORPP
			INNER JOIN
				OrgSeasonTeamRoster OSTR
				ON OSTR.TeamRosterId = ORPP.TeamRosterId
			LEFT JOIN
				dbo.OrgSeasonTeamRoster OST1
				ON OSTR.PlayerId = OST1.PlayerId
				AND OST1.SeasonTeamId = CAST(@Row_ReturnPrimary AS INT)
			WHERE
				OSTR.SeasonTEamId = @Row_SeasonTeamId
				AND OSTR.DeletedDate IS NULL;
				
		END;

			
			IF (ISNULL(@MsgType,'') <> 'ERROR')
				BEGIN
					SET @SeasonTeamList += ',' + @Row_ReturnPrimary 
				END
	END
	
	SET @SeasonTeamList = STUFF(@SeasonTeamList,1,1,'')
	
	IF (ISNULL(@SeasonTeamList, '') = '') SET @SeasonTeamList = '';

	IF (ISNULL(@MsgType,'') <> 'ERROR')
		BEGIN
			SET @MsgType = 'OK'
			SET @MsgText = 'Record Copied Successfully.'
		END


END



