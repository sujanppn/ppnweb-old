/* get the child list

Created by:      Manoj Kumar Shrestha
Created Date:    30-Oct-2017
Desc:            

Test:
EXEC [dbo].[sp.Parent.GetChildList]
    @RequestingUserId	= 1280
	,@RequestedBy = 'player'
	
EXEC [dbo].[sp.Parent.GetChildList]
    @RequestingUserId	= 7633
	,@RequestedBy = 'parent'
*/

ALTER PROCEDURE [dbo].[sp.Parent.GetChildList]
(
	@RequestingUserId	INT
	,@RequestedBy 	VARCHAR(10) = 'parent'  -- 'parent', 'player'
)
AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	
	/*SELECT UI.UserId, (UPPER(UI.LastName) + ', ' + UPPER(LEFT([UI].[FirstName], 1)) + RIGHT([UI].[FirstName], LEN([UI].[FirstName]) - 1)) UserFullName
	, UI.UserName, UI.UserEmail,PPM.MapId 
	FROM
		UserInfo UI
	INNER JOIN
		ParentPlayerMap PPM
		ON UI.UserId = (CASE WHEN @RequestedBy = 'parent' THEN PPM.PlayerUserId WHEN @RequestedBy = 'player' THEN PPM.ParentUserId END)  
	WHERE
		(CASE WHEN @RequestedBy = 'parent' THEN PPM.ParentUserId WHEN @RequestedBy = 'player' THEN PPM.PlayerUserId END) = @RequestingUserId
		AND PPM.CancelledDate IS NULL;*/
		
	SELECT 
	null MapId, UI.UserId, (UPPER(COALESCE(UI.LastName,PPR.LastName)) + ', ' + UPPER(LEFT(COALESCE([UI].[FirstName], PPR.FirstName), 1)) 
	 + RIGHT(COALESCE([UI].[FirstName],PPR.FirstName) , LEN(COALESCE([UI].[FirstName], PPR.FirstName)) - 1)) UserFullName
	, UI.UserName, PPR.UserEmail, PPR.RequestStatus, PPR.RequestGUID AS RequestGUID
	FROM
		ParentToPlayerRequest PPR
	LEFT JOIN
		UserInfo UI
		ON UI.UserId = (CASE WHEN @RequestedBy = 'parent' AND PPR.IsRequestedByParent = 1 THEN PPR.RequestedTo
							WHEN @RequestedBy = 'parent' AND PPR.IsRequestedByParent = 0 THEN PPR.RequestedBy
							WHEN @RequestedBy = 'player' AND PPR.IsRequestedByParent = 1 THEN PPR.RequestedBy
							WHEN @RequestedBy = 'player' AND PPR.IsRequestedByParent = 0 THEN PPR.RequestedTo
							END)
	WHERE
		(CASE WHEN @RequestedBy = 'parent' AND PPR.IsRequestedByParent = 1 THEN PPR.RequestedBy
		WHEN @RequestedBy = 'parent' AND PPR.IsRequestedByParent = 0 THEN PPR.RequestedTo
		WHEN @RequestedBy = 'player' AND PPR.IsRequestedByParent = 1 THEN PPR.RequestedTo
		WHEN @RequestedBy = 'player' AND PPR.IsRequestedByParent = 0 THEN PPR.RequestedBy
		END) = @RequestingUserId
		AND (PPR.RequestStatus IS NULL OR PPR.RequestStatus <> 'joined')
	UNION
	SELECT  PP.MapId,UI.UserId , UI.FullName AS UserFullName, U.UserName, UI.UserEmail, 'joined' AS RequestStatus, NULL AS RequestGUID
	FROM	   
		dbo.ParentPlayerMap PP
	INNER JOIN
		dbo.VW_UserProfile UI
		ON UI.UserId = (CASE WHEN @RequestedBy = 'parent' THEN PP.PlayerUserId ELSE PP.ParentUserId END)
    INNER JOIN
	   dbo.UserInfo U
	   ON U.UserId = UI.UserId
	WHERE
		(CASE WHEN @RequestedBy = 'parent' THEN PP.ParentUserId ELSE PP.PlayerUserId END) = @RequestingUserId
		AND PP.CancelledDate IS NULL
END;