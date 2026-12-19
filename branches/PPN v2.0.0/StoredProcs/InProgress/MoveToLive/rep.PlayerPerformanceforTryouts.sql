
-- =============================================
-- Author:		RAJ SILWAL
-- Create date: 8/12/2016
-- Description:	PROCEDURE FOR THE DETAIL OF PERFORMANCE IN PARTICULAR EVENT
/*
Exec [dbo].[rep.PlayerPerformanceforTryouts]
     @EventMetaId = 404339
	,@UserId= 1185
	,@RequestingUserId=1517

*/
/*
Updated By: Manoj Kumar Shrestha	
Change Log Date: 27-Sep-2018
Desc: If signup is not required in Evnet then show all the player whose has measurement

Updated By: Manoj Kumar Shrestha	
Change Log Date: 7-Dec-2018
Desc: PositionId and Position Name is selected for each user
*/
-- =============================================
ALTER PROCEDURE [dbo].[rep.PlayerPerformanceforTryouts]
	-- Add the parameters for the stored procedure here
	(
		@EventMetaId BIGINT
	   ,@UserId INT
	   ,@RequestingUserId INT=NUll
	)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

    -- Insert statements for procedure here
	
	-- get rootUrl value from table
	DECLARE @RootUrl VARCHAR(30) = (SELECT Value from ServerSetting WHERE Name = 'RootUrl');

	CREATE TABLE #tempPlayerMeasurementForActivityRank
    (
		RowNumber int identity,
        UserId INT ,
        PBActivityId INT ,
        ActivityName VARCHAR(100) ,
        PlayerName VARCHAR(100) ,
        MeasuredValue NVARCHAR(40) ,
        MeasuredValue2 NVARCHAR(40) ,
        MeasuredValue3 NVARCHAR(40) ,
        EvaluationPoint DECIMAL(9,2),
		ActivityRank Int,
		ActivityRank2 Int,
		ActivityRank3 Int,
		DefaultRankingMeasurement VARCHAR(10)

    );

	CREATE TABLE #tempPlayerMeasurement
    (
		
        UserId INT ,
		PlayerName VARCHAR(100) ,
        PBActivityId INT ,
        ActivityName VARCHAR(100) ,
		MeasurementType VARCHAR(50),
		MeasurementType2 VARCHAR(50),
		MeasurementType3 VARCHAR(50),
		MeasurementUnit VARCHAR(50),
		MeasurementUnit2 VARCHAR(50),
		MeasurementUnit3 VARCHAR(50),
        MeasuredValue VARCHAR(MAX) ,
        MeasuredValue2 VARCHAR(MAX) ,
        MeasuredValue3 VARCHAR(MAX) ,
        EvaluationPoint VARCHAR(MAX)
		,GroupDisplayOrder	INT
		,SectionDisplayOrder INT
		,ActivityDisplayOrder INT
		,UnitDataType1 VARCHAR(10)
		, UnitDataType2 VARCHAR(10)
		, UnitDataType3 VARCHAR(10)

    );
	
	CREATE TABLE #tempPlayerDefaultMeasurement
            (
			 UserId INT ,
              PBActivityId INT ,
              ActivityName VARCHAR(100) ,
              PlayerName VARCHAR(100) ,
              MeasuredValue NVARCHAR(40) ,
              EvaluationPoint DECIMAL(9,2),
			  ColorCode		VARCHAR(12),
			  ActivityRank Int	
			,UnitDataType VARCHAR(20)			  
            );


	CREATE TABLE #TempFinalOutput
	(
		UserId INT
		,PlayerName VARCHAR(200)
		,UserEmail VARCHAR(300)
		,ProfileImage VARCHAR(500)
		,BirthDate Date
		,Height Int		
		,Weight decimal(9,2)
		,HeightInFeet INT
		,HeightInInch INT
		,WeightUnit 	VARCHAR(10)
		,PhoneNumber varchar(50)
		,GradYear smallint
		,AverageScore Decimal(10,2)
		,Attendance VARCHAR(10)
		,StatusName VARCHAR(20)
		,ActivityMeasurements NVARCHAR(Max)
		,AverageRanking int
		,OrganizationName 	VARCHAR(500)
		,OrganizationId	INT
		,OrganizationLogo	VARCHAR(500)
		,PositionId			INT
		,PositionName 		VARCHAR(500)
	);

	Create Table #Tmp_ActivityList
	(
	  Id int,
	  Value Varchar(300)
	)

	Declare @OrganizationIdinput Int,@ActivityIds VARCHAR(500), @ProgramTemplateId INT;

	SELECT @ProgramTemplateId=ProgramTemplateId, @OrganizationIdinput=OwnerOrganizationId 
	FROM EventMeta 
	WHERE EventMetaId=@EventMetaId;

	Insert into #tmp_ActivityList
	EXEC [dbo].[sp.GetActivityListByPBTemplateId] @ProgramTemplateId

	SET @ActivityIds=STUFF((SELECT ','+ CAST(Id AS Varchar(10))
				FROM #Tmp_ActivityList
				FOR XML PATH('')),1,1,'')

