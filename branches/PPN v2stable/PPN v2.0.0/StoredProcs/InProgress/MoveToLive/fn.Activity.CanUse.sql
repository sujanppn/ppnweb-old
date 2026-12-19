
/* This Function is used to show if activity can used by given user or not
Created by:      Manoj Kumar Shrestha
Created Date:    14-Oct-2015
Desc:            To Get Data From [dbo].[PBActivity] 


Test: 

SELECT [dbo].[fn.Activity.CanUse] (@PBActivityId = 1, @RequestingUserId = 373) UsePermission

*/
/*
Updated By: 
Change Log Date:
Desc: 
*/


ALTER FUNCTION [dbo].[fn.Activity.CanUse]
(
	@PBActivityId	INT
	,@RequestingUserId	INT
) RETURNS BIT
AS
BEGIN
	
	
	DECLARE @CanUse BIT;
	
	DECLARE @SecurityType VARCHAR(2), @IsPublished BIT, @OrganizationId INT;
	
	-- Check if user is Activity owner
	IF Exists (Select 1 FROM PBActivity WITH (NOLOCK) 
				WHERE PBActivityId = @PBActivityId 
				AND CreatedBy = @RequestingUserId
				AND DeletedDate IS NULL)
	BEGIN
		Set @CanUse = 1
	END;
	
		
	-- check if Activity is 'Private' or 'Organization' or 'Public'
	SELECT @SecurityType= SecurityType , @OrganizationId = OrganizationId, @IsPublished = IsPublished
	FROM
		[dbo].[PBActivity] WITH (NOLOCK)
	WHERE
		PBActivityId = @PBActivityId
		AND DeletedDate IS NULL;
		
		
	IF ISNULL(@IsPublished,0) = 0
	BEGIN 
		IF NOT Exists (Select 1 FROM PBActivity WITH (NOLOCK) 
				WHERE PBActivityId = @PBActivityId 
				AND CreatedBy = @RequestingUserId
				AND DeletedDate IS NULL)
		BEGIN
			SET @CanUse = 0;
		END;

		IF @SecurityType = 'SY'
		Begin
		Set @CanUse=1
		
		End;
	END;
	ELSE -- EVENT IS PUBLISHED
	BEGIN


		--FOR ORGANIZATION LEVEL ACTIVITIES
		IF @SecurityType = 'OR'
		BEGIN
			IF EXISTS (SELECT 1 FROM [dbo].[OrganizationUserRoles] WITH (NOLOCK)
					WHERE OrganizationId = @OrganizationId
					AND UserId = @RequestingUserId
					AND UserRoleId IN (SELECT UserRoleId FROM [dbo].[UserRole] WITH (NOLOCK)
										WHERE CategoryType = 'ORGANIZATION'
										AND ShortName IN ('OA','RC')
										AND DeletedDate IS NULL)
					AND DeletedDate IS NULL)
			BEGIN
				
				Set @CanUse = 1
						
			END;
			
			IF EXISTS (SELECT 1 FROM [dbo].[OrganizationCoach] WITH (NOLOCK)
						WHERE OrganizationId = @OrganizationId
						AND UserId = @RequestingUserId
						AND DeletedDate IS NULL)
				OR EXISTS (SELECT 1 FROM [dbo].[OrgPlayer] WITH (NOLOCK)
						WHERE OrganizationId = @OrganizationId
						AND UserId = @RequestingUserId
						AND DeletedDate IS NULL)
			BEGIN
				Set @CanUse = 1
				
			END;	
			
			
		END;
		-- END OF ORGANIZATION SECURITY 
			
			IF @SecurityType = 'SY'
		BEGIN
			Set @CanUse=1
		END
		
	
	END;
	
	

	RETURN (@CanUse);
	
END;