
/*THIS PROCEDURE IS USED TO GET LOOKUP FOR THE KPM
@Created By: Manoj Kumar Shrestha
Created Date: 31-Dec-20015
Test: 

	DECLARE @LookupJSON VARCHAR(MAX)

	EXEC [dbo].[Kpm.Lookup.GetJSON] 
		@KpmTypeId = 3
		,@SportsId = 0
		,@KpmSubTypeId = 1
		,@LookupForCSV = 'ALL'
		,@LookupJSON = @LookupJSON OUTPUT

	SELECT @LookupJSON
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.UserPermittedModule.get]
(
	@UserId			INT
	,@OrganizationId INT = 0
	,@LookupForCSV VARCHAR(500) = 'ALL'
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT	
	,@LookupJSON VARCHAR(MAX) OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	SET @LookupForCSV = UPPER(RTRIM(@LookupForCSV));
	SET @LookupJSON = '';
	
	-- IF user is coach
	IF EXISTS (SELECT 1 FROM [dbo].[UserInfo] UI WITH (NOLOCK)
				INNER JOIN
					[dbo].[EditionCategory] E WITH (NOLOCK)
					ON UI.EditioncategoryId = E.EditionCategory
				WHERE
					UI.UserId = @UserId
					AND E.ShortName = 'CO'
					AND UI.DeletedDate IS NOT NULL)
	BEGIN
		IF ISNULL(@OrganizationId,0) = 0 
		BEGIN
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Please choose the Organization';
			RETURN;
		END;
		ELSE
		BEGIN
			-- IF NOT ORGANIZATION COACH
			IF NOT EXISTS (SELECT 1 FROM [OrganizationCoach] WITH (NOLOCK)
							WHERE OrganizationId = @OrganizationId
							AND UserId = @UserId
							AND DeletedDate IS NULL)
			BEGIN
				SET @MsgType = 'ERROR'
				SET @MsgText = 'You are not a coach of Organization';
				RETURN;
			END;
			ELSE
			BEGIN
				
			END;
			
		END;
	
	END;
	
	
	