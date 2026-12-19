
/* Check requesting user is parent of not
@Created By: Manoj Kumar Shrestha
Created Date: 05-Dec-2017
Test: 

DECLARE @IsParent BIT
EXEC [dbo].[sp.IsParent.check]
	 @UserId  = 335
	,@RequestingUserId = 1046
	,@IsParent = @IsParent OUTPUT
	
SELECT @IsParent IsParent

*/

/*
Updated By: 	
Change Log Date: 
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.IsParent.check]
(
	@UserId				INT = NULL
	,@RequestingUserId		INT =  NULL
	,@IsParent BIT = NULL OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	SET @IsParent = CAST(0 AS BIT);
	
	IF EXISTS (SELECT 1 FROM dbo.ParentPlayerMap
				WHERE
					ParentUserId = @RequestingUserId
					AND PlayerUserId = @UserId
					AND CancelledDate IS NULL)
	BEGIN
		SET @IsParent = CAST(1 AS BIT);
	END;

END;