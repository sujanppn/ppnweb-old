
/* This procedure not used
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.OrgLicenseBill.Save]
(
	@OrgLicenseId			INT = 0
	,@OrgLicenseDtlId		INT	= 0
	,@RequestingUserId		INT = 0
	,@BillRemarks			VARCHAR(50) = 'New License Charge'
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT	
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurDate DATETIME = GETUTCDATE(), @PlayerCnt INT;
	DECLARE @OrgLicenseBillIdOUTPUT TABLE (Id INT), @OrgLicenseBillId INT;
	DECLARE @LicenseTypeId INT, @LicenseSubTypeId INT, @NumberOfTeams  INT, @NumberOfPlayerLicense INT, @NumberOfPlayers INT
	DECLARE @EffectiveFromDate DATE, @EffectiveToDate DATE, @TotalPeriodInMonth INT
	DECLARE @BasePrice MONEY, @TeamRate MONEY, @PlayerRate MONEY, @PlayerLicenseRate MONEY,@TotalLicensePrice MONEY
	DECLARE @MaxPlayerAllowed INT;
	
	SET @ReturnPrimaryID =  ''
	
	--==
	SELECT @LicenseTypeId = OL.LicenseTypeId, @LicenseSubTypeId = OL.LicenseSubTypeId
		,@NumberOfTeams = OD.NumberOfTeams, @NumberOfPlayerLicense = OD.NumberOfPlayerLicense
		,@NumberOfPlayers = OD.NumberOfPlayers, @EffectiveFromDate = OD.EffectiveFromDate
		,@EffectiveToDate = OD.EffectiveToDate, @TotalPeriodInMonth = OD.TotalPeriodInMonth
	FROM
		[dbo].[OrgLicense] OL WITH (NOLOCK)
	INNER JOIN
		[dbo].[OrgLicenseDtl] OD WITH (NOLOCK)
		ON OL.OrgLicenseId = OD.OrgLicenseId
	WHERE
		OD.OrgLiceseDtlId = @OrgLicenseDtlId;
	
	--======= get the rate/charge of players on current date basis		
	SELECT
		@BasePrice = BasePrice, @TeamRate = PricePerAdditionTeam, @PlayerRate= PricePerAdditionPlayer
	, @MaxPlayerAllowed = MaxPlayerAllowed, @PlayerLicenseRate = PlayerLicenseRate 
	FROM 
		VWLicense
	WHERE
		LicenseTypeId = @LicenseTypeId
		AND ISNULL(LicenseSubTypeId,0) = ISNULL(@LicenseSubTypeId,0)
		
	-- Calculating total License Price
		SET @TotalLicensePrice = (@BasePrice 
		+ (CASE WHEN (@NumberOfPlayers - @MaxPlayerAllowed) > 0 
			THEN (@NumberOfPlayers - @MaxPlayerAllowed)* @PlayerRate  ELSE 0 END )
			+ ISNULL(@NumberOfPlayerLicense * @PlayerLicenseRate,0)) * @TotalPeriodInMonth
	
	-- GENERATE THE BILL OF THE LICENSE
	INSERT INTO [dbo].[OrgLicenseBill]
	(OrgLicenseId, NumberOfTeams, TeamRate, NumberOfPlayers, PlayerRate, NumberOfPlayerLicense, PlayerLicenseRate 
		,TotalMonth, EffectiveFromDate, EffectiveToDate, TotalLicensePrice
		, Remarks,BillState, OrgLicenseDtlId)
	OUTPUT inserted.OrgLicenseBillId INTO @OrgLicenseBillIdOUTPUT
	VALUES
		(@OrgLicenseId, @NumberOfTeams, @TeamRate, @NumberOfPlayers, @PlayerRate, @NumberOfPlayerLicense, @PlayerLicenseRate
		,@TotalPeriodInMonth , @EffectiveFromDate, @EffectiveToDate, @TotalLicensePrice
		, @BillRemarks, 'NEW', @OrgLicenseDtlId);
		
	-- get the Id of OrgLicenseBill table
		SELECT @OrgLicenseBillId = Id FROM @OrgLicenseBillIdOUTPUT;
	
	SET @ReturnPrimaryID = @OrgLicenseBillId;
	SET @MsgType = 'OK'
	SET @MsgText = 'Transaction Successful'	
END;