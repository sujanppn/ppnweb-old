/*
Created by:      Manoj Kumar Shrestha
Created Date:    15-Jul-2017
Desc:            To Get Data From [dbo].[MessageTemplate], EmailAccount 
Test: 
EXEC [dbo].[sp.MessageTemplate.GetDetail]
@Id = 0
,@Name = ''
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

CREATE PROCEDURE [dbo].[sp.MessageTemplate.GetDetail]
(
	@Id INT = 0
	,@Name NVARCHAR(200) = ''
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	
	WITH TMP_TBL AS
	(
	SELECT
	(ROW_NUMBER() OVER(ORDER BY M.[Id]))  AS RowNumber
	,M.Id
	FROM
	[dbo].[MessageTemplate] M WITH(NOLOCK)
	WHERE 
		(ISNULL(@Id,0) = 0 OR M.Id = @Id)
		AND (ISNULL(@Name,'') = '' OR M.Name = @Name)
	)
	SELECT
		RowNumber
		,ISNULL(M.[Id],0) AS Id
		,ISNULL(M.[Name],'') AS Name
		,ISNULL(M.[BccEmailAddresses],'') AS BccEmailAddresses
		,ISNULL(M.[Subject],'') AS Subject
		,ISNULL(M.[Body],'') AS Body
		,ISNULL(M.[IsActive],1) AS IsActive
		,ISNULL(M.[EmailAccountId],0) AS EmailAccountId
		,E.Email
		,E.DisplayName
		,E.Host
		,E.Port
		,E.Username
		,E.Password
		,E.EnableSSl
		,E.UseDefaultCredentials	
	FROM 
		TMP_TBL T
	INNER JOIN 
		[dbo].[MessageTemplate] M  
		WITH(NOLOCK) ON M.Id = T.Id
	INNER JOIN
		[dbo].[EmailAccount] E 
		ON E.Id = M.EmailAccountId
	

	 
END
