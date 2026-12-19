/* This procedure is used to get list of Tryout Event Players
Created by:      Raj Silwal
Created Date:    04-Aug-2016
Desc:            To Get Data From [dbo].[EventMeta], [dbo].[Tryouts]
Test: 


	EXEC [dbo].[Rep.Tryout.PlayerList_V2]
	@EventMetaId = 143808
	,@ActivityIds = '151,131,121'
	,@RequestingUserId	= 335
	,@showAllPlayer = 1
	,@Field 	= ''
	,@Dir	= ''
	,@PageNumber  = 1
	,@ShowDeleted  = 0
	,@PageSize  = 20
	,@ShowAll  = 0
	
	
*/

/*
Updated By: Manoj Kumar Shrestha	
Change Log Date: 25-Jun-2018
Desc: AverageRanking is ordered using the defaultRankingMeasurement

Updated By: Manoj Kumar Shrestha	
Change Log Date: 27-Sep-2018
Desc: If signup is not required in Evnet then show all the player whose has measurement
*/


ALTER PROCEDURE [dbo].[Rep.Tryout.PlayerList_V2]
(
	@EventMetaId BIGINT
	,@RequestingUserId INT
	,@ActivityIds Varchar(500)
	,@ShowAllPlayer BIT = 1
	,@Field 	VARCHAR(40)=''
	,@Dir		VARCHAR(5) =''
	,@PageNumber INT = 1
	,@ShowDeleted SMALLINT = 0
	,@PageSize INT = 20
	,@ShowAll INT = 0
)
AS

BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @TotalRecords INT = 0;
	
	-- for Sorting purpose only
	-- creating Temp table for sorting
	CREATE TABLE #Tmp_TryoutPlayers2
	(
		RowNumber1 INT
		,TryoutId INT
		,UserId INT
		,PlayerName VARCHAR(200)
		,UserEmail VARCHAR(300)
		,BirthDate Date
		,Height Int
		,Weight decimal
		,PhoneNumber varchar(50)
		,GradYear smallint
		,AverageScore Decimal(10,2)
		,Attendance VARCHAR(10)
		,StatusName VARCHAR(20)
		,ActivityMeasurements NVARCHAR(Max)
		--,TempAverageRanking DECIMAL(9,4)
		,AverageRanking int
	);


	
	CREATE TABLE #TempFinal
	(
		
		TryoutId INT
		,UserId INT
		,PlayerName VARCHAR(200)
		,UserEmail VARCHAR(300)
		,BirthDate Date
		,Height Int
		,Weight decimal
		,PhoneNumber varchar(50)
		,GradYear smallint
		,AverageScore Decimal(10,2)
		,Attendance VARCHAR(10)
		,StatusName VARCHAR(20)
		,ActivityMeasurements NVARCHAR(Max)
		,TempAverageRanking DECIMAL(9,4)
		,AverageRanking int
	);

	--Create Table #Tmp_ActivityList
	--(
	--  Id int,
	--  Value Varchar(300)
	--)

	CREATE TABLE #tempPlayerMeasurement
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

	Declare @OrganizationIdinput Int, @CheckAttendance Int;

	--CHECK EVENT IS TRYOUT EVENT OR NOT
	IF EXISTS (SELECT 1 FROM [dbo].[EventMeta] E WITH (NOLOCK) 
					INNER JOIN
						[dbo].[ProgramType] PT WITH (NOLOCK)
						ON E.ProgramTypeCode = PT.ProgramTypeCode
					WHERE E.EventMetaId = @EventMetaId
						AND PT.IsEvaluationRequired = 1
						--AND (ProgramTypeCode = 'TRYOUT' OR ProgramTypeCode = 'EVALUATION')
						AND E.DeletedDate IS Null)
	BEGIN
	    -- to get pbtemplate and to get the activitylist
		  SELECT @CheckAttendance=CheckAttendance, @OrganizationIdinput=OwnerOrganizationId from EventMeta where EventMetaId=@EventMetaId;

		--Insert into #tmp_ActivityList
		--EXEC [dbo].[sp.GetActivityListByPBTemplateId] @programTemplateId

		--set @ActivityIds=STUFF((Select ','+ Id
		--			from #Tmp_ActivityList
		--			FOR XML PATH('')),1,1,'')
		PRINT 'MANOJ'
		insert into #tempPlayerMeasurement
		Exec [dbo].[SP.ActivityRanking.DefaultMeasurement]
			@OrganizationId	= @OrganizationIdinput,
			@ActivityId = @ActivityIds,
			@EventMetaId = @EventMetaId
			
		PRINT 'MANOJ1'
			
			--select * from #tempPlayerMeasurement
		
			
		;WITH CTE AS
		(
			SELECT 
				UserId
				,SUM(ActivityRank) AS TotRank
			FROM
				#tempPlayerMeasurement
			GROUP BY
				UserId
		)
		SELECT
			UserId
			,(CASE WHEN TotRank IS NOT NULL THEN RANK() OVER(ORDER BY TotRank) ELSE NULL END) AS AverageRank
		INTO 
			#TmpAverageRank
		FROM
			CTE;
			
		SELECT
			UI.UserId AS UserId
			,T.TryOutID AS TryOutId
			,(UI.FirstName + ' ' + UI.LastName) AS PlayerName
			,UI.UserEmail As UserEmail
			,UP.BirthDate AS BirthDate
			,UP.Height As Height
			,UP.Weight As Weight
			,UP.PhoneNumber As PhoneNumber
			,UP.HighSchoolGraduation AS GradYear
			,(CASE WHEN T.InviteStatus = 'J' THEN 'Yes' ELSE 'No' END) AS Attendance
			,T.AverageScore AS AverageScore
			,C.StatusName AS StatusName	
			,(SELECT TR.AverageRank FROM #TmpAverageRank TR WHERE TR.UserId = UI.UserId) AS AverageRank
			,'[' + ISNULL(SUBSTRING((SELECT ',' 
						+ '{"ActivityId":' +  CAST( tPM.PBActivityId AS VARCHAR(10)) +',' 
						+ '"ActivityName":' + '"' + ISNULL(tPM.ActivityName,'') +  '",'
						--+ '"DefaultRankingMeasurement":"' + ISNULL(Tpm.DefaultRankingMeasurement,'1') + '",'
						+'"MeasuredValue":"' +  ISNull(tPM.MeasuredValue,'N/A') +'",'
						+ '"UnitDataType":"' + ISNULL(Tpm.UnitDataType,'') + '",'
						+'"EvaluationPoint":"' +ISNull(CAST(tPM.EvaluationPoint AS VARCHAR(10)),'N/A')  +'",'
						+'"ColorCode":"' + ISNULL(TPM.ColorCode,'') +'",'
						+'"ActivityRank":"' + ISNull(CAST(tPM.ActivityRank AS VARCHAR(10)),'N/A')  
						+ '"}'
			FROM #tempPlayerMeasurement tPM WITH(NOLOCK)
			WHERE tPM.userId= UI.UserId
			FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),2,200000),'') +']' as ActivityMeasurements
			
		INTO #Tmp_TryoutPlayers
		FROM 
			[dbo].[EventMeta] EM WITH (NOLOCK)
		INNER JOIN
			[dbo].[ProgramType] PT WITH (NOLOCK)
			ON Em.ProgramTypeCode = PT.ProgramTypeCode
		INNER JOIN
			[dbo].[Tryouts] T WITH (NOLOCK)
			ON EM.EventMetaId = T.EventMetaId
		INNER JOIN
			[dbo].[UserInfo] UI WITH (NOLOCK)
			ON T.UserId = UI.UserId
		INNER JOIN
			[dbo].[UserProfile] UP WITH (NOLOCK)
			ON T.UserId = UP.UserId
		INNER JOIN dbo.EditionCategory EC
			ON UI.EditionCategoryId = EC.EditionCategoryId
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
			AND PT.IsEvaluationRequired = 1
			AND EC.ShortName = 'PL'
			--AND ( EM.ProgramTypeCode = 'TRYOUT' OR EM.ProgramTypeCode = 'EVALUATION')
			AND T.InviteStatus = (CASE WHEN EM.IsSignUpRequired = 1 THEN 'J' ELSE T.InviteStatus END)
			AND EM.DeletedDate IS NULL
			AND T.DeletedDate IS NULL
			AND UI.DeletedDate IS NULL
			
			/*select TP.*, '[' + ISNULL(SUBSTRING(
			(SELECT ',' 
						+ '{"ActivityId":' +  CAST( tPM.PBActivityId AS VARCHAR(10)) +',' 
						+ '"ActivityName":' + '"' + ISNULL(tPM.ActivityName,'') +  '",'
						--+ '"DefaultRankingMeasurement":"' + ISNULL(Tpm.DefaultRankingMeasurement,'1') + '",'
						+'"MeasuredValue":"' +  ISNull(tPM.MeasuredValue,'N/A') +'",'
						+ '"UnitDataType":"' + ISNULL(Tpm.UnitDataType,'') + '",'
						+'"EvaluationPoint":"' +ISNull(CAST(tPM.EvaluationPoint AS VARCHAR(10)),'N/A')  +'",'
						+'"ColorCode":"' + ISNULL(TPM.ColorCode,'') +'",'
						+'"ActivityRank":"' + ISNull(CAST(tPM.ActivityRank AS VARCHAR(10)),'N/A')  
						+ '"}'
			FROM #tempPlayerMeasurement tPM WITH(NOLOCK)
			 inner join #Tmp_TryoutPlayers ttp on tPM.UserId=ttp.UserId
			 where tPM.userId= TP.UserId
			FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),2,200000),'') +']' as ActivityMeasurements
					 
			INTO #Tmp_TryoutsFinal
			FROM #Tmp_TryoutPlayers TP
			INNER JOIN #tempPlayerMeasurement TM
				on TP.UserId = TM.UserId*/

					
			
		
	--============
			/*SELECT
			UserId, TryoutId,PlayerName,Height,Weight,UserEmail,BirthDate,PhoneNumber,GradYear, AverageScore, Attendance, 
			StatusName,ActivityMeasurements, COALESCE(TempAverageRanking,TempAverageRanking2,TempAverageRanking3 ) AS TempAverageRanking,
			ROW_NUMBER() OVER (ORDER BY COALESCE(TempAverageRanking,TempAverageRanking2,TempAverageRanking3 ) ) as AverageRanking
			into  #Tmp_TryoutPlayers3
			FROM #Tmp_TryoutsFinal */
			/*group by UserId, TryoutId,PlayerName,Height,Weight,UserEmail,BirthDate,PhoneNumber,GradYear,
			AverageScore,Attendance, StatusName,ActivityMeasurements,TempAverageRanking*/
										 
			

			/*	UPDATE T2 SET T2.AverageRanking = T1.AverageRanking from #Tmp_TryoutPlayers3 T2 join 
			(SELECT TempAverageRanking, MIN(AverageRanking) AS AverageRanking FROM #Tmp_TryoutPlayers3 T
			Group By T.TempAverageRanking
			Having Count(T.TempAverageRanking) > 1 ) T1 on T2.TempAverageRanking = T1.TempAverageRanking*/
				
		--====================================='
		
		    IF(@ShowAllPlayer=1)
			BEGIN
				INSERT INTO #TempFinal (UserId, TryoutId,PlayerName,Height,Weight,UserEmail,BirthDate,PhoneNumber, GradYear
									 , AverageScore,Attendance, StatusName, ActivityMeasurements, AverageRanking)
				SELECT TP.UserId, TP.TryoutId,TP.PlayerName,TP.Height,TP.Weight,TP.UserEmail,TP.BirthDate,TP.PhoneNumber, TP.GradYear
									 , TP.AverageScore,TP.Attendance, TP.StatusName, TP.ActivityMeasurements, TP.Averagerank
				FROM
				 #Tmp_TryoutPlayers  TP

				 --select * from #TempFinal

			END;
			ELSE
			BEGIN
				INSERT INTO #TempFinal ( UserId, TryoutId,PlayerName,Height,Weight,UserEmail,BirthDate,PhoneNumber, GradYear
									 , AverageScore,Attendance, StatusName, ActivityMeasurements, AverageRanking)
				SELECT UserId, TryoutId,PlayerName,Height,Weight,UserEmail,BirthDate,PhoneNumber, GradYear
									 , AverageScore,Attendance, StatusName, ActivityMeasurements, Averagerank from #Tmp_TryoutPlayers
				WHERE TryoutId IN (select TryoutId FROM PlayerActivityMeasurement);
			END;
			
			--====to set null ActivityMeasurements to []======

			UPDATE #TempFinal
			SET
			   ActivityMeasurements = '[]'
			   where ActivityMeasurements IS NULL

			--select * from #TempFinal
			-- ADDED FOR SORTING PURPOSE ONLY ======	
			DECLARE @SQL NVARCHAR(MAX) = N'INSERT INTO #Tmp_TryoutPlayers2 (RowNumber1, UserId, TryoutId,PlayerName,Height,Weight,UserEmail,BirthDate,PhoneNumber, GradYear
		                                , AverageScore,Attendance, StatusName, ActivityMeasurements,AverageRanking)
										SELECT 
										(ROW_NUMBER() OVER( ORDER BY '
										+ (CASE WHEN ISNULL(@Field,'') = '' THEN 'PlayerName' ELSE @Field END) + ' '+
										(CASE WHEN ISNULL(@Dir,'') = '' THEN 'ASC' ELSE @Dir END) +
										')) AS RowNumber1, UserId, TryoutId,PlayerName,Height,Weight,UserEmail,BirthDate,PhoneNumber,GradYear, AverageScore, Attendance, 
										StatusName,ActivityMeasurements,AverageRanking
										FROM #TempFinal 
										GROUP BY UserId, TryoutId,PlayerName,Height,Weight,UserEmail,BirthDate,PhoneNumber,GradYear, AverageScore, Attendance, 
										StatusName,ActivityMeasurements,AverageRanking'

		--print @sql
										
		EXECUTE sp_executeSQL      -- Dynamic T-SQL

				@SQL

		DROP TABLE #Tmp_TryoutPlayers;
		--IF @ShowAllplayer=1
		--DROP TABLE #Tmp_TryoutsFinal;
		--ELSE
		--DROP TABLE #Tmp_TryoutsFinal2;
		--DROP TABLE #Tmp_TryoutsFinal;
		--DROP TABLE #Tmp_TryoutPlayers3;
		DROP TABLE #tempPlayerMeasurement;
		DROP TABLE #tempFinal;
		
	END;

    Select * from #Tmp_TryoutPlayers2
	WHERE 
	(@ShowAll =1 OR (RowNumber1 > ((@PageNumber-1) * @PageSize)))
	AND  ((@ShowAll = 1 OR RowNumber1 <=((@PageNumber-1) * @PageSize) +@PageSize))
	order by RowNumber1
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #Tmp_TryoutPlayers2

	-- ONLY WHEN SHOW ALL IS 0
	IF @ShowAll <> 1 
	BEGIN
		SELECT
		@PageNumber AS PageNumber
		,@PageSize AS PageSize
		,@TotalRecords AS TotalRecords
		,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END;
	
	DROP TABLE #Tmp_TryoutPlayers2;

END;