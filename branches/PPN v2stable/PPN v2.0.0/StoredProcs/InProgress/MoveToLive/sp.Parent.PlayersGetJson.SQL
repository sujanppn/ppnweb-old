/*THIS PROCEDURE IS USED TO GET child player List
@Created By: Manoj Kumar Shrestha
Created Date: 20-Nov-2017
Test: 
	DECLARE @LookupJSON VARCHAR(MAX)

	EXEC [dbo].[sp.Parent.PlayersGetJson] 
		@ParentUserId = 1046
		,@LookupJSON = @LookupJSON OUTPUT

	SELECT @LookupJSON
*/

/*
Updated By: 
Change Log Date: 
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.Parent.PlayersGetJson]
(
	@ParentUserId		INT
	,@LookupJSON VARCHAR(MAX) OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurDate DATETIME = GETUTCDATE();
	
	SET @LookupJSON = '';
	SET @LookupJSON += '"PLAYERLIST" : [';
	
	SELECT 		
	@LookupJSON  +=  ISNULL(STUFF(
		(SELECT ',' 
					+ '{"UserId":' + CAST(A.PlayerUserId AS VARCHAR(10)) + ','
					+ '"PlayerFullName":"' + A.PlayerFullName+ '",'
					+ '"SPORTSLIST":[' 
						+ ISNULL(STUFF(( SELECT ',' + '{"SportsId":' + CAST(ST.SportsId AS VARCHAR(3)) + ','
													+ '"SportsName":"'+ ST.SportsName + '"}'
											FROM
												dbo.PlayerDraft PD
											INNER JOIN
												dbo.SportsType ST
												ON ST.SportsId = PD.SportsId
											WHERE PD.UserId = A.PlayerUserId
												AND PD.DeletedDate IS NULL
											GROUP BY ST.SportsId, ST.SportsName
											FOR XML PATH(''), root('MyString'), type 
										).value('/MyString[1]','varchar(max)'),1,1,''),'') + ']}'				
					
		FROM
			(SELECT UI.UserId AS PlayerUserId, UI.FullName AS PlayerFullName, 'joined' AS RequestStatus, NULL AS IsRequestedByParent
			FROM	   
				dbo.ParentPlayerMap PP
			INNER JOIN
				dbo.VW_UserProfile UI
				ON UI.UserId = PP.PlayerUserId
			WHERE
				PP.ParentUserId = @ParentUserId
				AND PP.CancelledDate IS NULL
			/*UNION
			SELECT  UI.UserId AS PlayerUserId
			, (CASE WHEN UI.UserId IS NULL 
				THEN UI.FullName ELSE (UPPER(PR.LastName)+', '+UPPER(LEFT(PR.FirstName, 1)) + RIGHT(PR.FirstName, LEN(PR.FirstName) - 1)) END) AS PlayerFullName	
			  , (CASE WHEN PR.RequestStatus IS NULL THEN 'requested' ELSE PR.RequestStatus END) AS RequestStatus
			  , (CASE WHEN PR.RequestStatus = 'joined' THEN NULL ELSE IsRequestedByParent END) AS 	IsRequestedByParent							
			FROM ParentToPlayerRequest PR
			LEFT JOIN
				dbo.VW_UserProfile UI
				ON UI.UserEmail = PR.UserEmail
			WHERE
				PR.RequestedBy = (CASE WHEN PR.IsRequestedByParent = 1 THEN @ParentUserId END)
			UNION
			SELECT UI.UserId AS PlayerUserId, UI.FullName
			  , (CASE WHEN PR.RequestStatus IS NULL THEN 'requested' ELSE PR.RequestStatus END) AS RequestStatus
			  ,(CASE WHEN PR.RequestStatus = 'joined' THEN NULL ELSE IsRequestedByParent END) AS 	IsRequestedByParent	 	
			FROM	  
			   ParentToPlayerRequest PR
			INNER JOIN
				UserInfo UI1
				ON UI1.UserEmail = PR.UserEmail
				AND PR.IsRequestedByParent = 0
				AND UI1.UserId = @ParentUserId
			INNER JOIN
				 dbo.VW_UserProfile UI
				ON PR.RequestedBy = UI.UserId*/) A
		FOR XML PATH(''), root('MyString'), type 
		).value('/MyString[1]','varchar(max)'),1,1,''),'');
		
	SET @LookupJSON += ']';
	
	-- Finally Add Start & End Tags to Lookup JSON
	SET @LookupJSON = '{' + @LookupJSON + '}'
END;