--SELECT @ActivityIds,@OrganizationIdinput 
	--INSERT INTO #TempTryoutPlayerList

	--EXEC [dbo].[Rep.Tryout.PlayerList_V2]
	--	@EventMetaId = @EventMetaId
	--	,@ActivityIds = @ActivityIds
	--	,@RequestingUserId	= @RequestingUserId

	--===gets the record of the all player who had performed in the event and rank for each measurement

	INSERT INTO #tempPlayerMeasurementForActivityRank
	EXEC [dbo].[rep.Report.TryOutActivity_Measurement]
		@OrganizationId	= @OrganizationIdinput,
		@ActivityId = @ActivityIds,
		@EventMetaId = @EventMetaId
		
		--PRINT @OrganizationIdinput
		--PRINT @ActivityIds
		--PRINT EventMetaId
	--select * from #tempPlayerMeasurementForActivityRank 
	--===to get the overall rank of the player for that event
	/*SELECT TPMA.userid, AVG(CAST(activityrank AS DECIMAL(9,2))) as AverageRanking
	,Row_Number()OVER(ORDER BY(SELECT AVG(CAST(activityrank AS DECIMAL(9,2))) FROM #tempPlayerMeasurementForActivityRank GROUP BY UserId HAVING userid =TPMA.userid)) AS Ranking 
	INTO #tempRanking FROM #tempPlayerMeasurementForActivityRank TPMA
	WHERE 
		TPMA.UserId = @UserId
	GROUP BY UserId

	UPDATE T2 SET T2.Ranking = T1.Ranking from #tempRanking T2 join 
			(SELECT averageRanking, MIN(Ranking) AS Ranking FROM #tempRanking T
			Group By T.averageRanking
			Having Count(T.averageRanking) > 1 ) T1 on T2.averageRanking = T1.averageRanking*/
			
	---==== FOR USER AVERAGE RANKING =============== START 
	insert into #tempPlayerDefaultMeasurement
		Exec [dbo].[SP.ActivityRanking.DefaultMeasurement]
			@OrganizationId	= @OrganizationIdinput,
			@ActivityId = @ActivityIds,
			@EventMetaId = @EventMetaId
			
			
			
		;WITH CTE AS
		(
			SELECT 
				UserId
				,SUM(ActivityRank) AS TotRank
			FROM
				#tempPlayerDefaultMeasurement
			GROUP BY
				UserId
		)
		SELECT
			UserId
			,(CASE WHEN TotRank IS NOT NULL THEN RANK() OVER(ORDER BY TotRank) ELSE NULL END) AS AverageRank
		INTO 
			#tempRanking
		FROM
			CTE;

	---==== FOR USER AVERAGE RANKING =============== END =========

	--select * from #tempRanking

	--===gets the records of the player performance for each activity 
	INSERT INTO #tempPlayerMeasurement
	EXEC [dbo].[rep.PlayerPerformanceForEvent]
		@OrganizationId	= @OrganizationIdinput,
		@ActivityId = @ActivityIds,
		@EventMetaId = @EventMetaId,
		@UserId=@UserId

	--SELECT * FROM #tempPlayerMeasurement

	--===brings the record of the player who are attended in that event
	SELECT
			UI.UserId AS UserId
			,T.TryOutID AS TryOutId
			,(UI.FullName) AS PlayerName
			,UI.UserEmail As UserEmail
			,UP.UserProfileImage As ProfileImage
			,UP.BirthDate AS BirthDate
			,UP.Height As Height
			,UP.Weight As Weight
			,UP.Height / 12 AS HeightInFeet
			,UP.Height % 12 AS HeightInInch
			,(SELECT ShortName FROM dbo.MeasurementUnit WHERE MeasurementId = UP.WeightUnitId) AS WeightUnit
			,UP.PhoneNumber As PhoneNumber
			,UP.HighSchoolGraduation AS GradYear
			,(CASE WHEN T.InviteStatus = 'J' THEN 'Yes' ELSE 'No' END) AS Attendance
			,T.AverageScore AS AverageScore
			,C.StatusName AS StatusName	
			,OI.OrganizationName AS OrganizationName
			,OI.OrganizationId AS OrganizationId
			,(CASE WHEN OI.ProfilePhoto IS NOT NULL AND OI.ProfilePhoto <> '' THEN @RootURL+OI.ProfilePhoto ELSE '' END) AS OrganizationLogo
			
			,(CASE WHEN TC.OfferedPositionId IS NULL THEN 
				ISNULL(([dbo].[Fn.SeasonTeam.GetPrimaryPosition] (UI.UserId, ([dbo].[Fn.PlayerLatestTeam.Organizationwise] (UI.UserId, EM.OwnerOrganizationId)))),				
						(SELECT PositionId FROM PlayerPosition PD 
							WHERE PD.UserId = UI.UserId 
							AND PD.SportsId = OI.DefaultSportsId 
							AND PD.DisplayOrder = 1
							AND PD.DeletedDate IS NULL)) 
						ELSE TC.OfferedPositionId END) AS PositionId
				,(CASE WHEN TC.OfferedPositionId IS NULL THEN 
					ISNULL((SELECT ShortName FROM [dbo].Position WITH (NOLOCK) WHERE PositionId 
						= ([dbo].[Fn.SeasonTeam.GetPrimaryPosition] (UI.UserId, ([dbo].[Fn.PlayerLatestTeam.Organizationwise] (UI.UserId, EM.OwnerOrganizationId))))),					
						(SELECT ShortName FROM [dbo].Position P1 WITH (NOLOCK)
							INNER JOIN PlayerPosition PD 
							ON PD.PositionId = P1.PositionId 
							WHERE PD.UserId = UI.UserId 
							AND PD.SportsId = OI.DefaultSportsId
							AND PD.DisplayOrder = 1
							AND PD.DeletedDate IS NULL))
						ELSE (SELECT ShortName FROM [dbo].Position WITH (NOLOCK) 
						WHERE PositionId = TC.OfferedPositionId) END) AS PositionName
		INTO #Tmp_TryoutPlayers
		FROM 
			[dbo].[EventMeta] EM WITH (NOLOCK)
		INNER JOIN
			[dbo].[ProgramType] PT WITH (NOLOCK)
			ON EM.ProgramTypeCode = PT.ProgramTypeCode
		INNER JOIN
			dbo.OrganizationInfo OI 
			ON OI.OrganizationId = EM.OwnerOrganizationId
		INNER JOIN
			[dbo].[Tryouts] T WITH (NOLOCK)
			ON EM.EventMetaId = T.EventMetaId
		INNER JOIN
			[dbo].[VW_UserProfile] UI WITH (NOLOCK)
			ON T.UserId = UI.UserId
		INNER JOIN
			[dbo].[UserProfile] UP WITH (NOLOCK)
			ON T.UserId = UP.UserId
		LEFT JOIN
			[dbo].[TryoutContract] TC WITH (NOLOCK)
			ON T.TryoutId = TC.TryoutId
			AND TC.DeletedDate IS NULL
		LEFT JOIN
			[dbo].[ContractStatus] C WITH (NOLOCK)
			ON TC.ContractStatusId = C.StatusId
			AND C.DeletedDate IS NULL
		WHERE
			EM.EventMetaId = @EventMetaId
			AND UI.UserId = @UserId
			AND PT.IsEvaluationRequired = 1
			--AND (EM.ProgramTypeCode = 'TRYOUT' OR EM.ProgramTypeCode = 'EVALUATION')
			AND T.InviteStatus = (CASE WHEN EM.IsSignUpRequired = 1 THEN 'J' ELSE T.InviteStatus END)
			AND EM.DeletedDate IS NULL
			AND T.DeletedDate IS NULL


	IF EXISTS(SELECT 1 FROM #tempPlayerMeasurement)
	BEGIN

	--print 'hello'
	--=== to get the table with ranks for each measurement
	    SELECT TPM.UserId,TPM.PlayerName,TPM.PBActivityId, TPM.ActivityName,TPM.MeasurementType,
		        TPM.MeasurementType2,TPM.MeasurementType3,TPM.MeasurementUnit,TPM.MeasurementUnit2,TPM.MeasurementUnit3
			   ,TPM.MeasuredValue,TPM.MeasuredValue2,TPM.MeasuredValue3,TPM.EvaluationPoint
			   ,TPA.ActivityRank,TPA.ActivityRank2,TPA.ActivityRank3, TPA.DefaultRankingMeasurement
			   ,TPM.GroupDisplayOrder,TPM.SectionDisplayOrder,TPM.ActivityDisplayOrder, TPM.UnitDataType1
			   , TPM.UnitDataType2, TPM.UnitDataType3
		INTO #tempPlayerMeasurement2
		FROM #tempPlayerMeasurement TPM
		LEFT JOIN 
		#tempPlayerMeasurementForActivityRank TPA
		ON TPM.UserId=TPA.UserId
		AND TPM.PBACTIVITYID=TPA.PBACTIVITYID
		

		--select * from #tempPlayerMeasurement2
		
		select DISTINCT UserId,PlayerName INTO #TmpPlayer from #tempPlayerMeasurement2

		SELECT   TPM2.UserId,TPM2.PlayerName,
		'[' + ISNULL(SUBSTRING(
			(SELECT ',' 
						+ '{"ActivityId":' +  CAST( tPM.PBActivityId AS VARCHAR(10)) +',' 
						+ '"ActivityName":' + '"' + ISNULL(tPM.ActivityName,'') +  '",'
						+ '"MeasurementType":' + '"' + ISNULL(tPM.MeasurementType,'') +  '",'
						+ '"MeasurementType2":' + '"' + ISNULL(tPM.MeasurementType2,'') +  '",'
						+ '"MeasurementType3":' + '"' + ISNULL(tPM.MeasurementType3,'') +  '",'
						+ '"MeasurementUnit":' + '"' + ISNULL(tPM.MeasurementUnit,'') +  '",'
						+ '"MeasurementUnit2":' + '"' + ISNULL(tPM.MeasurementUnit2,'') +  '",'
						+ '"MeasurementUnit3":' + '"' + ISNULL(tPM.MeasurementUnit3,'') +  '",'
						+ '"MeasuredValueList":' + '{' 
						   +'"MeasuredValue":' + ISNULL(tPM.MeasuredValue,'') +','
						   +'"MeasuredValue2":' + ISNULL(tPM.MeasuredValue2,'')  +','
						   +'"MeasuredValue3":' + ISNULL(tPM.MeasuredValue3,'')  +','
						   +'"UnitDataType1":"' + ISNULL(Tpm.UnitDataType1,'N2') + '",'
						   +'"UnitDataType2":"' + ISNULL(Tpm.UnitDataType2,'N2') + '",'
						   +'"UnitDataType3":"' + ISNULL(Tpm.UnitDataType3,'N2')+ '",'
						   +'"EvaluationPoint":' + CASE WHEN TPM.EvaluationPoint IS NULL THEN '""' ELSE CAST(tPM.EvaluationPoint AS VARCHAR(MAX)) END +','
						   +'"ActivityRank":"' + ISNULL(CAST(tPM.ActivityRank AS VARCHAR(300)),'N/A') +'",'
						   +'"ActivityRank2":"' +ISNULL( CAST(tPM.ActivityRank2 AS VARCHAR(300)),'N/A') +'",'
						   +'"DefaultRankingMeasurement":' + ISNull(tPM.DefaultRankingMeasurement,'1') +','
						   +'"ActivityRank3":"' + ISNULL(CAST(tPM.ActivityRank3 AS VARCHAR(300)),'N/A') 
						+ '"}}'
			FROM #tempPlayerMeasurement2 tPM WITH(NOLOCK)
			 where tPM.userId= TPM2.UserId
			 ORDER BY TPM.GroupDisplayOrder,TPM.SectionDisplayOrder,TPM.ActivityDisplayOrder
			FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),2,200000),'') +']' as ActivityMeasurements 
		INTO #TEMP
		FROM #TmpPlayer TPM2


		--select * from #temp

		INSERT INTO #TEMPFINALOUTPUT
		SELECT TTP.USERID
		,TTP.PLAYERNAME
		,TTP.UserEmail 
		,TTP.ProfileImage
		,TTP.BirthDate 
		,TTP.Height 
		,TTP.Weight 
		,TTP.HeightInFeet
		,TTP.HeightInInch
		,TTP.WeightUnit
		,TTP.PhoneNumber 
		,TTP.GradYear 
		,TTP.AverageScore 
		,TTP.Attendance 
		,TTP.StatusName 
		,T.ActivityMeasurements 
		,TR.AverageRank
		,TTP.OrganizationName
		,TTP.OrganizationId
		,TTP.OrganizationLogo
		,TTP.PositionId
		,TTP.PositionName
		FROM #TEMP T 
		INNER JOIN #Tmp_TryoutPlayers TTP
		ON T.USERID=TTP.USERID
		INNER JOIN #tempRanking TR
		ON T.USERID=TR.USERID

		DROP TABLE #tempPlayerMeasurement2
		DROP TABLE #TEMP
		DROP TABLE #TmpPlayer;
	END
	
	ELSE
	BEGIN

	INSERT INTO #TEMPFINALOUTPUT
		SELECT USERID
		,PLAYERNAME
		,UserEmail 
		,ProfileImage
		,BirthDate 
		,Height 
		,Weight 
		,HeightInFeet
		,HeightInInch
		,WeightUnit
		,PhoneNumber 
		,GradYear 
		,AverageScore 
		,Attendance 
		,StatusName 
		,'[]' 
		,null 
		,OrganizationName
		,OrganizationId
		,OrganizationLogo
		,PositionId
		,PositionName
		FROM  #Tmp_TryoutPlayers
		
		WHERE 
		USERID=@USERID
	END

	SELECT * FROM #TEMPFINALOUTPUT ORDER BY PlayerName;

	DROP TABLE #TEMPFINALOUTPUT
	DROP TABLE #tempPlayerMeasurementForActivityRank
	DROP TABLE #tempPlayerMeasurement
	DROP TABLE #Tmp_TryoutPlayers
	
END
