
/*
Created by:      Sunil
Created Date:    5/5/2017
Desc:            To Get Data From [dbo].[CardNumber] 
Test: 
DECLARE @MsgType varchar(20),@MsgText VARCHAR(100)
EXEC [dbo].[sp.CardNumber.Get]
	@Id = 0
	,@UserId = 0
	,@OrganizationId = 0
	,@IsSystemRequest  = 0
	,@RequestingUserId  = 0
	,@MsgType  = @MsgType  OUTPUT
	,@MsgText   = @MsgText OUTPUT
SELECT @MsgType AS MsgType, @MsgText AS MsgText

*/

/*
Updated By: Manoj Kumar Shrestha
Change Log Date: 12-May-2017 
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.CardNumber.Get]
(
	@Id INT = 0
	,@UserId INT = 0
	,@OrganizationId INT = 0
	,@IsSystemRequest BIT = 0
	,@RequestingUserId INT = 0
	,@MsgType VARCHAR(10) = NULL OUTPUT
	,@MsgText VARCHAR(100)  = NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @IsParent BIT
	
	SET @MsgType = 'ERROR';
	SET @MsgText = 'ERROR';
	
	
	IF ISNULL(@Id,0) = 0 AND ISNULL(@UserId,0) = 0
	BEGIN
		SET @MsgType = 'ERROR';
		SET @MsgText = 'User or cardId not selected'
		RETURN;
	END;
		
	EXEC [dbo].[sp.IsParent.check]
		 @UserId  = @UserId
		,@RequestingUserId = @RequestingUserId
		,@IsParent = @IsParent OUTPUT
	
	IF ISNULL(@Id,0) <> 0
	BEGIN
		SELECT @UserId = UserId FROM CardNumber WITH (NOLOCK)
		WHERE
			Id = @Id;
	END;
	
	IF @UserId <> @RequestingUserId AND ISNULL(@IsSystemRequest,0) = 0 AND @IsParent <> 1
	BEGIN
		SET @MsgType = 'ERROR';
		SET @MsgText = 'You are not authorized to get card information'
		RETURN;
	END;
	
	
	SELECT
		ISNULL(C.[Id],0) AS Id
		,ISNULL(C.[CardType],'') AS CardType
		,ISNULL(C.[CardName],'') AS CardName
		,ISNULL(C.[CardNumber],'') AS CardNumber
		,ISNULL(C.[MaskedCreditCardNumber],'') AS MaskedCreditCardNumber
		,ISNULL(C.[CardCvv2],'') AS CardCvv2
		,ISNULL(C.[CardExpirationMonth],'') AS CardExpirationMonth
		,ISNULL(C.[CardExpirationYear],'') AS CardExpirationYear
		,ISNULL(C.[UserId],0) AS UserId
		,C.[CreatedOnUtc] AS CreatedOnUtc
		,C.[UpdateOnUtc] AS UpdateOnUtc
		,C.CardExpireDate AS CardExpireDate
		,C.CardExpireNotificationCnt AS CardExpireNotificationCnt
		,ISNULL(C.[OrganizationId],0) AS OrganizationId
		,C.BillingAddressId AS BillingAddressId
		,A.FirstName AS FirstName 
		, A.LastName AS LastName
		, A.Email AS Email
		, A.City AS City
		,A.ZipCode AS ZipPostalCode
		,OI.OrganizationName AS Company
		, Co.CountryName As Country
		,S.StateName AS StateProvince
		,S.Abbreviation AS StateProvinceAbbreviation
	FROM 
		[dbo].[CardNumber] C  WITH(NOLOCK) 
	LEFT JOIN
		[dbo].[Address] A WITH (NOLOCK)
		ON C.BillingAddressId = A.AddressId
		AND	A.AddressType IS NOT NULL
		AND A.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[OrganizationInfo] OI WITH (NOLOCK)
		ON A.OrganizationId = OI.OrganizationId
		AND OI.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[Country] Co WITH (NOLOCK)
		ON A.CountryId = Co.CountryId
		AND Co.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[StateProvince] S WITH (NOLOCK)
		ON A.StateId = S.StateId
		AND S.DeletedDate IS NULL
	WHERE
		C.UserId = @UserId
		AND C.OrganizationId IS NULL
		
	SET @MsgType = 'OK';
	SET @MsgText = 'OK';

END
