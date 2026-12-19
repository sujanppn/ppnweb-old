


/* This procedure is used to SAVE THE Exceed Bill
Created by:      Manoj Kumar Shrestha
Created Date:    29-Jul-2016
Desc:            get data from [dbo].[OrgLicense] , OrgLicenseDtl
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)
EXEC [dbo].[LC.OrgLicenseExceedBill.Save]
	@OrgLicenseId = 2
	,@RequestingUserId = NULL
	,@BillGeneratedDate = '2016-08-05 11:51:09.903'
	,@MsgType	=	@MsgType OUTPUT
	,@MsgText	=	@MsgText OUTPUT	

SELECT @MsgType, @MsgText

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[LC.OrgLicenseExceedBill.Save]
(
	@OrgLicenseId	INT
	,@RequestingUserId	INT = NULL
	,@BillGeneratedDate DATETIME
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT	
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @OrganizationId INT , @ActivePlayers INT, @LicenseTypeId INT, @LicenseSubTypeId INT
	DECLARE @NumberOfPlayers INT
	DECLARE @EffectiveFROMDate DATETIME, @EffectiveToDate DATETIME, @ChkDate DATETIME
		,@BillFromDate DATETIME,@BillToDate	DATETIME
	DECLARE @ExceedPlayers INT,@MonthDiff INT
	DECLARE @PlayerRate MONEY;
	
	--== GET THE MONTH LAST DATE
	--SET @MonthLastdate = EOMONTH(@MonthDate);
	
	--=== selecting total no. of player for orglicense
	SELECT @NumberOfPlayers = SUM(NumberOfPlayers)
		, @EffectiveFromDate = MIN(EffectiveFromDate)
		, @EffectiveToDate = MAX(EffectiveToDate )
	FROM 
		[dbo].[OrgLicenseDtl] WITH (NOLOCK)
	WHERE
		OrgLicenseId = @OrgLicenseId
		AND @BillGeneratedDate BETWEEN EffectiveFromDate AND EffectiveToDate;	
		
	SET @NumberOfPlayers = ISNULL(@NumberOfPlayers,0)
	
	
	-- MONTH Difference betwwen effectivedate and check date
	SET @MonthDiff =  DATEDIFF(MM, @EffectiveFromDate, @BillGeneratedDate);
	
	--
	SET @ChkDate= DATEADD(MM,@MonthDiff, @EffectiveFromDate)
	
	-- to find out bill from date and to date
	IF @ChkDate > @BillGeneratedDate
	BEGIN
		SET @BillFromDate = DATEADD(MM, -1, @ChkDate)
		SET @BillToDate = @ChkDate
	END;
	ELSE
	BEGIN
		SET @BillFromDate = @ChkDate
		SET @BillToDate =  DATEADD(MM, 1, @ChkDate)
	END;
			
	-- SELECTING Organization, LicenseType, LicenseSubType -- checking the license they have
	SELECT @OrganizationId = OrganizationId, @LicenseTypeId = LicenseTypeId, @LicenseSubTypeId = LicenseSubTypeId
	FROM
		[dbo].[OrgLicense] WITH (NOLOCK)
	WHERE
		OrgLicenseId = @OrgLicenseId;
		
	
		
	--=== Active player in the give date =====
	SET @ActivePlayers = [dbo].[Fn.OrgActivePlayer.count] (@OrganizationId, @BillGeneratedDate, NULL)
			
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
										AND EffectiveDate <= @BillGeneratedDate)
			
		INSERT INTO [dbo].[OrgLicenseExceedBill]
		(OrgLicenseId, ExceedPlayers, PlayerRate, TotalMonth,EffectiveFromDate, EffectiveToDate, TotalLicensePrice
		,Remarks,BillState,BillDate)
		VALUES( @OrgLicenseId,@ExceedPlayers, @PlayerRate,1,@BillFromDate, @BillToDate,  (@ExceedPlayers * @PlayerRate)
		,'Charge for exceed players','NEW', @BillGeneratedDate);		
	END;
	
	SET @MsgTypE = 'OK'
	SET @MsgText = 'Transaction successful'

END;
--SELECT * FROM [OrgLicenseExceedBill]

--SELECT * FROM OrgLicense
--SELECT * FROM OrgLicenseDtl