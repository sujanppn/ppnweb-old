
/*THIS PROCEDURE IS USED TO LIST THE PLAYER WHO ARE INVITED FOR TRYOUT
@Created By: Manoj Kumar Shrestha
Created Date: 1-JUL-20015
Test: 

	EXEC [dbo].[sp.TryoutInviteesPlayer.Get]
	@EventMetaId	= 248
	,@RequestingUserId = 273
	,@SportsId	= 1
	,@PageNumber  = 1
	,@ShowDeleted  = 0
	,@PageSize  = 1
	,@ShowAll  = 1

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.TryoutInviteesPlayer.Get]
(
	@EventMetaId	BIGINT
	,@RequestingUserId INT
	,@SportsId		INT
	,@PageNumber INT = 1
	,@ShowDeleted SMALLINT = 0
	,@PageSize INT = 1
	,@ShowAll INT = 1
)
AS
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @OwnerOrganizationId INT, @MaxRowNumber INT;
	DECLARE @TotalRecords INT = 0;
	
	IF NOT EXISTS (SELECT 1 FROM [dbo].[EventMeta] EM WITH (NOLOCK)
						INNER JOIN 
							[dbo].[ProgramType] PT WITH (NOLOCK)
							ON EM.ProgramTypeCode = PT.ProgramTypeCode
						WHERE 
							EM.EventMetaId = @EventMetaId
							AND PT.IsEvaluationRequired = 1)
		BEGIN
			RETURN;
		END;
	
	
	-- SELECTING OWNER USER OF EVENT
	SELECT OwnerUserId AS UserId
	INTO #TmpUser
	FROM 
		[dbo].[EventMeta] WITH (NOLOCK)
	WHERE EventMetaId = @EventMetaId
	AND DeletedDate IS NULL;
	
	-- SELECTING ASSIGNED COACH OF EVENT
	INSERT INTO #TmpUser (UserId)
	SELECT OC.UserId
	FROM
		[dbo].[EventCoach] EC WITH (NOLOCK)
	INNER JOIN
		[dbo].[OrganizationCoach] OC WITH (NOLOCK)
		ON EC.CoachId = OC.CoachId
	WHERE 
		EC.EventMetaId = @EventMetaId
		AND EC.DeletedDate IS NULL
		AND OC.DeletedDate IS NULL;
		
	-- SELECTING OwnerOrganization
	SELECT @OwnerOrganizationId = OwnerOrganizationId
	FROM 
		[dbo].[EventMeta] WITH (NOLOCK)
	WHERE EventMetaId = @EventMetaId
	AND DeletedDate IS NULL;
		
	-- SELECTING ADMIN AND REGIONAL COACH OF THE EVENT CREATED ORGANIZATION
	IF @OwnerOrganizationId IS NOT NULL
		BEGIN
			INSERT INTO #TmpUser (UserId)
			SELECT OUR.UserId
			FROM 
				[dbo].[OrganizationUserRoles] OUR WITH (NOLOCK)
			INNER JOIN
				[dbo].[UserRole] UR WITH (NOLOCK)
				ON OUR.UserRoleId = UR.UserRoleId
			WHERE 
				OUR.OrganizationId = @OwnerOrganizationId
				AND UR.RoleName IN ('Org_Admin','Org_Executive')
				AND OUR.DeletedDate IS NULL
				AND UR.DeletedDate IS NULL;
		END;
		
	-- CHECKING FOR Requesting User Permission
	IF @RequestingUserId IN ( SELECT UserId FROM #TmpUser)
		BEGIN
			CREATE TABLE #TmpTryoutPlayer (RowNumber INT,  FullName VARCHAR(300), TryOUtNumber INT, Age INT, GraduationYear INT, ContractStatus VARCHAR(100));
			
			INSERT INTO #TmpTryoutPlayer(RowNumber, FullName, TryOutNumber, Age, GraduationYear, ContractStatus)
			SELECT 
				(ROW_NUMBER() OVER (ORDER BY UI.UserId)) AS RowNumber
				,UI.FirstName + ' '+ UI.LastName As FullName
				, T.TryoutNumber AS TryOutNumber
				,[dbo].[Fn.UserAge] (UI.UserId,@SportsId) AS Age
				, UP.HighSchoolGraduation AS GraduationYear
				, CS.StatusName AS ContractStatus
				
			FROM 
				[dbo].[TryOuts] T WITH (NOLOCK)
			INNER JOIN
				[dbo].[UserInfo] UI WITH (NOLOCK)
				ON T.UserId = UI.UserId
			INNER JOIN
				[dbo].[UserProfile] UP WITH (NOLOCK)
				ON UI.UserId = UP.UserId
			INNER JOIN
				[dbo].[TryoutContract] TC WITH (NOLOCK)
				ON T.TryoutId = TC.TryoutId
			LEFT JOIN
				[dbo].[ContractStatus] CS WITH (NOLOCK)
				ON TC.ContractStatusId = CS.StatusId
			WHERE 
				T.EventMetaId = @EventMetaId
				AND T.DeletedDate IS NULL;
			
			
				
			SELECT * FROM #TmpTryoutPlayer
			WHERE 
			 (@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
			 AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
			 -- Finally Bind Pagination Info
			SELECT @TotalRecords = COUNT(1) FROM #TmpTryoutPlayer

			IF (ISNULL(@ShowAll,0) <> 1)
				BEGIN
					 SELECT
						 @PageNumber AS PageNumber
						 ,@PageSize AS PageSize
						 ,@TotalRecords AS TotalRecords
						 ,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
				END

			DROP TABLE #TmpTryoutPlayer;
		
		END;
		-- Requesting User Permission check END
	

END;


