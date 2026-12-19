
GO
/****** Object:  StoredProcedure [dbo].[sp.BankAccount.Get]    Script Date: 2/23/2017 10:08:07 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
/*
Created by:      Abin
Created Date:    2/16/2017
Desc:            To Get Data From [dbo].[BankAccount] 
Test: 
EXEC [dbo].[sp.BankAccount.Get] 
@BankAccountId = 0 
,@OrganizationId = 2
,@RequestingUserId = 3
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

CREATE PROCEDURE [dbo].[sp.BankAccount.Get]
(
	@BankAccountId INT = 0
	,@OrganizationId INT = 0
	,@RequestingUserId INT = 0
) AS 
BEGIN
	SELECT
		ISNULL(B.[BankAccountId],0) AS BankAccountId
		,ISNULL(B.[AccountName],'') AS AccountName
		,ISNULL(B.[AccountNumber],'') AS AccountNumber
		,ISNULL(B.[RoutingNumber],'') AS RoutingNumber
		,ISNULL(B.[BankName],'') AS BankName
		,ISNULL(B.[Address],'') AS Address
		,ISNULL(B.[CountryId],'') AS CountryId
		,ISNULL(CN.[CountryName],'') AS CountryName
		,ISNULL(B.[StateId],'') AS StateId
		,ISNULL(ST.[StateName],'') AS StateName
		,ISNULL(B.[City],'') AS City
		,ISNULL(B.[ZipCode],'') AS ZipCode
		,ISNULL(B.[PhoneNumber],'') AS PhoneNumber
		,ISNULL(B.[OrganizationId],0) AS OrganizationId
	FROM 
		[dbo].[BankAccount] B  WITH(NOLOCK)
	LEFT JOIN
		[dbo].[Country] CN WITH(NOLOCK) ON B.CountryId = CN.CountryId
	LEFT JOIN
		[dbo].[StateProvince] ST WITH(NOLOCK) ON B.StateId = ST.StateId
	WHERE 
		(ISNULL(@BankAccountId,0) = 0 OR B.BankAccountId = @BankAccountId)
		AND B.DeletedDate IS NULL

END
