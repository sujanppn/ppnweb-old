
/* This Procedrue is used count the initial active player and new Active Player
Created by:      Manoj Kumar Shrestha
Created Date:    14-Oct-2015
Desc:            To Get Data From [dbo].[PBActivity] 


Test: 

DECLARE @ActivePlayer INT ,@NewActivePlayer INT ,@FromDate DATETIME

EXEC [dbo].[Lc.OrgActivePlayer.Count] 
	@OrganizationId = 2
	,@PlayerCheckDate = '2016-08-21 05:09:35.673'
	,@RequestingUserId = 0
	,@ActivePlayer   = @ActivePlayer OUTPUT
	,@NewActivePlayer   = @NewActivePlayer  OUTPUT


SELECT @ActivePlayer  ,@NewActivePlayer  ,@FromDate 
*/
/*
Updated By: 
Change Log Date:
Desc: 
*/


ALTER PROCEDURE [dbo].[Lc.OrgActivePlayer.Count]
(
	@OrganizationId		INT
	,@PlayerCheckDate 	DATETIME
	,@RequestingUserId	INT = NULL
	,@ActivePlayer INT = NULL OUTPUT
	,@NewActivePlayer INT = NULL  OUTPUT
)

AS
BEGIN
	DECLARE @CurDateTime DATETIME = GETUTCDATE();
	DECLARE @StartCnt INT, @TotalCnt INT, @Cnt INT, @MonthDiff INT;
	DECLARE @EffectiveFROMDate DATETIME, @EffectiveToDate DATETIME, @ChkDate DATETIME,@ToDate DATETIME
		,@FromDate 	DATETIME
	
	IF @PlayerCheckDate IS NULL
		SET @PlayerCheckDate = @CurDateTime;
	
	
	--=== selecting total no. of player for orglicense
	SELECT @EffectiveFromDate = MIN(OD.EffectiveFromDate)
		, @EffectiveToDate = MAX(OD.EffectiveToDate )
	FROM 
		[dbo].[OrgLicenseDtl] OD WITH (NOLOCK)
	INNER JOIN
		[dbo].[Orglicense] OL WITH (NOLOCK)
		ON OD.OrgLicenseId = OL.OrgLicenseId
	INNER JOIN
		[dbo].[OrganizationInfo] OI WITH (NOLOCK)
		ON OL.OrganizationId = OI.OrganizationId
	WHERE
		OI.OrganizationId = @OrganizationId
		AND @PlayerCheckDate BETWEEN OD.EffectiveFromDate AND OD.EffectiveToDate;	
		
	
	-- MONTH Difference betwwen effectivedate and check date
	SET @MonthDiff =  DATEDIFF(MM, @EffectiveFromDate, @PlayerCheckDate);
	
	--
	SET @ChkDate= DATEADD(MM,@MonthDiff, @EffectiveFromDate)
	
	-- to find out bill from date and to date
	IF @ChkDate > @PlayerCheckDate
	BEGIN
		SET @FromDate = DATEADD(MM, -1, @ChkDate)
		--SET @ToDate = @ChkDate
	END;
	ELSE IF @ChkDate <= @PlayerCheckDate
	BEGIN
		SET @FromDate = @ChkDate
		--SET @ToDate =  DATEADD(MM, 1, @ChkDate)
	END;
	ELSE IF @EffectiveFromDate IS NULL
		SET @FromDate = @PlayerCheckDate;
	
	-- Active Player Count at the starting
	SELECT @StartCnt = COUNT(*)
	FROM
		[dbo].[OrgUserStatus] OUS WITH (NOLOCK)
	INNER JOIN
		[dbo].[OrgPlayer] OP WITH (NOLOCK)
		ON OUS.OrganizationId = OP.OrganizationId
		AND OUS.UserId = OP.UserId
	INNER JOIN
		[dbo].[ContractStatus] CS WITH (NOLOCK)
		ON OUS.UserStatusId = CS.StatusId
	WHERE
		OUS.OrganizationId = @OrganizationId
		AND @FromDate  BETWEEN OUS.EffectiveDate AND ISNULL(OUS.EffectiveToDate,@CurDateTime)
		AND OP.DeletedDate IS NULL
		AND OUS.DeletedDate IS NULL
		AND CS.LookupName = 'activeuserstatus'
		
	-- Counting Number of activation between the given date
	SELECT @Cnt = COUNT(*)
	FROM
		[dbo].[OrgUserStatus] OUS WITH (NOLOCK)
	INNER JOIN
		[dbo].[OrgPlayer] OP WITH (NOLOCK)
		ON OUS.OrganizationId = OP.OrganizationId
		AND OUS.UserId = OP.UserId
	INNER JOIN
		[dbo].[ContractStatus] CS WITH (NOLOCK)
		ON OUS.UserStatusId = CS.StatusId
	WHERE
		OUS.OrganizationId = @OrganizationId
		AND OUS.EffectiveDate BETWEEN @FromDate AND @PlayerCheckDate
		AND OP.DeletedDate IS NULL
		AND OUS.DeletedDate IS NULL
		AND CS.LookupName = 'activeuserstatus'	
	
	SET @ActivePlayer = @StartCnt;
	SET @NewActivePlayer = @Cnt; 
	
END;
