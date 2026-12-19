
/* This procedure is used to get current due bill of Organization/User in list
Created by:      Manoj Kumar Shrestha
Created Date:    02-Sep-2016
Desc:            get data from [dbo].[PPNBill] , PPNBillDtl
Test: 

EXEC [dbo].[Lc.CurrentDueBill.Get]
	@OrganizationId = 2
	,@RequestingUserId = NULL


*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[Lc.CurrentDueBill.Get]
(
	@OrganizationId	INT = 0
	,@UserId		INT = 0
	,@RequestingUserId	INT = NULL
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @CurDateTime DATETIME  = GETUTCDATE();
	
	IF ISNULL(@OrganizationId,0) <> 0
	BEGIN
		WITH Tmp AS
		(
		SELECT 
			ROW_NUMBER() OVER (PARTITION BY BillType ORDER BY BillDate DESC) AS RowNumber
			,PPNBillId, EffectiveFromDate, EffectiveToDate, TotalMonth
			,(CASE WHEN BillType = 'ORGLICENSE' THEN 'PPNLicense' WHEN BillType = 'ACTIVEPLAYER' THEN 'Player Activation' END) AS BillOf
			, (TotalAmount + VatAmount) AS WithTaxAmount, RemainingAmount, Remarks
		FROM
			[dbo].[PPNBill] WITH (NOLOCK) 
		WHERE
			OrganizationId = @OrganizationId
			AND BillFor = 'ORGANIZATION'
			AND ISNULL(BillState,'NEW') NOT IN ('PAID','CANCELLED')
		)
		SELECT PPNBillId, EffectiveFromDate, EffectiveToDate, TotalMonth, BillOf
			, WithTaxAmount, RemainingAmount, Remarks
		FROM
			Tmp
		WHERE
			RowNumber = 1;
	END;
	
	IF ISNULL(@UserId,0) <> 0
	BEGIN
		WITH Tmp AS
		(
		SELECT 
			ROW_NUMBER() OVER (PARTITION BY BillType ORDER BY BillDate DESC) AS RowNumber
			,PPNBillId, EffectiveFromDate, EffectiveToDate, TotalMonth
			,(CASE WHEN BillType = 'PLAYERLICENSE' THEN 'PPNLicense' END) AS BillOf
			, (TotalAmount + VatAmount) AS WithTaxAmount, RemainingAmount, Remarks
		FROM
			[dbo].[PPNBill] WITH (NOLOCK) 
		WHERE
			UserId = @UserId
			AND BillFor = 'PLAYER'
			AND ISNULL(BillState,'NEW') NOT IN ('PAID','CANCELLED')
		)
		SELECT PPNBillId, EffectiveFromDate, EffectiveToDate, TotalMonth, BillOf
			, WithTaxAmount, RemainingAmount, Remarks
		FROM
			Tmp
		WHERE
			RowNumber = 1;
	END;
		
		
END;