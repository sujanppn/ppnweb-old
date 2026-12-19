/* THIS PROCEDURE IS USED TO get list of Organization name, domain and paymentsystem 
Created by:      Manoj Kumar Shrestha
Created Date:    30-Sep-2016
Desc:             [dbo].[OrganizationInfo] 
Test: 

EXEC [dbo].[sp.OrgPaymentEnable.GetList]
	@OrganizationName  = ''
	,@RequestingUserId = 0
	,@PageNumber	 = 1
	,@PageSize		 = 20
	,@ShowAll	 = 1

*/

/*
Updated By:
Change Log Date: 
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.OrgPaymentEnable.GetList]
(
	@OrganizationName	VARCHAR(200) = NULL
	,@RequestingUserId	INT = 0
	,@PageNumber INT = 1
	,@PageSize INT = 1
	,@ShowAll INT = 1
	
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @TotalRecords INT;
	
	IF @OrganizationName IS NULL
		SET @OrganizationName = ''
	
	SELECT OI.OrganizationId AS OrganizationId, OI.OrganizationName AS OrgName
	, OI.PPNDomain AS OrgDomain, ISNULL(OPS.EnableLicenseFee,0) AS EnableLicenseFee
	,ISNULL(OPS.EnableOrgMembershipFee,0) AS EnableOrgMembershipFee,  ISNULL(OPS.EnableEventFee,0) AS EnableEventFee
	,ISNULL(OPS.EnableStationReservation,0) AS EnableStationReservation, ISNULL(OPS.EnableCashNCheque,0) AS EnableCashNCheque
	,ISNULL(OT.IsActive, CAST(0 AS BIT)) AS EnableOrgAccessToken
	FROM
		[dbo].[OrganizationInfo] OI WITH (NOLOCK)
	LEFT JOIN
		[dbo].[OrgPaymentSettingByPPN] OPS WITH (NOLOCK)
		ON OPS.OrganizationId = OI.OrganizationId
	LEFT JOIN
		dbo.OrgAccessToken OT
		ON OT.OrganizationId = OI.OrganizationId
	WHERE
		OrganizationName LIKE '%' + @OrganizationName + '%'
		AND DeletedDate IS NULL
	ORDER BY OrganizationName;
	
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) 
	FROM 
		[dbo].[OrganizationInfo] WITH (NOLOCK)
	WHERE
		OrganizationName LIKE '%' + @OrganizationName + '%'
		AND DeletedDate IS NULL;

	IF (ISNULL(@ShowAll,0) <> 1)
	BEGIN
		 SELECT
			 @PageNumber AS PageNumber
			 ,@PageSize AS PageSize
			 ,@TotalRecords AS TotalRecords
			 ,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END
	
END;