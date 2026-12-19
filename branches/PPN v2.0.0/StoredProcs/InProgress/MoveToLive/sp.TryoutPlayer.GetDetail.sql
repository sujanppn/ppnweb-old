
/*THIS PROCEDURE IS USED TO LIST THE PLAYER WHO ARE INVITED FOR TRYOUT
@Created By: Vivek Shrestha
Created Date: 1-JUL-2015
Test: 
	select * from Tryouts order by 1 desc
	EXEC [dbo].[sp.TryoutPlayer.GetDetail]
	@TryoutId	= 3097
	,@RequestingUserId = 3
	,@RootURL = 'http://localhost'

	Select * from InviteesAttendance Where EVEntMetaId = 3483 and UserId = 4
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.TryoutPlayer.GetDetail]
(
	@TryoutId INT
	,@RequestingUserId INT
	,@SportsId INT = NULL
	,@RootURL VARCHAR(MAX) = ''
)
AS
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @OwnerOrganizationId INT, @MaxRowNumber INT;
	DECLARE @TotalRecords INT = 0;
	DECLARE @OtherPositionIds VARCHAR(500);
	
	Declare @EventMetaId INT
	Select @EventMetaId = EventMetaId from Tryouts Where TryoutId = @TryoutId AND DeletedDate IS NULL

	IF @EventMetaId IS NULL
	BEGIN
		RETURN;
	END;
	
	-- IF SPORTS ID IS NOT SENT, TAKE SPORTS ID FROM EVENT TYPE OF THE TRYOUT
	Select @SportsId = OI.DefaultSportsId 
	FROM
		EventMeta EM WITH (NOLOCK)
	INNER JOIN 
		OrganizationInfo OI WITH (NOLOCK) 
		ON OI.OrganizationId  = EM.OwnerOrganizationId
	Where EventMetaId = @EventMetaId 
		AND EM.DeletedDate IS NULL 
		AND OI.DeletedDate IS NULL
	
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

	--Select * from #TmpUser
		
	-- CHECKING FOR Requesting User Permission
	IF @RequestingUserId IN ( SELECT UserId FROM #TmpUser)
		BEGIN
			CREATE TABLE #TmpTryoutPlayer (RowNumber INT,  FullName VARCHAR(300), TryoutId INT, UserId INT, TryOutNumber INT, Age INT, GraduationYear INT,
			UserProfileImage VARCHAR(MAX), PhoneNumber VARCHAR(20), Email VARCHAR(200), OfferedPositionId INT, OfferedPositionName VARCHAR(80), HasAttended BIT, Paid BIT, OtherPositionIds VARCHAR(500),
			Amount DECIMAL (10,4), ContractStatusId INT, ContractStatusName VARCHAR(50), ContractType VARCHAR(100), ContractChangedDate DATETIME, EventTitle VARCHAR(500), OrganizationId INT
			);
			
			INSERT INTO #TmpTryoutPlayer(RowNumber, FullName, TryoutId, UserId, TryOutNumber, Age, GraduationYear, UserProfileImage, PhoneNumber, Email, OfferedPositionId, OfferedPositionName, 
							HasAttended, Paid, Amount, ContractStatusId, ContractStatusName, ContractType, ContractChangedDate, EventTitle, OrganizationId
			)
			SELECT 
				(ROW_NUMBER() OVER (ORDER BY UI.UserId)) AS RowNumber
				,UI.FullName As FullName
				,T.TryoutId AS TryoutId
				,UI.UserId AS UserId
				,T.TryoutNumber AS TryOutNumber
				,[dbo].[Fn.UserAge] (UI.UserId,@SportsId) AS Age
				,UP.HighSchoolGraduation AS GraduationYear
				,CASE WHEN UP.UserProfileImage IS NOT NULL THEN @RootURL+ UP.UserProfileImage ELSE '' END AS UserProfileImage
				,ISNULL(UP.PhoneNumber,'') AS PhoneNumber
				,UI.UserEmail AS Email
				,TC.OfferedPositionId AS OfferedPositionId
				,P.PositionName AS OfferedPositionName
				,ISNULL(IA.AttendanceFlag, 0) AS HasAttended
				,ISNULL(TC.Paid,0) AS Paid
				,TC.Amount AS Amount
				,TC.ContractStatusId AS ContractStatusId
				,ISNULL(CS.StatusName,'') AS ContractStatusName
				,TC.ContractType AS ContractType
				,TC.ContractChangedDate AS ContractChangedDate
				,EM.EventTitle AS EventTitle
				,EM.OwnerOrganizationId AS OrganizationId
			FROM 
				[dbo].[TryOuts] T WITH (NOLOCK)
			INNER JOIN
				[dbo].[EventMeta] EM WITH (NOLOCK)
				ON T.EventMetaId = EM.EventMetaId
			INNER JOIN
				[dbo].[VW_UserProfile] UI WITH (NOLOCK)
				ON T.UserId = UI.UserId
			LEFT JOIN
				[dbo].[UserProfile] UP WITH (NOLOCK)
				ON T.UserId = UP.UserId AND UP.DeletedDate IS NULL
			LEFT JOIN
				[dbo].[TryoutContract] TC WITH (NOLOCK)
				ON T.TryoutId = TC.TryoutId
			LEFT JOIN
				[dbo].[ContractStatus] CS WITH (NOLOCK)
				ON TC.ContractStatusId = CS.StatusId
			LEFT JOIN
				[dbo].[Position] P WITH (NOLOCK)
				ON P.PositionId = TC.OfferedPositionId
			LEFT JOIN
				InviteesAttendance IA 
				ON T.UserId = IA.UserID AND T.EventMetaId = IA.EventMetaId AND IA.DeletedDate IS NULL
			WHERE 
				T.EventMetaId = @EventMetaId
				AND T.TryoutId = @TryoutId
				AND T.DeletedDate IS NULL;
				
				
			SET @OtherPositionIds = ISNULL(('[' + STUFF((SELECT ','+ CAST(PositionId AS VARCHAR(10)) 
									FROM 
										[dbo].[TryoutPosition] WITH (NOLOCK)
									WHERE 
										TryoutContractId = (SELECT TryoutContractId FROM [dbo].[TryoutContract] WHERE TryoutId = @TryoutId AND DeletedDate IS NULL)
										AND DeletedDate IS NULL
										FOR XML PATH ('')),1,1,'') + ']'),'[]');
										
			UPDATE #TmpTryoutPlayer
			SET 
				OtherPositionIds = @OtherPositionIds;
				
			SELECT * FROM #TmpTryoutPlayer

			DROP TABLE #TmpTryoutPlayer;
		
		END;
		-- Requesting User Permission check END
	

END;

