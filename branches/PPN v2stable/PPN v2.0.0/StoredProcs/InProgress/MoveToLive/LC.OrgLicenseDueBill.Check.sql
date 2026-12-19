


/* This procedure is used to check THE Exceed Players due
Created by:      Manoj Kumar Shrestha
Created Date:    12-Aug-2016
Desc:            get data from [dbo].[OrgLicense] , OrgLicenseDtl
Test: 

--DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)

EXEC [dbo].[LC.OrgLicenseDueBill.Check]
	@OrganizationId = 2
	,@RequestingUserId = NULL
	,@BillCheckDate = '2016-08-25 11:51:09.903'
	
	
	--,@MsgType	=	@MsgType OUTPUT
	--,@MsgText	=	@MsgText OUTPUT	

--SELECT @MsgType, @MsgText

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[LC.OrgLicenseDueBill.Check]
(
	@OrganizationId	INT
	,@RequestingUserId	INT = NULL
	,@BillCheckDate DATETIME
	--,@MsgType	VARCHAR(10) =	NULL OUTPUT
	--,@MsgText	VARCHAR(100) =	NULL OUTPUT	
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @ActivePlayers INT, @LicenseTypeId INT, @LicenseSubTypeId INT
	DECLARE @NumberOfPlayers INT
	DECLARE @EffectiveFROMDate DATETIME, @EffectiveToDate DATETIME, @ChkDate DATETIME
		,@BillFromDate DATETIME,@BillToDate	DATETIME
	DECLARE @ExceedPlayers INT,@MonthDiff INT
	DECLARE @PlayerRate MONEY;
	
	CREATE TABLE #Tmp_ExceedPlayer
	(ExceedPlayers INT, PlayerRate MONEY, TotalPrice MONEY);
	
	--== GET THE MONTH LAST DATE
	--SET @MonthLastdate = EOMONTH(@MonthDate);
	
	--=== selecting total no. of player for orglicense
	SELECT @NumberOfPlayers = SUM(OD.NumberOfPlayers)
		, @EffectiveFromDate = MIN(OD.EffectiveFromDate)
		, @EffectiveToDate = MAX(OD.EffectiveToDate )
		,@LicenseTypeId = MAX(LicenseTypeId), @LicenseSubTypeId = MAX(LicenseSubTypeId)
		-- WILL HAVE A SAME LicenseTypeId, LicenseSubTypeId. So we used Max
	FROM 
		[dbo].[OrgLicenseDtl]  OD WITH (NOLOCK)
	INNER JOIN
		[dbo].[Orglicense] OL WITH (NOLOCK)
		ON OD.OrgLicenseId = OL.OrgLicenseId
	INNER JOIN
		[dbo].[OrganizationInfo] OI WITH (NOLOCK)
		ON OL.OrganizationId = OI.OrganizationId
	WHERE
		OI.OrganizationId = @OrganizationId
		AND @BillCheckDate BETWEEN OD.EffectiveFromDate AND OD.EffectiveToDate;	
		
	SET @NumberOfPlayers = ISNULL(@NumberOfPlayers,0)
	
	
	-- MONTH Difference betwwen effectivedate and check date
	SET @MonthDiff =  DATEDIFF(MM, @EffectiveFromDate, @BillCheckDate);
	
	--
	SET @ChkDate= DATEADD(MM,@MonthDiff, @EffectiveFromDate)
	
	-- to find out bill from date and to date
	IF @ChkDate > @BillCheckDate
	BEGIN
		SET @BillFromDate = DATEADD(MM, -1, @ChkDate)
		SET @BillToDate = @ChkDate
	END;
	ELSE
	BEGIN
		SET @BillFromDate = @ChkDate
		SET @BillToDate =  DATEADD(MM, 1, @ChkDate)
	END;
			
	/*-- SELECTING Organization, LicenseType, LicenseSubType -- checking the license they have
	SELECT @OrganizationId = OrganizationId, @LicenseTypeId = LicenseTypeId, @LicenseSubTypeId = LicenseSubTypeId
	FROM
		[dbo].[OrgLicense] WITH (NOLOCK)
	WHERE
		OrgLicenseId = @OrgLicenseId;*/
		
	
		
	--=== Active player in the give date =====
	SET @ActivePlayers = [dbo].[Fn.LcOrgActivePlayer.count] (@OrganizationId, @BillCheckDate, NULL);
	
	
			
	-- IF Organization Active Player is greater than the Number of Players in License then create the bill
	IF @ActivePlayers > @NumberOfPlayers
	BEGIN
		SET @ExceedPlayers = @ActivePlayers - @NumberOfPlayers;
		
		
		SELECT @PlayerRate = PricePerAdditionPlayer
		FROM
			[dbo].[LicenseTypeDtl]
		WHERE
			LicenseTypeId = @LicenseTypeId
			AND LicenseSubTypeId = @LicenseSubTypeId
			AND EffectiveDate = (SELECT  Max(EffectiveDate) FROM [dbo].[LicenseTypeDtl]
									WHERE 
										LicenseTypeId = @LicenseTypeId
										AND LicenseSubTypeId = @LicenseSubTypeId
										AND EffectiveDate <= @BillCheckDate)
			
		/*INSERT INTO [dbo].[OrgLicenseExceedBill]
		(OrgLicenseId, ExceedPlayers, PlayerRate, TotalMonth,EffectiveFromDate, EffectiveToDate, TotalLicensePrice
		,Remarks,BillState,BillDate)
		VALUES( @OrgLicenseId,@ExceedPlayers, @PlayerRate,1,@BillFromDate, @BillToDate,  (@ExceedPlayers * @PlayerRate)
		,'Charge for exceed players','NEW', @BillGeneratedDate);	*/

		INSERT INTO #Tmp_ExceedPlayer
		(ExceedPlayers, PlayerRate, TotalPrice)
		VALUES
		(@ExceedPlayers, @PlayerRate, (@ExceedPlayers * @PlayerRate));
		
	END;
	
	SELECT * FROM #Tmp_ExceedPlayer;

END;
