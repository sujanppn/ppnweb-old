
/*THIS PROCEDURE IS USED TO GET General List
@Created By: Manoj Kumar Shrestha
Created Date: 25-Mar-20015
Test: 

	DECLARE @LookupJSON VARCHAR(MAX)

	EXEC [dbo].[sp.GeneralLookupBySportsId.GetJSON] 
		@SportsId = 1
		,@LookupForCSV = 'ALL'
		,@LookupJSON = @LookupJSON OUTPUT

	SELECT @LookupJSON
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.GeneralLookupBySportsId.GetJSON]
(
	@SportsId INT = NULL
	,@LookupForCSV VARCHAR(500) = 'ALL'
	,@LookupJSON VARCHAR(MAX) OUTPUT
)
AS
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	SET @LookupForCSV = UPPER(RTRIM(@LookupForCSV));
	SET @LookupJSON = '';
	
	-- SELECTING INPUT PARAMTER FOR SEARCH
	SELECT 
		items
	INTO #LookupList
	FROM [dbo].[SplitBy](@LookupForCSV,',');	
	
	
	-- CHECKING FOR INPUT PARAMETER 'AGEGROUP'
	IF EXISTS (SELECT 1 FROM #LookupList WHERE items IN ('AGEGROUP','ALL'))
	BEGIN
		-- Fill for AGEGROUP
		SET @LookupJSON += ', "AGEGROUP" : ['
		
		SELECT 		
		@LookupJSON  +=  ISNULL(SUBSTRING(
			(SELECT ',' 
						+ '{"Id":' +  CAST( A.GroupId AS VARCHAR(4)) +',' 
						+ '"Value":' + '"' + ISNULL(A.GroupName,'') +  '",'
						+ '"UptoAge":' + '' + CAST(A.[UptoAge] AS VARCHAR(4)) + ' }'
			FROM [dbo].[AgeGroup] A WITH(NOLOCK)
			WHERE
				A.IsActive = 1
				AND  A.DeletedDate IS NULL
			ORDER BY A.GroupName,[UptoAge]
			FOR XML PATH('') , root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),2,200000),'');
		
		SET @LookupJSON += ']';
	END ;  	-- AGEGROUP END IF
	

	IF Substring(@LookupJSON,1,1) = ','
	BEGIN
		SET @LookupJSON = STUFF(@LookupJSON,1,1,'');
	END;
	
	SET @LookupJSON = '{' + @LookupJSON + '}'

END; -- END OF PROCEDURE




