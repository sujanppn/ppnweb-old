
/* THIS PROCEDURE IS USED TO GET Module available for requesting User
(If Coach is requesting Organization wise get the available module) 
(for now OrgLicense only is done)
Created by:      Manoj Kumar Shrestha
Created Date:    13-Jul-2016
Desc:            get data from [dbo].[OrgLicenseDtl]
Test: 
DECLARE @LookupJSON VARCHAR(MAX)
EXEC [dbo].[sp.UserAvailableModule.GetJSON]
	@OrganizationId = 13
	,@RequestingUserId	 = 0
	,@LookupJSON  = @LookupJSON OUTPUT

SELECT @LookupJSON AS AvailableModule
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.UserAvailableModule.GetJSON]
(
	@OrganizationId	INT = 0
	,@RequestingUserId	INT = 0
	,@LookupJSON VARCHAR(MAX) OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @CurDate DATE = CAST(GETUTCDATE() AS DATE);
	
	--SET @LookupJSON = '';
	--SET @LookupJSON += '"AVAILABLEMODULE" : [';
	
	
	
	-- CHECKING THE OrgLicense and module available for Organization
	SELECT 
			@LookupJSON  =  
	(SELECT  '{"LicenseTypeId":' + CAST (VL.LicenseTypeId AS VARCHAR(10)) + ' ,'
		+ '"LicenseTypeName":"' + LT.LicenseTypeName +'" ,'
		+ '"LicenseSubTypeId":' + CAST (VL.LicenseSubTypeId AS VARCHAR(10)) + ' ,'
		+ '"LicenseSubTypeName":"' + LST.LicenseSubTypeName +'" ,'
		+ '"AVAILABLEMODULE" : [' +	
		ISNULL(SUBSTRING(
	(SELECT ', '
		+ '{"LicenseModuleId":' + CAST (LM.LicenseModuleId AS VARCHAR(10)) + ' ,'
		+ '"LicenseModuleLookup":"' + LM.LookUPName +'" }'
	FROM
		[dbo].[LicenseModuleMap] LMM WITH (NOLOCK)
	INNER JOIN
		[dbo].[LicenseModule] LM WITH (NOLOCK)
		ON LM.LicenseModuleId = LMM.LicenseModuleId
	WHERE
		LMM.LicenseTypeId = VL.LicenseTypeId
		AND LMM.LicenseSubTypeId = VL.LicenseSubTypeId
		AND LMM.IsActive = 1
		AND LM.IsActive = 1
	FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),2,200000),'')
	FROM
		VWOrgLicense VL
	INNER JOIN
		[dbo].[LicenseType] LT WITH (NOLOCK)
		ON LT.LicenseTypeId = VL.LicenseTypeId
	INNER JOIN
		[dbo].[LicenseSubType] LST WITH (NOLOCK)
		ON LST.LicenseSubTypeId = VL.LicenseSubTypeId 
	WHERE
		VL.OrganizationId = @OrganizationId
		AND LT.IsActive = 1
		AND LST.IsActive = 1
		);
	
	SET @LookupJSON += '}]';
	
	-- Finally Add Start & End Tags to Lookup JSON
	SET @LookupJSON = '{' + @LookupJSON + '}'
	
END;