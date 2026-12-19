
/*
Created by:      Sunil
Created Date:    8/26/2016
Desc:            To Get Data From [dbo].[PaymentStatus] 
Test: 
EXEC [dbo].[Lc.PaymentStatus.Get]
@PaymentStatusId = 0
,@PaymentStatusName = ''
,@LookupName = ''
,@IsActive = 1

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[Lc.PaymentStatus.Get]
(
	@PaymentStatusId INT = 0
	,@PaymentStatusName VARCHAR(30) = ''
	,@LookupName VARCHAR(30) = ''
	,@IsActive BIT = 1
	
) AS 
BEGIN

	
	SELECT
		P.PaymentStatusId
		,ISNULL(P.[PaymentStatusName],'') AS PaymentStatusName
		,ISNULL(P.[LookupName],'') AS LookupName
		,ISNULL(P.[IsActive],1) AS IsActive
		From
		[dbo].[PaymentStatus] P WITH(NOLOCK)
	WHERE 
		(ISNULL(@PaymentStatusId,0) = 0 OR P.PaymentStatusId = @PaymentStatusId)
		AND (ISNULL(@PaymentStatusName,'') = '' OR P.PaymentStatusName = @PaymentStatusName)
		AND (ISNULL(@LookupName,'') = '' OR P.LookupName = @LookupName)
		AND (ISNULL(@IsActive,1) = 1 OR P.IsActive = @IsActive)
		
	
END
