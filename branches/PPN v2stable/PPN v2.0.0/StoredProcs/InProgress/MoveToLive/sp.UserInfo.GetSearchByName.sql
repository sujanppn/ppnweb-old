
-- =============================================
-- Author:		Raj Silwal
-- Create date: 8/24/2016
-- Description:	this procedure is used to get the info of orgnization when player search the
--              organization with the organization name
/*
   EXEC [dbo].[sp.UserInfo.GetSearchByName]
		 @FirstName='SUNIL'
		--,@LastName='Paudel'
		,@OrganizationId=2
		,@CoachSearch=0
		,@PlayerSearch=1
		,@RequestingUser=3
*/
-- =============================================
ALTER PROCEDURE [dbo].[sp.UserInfo.GetSearchByName]
	-- Add the parameters for the stored procedure here
	@FirstName VARCHAR(300)
	,@LastName VARCHAR(300) = NULL
	,@PlayerSearch BIT = 0
	,@CoachSearch BIT = 0
	,@OrganizationId INT = NULL
	,@RequestingUser INT = NULL
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @EditionCategoryId INT = NULL, @AdminCoachId INT=NULL;
	
    IF @PlayerSearch = 1
	BEGIN
	  SELECT @EditionCategoryId = EC.EditionCategoryID FROM
	  [dbo].[EditionCategory] EC WITH (NOLOCK)
	  WHERE
	  EC.ShortName='PL'
	END
	ELSE IF @CoachSearch = 1
	BEGIN
	  SELECT @EditionCategoryId = EC.EditionCategoryID FROM
	  [dbo].[EditionCategory] EC WITH (NOLOCK)
	  WHERE
	  EC.ShortName='CO'
	END 
	
	CREATE TABLE #temp
	(
	  RowNumber INT,
	  UserId INT
	)
    -- Insert statements for procedure here
	IF @LastName IS NULL OR @LastName = ''
	BEGIN
	        INSERT INTO #temp
			(
			  RowNumber
			  ,UserId
			)
			SELECT
			ROW_NUMBER() OVER(ORDER BY UI.FirstName) AS RowNumber,
			UI.UserId
			FROM [dbo].UserInfo UI WITH (NOLOCK)
			WHERE 
			UI.FirstName LIKE '%'+ @FirstName + '%'
			OR
			UI.LastName LIKE '%'+ @FirstName + '%'
			--AND
			--UI.EditionCategoryId=@EditionCategoryId
			AND UI.DeletedDate IS NULL
		
	END
	ELSE
	BEGIN
			INSERT INTO #temp
			(
			  RowNumber
			  ,UserId
			)
			SELECT
			ROW_NUMBER() OVER(ORDER BY UI.FirstName) AS RowNumber,
			UI.UserId
			FROM [dbo].UserInfo UI WITH (NOLOCK)
			WHERE 
			UI.FirstName = @FirstName 
			AND
			UI.LastName = @LastName 
			--AND
			--UI.EditionCategoryId=@EditionCategoryId
			AND UI.DeletedDate IS NULL
		
	END
	--to check if the requesting user has the previlege to invite the player(if he is an admin coach)
    /*SELECT @AdminCoachId = OC.UserId from OrganizationCoach OC
	INNER JOIN OrganizationUserRoles OUR
	ON OC.UserId=OUR.UserId 
	AND OC.OrganizationId=OUR.OrganizationId
	where OUR.OrganizationId=@OrganizationId 
	AND (OUR.UserRoleId IN (SELECT UserRoleId FROM [dbo].[UserRole] WITH (NOLOCK)
			WHERE CategoryType = 'ORGANIZATION'
			AND ShortName IN ('OA','OE')
			AND DeletedDate IS NULL))
	And OC.UserId=@RequestingUser
	AND OC.DeletedDate is NULL*/
	SELECT @AdminCoachId = OC.UserId FROM OrganizationCoach OC
	WHERE
		([dbo].[Fn.IsOrgExecutive] (OC.UserId,@OrganizationId)) = 1 OR 
		([dbo].[Fn.AdminUserRole.check] (OC.UserId,@OrganizationId,'NAME')) = 'Org_Admin' 
	

	-- to check the status of the searched players or coaches to the organization 
	Select UserId into #tempPlayer from Orgplayer where OrganizationId=@OrganizationId AND DeletedDate IS NULL
	Select UserId into #tempCoach from OrganizationCoach where OrganizationId=@OrganizationId AND DeletedDate IS NULL

	SELECT 
	UI.UserId
	,UI.FirstName + ' ' + UI.LastName AS Name
	,ISNUll(UI.UserEmail,'') AS Email
	,ISNULL(UP.UserProfileImage,'') As ProfileImage
	,EC.ShortName As Type
	,CASE WHEN OI.InviteStatus='J' OR UI.UserId=TP.UserId OR UI.UserId=TC.UserId
	 THEN 'JOINED' 
	 ELSE 
		 CASE WHEN OI.InviteStatus='A'
		 THEN 'ACCEPTED'
		 ELSE
			 CASE WHEN OI.InviteStatus='P'
			 THEN 'PENDING'
				 ELSE
				 CASE WHEN @AdminCoachId IS NULL 
				 THEN
				 ''
				 ELSE
				'INVITE' END 
			END	
		END
	 END AS Status
	--,ST.SportsName
	--,OT.OrgTypeName 
	FROM [dbo].[UserInfo] UI 
	INNER JOIN #temp T
	ON
	UI.UserId = T.UserId
	INNER JOIN
	[dbo].[UserProfile] UP ON
	UI.UserId=UP.UserID
	INNER JOIN
	[dbo].[EditionCategory] EC ON
	UI.EditionCategoryId = EC.EditioncategoryId
	LEFT JOIN
	[dbo].[OrgInvitation] OI ON
	UI.UserEmail=OI.InviteeEmail 
	AND OI.OrganizationId=@OrganizationId
	LEFT JOIN
	#tempPlayer TP ON
	TP.UserId=UI.UserId
	LEFT JOIN
	#tempCoach TC ON
	TC.UserId=UI.UserId
	WHERE (ISNULL(@EditionCategoryId,0) = 0 OR UI.EditioncategoryId = @EditionCategoryId)

	DROP TABLE #temp
END
