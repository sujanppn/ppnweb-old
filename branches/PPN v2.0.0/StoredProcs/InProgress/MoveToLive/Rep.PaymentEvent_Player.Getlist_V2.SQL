
/* This procedure is used to get list of Tryout Events
Created by:      RAJ SILWAL
Created Date:    30-Dec-2015
Desc:            To Get Data From [dbo].[EventMeta] 
Test: 

	EXEC [dbo].[Rep.PaymentEvent_Player.Getlist]
	@SearchText= ''
	,@EventMetaId= 3871
	,@IsInterested= NULL
	,@IsSignedUp= 1
	,@IsWaitingList=NULL
	,@RequestingUserId	= 3
	,@Field 	= ''
	,@Dir	= ''
	,@PageNumber  = 1
	,@ShowDeleted  = 0
	,@PageSize  = 20
	,@ShowAll  = 1
	
	
	
*/

/*
Updated By: 
Change Log Date: 
Desc: 
*/

ALTER PROCEDURE [dbo].[Rep.PaymentEvent_Player.Getlist_V2]
(
	
	@SearchText	VARCHAR(100) = ''
	,@EventMetaId	INT
	,@IsInterested BIT
	,@IsSignedUp BIT
	,@IsWaitingList BIT
	,@RequestingUserId	INT
	,@Field 	VARCHAR(40)
	,@Dir		VARCHAR(5)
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
	SET @ShowAll = 1;
	-- for Sorting purpose only
	-- creating Temp table for sorting
	CREATE TABLE #Tmp_Players
	(
		RowNumber1 INT
		,UserId INT
		,ProfileImage VARCHAR(1000)
		,PlayerName VARCHAR(500)
		,BirthDate DATETIME
		,GradYear INT
		,TeamName VARCHAR(300)
		,CardType VARCHAR(100)
		,PaidAmount VARCHAR(15)
		,TransactionFee VARCHAR(15)
		,Confirmation VARCHAR(100)
		,Category VARCHAR(20)
		,SortPaidAmount BIT
		,RefundedAmount MONEY
	);
	
	--== CHECKING FOR ORGANIZATION ADMIN
	
	BEGIN
	
		-- SELECTING PLAYERLIST THAT ARE SIGNED UP/INTERESTED/INWAITINGLIST AND INSERTING INTO TEMPTABLE
		SELECT 
			--(ROW_NUMBER() OVER(ORDER BY EventMetaId)) AS RowNumber
			IA.UserId AS UserId
			,UP.UserProfileImage AS ProfileImage
			,UI.FirstName + ' ' + UI.LastName  AS PlayerName
			,UP.BirthDate AS BirthDate
			,UP.HighSchoolGraduation AS GradYear
			,T.CardType AS CardType
			,ISNULL(T.OrgCommission,0) AS TransactionFee
			,T.AuthorizationTransactionCode AS Confirmation
			,U.TeamName AS TeamName
			,ISNULL((SELECT SUM(NetPayAmt)  FROM [dbo].[EventPayment] EP INNER JOIN PaymentStatus PS ON EP.PaymentStatusId=PS.PaymentStatusId
			   WHERE PaidBy = IA.UserId AND EventMetaId=@EventMetaId AND PS.LookUpName='paid'),0) AS PaidAmount
			,(SELECT EditionCategoryName FROM EditionCategory EC INNER JOIN UserInfo UI on EC.EditionCategoryId = UI.EditionCategoryId WHERE UI.UserId = IA.UserId) AS Category
			, ISNULL(T.RefundedAmount,0) AS RefundedAmount
		INTO #Tmp_Player
		FROM 
			[dbo].[InviteesAttendance] IA
		INNER JOIN [dbo].[UserInfo] UI 
		ON IA.UserId=UI.UserId
		INNER JOIN [dbo].[UserProfile] UP 
		ON IA.UserId=UP.UserId
		LEFT JOIN 
		(SELECT EP2.* FROM [dbo].[EventPayment] EP2 INNER JOIN PaymentStatus PS2 ON EP2.PaymentStatusId=PS2.PaymentStatusId
			   WHERE /*PaidBy = IA.UserId AND*/ EventMetaId=@EventMetaId AND PS2.LookUpName='paid') T ON
			   T.PaidBy=IA.UserId --to select only one user with status paid from the eventpaymenttable
		LEFT JOIN
		(SELECT  OST.SeasonTeamName AS TeamName, OP.UserId AS UserId FROM eventmeta EM
			INNER JOIN OrgSeason OS ON em.SeasonId=OS.SeasonId
			INNER JOIN OrgSeasonTeam OST ON OS.SeasonId=OST.SeasonId
			INNER JOIN SeasonPlayer SP ON sp.SeasonId=OS.SeasonId
			INNER JOIN OrgSeasonTeamRoster OSTR ON OST.SeasonTeamId=OSTR.SeasonTeamId and SP.playerid=OSTR.playerid
			INNER JOIN OrgPlayer OP ON SP.PlayerId=OP.PlayerId
			where EM.EventMetaId=@EventMetaId)U 
			ON  U.UserId=IA.UserId
		WHERE
			IA.EventMetaId = @EventMetaId
			AND (ISNULL(@IsSignedUp,0)=0 OR IsSignUped=@IsSignedUp)
			AND (ISNULL(@IsInterested,0)=0 OR IsInterested=@IsInterested)
			AND (ISNULL(@IsWaitingList,0)=0 OR IsInWaitingList=@IsWaitingList)
			AND (UI.FirstName + ' ' + UI.LastName LIKE '%'+@SearchText+'%')
			AND IA.DeletedDate IS NULL
			
		

		-- ADDED FOR SORTING PURPOSE ONLY ======	
	
		DECLARE @SQL NVARCHAR(MAX) = N'INSERT INTO #Tmp_Players (RowNumber1, UserId, ProfileImage, PlayerName, BirthDate, GradYear, CardType, PaidAmount
		                             , TeamName, TransactionFee, Confirmation, Category,SortPaidAmount, RefundedAmount)
										SELECT 
										(ROW_NUMBER() OVER( ORDER BY '
										+ (CASE WHEN ISNULL(@Field,'') = '' THEN 'PlayerName' ELSE @Field END) + ' '+
										(CASE WHEN ISNULL(@Dir,'') = '' THEN 'ASC' ELSE @Dir END) +
										')) RowNumber1, UserId, ProfileImage, PlayerName, BirthDate, GradYear, CardType,''$ '' + CONVERT(VARCHAR(15),PaidAmount), TeamName, ''$ '' + CONVERT(VARCHAR(15),TransactionFee), Confirmation,Category
										,(CASE WHEN  PaidAmount = 0 THEN 0 ELSE 1 END) ,RefundedAmount
										 FROM #Tmp_Player '
										 

		--print @sql
										
		EXECUTE sp_executeSQL      -- Dynamic T-SQL
				@SQL
		
		
	END;
	
			
	SELECT * FROM #Tmp_Players
	WHERE 
	(@ShowAll =1 OR (RowNumber1 > ((@PageNumber-1) * @PageSize)))
	AND  ((@ShowAll = 1 OR RowNumber1 <=((@PageNumber-1) * @PageSize) +@PageSize))
	order by SortPaidAmount DESC, PlayerName ASC 
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #Tmp_Players

	-- ONLY WHEN SHOW ALL IS 0
	IF @ShowAll <> 1 
	BEGIN
		SELECT
		@PageNumber AS PageNumber
		,@PageSize AS PageSize
		,@TotalRecords AS TotalRecords
		,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END;
	
	SELECT '$ ' +CONVERT(VARCHAR(15),ISNULL(SUM(PaidAmount),0)) AS EventFee, '$ ' +CONVERT(VARCHAR(15),ISNULL(SUM(TransactionFee),0)) AS TransactionFee, '$ ' +CONVERT(VARCHAR(15),(ISNULL(SUM(PaidAmount),0) + ISNULL(SUM(TransactionFee),0))) AS EventTotal FROM #Tmp_Player


	DROP TABLE #Tmp_Player;
	DROP TABLE #Tmp_Players;
	
	
END;