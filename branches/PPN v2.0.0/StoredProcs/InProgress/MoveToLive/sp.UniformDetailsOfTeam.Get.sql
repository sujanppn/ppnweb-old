
/*
@Created By		: Amrit Nepal
Created Date	: 2020-06-09
Remarks			:	It is used to get Uniform details of a team. SeasonTeamId must be passed

TEST:
	EXEC [dbo].[sp.UniformDetailsOfTeam.Get]
		@SeasonTeamId = 16391

*/

ALTER PROCEDURE [dbo].[sp.UniformDetailsOfTeam.Get]
(
	@SeasonTeamId	INT	= NULL
)
AS 

BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @SportsId INT, @TotalUniformsCount INT;

	SET @SportsId = (SELECT SportsId FROM OrgSeasonTeam WHERE SeasonTeamId = @SeasonTeamId)

	SET @TotalUniformsCount = (SELECT COUNT(*) FROM Uniforms WHERE SportsId = @SportsId)

	CREATE TABLE #Tmp_Users(ID INT IDENTITY(1,1), UserId INT)
	CREATE TABLE #Tmp_UniformInfo (ID INT IDENTITY(1,1), UserUniformId INT, UserId INT, FullName VARCHAR(100), PreferredJerseyNumber VARCHAR(8), UniformName VARCHAR(100), SizeType VARCHAR(100), SizeMeasurement VARCHAR(100))

	CREATE TABLE #Tmp_FinalOutputWithJSON (ID INT IDENTITY(1,1), UserId INT, FullName VARCHAR(100), PreferredJerseyNumber VARCHAR(8), UniformInfo VARCHAR(MAX))

	INSERT INTO #Tmp_Users
	SELECT OP.UserId
	FROM OrgSeasonTeamRoster OSTR
	INNER JOIN OrgPlayer OP
	ON OP.PlayerId = OSTR.PlayerId
	WHERE OSTR.SeasonTeamId = @SeasonTeamId


	DECLARE @i INT = 0, @j INT = 0, @TmpUserId INT, @Tmp_UniqueUserId INT;
	SET @j = (SELECT COUNT(*) FROM #Tmp_Users)
	WHILE @i <= @j
	BEGIN
		
		SET @TmpUserId = (SELECT UserId FROM #Tmp_Users WHERE ID = @i)
		
		INSERT INTO #Tmp_UniformInfo
		SELECT TOP (@TotalUniformsCount) UUM.UserUniformId, UI.UserId, UI.fullName AS FullName, PD.PreferredJerseyNumber, U.UniformName, SizeType, SizeMeasurement
		FROM UserUniformMeasurement UUM
		INNER JOIN Uniforms U
		ON UUM.UniformId = U.UniformId
		INNER JOIN VW_AllUserProfile UI
		ON UI.UserId = UUM.UserId
		LEFT JOIN PlayerDraft PD
		ON PD.UserId = UI.UserId
		WHERE UUM.UserId  = @TmpUserId
		AND U.IsActive = 1
		AND PD.SportsId = @SportsId
		ORDER BY 1 DESC
		
		SET @Tmp_UniqueUserId = @TmpUserId

		INSERT INTO #Tmp_FinalOutputWithJSON (UserId, FullName, PreferredJerseyNumber)
		SELECT TOP 1 @Tmp_UniqueUserId, FullName, PreferredJerseyNumber FROM #Tmp_UniformInfo WHERE UserId = @TmpUserId
		
		SET @i = @i + 1 ;
	END

	SELECT UniformName FROM Uniforms WHERE SportsId=@SportsId ORDER BY UniformName

	SELECT COUNT(*) AS TotalUniformTypes FROM Uniforms WHERE SportsId = @SportsId

	SELECT UserId, FullName, PreferredJerseyNumber, UniformName, SizeMeasurement
	INTO #Tmp_FinalOutput
	FROM #Tmp_UniformInfo ORDER BY FullName, UniformName


	SET @i = 0; SET @j = 0;
	SET @j = (SELECT COUNT(*) FROM #Tmp_Users)
	WHILE @i <= @j
	BEGIN
		SET @TmpUserId = (SELECT UserId FROM #Tmp_Users WHERE ID = @i)

		DECLARE @LookupJSON VARCHAR(MAX);
		SET @LookupJSON = '';
		SELECT 		
					@LookupJSON  +=  ISNULL(SUBSTRING(
						(SELECT ',' 
									+ '{"UniformName":' + '"' +  CAST( PAC.UniformName AS VARCHAR(50)) + '"' +',' 
									+ '"UniformSize":' + '"' + ISNULL(PAC.SizeMeasurement,'')  + '" }'
						FROM 
							#Tmp_FinalOutput PAC WITH(NOLOCK)
							WHERE UserId = @TmpUserId
							ORDER BY UniformName
							FOR XML PATH(''), root('MyString'), type 
    					 ).value('/MyString[1]','varchar(max)'),2,200000),'');

		SET @LookupJSON += ']';

		SET @LookupJSON = '[' + @LookupJSON

		UPDATE #Tmp_FinalOutputWithJSON SET UniformInfo = @LookupJSON WHERE UserId = @TmpUserId

		SET @i = @i + 1 ;
	END

	SELECT * FROM #Tmp_FinalOutputWithJSON ORDER BY FullName

	DROP TABLE #Tmp_Users

END;
