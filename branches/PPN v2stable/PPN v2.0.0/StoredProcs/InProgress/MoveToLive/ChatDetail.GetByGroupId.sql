
-- =============================================
-- Author:		Abin
-- Create date: 3/21/2018
-- Description:	Getting chat detail by event/team/group id
-- =============================================
/* 

EXEC [dbo].[ChatDetail.GetByGroupId]
@RequestingUserId = 3,
@GroupId = 0,
@GroupType = 'E'
	
*/

ALTER PROCEDURE [dbo].[ChatDetail.GetByGroupId] 
(
	@RequestingUserId      	INT = NULL,
	@GroupId				BIGINT,
	@GroupType				CHAR(1) = ''
)								
AS
BEGIN
	SET NOCOUNT ON;
	
	SELECT 
		ChatId, 
		GroupName 
	FROM 
		[PPNChat].[dbo].[Chat]
	WHERE 
		GroupId = @GroupId 
		AND GroupType = @GroupType
	
END