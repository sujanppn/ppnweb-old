

/* This Function is used to show if activity can used by given user or not
Created by:      Manoj Kumar Shrestha
Created Date:    14-Oct-2015
Desc:            To Get Data From [dbo].[PBActivity] 


Test: 

SELECT [dbo].[Fn.LcOrgActivePlayer.count] 
	(2, '2016-08-21 05:09:35.673',0
	) UsePermission

SELECT [dbo].[Fn.LcOrgActivePlayer.count] 
	(
	@OrganizationId = 1
	,@PlayerCheckDate = '2016-08-21 05:09:35.673'
	--, @FromDate = '2016-05-11 05:09:35.673'
	--,@ToDate = '2016-06-11 05:09:35.673'
	,@RequestingUserId = 0
	) UsePermission	
*/
/*
Updated By: 
Change Log Date:
Desc: 
*/


ALTER FUNCTION [dbo].[Fn.LcOrgActivePlayer.count]
(
	@OrganizationId		INT
	,@PlayerCheckDate 	DATETIME
	--,@FromDate			DATETIME
	--,@ToDate			DATETIME
	,@RequestingUserId	INT = NULL
)
RETURNS INT
AS
BEGIN
	DECLARE @CurDateTime DATETIME = GETUTCDATE();
	DECLARE @StartCnt INT, @TotalCnt INT, @Cnt INT, @MonthDiff INT;
	DECLARE @EffectiveFROMDate DATETIME, @EffectiveToDate DATETIME, @ChkDate DATETIME,@FromDate DATETIME,@ToDate DATETIME
	
	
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
	ELSE
	BEGIN
		SET @FromDate = @ChkDate
		--SET @ToDate =  DATEADD(MM, 1, @ChkDate)
	END;
	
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
		AND CAST(@FromDate AS DATE) BETWEEN OUS.EffectiveDate AND ISNULL(OUS.EffectiveToDate,@CurDateTime)
		AND OP.DeletedDate IS NULL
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
		AND CS.LookupName = 'activeuserstatus'	
	
	-- This is the Total Active Player Have to charge for License
	SET @TotalCnt = @StartCnt + @Cnt;
	
	RETURN (@TotalCnt);
END;
