/*
Created By: mahesh thakur
Created ON: 3/12/2015

Desc: Get Lookup values while editing Coach details.

DECLARE @LookupJSON VARCHAR(MAX)

EXEC [dbo].[sp.OrgCoach.GetCoachTitleJSON] 
	@LookupForCSV = 'ALL'
	,@LookupJSON = @LookupJSON OUTPUT
	--,@OrganizationId = 2

SELECT @LookupJSON

*/
/*	
@Updated By :
Updated Date:
Changed Remarks :
*/



ALTER PROCEDURE [dbo].[sp.OrgCoach.GetCoachTitleJSON]
(
	@OrganizationId		INT = 0
	,@SportsId			INT = 0
	,@CoachId			INT = 0
	,@LookupForCSV VARCHAR(500) = 'ALL'
	,@LookupJSON VARCHAR(MAX) OUTPUT
)
AS
BEGIN
	SET @LookupForCSV = UPPER(RTRIM(@LookupForCSV))
	SET @LookupJSON = ''
	DECLARE @VSportsId INT

	IF ISNULL(@SportsId,0) <> 0
		BEGIN
		-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
		SET NOCOUNT ON;

			SET @VSportsId = @SportsId;
		END;

	IF ISNULL(@OrganizationId,0)<> 0 AND ISNULL(@SportsId,0) = 0 
		BEGIN
			SELECT @VSportsId = DefaultSportsId 
			FROM 
				[dbo].[OrganizationInfo] WITH (NOLOCK)
			WHERE OrganizationId = @OrganizationId;
		END;
	
		print 'sportsid'
		print @VSPortsId
		--PRINT 'SportsId'+cast(@VSportsId as varchar(10));
	


	SELECT 
		items
	INTO #LookupList
	FROM [dbo].[SplitBy](@LookupForCSV,',')

	-- Fill for Organization Coach Title
	-- & Close It
	SET @LookupJSON += '"COACHTITLE" : ['
	IF EXISTS (SELECT 1 FROM #LookupList WHERE items IN ('COACHTITLE','ALL'))
		BEGIN
			SELECT 
		
			@LookupJSON  +=  ISNULL(SUBSTRING(
				(SELECT ',' 
							+ '{"Id":'  + CAST( [CoachTitleId] AS VARCHAR(4)) +',' 
							+ '"Value":' + '"' + [CoachTitle] +'",' 
							+ '"ShortName":' + '"' + [ShortName] + '" }'
				FROM [dbo].[CoachTitle] WITH(NOLOCK)
				WHERE DeletedDate IS NULL
				ORDER BY [CoachTitle]
				FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),2,200000),'')
		END
	SET @LookupJSON += ']'

	-- Finally Add Start & End Tags to Lookup JSON

	SET @LookupJSON = '{' + @LookupJSON + '}'
END





