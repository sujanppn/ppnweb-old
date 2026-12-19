/* search the user using useremail or username

Created by:      Manoj Kumar Shrestha
Created Date:    27-Oct-2017
Desc:            

Test:
EXEC [dbo].[sp.UserInfo.Search]
    @SearchText	 = 'gno'
	,@RequestingUserId	= 1
*/

ALTER PROCEDURE [dbo].[sp.UserInfo.Search]
(
	@SearchText		VARCHAR(300) = ''
	,@RequestingUserId	INT
)
AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	
	SELECT UI.UserId, (UPPER(UI.LastName) + ', ' + UPPER(LEFT([UI].[FirstName], 1)) + RIGHT([UI].[FirstName], LEN([UI].[FirstName]) - 1)) UserFullName
	, UI.UserName, UI.UserEmail , EI.EditionCategoryName AS UserType
	FROM
		UserInfo UI
	INNER JOIN
		EditionCategory EI
		ON EI.EditionCategoryId  = UI.EditionCategoryId
	WHERE
		UI.UserName LIKE '%' + @SearchText + '%'
		OR UI.UserEmail LIKE '%' + @SearchText + '%'
	
	

END;