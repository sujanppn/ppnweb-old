
/* THIS FUNCTION IS USED TO GET ONE COACH OF THE SEASONTEAM ON PRIORITY BASIS
@Created By: Manoj Kumar Shrestha
Created Date: 15-APR-2015 

Test: 

select [dbo].[Fn.FindTeamCoach] (1,'COACHID') AS CoachName

*/
/*	
@Updated By : Manoj Kumar Shrestha	
Updated Date : 03-Jan-2016
Changed Remarks : UserId and CoachId return function is added
*/

--@ReturnValue = 'NAME' RETURNS USERNAME, @ReturnValue = 'EMAIL' RETURNS USEREMAIL, @ReturnValue = 'COACHID' RETURNS COACHID
--@ReturnValue = 'USERID' RETURNS USERID
ALTER FUNCTION [dbo].[Fn.FindTeamCoach]
(
	@SeasonTeamId INT
	,@ReturnValue VARCHAR(10)  
)
RETURNS VARCHAR(200)
AS
BEGIN
	DECLARE @CoachId INT, @CoachName VARCHAR(100),@CoachEmail VARCHAR(200), @ReturnVal VARCHAR(200) ;
	DECLARE  @UserId INT;
	
	SET @CoachId = ( SELECT TOP 1 CoachId
	FROM 
		[dbo].[SeasonTeamCoach] STC WITH (NOLOCK)
	WHERE 
		SeasonTeamId = @SeasonTeamId
		AND CoachTitle = 'HC'
		AND DeletedDate IS NULL)
		
	IF ISNULL( @CoachId,0) = 0
		BEGIN
			SET @CoachId =  (SELECT TOP 1 CoachId
			FROM 
				[dbo].[SeasonTeamCoach] STC WITH (NOLOCK)
			WHERE 
				SeasonTeamId = @SeasonTeamId
				AND CoachTitle = 'RC'
				AND DeletedDate IS NULL)
		END;
		
	IF ISNULL( @CoachId,0) = 0
		BEGIN
			SET @CoachId =  (SELECT TOP 1 CoachId
			FROM 
				[dbo].[SeasonTeamCoach] STC WITH (NOLOCK)
			WHERE 
				SeasonTeamId = @SeasonTeamId
				AND CoachTitle = 'AC'
				AND DeletedDate IS NULL)
		END;
		
	SELECT @CoachName = ISNULL(UI.FirstName+' '+UI.LastName, UI.FirstName) , @CoachEmail = UI.UserEmail
		,@UserId = UI.UserId
	FROM
		[dbo].[UserInfo] UI WITH (NOLOCK)
	INNER JOIN [dbo].[UserProfile] UP WITH (NOLOCK)
		ON UI.UserId = UP.UserId
	INNER JOIN [dbo].[OrganizationCoach] OC WITH (NOLOCK)
		ON UI.UserId = OC.UserId
	WHERE 
		OC.CoachId = @CoachId;
		
	IF @ReturnValue = 'NAME'
		SET @ReturnVal = @CoachName
	ELSE IF @ReturnValue = 'COACHID'
		SET @ReturnVal = @CoachId
	ELSE IF @ReturnValue = 'USERID'
		SET @ReturnVal = @UserId
	ELSE IF @ReturnValue = 'EMAIL'
		SET @ReturnVal = @CoachEmail
	ELSE
		SET @ReturnVal =  NULL
		
	RETURN (@ReturnVal)
	
END;
-- END OF FUNCTION




