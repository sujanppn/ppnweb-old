

/*THIS PROCEDURE IS USED TO Insert data into UserInfo, UserProfile and OrgPlayer Table
@Created By: Manoj Kumar Shrestha
Created Date: 28-Dec-2015
Test: 
EXEC [dbo].[sp.RawPlayer.Save]
	@OrganizationId = 2
	,@SeasonTeamID = 5
	,@PlayerXML = 
			'<Players>
				<Player>
					<FirstName> </FirstName>
					<LastName> </LastName>
					<PlayerEmail> </PlayerEmail>
					<Dob> </Dob>
					<Gender> </Gender>
					<PhoneNumber> </PhoneNumber>
					<JerseyNumber> </JerseyNumber>
					<ParentEmail> </ParentEmail>
					<PositionId> </PositionId>
					<HitDominantSide> </HitDominantSide>
					<ThrowDominantSide> </ThrowDominantSide>
					<PositionId> </PositionId>
				</Player>
			</Players>'
	,@RequestingUserId = 4
					

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/



ALTER PROCEDURE [dbo].[sp.RawPlayer.Save]
(
	@OrganizationId INT
	,@SeasonTeamId 	INT
	,@PlayerXML XML
	,@RequestingUserId INT
)
AS
BEGIN
	
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurrentDate DATETIME = GETUTCDATE();
	DECLARE @MaxImportNumber INT;
	
	-- selecting value from XML format
	SELECT
		ROW_NUMBER() OVER (ORDER BY T.C.value('FirstName[1]','VARCHAR(50)')) AS ID 
		,T.C.value('FirstName[1]','VARCHAR(50)') AS FirstName
		,T.C.value('LastName[1]','VARCHAR(50)') AS LastName
		,T.C.value('PlayerEmail[1]','VARCHAR(300)') AS PlayerEmail
		,T.C.value('DOB[1]','DATETIME') AS DOB
		,T.C.value('Gender[1]','VARCHAR(10)') AS Gender
		,T.C.value('PhoneNumber[1]','VARCHAR(20)') AS PhoneNumber
		,T.C.value('JerseyNumber[1]','INT') AS JerseyNumber
		,T.C.value('ParentEmail[1]','VARCHAR(300)') AS ParentEmail
		,T.C.value('PositionId[1]','INT') AS PositionId
		,T.C.value('HitDominantSide[1]','VARCHAR(6)') AS HitDominantSide
		,T.C.value('ThrowDominantSide[1]','VARCHAR(6)') AS ThrowDominantSide
	INTO #Tmp_Player
	FROM
		@PlayerXML.nodes('/Players/Player') T(C)
		
	SELECT @MaxImportNumber = Max(ImportNumber) 
	FROM 
		[dbo].[PlayerImport] WITH (NOLOCK);
	
	SET @MaxImportNumber = ISNULL(@MaxImportNumber,0);
	
	SET @MaxImportNumber = @MaxImportNumber + 1;
		
	
	
	-- inserting player info into the raw table 'PlayerImport'	
	INSERT INTO [dbo].[PlayerImport]
	(
		[SerialNumber],[ImportNumber],[ImportDate],[FirstName],[LastName],[PlayerEmail]
		,[DateOfBirth],[Gender],[PhoneNumber],[JoinDate],[JerseyNumber],[ParentEmail]
		,[OrganizationId],[SeasonTeamId],[HitDominantSide],[ThrowDominantSide]
		,[ImportedFlag],[PlayerPositionId],[PlayerPositionName]
	)
    SELECT 
		Id,@MaxImportNumber,@CurrentDate,FirstName,LastName, PlayerEmail
		,Dob, Gender, PhoneNumber, @CurrentDate, JerseyNumber, ParentEmail
		,@OrganizationId, @SeasonTeamId, HitDominantSide, ThrowDominantSide
		,0 , PositionId, Null
	FROM
		#Tmp_Player		
	

END;