

/* This Procedure is used to List the Active Player
Created by:      Manoj Kumar Shrestha
Created Date:    01-Sep-2016
Desc:            To Get Data From [dbo].[OrgUserStatus] , ContractStatus, UserInfo


Test: 

EXEC [dbo].[Lc.OrgActivePlayers.GetList] 
	@OrganizationId = 2
	,@PlayerCheckDate = '2016-08-21 05:09:35.673'
	,@RequestingUserId = 0
	,@ActiveTagType  = 'Both'

*/
/*
Updated By: 
Change Log Date:
Desc: 
*/


ALTER PROCEDURE [dbo].[Lc.OrgActivePlayers.GetList]
(
	@OrganizationId		INT
	,@PlayerCheckDate 	DATETIME
	,@RequestingUserId  INT = 0
	,@ActiveTagType VARCHAR(50) = 'Both'  -- 'Active', 'NewActive', 'Both'
)
AS
BEGIN
	DECLARE @CurDateTime DATETIME = GETUTCDATE();
	DECLARE @StartCnt INT, @TotalCnt INT, @Cnt INT, @MonthDiff INT;
	DECLARE @EffectiveFROMDate DATETIME, @EffectiveToDate DATETIME, @ChkDate DATETIME,@ToDate DATETIME
		,@FromDate DATETIME
	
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
	ELSE
	BEGIN
		SET @FromDate = @ChkDate
		--SET @ToDate =  DATEADD(MM, 1, @ChkDate)
	END;
	
	
	IF @ActiveTagType = 'Both'
	BEGIN
		SELECT PlayerName, ActivatedDate, ActivatedBy, ActiveTag
		FROM
		(
		-- Active Player list at the starting date
		SELECT (UI.FirstName + ' ' + UI.LastName) AS PlayerName, OUS.CreatedDate AS ActivatedDate
			, (UI1.FirstName + ' ' + UI1.LastName) AS ActivatedBy, 'InitialActivePlayers' AS ActiveTag
		FROM
			[dbo].[OrgUserStatus] OUS WITH (NOLOCK)
		INNER JOIN
			[dbo].[OrgPlayer] OP WITH (NOLOCK)
			ON OUS.OrganizationId = OP.OrganizationId
			AND OUS.UserId = OP.UserId
		INNER JOIN
			[dbo].[ContractStatus] CS WITH (NOLOCK)
			ON OUS.UserStatusId = CS.StatusId
		INNER JOIN
			[dbo].[UserInfo] UI WITH (NOLOCK)
			ON OUS.UserId = UI.UserId
		LEFT JOIN
			[dbo].[UserInfo] UI1 WITH (NOLOCK)
			ON OUS.CreatedBy = UI1.UserId
		WHERE
			OUS.OrganizationId = @OrganizationId
			AND CAST(@FromDate AS DATE) BETWEEN OUS.EffectiveDate AND ISNULL(OUS.EffectiveToDate,@CurDateTime)
			AND OP.DeletedDate IS NULL
			AND CS.LookupName = 'activeuserstatus'
		UNION ALL	
		-- Listing Number of activation between the given date
		SELECT (UI.FirstName + ' ' + UI.LastName) AS PlayerName, OUS.CreatedDate AS ActivatedDate
			, (UI1.FirstName + ' ' + UI1.LastName) AS ActivatedBy, 'NewActivePlayers' AS ActiveTag
		FROM
			[dbo].[OrgUserStatus] OUS WITH (NOLOCK)
		INNER JOIN
			[dbo].[OrgPlayer] OP WITH (NOLOCK)
			ON OUS.OrganizationId = OP.OrganizationId
			AND OUS.UserId = OP.UserId
		INNER JOIN
			[dbo].[ContractStatus] CS WITH (NOLOCK)
			ON OUS.UserStatusId = CS.StatusId
		INNER JOIN
			[dbo].[UserInfo] UI WITH (NOLOCK)
			ON OUS.UserId = UI.UserId
		LEFT JOIN
			[dbo].[UserInfo] UI1 WITH (NOLOCK)
			ON OUS.CreatedBy = UI1.UserId
		WHERE
			OUS.OrganizationId = @OrganizationId
			AND OUS.EffectiveDate BETWEEN @FromDate AND @PlayerCheckDate
			AND OP.DeletedDate IS NULL
			AND CS.LookupName = 'activeuserstatus'
		) A;
	END;
	ELSE IF @ActiveTagType = 'Active'
	BEGIN
		-- Active Player list at the starting date
		SELECT (UI.FirstName + ' ' + UI.LastName) AS PlayerName, OUS.CreatedDate AS ActivatedDate
			, (UI1.FirstName + ' ' + UI1.LastName) AS ActivatedBy, 'InitialActivePlayers' AS ActiveTag
		FROM
			[dbo].[OrgUserStatus] OUS WITH (NOLOCK)
		INNER JOIN
			[dbo].[OrgPlayer] OP WITH (NOLOCK)
			ON OUS.OrganizationId = OP.OrganizationId
			AND OUS.UserId = OP.UserId
		INNER JOIN
			[dbo].[ContractStatus] CS WITH (NOLOCK)
			ON OUS.UserStatusId = CS.StatusId
		INNER JOIN
			[dbo].[UserInfo] UI WITH (NOLOCK)
			ON OUS.UserId = UI.UserId
		LEFT JOIN
			[dbo].[UserInfo] UI1 WITH (NOLOCK)
			ON OUS.CreatedBy = UI1.UserId
		WHERE
			OUS.OrganizationId = @OrganizationId
			AND CAST(@FromDate AS DATE) BETWEEN OUS.EffectiveDate AND ISNULL(OUS.EffectiveToDate,@CurDateTime)
			AND OP.DeletedDate IS NULL
			AND CS.LookupName = 'activeuserstatus'
	END;
	ELSE IF @ActiveTagType = 'NewActive'
	BEGIN
		-- Listing Number of activation between the given date
		SELECT (UI.FirstName + ' ' + UI.LastName) AS PlayerName, OUS.CreatedDate AS ActivatedDate
			, (UI1.FirstName + ' ' + UI1.LastName) AS ActivatedBy, 'NewActivePlayers' AS ActiveTag
		FROM
			[dbo].[OrgUserStatus] OUS WITH (NOLOCK)
		INNER JOIN
			[dbo].[OrgPlayer] OP WITH (NOLOCK)
			ON OUS.OrganizationId = OP.OrganizationId
			AND OUS.UserId = OP.UserId
		INNER JOIN
			[dbo].[ContractStatus] CS WITH (NOLOCK)
			ON OUS.UserStatusId = CS.StatusId
		INNER JOIN
			[dbo].[UserInfo] UI WITH (NOLOCK)
			ON OUS.UserId = UI.UserId
		LEFT JOIN
			[dbo].[UserInfo] UI1 WITH (NOLOCK)
			ON OUS.CreatedBy = UI1.UserId
		WHERE
			OUS.OrganizationId = @OrganizationId
			AND OUS.EffectiveDate BETWEEN @FromDate AND @PlayerCheckDate
			AND OP.DeletedDate IS NULL
			AND CS.LookupName = 'activeuserstatus'
	END;
	
	
END;
	