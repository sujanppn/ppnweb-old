-- =============================================
-- Author:		KRISHNA PRASAD BELBASE
-- Create date: 2017-12-28
-- Description:	GET GROUP  MEMBER LIST
/*
      EXEC [dbo].[GroupMemberList.Get]
	 @RequestingUserId =6,
	@ChatId =6
*/
/*
Updated By: Manoj Kumar Shrestha
Change Log Date: 31-Dec-2018
Desc: IsChatAdmin selected
*/
-- =============================================
ALTER PROCEDURE [dbo].[GroupMemberList.Get]
(
    @RequestingUserId INT,
	@ChatId BIGINT
)	
AS
BEGIN
	SET NOCOUNT ON;
	
	SELECT 
		CM.UserId, 
		UP.UserName, 
		UP.FullName AS Name,
		UP.UserProfileImage AS UserImage,
		LastSeenId,
		LastSeenDate ,
		CAST((CASE WHEN CA.ChatAdminId IS NOT NULL THEN 1 ELSE 0 END) AS BIT) IsChatAdmin
	FROM 
		ChatMember CM
	INNER JOIN 
		VW_UserProfile UP 
		ON (UP.UserId=CM.UserId) 
	LEFT JOIN
		dbo.ChatAdmin CA
		ON CA.ChatId = CM.ChatId
		AND CA.UserId = CM.UserId
	WHERE 
		CM.ChatId = @ChatId 
		AND CM.DeletedDate IS NULL
	ORDER BY UP.FullName
   
END
