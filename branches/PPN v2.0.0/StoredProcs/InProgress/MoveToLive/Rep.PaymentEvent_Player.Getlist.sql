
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

ALTER PROCEDURE [dbo].[Rep.PaymentEvent_Player.Getlist]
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
		,CardType VARCHAR(100)
			
		--,PaidAmount NUMERIC(12,2)
		--,TransactionFee NUMERIC(12,2)
		,Confirmation VARCHAR(100)
		,TeamName VARCHAR(300)
		--=====
		,CollectedAmtFromPlayer NUMERIC(12,2)
		,RefundedAmount NUMERIC(12,2)
		,PPNReceives NUMERIC(12,2)
		,OrganizationReceives NUMERIC(12,2)
		,PPNToOrgAmount NUMERIC(12,2)
		
		,Category VARCHAR(20)
		,SortPaidAmount BIT
		,Note VARCHAR(50)
		--,RefundedAmount NUMERIC(12,2)
		,PaymentGUID VARCHAR(50)
		,SignupStatus VARCHAR(50)
		,PaymentStatus 	VARCHAR(50)
		--,CashNChequeCharge NUMERIC(12,2)
		,PaymentMethodSystemName VARCHAR(30)
		,MaxRefundAmount NUMERIC(12,2)
	);
	SELECT * INTO #Tmp_Player FROM #Tmp_Players
	
	
	--== CHECKING FOR ORGANIZATION ADMIN
	
	BEGIN
	
		-- SELECTING PLAYERLIST THAT ARE SIGNED UP/INTERESTED/INWAITINGLIST AND INSERTING INTO TEMPTABLE
		INSERT INTO #Tmp_Player ( UserId, ProfileImage, PlayerName, BirthDate, GradYear, CardType, --TransactionFee,
		                            Confirmation , TeamName, CollectedAmtFromPlayer
									,RefundedAmount,PPNReceives,OrganizationReceives,PPNToOrgAmount
									, Category,Note,PaymentGUID,SignupStatus,PaymentStatus
									,PaymentMethodSystemName, MaxRefundAmount )
		SELECT 
			--(ROW_NUMBER() OVER(ORDER BY EventMetaId)) AS RowNumber
			IA.UserId AS UserId
			,UP.UserProfileImage AS ProfileImage
			,UI.FullName  AS PlayerName
			,UP.BirthDate AS BirthDate
			,UP.HighSchoolGraduation AS GradYear
			,EP2.CardType AS CardType			
			,EP2.AuthorizationTransactionCode AS Confirmation
			,ISNULL(STUFF((Select ',' + T.TeamName From (SELECT  distinct  OST.SeasonTeamName AS TeamName FROM eventmeta EM
			INNER JOIN OrgSeason OS ON em.SeasonId=OS.SeasonId
			INNER JOIN OrgSeasonTeam OST ON OS.SeasonId=OST.SeasonId
			INNER JOIN SeasonPlayer SP ON sp.SeasonId=OS.SeasonId
			INNER JOIN OrgSeasonTeamRoster OSTR ON OST.SeasonTeamId=OSTR.SeasonTeamId and SP.playerid=OSTR.playerid
			INNER JOIN OrgPlayer OP ON SP.PlayerId=OP.PlayerId
			where EM.EventMetaId=@EventMetaId AND OP.UserId=IA.UserId)T
				FOR XML PATH('')),1,1,''),'') AS TeamName			
			--====================				
			,EP2.CheckOutPrice AS CollectedAmtFromPlayer
			, ISNULL(EPR.TotalRefund,0.00) AS RefundedAmount
			,(EP2.TransactionFee + EP2.CreditCardFee - EP2.OrgCommission) AS PPNReceives
			,(CASE WHEN (EP2.CheckoutPrice + EP2.OrgCommission - EP2.TransactionFee - EP2.CreditCardFee- ISNULL(EPR.TotalRefund,0.00))<=0 THEN 0 
				ELSE (EP2.CheckoutPrice + EP2.OrgCommission - EP2.TransactionFee - EP2.CreditCardFee- ISNULL(EPR.TotalRefund,0.00)) END) AS OrganizationReceives
				
			,(EP2.NetPayAmt + EP2.OrgCommission 
				- (CASE WHEN EP2.PaymentMethodSystemName = 'CreditCard' THEN ISNULL(EPR.TotalRefund,0.00) ELSE 0 END)) AS PPNToOrgAmount
			--==========
			,(SELECT EditionCategoryName FROM EditionCategory EC INNER JOIN UserInfo UI on EC.EditionCategoryId = UI.EditionCategoryId WHERE UI.UserId = IA.UserId) AS Category
			,' ' AS Note			
			,EP2.PaymentGUID
			, (CASE WHEN IA.IsSignuped = 0 THEN 'Sign up cancelled' WHEN IA.IsSignuped = 1 THEN 'Signed up' ELSE 'Not Signed up' END) AS SignupStatus
			,(CASE WHEN EP2.PaymentMethodSystemName = 'CreditCard' AND EP2.Lookupname = 'pending' THEN 'Payment Failed' 
				ELSE EP2.PaymentStatusName END) AS PaymentStatus			
			,EP2.PaymentMethodSystemName AS PaymentMethodSystemName
			,(ISNULL(EP2.CheckOutPrice,0.00)  - ISNULL(EPR.TotalRefund,0.00)) AS MaxRefundAmount

		FROM 
			[dbo].[InviteesAttendance] IA
		INNER JOIN [dbo].[VW_UserProfile] UI 
			ON IA.UserId=UI.UserId
		INNER JOIN [dbo].[UserProfile] UP 
			ON IA.UserId=UP.UserId
		LEFT JOIN 
			[dbo].[VW_EventPayment] EP2 WITH (NOLOCK)
			ON EP2.PaidBy = IA.UserId
			AND IA.EventMetaId = EP2.EventMetaId
			AND EP2.IsReversed IS NULL
			AND ((EP2.PaymentMethodSystemName = 'CreditCard' 
				AND EP2.Lookupname IN ('paid', 'partiallyrefunded','refunded')) OR
				(EP2.PaymentMethodSystemName = 'CashCheck' 
				AND EP2.Lookupname IN ('paid', 'partiallyrefunded','refunded','pending')))
		--LEFT JOIN
		--	[dbo].[PaymentStatus] PS WITH (NOLOCK)
		--	ON  EP2.PaymentStatusId=PS.PaymentStatusId
		
		/*(SELECT EP2.*,PS2.PaymentStatusName FROM [dbo].[EventPayment] EP2 INNER JOIN PaymentStatus PS2 ON EP2.PaymentStatusId=PS2.PaymentStatusId
			   WHERE  EventMetaId=@EventMetaId 
			   AND PS2.LookUpName IN ('paid', 'partiallyrefunded','refunded')) T ON
			   T.PaidBy=IA.UserId --to select only one user with status paid from the eventpaymenttable*/
		LEFT JOIN
			(SELECT EventPaymentId, SUM(RefundedAmount) AS TotalRefund FROM [dbo].[EventPaymentRefund] WITH (NOLOCK)
				GROUP BY EventPaymentId)  EPR
			ON EP2.EventPaymentId = EPR.EventPaymentId
		WHERE
			IA.EventMetaId = @EventMetaId
			AND (ISNULL(@IsSignedUp,0)=0 OR IsSignUped=@IsSignedUp)
			AND (ISNULL(@IsInterested,0)=0 OR IsInterested=@IsInterested)
			AND (ISNULL(@IsWaitingList,0)=0 OR IsInWaitingList=@IsWaitingList)
			AND (UI.FullName LIKE '%'+@SearchText+'%')
			AND IA.DeletedDate IS NULL
			
		UNION ALL
		--======= cancel singup case ===========
		SELECT 
			--(ROW_NUMBER() OVER(ORDER BY EventMetaId)) AS RowNumber
			 EP.Paidby AS UserId
			,UP.UserProfileImage AS ProfileImage
			,UI.FullName  AS PlayerName
			,UP.BirthDate AS BirthDate
			,UP.HighSchoolGraduation AS GradYear
			,EP.CardType AS CardType
			,EP.AuthorizationTransactionCode AS Confirmation
			,ISNULL(STUFF((Select ',' + T.TeamName From (SELECT  distinct  OST.SeasonTeamName AS TeamName FROM eventmeta EM
			INNER JOIN OrgSeason OS ON em.SeasonId=OS.SeasonId
			INNER JOIN OrgSeasonTeam OST ON OS.SeasonId=OST.SeasonId
			INNER JOIN SeasonPlayer SP ON sp.SeasonId=OS.SeasonId
			INNER JOIN OrgSeasonTeamRoster OSTR ON OST.SeasonTeamId=OSTR.SeasonTeamId and SP.playerid=OSTR.playerid
			INNER JOIN OrgPlayer OP ON SP.PlayerId=OP.PlayerId
			where EM.EventMetaId=@EventMetaId AND OP.UserId=IA.UserId)T
				FOR XML PATH('')),1,1,''),'') AS TeamName
			--====================				
			,EP.CheckOutPrice AS CollectedAmtFromPlayer
			, ISNULL(EPR.TotalRefund,0.00) AS RefundedAmount
			,(EP.TransactionFee + EP.CreditCardFee - EP.OrgCommission) AS PPNReceives
			,(CASE WHEN (EP.CheckoutPrice + EP.OrgCommission - EP.TransactionFee - EP.CreditCardFee- ISNULL(EPR.TotalRefund,0.00))<=0 THEN 0 
				ELSE (EP.CheckoutPrice + EP.OrgCommission - EP.TransactionFee - EP.CreditCardFee- ISNULL(EPR.TotalRefund,0.00)) END) AS OrganizationReceives
				
			,(EP.NetPayAmt + EP.OrgCommission 
				- (CASE WHEN EP.PaymentMethodSystemName = 'CreditCard' THEN ISNULL(EPR.TotalRefund,0.00) ELSE 0 END)) AS PPNToOrgAmount
			--==========
			,(SELECT EditionCategoryName FROM EditionCategory EC INNER JOIN UserInfo UI on EC.EditionCategoryId = UI.EditionCategoryId WHERE UI.UserId = IA.UserId) AS Category
			,'Signup cancelled' AS Note
			,EP.PaymentGUID
			, (CASE WHEN IA.IsSignuped = 0 THEN 'Sign up cancelled' WHEN IA.IsSignuped = 1 THEN 'Signed up' ELSE 'Not Signed up' END) AS SignupStatus
			,(CASE WHEN EP.PaymentMethodSystemName = 'CreditCard' AND EP.Lookupname = 'pending' THEN 'Payment Failed' 
				ELSE EP.PaymentStatusName END) AS PaymentStatus
			,EP.PaymentMethodSystemName AS PaymentMethodSystemName
			,(ISNULL(EP.CheckoutPrice,0.00)  - ISNULL(EPR.TotalRefund,0.00)) AS MaxRefundAmount
		FROM 
			[dbo].[VW_EventPayment] EP
		INNER JOIN 
			[dbo].[InviteesAttendance] IA
			ON EP.PaidBy=IA.UserId 
			And EP.EventMetaId=IA.EventMetaId 
			AND (IA.IsSignUped is null OR IA.IsSignUped = 0)
			AND (IA.AcceptEvent is null OR IA.AcceptEvent = 0)
			AND (IA.IsInWaitingList is null OR IA.IsInWaitingList = 0)
			AND (IA.IsInterested is null OR IA.IsInterested = 0)
		INNER JOIN [dbo].[VW_UserProfile] UI 
			ON IA.UserId=UI.UserId
		INNER JOIN [dbo].[UserProfile] UP 
			ON IA.UserId=UP.UserId
		--INNER JOIN PaymentStatus PS 
		 --   ON EP.PaymentStatusId=PS.PaymentStatusId
		LEFT JOIN
			(SELECT EventPaymentId, SUM(RefundedAmount) AS TotalRefund FROM [dbo].[EventPaymentRefund] WITH (NOLOCK)
				GROUP BY EventPaymentId)  EPR
			ON EP.EventPaymentId = EPR.EventPaymentId
		WHERE
			EP.EventMetaId = @EventMetaId
			AND EP.IsReversed IS NULL
			AND ((EP.PaymentMethodSystemName = 'CreditCard' 
				AND EP.Lookupname IN ('paid', 'partiallyrefunded','refunded')) OR
				(EP.PaymentMethodSystemName = 'CashCheck' 
				AND EP.Lookupname IN ('paid', 'partiallyrefunded','refunded','pending')))
			AND (UI.FullName LIKE '%'+@SearchText+'%')
			AND IA.DeletedDate IS NULL

		-- ADDED FOR SORTING PURPOSE ONLY ======	
	
		DECLARE @SQL NVARCHAR(MAX) = N'INSERT INTO #Tmp_Players (RowNumber1, UserId, ProfileImage, PlayerName, BirthDate
									, GradYear, CardType, CollectedAmtFromPlayer
									,RefundedAmount,PPNReceives,OrganizationReceives,PPNToOrgAmount
		                             , TeamName, Confirmation, Category,SortPaidAmount,Note,PaymentGUID
									,SignupStatus,PaymentStatus,PaymentMethodSystemName,  MaxRefundAmount)
										SELECT 
										(ROW_NUMBER() OVER( ORDER BY '
										+ (CASE WHEN ISNULL(@Field,'') = '' THEN 'PlayerName' ELSE @Field END) + ' '+
										(CASE WHEN ISNULL(@Dir,'') = '' THEN 'ASC' ELSE @Dir END) +
										')) RowNumber1
									, UserId, ProfileImage, PlayerName, BirthDate, GradYear, CardType
									, CollectedAmtFromPlayer
									,RefundedAmount,PPNReceives,OrganizationReceives,PPNToOrgAmount
									, TeamName,Confirmation,Category
									,(CASE WHEN  CollectedAmtFromPlayer = ''0'' THEN 0 ELSE 1 END),Note
									,PaymentGUID, SignupStatus,PaymentStatus
									,PaymentMethodSystemName, MaxRefundAmount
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
	
	SELECT ISNULL(SUM(CollectedAmtFromPlayer),0) AS CollectedAmtFromPlayer
	, ISNULL(SUM(RefundedAmount),0) AS RefundedAmount
	, ISNULL(SUM(PPNReceives),0) AS PPNReceives
	, ISNULL(SUM(PPNToOrgAmount),0) AS PPNToOrgAmount 
	, ISNULL(SUM(OrganizationReceives),0) AS OrganizationReceives
	FROM #Tmp_Player


	DROP TABLE #Tmp_Player;
	DROP TABLE #Tmp_Players;
	
	
END;