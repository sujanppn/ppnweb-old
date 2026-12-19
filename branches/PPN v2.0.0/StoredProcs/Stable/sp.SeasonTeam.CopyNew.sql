
--select * from OrgSeasonTeam

--SELECT * FROM [dbo].[OrgSeasonTeam]
-- WHERE SeasonId = 2039 
-- AND SeasonYear = 2015 
-- AND OrganizationId = @Row_OrganizationId AND DeletedDate IS NULL

/*
Created By: Prashant
Created On: 3/23/2015
Desc: Copy Previous season team 

TEST:
DECLARE @MsgType VARCHAR(10) = '', @MsgText VARCHAR(100) = '', @ReturnList VARCHAR(1000) = ''

EXEC [dbo].[sp.SeasonTeam.CopyNew]
@SeasonTeamXML = '<SeasonTeams><SeasonTeam>21</SeasonTeam><SeasonTeam>10</SeasonTeam><SeasonTeam>20</SeasonTeam></SeasonTeams>'
,@SeasonId = 52
,@UserId  = 3
,@MsgType = @MsgType OUTPUT
,@MsgText = @MsgText OUTPUT
,@SeasonTeamList = @ReturnList OUTPUT

SELECT @MsgType, @MsgText, @ReturnList

*/

ALTER PROCEDURE [dbo].[sp.SeasonTeam.CopyNew]
(
		@SeasonTeamXML XML = ''
		,@UserId INT
		,@SeasonId INT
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
		AND OST.Rosterstatus ='A'

	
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
	DECLARE @Row_ReturnPrimary VARCHAR(10) = ''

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
		FROM #TMPSeasonTeamList T
		INNER JOIN 
			[dbo].[OrgSeasonTeam] OST WITH(NOLOCK) ON OST.SeasonTeamId = T.SeasonTeamId
		WHERE T.ID > @Row_Id
		ORDER BY T.ID

				
		IF EXISTS (SELECT 1 FROM [dbo].[OrgSeasonTeam] WHERE SeasonId = @SeasonId AND  OrganizationId = @Row_OrganizationId AND DeletedDate IS NULL)
			/*BEGIN
				--select 'select * 
				--from [dbo].[OrgSeasonTeam] 
				--WHERE SeasonId = '+CAST(@SeasonId AS VARCHAR(10))+' 
				--AND SeasonYear = '+CAST(@SeasonYear AS VARCHAR(10))+' 
				--AND OrganizationId = '+CAST(@Row_OrganizationId AS VARCHAR(10))+' 
				--AND DeletedDate IS NULL'
				CONTINUE;
			END*/

	SELECT 'abc'
		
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
			,@IsActive = @Row_IsActive
			,@CreatedBy = @UserId
			,@CreatedDate = @CurrentDate
			,@ReturnPrimaryList = @Row_ReturnPrimary OUTPUT
			,@MsgType = @MsgType OUTPUT
			,@MsgText = @MsgText OUTPUT

			
			IF (ISNULL(@MsgType,'') <> 'ERROR')
				BEGIN
					SET @SeasonTeamList += @Row_ReturnPrimary + ','  
				END
	END

	IF (ISNULL(@MsgType,'') <> 'ERROR')
		BEGIN
			SET @MsgType = 'OK'
			SET @MsgText = 'Record Copied Successfully.'
		END


END



