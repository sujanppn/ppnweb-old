/*Hitter Handicap score list
@Created By: Manoj Kumar Shrestha
Created Date: 23-Jan-2019
Test: 


EXEC [dbo].[sp.HitterHandicap.GET]
	@EventMetaId		 = 736018
	, @UserId = 1185
	,@IncludeProfile = 0
	,@RequestingUserId = null

*/

/*
Updated By:
Change Log Date: 
Desc: 
*/
ALTER PROCEDURE [dbo].[sp.HitterHandicap.GET]
(
	@EventMetaId			BIGINT = NULL
	,@UserId				INT = NULL
	,@IncludeProfile		BIT = 0
	,@RootURL 				VARCHAR(200) = ''
	,@RequestingUserId		INT = NULL
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @LatestRetakeId INT, @LatestRetakeNo SMALLINT,@LatestRetakeDate DATE
	, @OrganizationId INT, @SportsId INT ;
	
	SELECT
		HH.HitterHandicapId
		,HH.EventMetaId
		,HH.UserId
		,HH.HitterRound
		,HH.SerialNo
		,ISNULL(HH.RetakeId,0) AS  RetakeId
		,ISNULL((SELECT RetakeNo FROM HitterHandiCapRetake HR WHERE HR.RetakeId = HH.RetakeId),0) AS RetakeNo
		,HH.Score
		
	FROM
		HitterHandicap HH
	WHERE
		EventMetaId = @EventMetaId
		AND UserId = @UserId
	ORDER BY HH.ReTakeId,HH.HitterRound, HH.SerialNo;
	
	WITH CTE AS
	(SELECT
		HH.EventMetaId
		,HH.HitterRound
		,ISNULL(HS.IsCompleted,0) AS IsCompleted
		,ISNULL(HH.RetakeId,0) AS RetakeId
		,SUM(Score) AS TotalScore
		,Max(Score) AS HighScore
		,MIN(Score) AS LowScore
	FROM
		HitterHandicap HH
	LEFT JOIN
		HitterHandicapStatus HS
		ON HH.EventMetaId = HS.EventMetaId
		AND HH.UserId = HS.UserId
		AND ISNULL(HH.RetakeId,0) = ISNULL(HS.RetakeId,0)
	WHERE
		HH.EventMetaId = @EventMetaId
		AND HH.UserId = @UserId
	GROUP BY 
		HH.EventMetaId,HH.UserId,HH.HitterRound,ISNULL(HH.RetakeId,0),HS.IsCompleted)
	SELECT
		HitterRound
		,CAST(IsCompleted AS BIT) AS IsCompleted
		,RetakeId
		,ISNULL((SELECT RetakeNo FROM HitterHandiCapRetake HR WHERE HR.RetakeId = CTE.RetakeId),0) AS RetakeNo
		,TotalScore
		,HighScore
		,LowScore
		,(HighScore-LowScore) AS HitterHandicap
		,(TotalScore - LAG(TotalScore) OVER (PARTITION BY HitterRound ORDER BY RetakeId)) AS Improvement
		
	--INTO #Tbl_HH
	FROM
		CTE;
		
	SELECT @LatestRetakeId = MAX(RetakeId)  , @LatestRetakeNo = MAX(RetakeNo), @LatestRetakeDate = Max(RetakeDate) 
	FROM 
		HitterHandiCapRetake HR 
	WHERE 
		HR.EventMetaId = @EventMetaId
		
	
	
		
	SELECT @LatestRetakeId  AS LatestRetakeId, ISNULL(@LatestRetakeNo,0) AS LatestRetakeNo, @LatestRetakeDate AS LatestRetakeDate
		
	/*SELECT
		HitterRound
		,RetakeId
		,TotalScore
		,HighScore
		,LowScore
		,HitterHandicap
		,(TotalScore - LAG(TotalScore) OVER (PARTITION BY HitterRound ORDER BY RetakeId)) AS Improvement
	FROM #Tbl_HH*/
	
	IF @IncludeProfile = 1 
	BEGIN
		SELECT @OrganizationId = EM.OwnerOrganizationId , @SportsId = OI.DefaultSportsId
		FROM
			EventMeta EM
		INNER JOIN
			OrganizationInfo OI
			ON EM.OwnerOrganizationId = OI.OrganizationId
		WHERE 
			EM.EventMetaId = @EventMetaId;
			
		SET @RootURL = (SELECT Value from ServerSetting WHERE Name = 'RootUrl');
		
		SELECT
			UI.FullName AS PlayerName
			,UI.UserId AS UserId
			,UI.BirthDate AS DateOfBirth
			,[dbo].[Fn.UserAge] (UI.UserId,@SportsId) AS Age
			,UP.HighSchoolGraduation  AS GraduationYear
			,UI.UserEmail AS UserEmail
			,UP.Weight AS UserWeight
			,M.UnitName AS WeightUnitName
			,UP.Height / 12 AS HeightFeet
			,UP.Height % 12 AS HeightInch
			,UP.PhoneNumber AS PhoneNumber
			,(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage
			,ISNULL(UP.UpdatedDate,UP.CreatedDate) AS ProfileUpdateOnUtc
			,(SELECT OrganizationName FROM OrganizationInfo WHERE OrganizationId = @OrganizationId) AS OrganizationName
			,(SELECT (CASE WHEN OI.ProfilePhoto IS NOT NULL AND OI.ProfilePhoto <> '' THEN @RootURL+OI.ProfilePhoto ELSE '' END) 
				FROM  OrganizationInfo OI WHERE OrganizationId = @OrganizationId) AS OrganizationLogo
			,(SELECT EventTitle FROM EventMeta WHERE EventMetaId = @EventMetaId) AS EventTitle
			,(SELECT [TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (EventTimeZone,StartDate)
				FROM EventMeta WHERE EventMetaId = @EventMetaId) AS EventDate
		FROM
			[dbo].[VW_UserProfile] UI
		LEFT JOIN
			UserProfile UP
			ON UI.UserId = UP.UserId
		LEFT JOIN
			[dbo].[MeasurementUnit] M WITH (NOLOCK)
			ON UP.WeightUnitId = M.MeasurementId
		WHERE 
			UI.UserId = @UserId;
	END;
		
		
END;
	