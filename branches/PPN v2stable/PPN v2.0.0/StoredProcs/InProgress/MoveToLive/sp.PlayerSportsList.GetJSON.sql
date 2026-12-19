/* THIS PROCEDURE IS USED TO FETCH Player (user type) Sports Info
@Created By: Manoj Kumar Shrestha
Created Date: 29-Feb-2016

Test: 
DECALRE @LookupJSON VARCHAR(MAX)
EXEC [dbo].[sp.PlayerSportsList.GetJSON]
	@UserId = 10
	,@RequestingUserId = 0
	,@LookupJSON = @LookupJSON OUTPUT
	
SELECT @LookupJSON 
	
@Updated By :
Updated Date :
Changed Remarks :
*/

ALTER PROCEDURE [dbo].[sp.PlayerSportsList.GetJSON]
(
	@UserId		INT
	,@RequestingUSerId INT = 0
	,@LookupJSON VARCHAR(MAX) OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurDate DATE = GETUTCDATE();
	
	SET @LookupJSON = '';
	
	-- if user is player category
	IF EXISTS (SELECT 1 FROM [dbo].[UserInfo] UI WITH (NOLOCK)
				INNER JOIN [dbo].[EditionCategory] EC WITH (NOLOCK)
					ON UI.EditionCategoryId = EC.EditionCategoryId
				WHERE UI.UserId = @UserId
				AND	EC.ShortName = 'PL')
	BEGIN
		SET @LookupJSON += '"SportsList" : [';
	
		-- IF PLAYER FILL UPS SPORTS INFO
		IF EXISTS (SELECT 1 FROM [dbo].[PlayerDraft] WITH (NOLOCK)
					WHERE UserId = @UserId
					AND DeletedDate IS NULL)
		BEGIN
			SELECT 		
			@LookupJSON  +=  ISNULL(SUBSTRING(
				(SELECT ',' 
							+ '{"SportsId":' +  CAST( PD.SportsId AS VARCHAR(10)) +',' 
							+ '"SportsName":' + '"' + ST.SportsName +  '" ,'
							+ '"LookupName":' + '"' + ST.DefSportsId  +  '" ,'
							+ '"IsPrimary":'  + (CASE WHEN PD.SportsId = UP.SportsId THEN 'true' ELSE 'false' END) +  '}'
				FROM [dbo].[PlayerDraft] AS PD WITH(NOLOCK)
				INNER JOIN 
					[dbo].[SportsType] AS ST WITH(NOLOCK)
					ON PD.SportsId = ST.SportsId
				INNER JOIN 
					[dbo].[UserProfile] UP WITH (NOLOCK)
					ON UP.UserId = PD.UserId
				WHERE PD.UserId = @UserId 
				AND PD.DeletedDate IS NULL
				AND UP.DeletedDate IS NULL
				ORDER BY ST.SportsName
				FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),2,200000),'');
		END;
		ELSE
		BEGIN
			SELECT @LookupJSON  +=  ISNULL(SUBSTRING(
				(SELECT ',' 
							+ '{"SportsId":' +  CAST( UP.SportsId AS VARCHAR(10)) +',' 
							+ '"SportsName":' + '"' + ST.SportsName +  '" ,'
							+ '"LookupName":' + '"' + ST.DefSportsId  +  '" ,'
							+ '"IsPrimary":'  + 'true' +  '}'
				FROM [dbo].[UserProfile] UP WITH(NOLOCK)
				INNER JOIN 
					[dbo].[SportsType] AS ST WITH(NOLOCK)
					ON UP.SportsId = ST.SportsId
				WHERE UP.UserId = @UserId 
				AND UP.DeletedDate IS NULL
				ORDER BY ST.SportsName
				FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),2,200000),'');
		END;
		
		SET @LookupJSON += ']';
		
		-- Finally Add Start & End Tags to Lookup JSON
		SET @LookupJSON = '{' + @LookupJSON + '}'
	END;
END; -- END OF PROCEDURE;

	
	