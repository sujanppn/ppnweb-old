
/*THIS FUNCTION IS USED TO CHECK USER IS ALLOWED TO EDIT GIVEN EVENT OR NOT
@Created By: Manoj Kumar Shrestha
Created Date: 31-JUL-2015
Test:

	
	SELECT [dbo].[Fn.AllowEventEdit]
	(
		487
		,416	
	) AllowEdit;
	
*/

/*
Updated By:  
Change Log Date: 
Desc: IF EVENT IS CREATED BY COACH THEN ORGANIZATION ADMIN AND REGIONAL COACH GET THE PERMISSION TO EDIT
*/

ALTER FUNCTION [dbo].[Fn.AllowEventEdit]
(
	@EventMetaId BIGINT
	,@UserId	INT
)
RETURNS BIT AS
BEGIN
	DECLARE @CurrentDate DATETIME = GETUTCDATE();
	DECLARE @EventEndDate DATETIME, @OwnerUserId INT, @AllowEdit BIT, @RecurrenceRule VARCHAR(MAX), @OrganizationId INT, @SeasonTeamId INT,  @IsTeamEvent  BIT ;
	
	-- getting required data from eventMeta
	SELECT @EventEndDate = EndDate, @OwnerUserId = OwnerUserId, @RecurrenceRule = RecurrenceRule
		, @OrganizationId = ISNULL(OwnerOrganizationId,0), @IsTeamEvent = ISNULL(IsTeamEvent,0), @SeasonTeamId = SeasonTeamId
	FROM
		[dbo].[EventMeta] WITH (NOLOCK)
	WHERE 
		EventMetaId = @EventMetaId
		AND DeletedDate IS NULL;
		
	-- Find out the owner of Organization -- IF TEAM EVENT AND Team Coach is other than Assistant coach 
	IF EXISTS (SELECT 1 FROM [dbo].[OrganizationUserRoles] WITH (NOLOCK)
				WHERE OrganizationId = @OrganizationId
				AND UserId = @UserId
				AND UserRoleId IN (SELECT UserRoleId FROM [dbo].[UserRole] WITH (NOLOCK)
									WHERE CategoryType = 'ORGANIZATION'
									AND ShortName IN ('OA','RC')
									AND DeletedDate IS NULL)
				AND DeletedDate IS NULL)
	    OR( @IsTeamEvent = 1 
		  AND EXISTS (SELECT 1 FROM SeasonTeamCoach SC
					   INNER JOIN 
						  OrganizationCoach OC
						  ON OC.CoachId = SC.CoachId
					   WHERE
						  OC.UserId = @UserId
						  AND SC.CoachTitle <> 'AC'
						  AND SC.DeletedDate IS NULL
						  AND OC.DeletedDate IS NULL))
					   
	BEGIN
		SET @AllowEdit = 1;
	END
	ELSE IF @OwnerUserId = @UserId
	BEGIN
		SET @AllowEdit = 1;
	END;
	ELSE
	BEGIN
		SET @AllowEdit = 0;
	END;
	
	/*IF ISNULL(@RecurrenceRule,'') <> '' AND @OwnerUserId = @UserId
		SET @AllowEdit = 1;	
	ELSE IF ISNULL(@RecurrenceRule,'') = '' AND @OwnerUserId = @UserId --AND @CurrentDate < @EventEndDate --Past event edit allowed for now.
		SET @AllowEdit = 1;
	ELSE
		SET @AllowEdit = 0
	*/


	RETURN(@AllowEdit)
	
	
END;