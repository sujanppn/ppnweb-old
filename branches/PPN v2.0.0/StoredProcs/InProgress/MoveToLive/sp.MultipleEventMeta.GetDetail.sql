
/*
Created by:      Manoj Kumar Shrestha
Created Date:    20-Jan-2017
Desc:            To Get Data From [dbo].[EventMeta] 
Test:

EXEC [dbo].[sp.MultipleEventMeta.GetDetail]
@EventMetaIds = '4380'
,@RequestingUserID = 3
,@RootURL = 'https://api.ppnsports.com'

*/

/*
Updated By:
Change Log Date: 
Desc: 

*/

ALTER PROCEDURE [dbo].[sp.MultipleEventMeta.GetDetail]
(
	@EventMetaIds VARCHAR(MAX) = ''
	,@RequestingUserID INT
	,@RootURL VARCHAR(100) = 'https://api.ppnsports.com'
) AS 
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	Declare @HasAccess BIT = NULL, @HasReadAccess BIT = NULL, @EventCoach BIT, @SportsId INT, @SportsName VARCHAR(100);
	DECLARE @AcceptEvent BIT, @IsSignuped BIT, @SignupCnt INT, @IsInWaitingList BIT, @IsInterested BIT,@IsSystemRequest BIT; 
	DECLARE @DiscountAmount NUMERIC(14,4)=0, @IsValid BIT;
	
	
	
	-- Eventids store in tabular form
	SELECT 
		CAST(items AS BIGINT) AS EventMetaId
	INTO #Tmp_Events
	FROM [dbo].[SplitBy](@EventMetaIds,',');
		 
	SELECT
		(ROW_NUMBER() OVER(ORDER BY E.[StartDate])) AS RowNumber
		,ISNULL(E.[EventMetaId],0) AS EventMetaId
		,ISNULL(E.[EventTitle],'') AS EventTitle
		,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (E.EventTimeZone,E.[StartDate]) AS StartDateWithTimeZone
		,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (E.EventTimeZone,E.[EndDate] ) AS EndDateWithTimeZone
		,(SELECT DisplayName FROM  [TSqlToolbox].[DateTimeUtil].[Timezone] a
			WHERE a.Identifier = E.EventTimeZone ) AS TimeZoneDisplayName
			
		, ISNULL(E.CreditCardFeesByInvitee,1) AS CreditCardFeesByInvitee
		, ISNULL(E.TransactionFeesByInvitee,1) AS TransactionFeesByInvitee
		--,[dbo].[Fn.EventPayPrice.Get](E.EventMetaId, 'CP', DEFAULT,DEFAULT) AS CheckOutPricewithoutDiscount		
		,[dbo].[Fn.EventBillAmount.Get](E.EventMetaId, DEFAULT,
			(CASE WHEN D.DiscountAmount <> 0 THEN D.DiscountAmount ELSE D.DiscountPercentage * E.FeeAmount/100 END)) AS CheckOutPricewithoutDiscount
		, OI.OrganizationName AS OwnerOrganizationName
		,(CASE WHEN ISNULL(OI.ProfilePhoto,'') <> '' THEN @RootURL + OI.ProfilePhoto ELSE '' END) AS OrganizationLogo
		, ISNULL(EP.DiscountAmount, @DiscountAmount) AS DiscountAmount
		,E.EventMetaGuid AS EventMetaGuid
		,ISNULL(E.[OwnerOrganizationId],0) AS OwnerOrganizationId
		,ISNULL(E.[OwnerUserID],0) AS OwnerUserID
		,ISNULL(E.[EventTypeId],0) AS EventTypeId
		,ISNULL(ET.[EventTypeName],'') AS EventType
		,ISNULL(E.[Description],'') AS [Description]
		,ISNULL(E.[Remarks],'') AS Remarks
		,[dbo].[fn.EventLocation.Get](E.EventMetaId) as Location
		,ISNULL(E.[FeeAmount],0.0) AS FeeAmount
		, E.EventTimeZone As EventTimeZone			
		,EML.LocationId as LocationId			
	INTO
		#TmpEventMeta
	FROM 
		[dbo].[EventMeta] E  WITH(NOLOCK) 
	INNER JOIN
		#Tmp_Events T
		ON T.EventMetaId = E.EventMetaId
	INNER JOIN
		[dbo].[EventType] ET WITH (NOLOCK) ON E.EventTypeId = ET.EventTypeId AND ET.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[EventMetaLocation] EML WITH (NOLOCK)
		ON E.EventMetaId = EML.EventMetaId
		AND EML.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[OrganizationInfo] OI WITH (NOLOCK)
		ON E.OwnerOrganizationId = OI.OrganizationId
	LEFT JOIN
		[dbo].[OrgPaymentSetting] OPS
		ON OPS.OrganizationId = OI.OrganizationId
	LEFT JOIN
		DiscountAppliedToEvents DE
		ON E.EventMetaId = DE.EventMetaId
	LEFT JOIN
		Discount D
		ON D.DiscountId = DE.DiscountId
	LEFT JOIN
		(SELECT top 1 EPD.EventMetaId, EP1.PaymentMethodSystemName, EP1.PaymentStatusId, EP1.EventMetaId AS ParentEventId
			,EP1.TransactionFee, EP1.CreditCardFee, EP1.CheckOutPrice, EP1.NetPayAmt, EP1.DiscountAmount
		FROM
			EventPayment EP1
		INNER JOIN
			EventPaymentDtl EPD
			ON EP1.EventPaymentId = EPD.EventPaymentId
		WHERE
			 EP1.PaidBy = @RequestingUserId) EP
		ON EP.EventMetaId = E.EventMetaId
	LEFT JOIN
		[dbo].[PaymentStatus] PS WITH (NOLOCK)
		ON EP.PaymentStatusId = PS.PaymentStatusId
	
	WHERE
		E.DeletedDate IS NULL;
		
	SELECT T.*, L.LocationName
	FROM #TmpEventMeta T
	LEFT JOIN 
		[Location] L WITH (NOLOCK)
		ON L.LocationId = T.LocationId
		AND L.DeletedDate IS NULL
	

	DROP TABLE #TmpEventMeta
	
END
