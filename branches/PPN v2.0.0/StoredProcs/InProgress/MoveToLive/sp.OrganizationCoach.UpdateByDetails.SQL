
/*

Created by: Prashant Chalise
Created on: 3/13/2015
Desc: Update Organization Coach By Details

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)

EXEC [dbo].[sp.OrganizationCoach.UpdateByDetails]
@CoachId = 39
,@UserId = 3
,@CreatedBy = 3
,@OrgCoachTitleXML = '<CoachTitles><CoachTitle>3</CoachTitle></CoachTitles>'
,@CoachRoleId = 4
,@PlayingCategoryXML = '
				<PlayingCategories><PlayingCategory>1</PlayingCategory><PlayingCategory>2</PlayingCategory></PlayingCategories>'
,@AvailableId = 1
,@UserStatusId = 1
,@SpecialityXML = '
				<Specialities><Speciality>1</Speciality></Specialities>
'
,@CreatedDate  = '9/3/2015 7:39:54 AM'
,@CoachNote = ''
,@MsgType = @MsgType OUTPUT
,@MsgText = @MsgText OUTPUT

SELECT @MsgType, @MsgText


*/
ALTER PROCEDURE [dbo].[sp.OrganizationCoach.UpdateByDetails]
(
	@CoachId			INT
	,@UserId			INT
	,@CreatedBy			INT = NULL
	,@CreatedDate		DATETIME = NULL
	,@OrgCoachTitleXML	XML
	,@CoachRoleId		INT = NULL
	,@PlayingCategoryXML	XML
	,@AvailableId		INT = NULL
	,@ContractStatusId	INT = NULL
	,@UserStatusId 		INT = NULL
	,@SpecialityXML		XML
	,@DontSendEmail     BIT
	,@CoachNote			VARCHAR(500)  = NULL
	,@MsgType			VARCHAR(10) =	NULL OUTPUT
	,@MsgText			VARCHAR(100) =	NULL OUTPUT

)
AS
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @CurrentDate DATETIME = GETUTCDATE()
	SET @MsgType = ''
		
	-- Validations
	-- Check if User Exists

	IF NOT EXISTS(SELECT 1 FROM [dbo].[UserInfo] WITH(NOLOCK) WHERE UserId= ISNULL(@UserId,0) AND DeletedDate Is NULL)
		BEGIN
			SET @MsgType='ERROR'
			SET @MsgText='User does not exist.'
			RETURN;
		END


	-- Check if Coach Exists

	IF NOT EXIsTS(SELECT 1 FROM [dbo].[OrganizationCoach] WITH(NOLOCK) WHERE CoachId = @CoachId AND DeletedDate Is NULL)
		BEGIN
			SET @MsgType='ERROR'
			SET @MsgText='Coach Record does not exist.'
			RETURN;
		END

	-- Currently no roles are enable and to insert season teams, 
	-- the current user must match with the UserId from OrganiztionInfo table
	-- Roles needed to be enabled later.

	--IF (@CurrentUserId <> @UserId)
	--	BEGIN
	--		SET @MsgType='ERROR'
	--		SET @MsgText='Permission denied: User not allowed to perform current transaction.'
	--		RETURN;
	--	END

	-- Update DontSendEmail flag of Coach
	UPDATE USERINFO SET DontSendEmail = @DontSendEmail WHERE UserId = (SELECT UserId FROM ORGANIZATIONCOACH WHERE CoachId = @CoachId);


	--Initialize XML Pointer
	DECLARE @XmlPtr AS INT

	CREATE TABLE #tmpCoachTitleList(ID INT IDENTITY(1,1), CoachTitleId INT)
	CREATE TABLE #tmpPlayingCategoryList(ID INT IDENTITY(1,1), [PlayingCategoryId] INT)
	CREATE TABLE #tmpCoachSpecialityList(ID INT IDENTITY(1,1), [SpecialityId] INT)

	--IF (ISNULL(@OrgCoachTitleXML,'') <> '')
	IF @OrgCoachTitleXML IS NOT NULL
	BEGIN
		

		INSERT INTO #tmpCoachTitleList(CoachTitleId)
		SELECT 
		 T.C.value('.','INT') CoachTitleId
		 FROM  @OrgCoachTitleXML.nodes('/CoachTitles/CoachTitle') T(C)
		/*EXECUTE sp_xml_preparedocument @XmlPtr OUTPUT, @OrgCoachTitleXML
		INSERT INTO #tmpCoachTitleList(CoachTitleId)

		SELECT 
			CoachTitleId
		FROM
		OPENXML (@XmlPtr, '/CoachTitles/CoachTitle', 2) WITH
		(
			CoachTitleId INT  '.'
		)
		*/
	END

	--IF (ISNULL(@PlayingCategoryXML,'') <> '')
	IF @PlayingCategoryXML IS NOT NULL
	BEGIN
		INSERT INTO #tmpPlayingCategoryList([PlayingCategoryId])
		SELECT 
		 T.C.value('.','INT') PlayingCategoryId
		 FROM  @PlayingCategoryXML.nodes('/PlayingCategories/PlayingCategory') T(C)

	/*	EXECUTE sp_xml_preparedocument @XmlPtr OUTPUT, @PlayingCategoryXML
		INSERT INTO #tmpPlayingCategoryList([PlayingCategoryId])

		SELECT 
			[PlayingCategoryId]
		FROM
		OPENXML (@XmlPtr, '/PlayingCategories/PlayingCategory', 2) WITH
		(
			[PlayingCategoryId] INT  '.'
		)*/

	END

	--IF (ISNULL(@SpecialityXML,'') <> '')
	IF @SpecialityXML IS NOT NULL
	BEGIN
		INSERT INTO #tmpCoachSpecialityList([SpecialityId])
		SELECT 
		 T.C.value('.','INT') SpecialityId
		 FROM  @SpecialityXML.nodes('/Specialities/Speciality') T(C)

		/*EXECUTE sp_xml_preparedocument @XmlPtr OUTPUT, @SpecialityXML
		INSERT INTO #tmpCoachSpecialityList([SpecialityId])

		SELECT 
			[SpecialityId]
		FROM
		OPENXML (@XmlPtr, '/Specialities/Speciality', 2) WITH
		(
			[SpecialityId] INT  '.'
		)
		*/
	END
	--EXECUTE sp_xml_removedocument @XmlPtr

	BEGIN TRANSACTION T1

	-- ADDED BY MANOJ === 17-Mar-2015 ========
	DECLARE @OrganizationId INT, @CoachUserId INT, @Cnt INT, @RoleName VARCHAR(100);
	DECLARE @OrganizationRoleId INT;
	
	-- SELECT ROLE NAME FROM COACH ROLE ID
	SELECT @RoleName = RoleName FROM [dbo].[UserRole] WITH (NOLOCK)
		WHERE UserRoleId = @CoachRoleId;
	
	SELECT @OrganizationId = OrganizationId, @CoachUserId = UserId 
	FROM [dbo].[OrganizationCoach] WITH (NOLOCK)
		WHERE CoachId = @CoachId;
		
	SELECT @Cnt = COUNT(*) FROM [dbo].[OrganizationUserRoles] WITH (NOLOCK)
		WHERE OrganizationId = @OrganizationId
		AND UserId = @CoachUserId
		AND DeletedDate IS NULL;
		
	SELECT @OrganizationRoleId = OrganizationRoleId 
	FROM [dbo].[OrganizationUserRoles] WITH (NOLOCK)
		WHERE OrganizationId = @OrganizationId
		AND UserId = @CoachUserId
		AND DeletedDate IS NULL;
	
	IF @Cnt = 0
	-- INSERTING COACH ROLE FOR ORGANIZATION
	BEGIN
		EXEC [dbo].[sp.OrganizationUserRoles.Update]
		@ActionType  = 'ADD'
		,@OrganizationRoleId = 0
		,@OrganizationId = @OrganizationId
		,@UserId = @CoachUserId
		,@RoleName = @RoleName
		,@MsgType =	@MsgType OUTPUT
		,@MsgText =	@MsgText OUTPUT ;
	END;
	
	IF @Cnt > 0 
	BEGIN
		IF @CoachRoleId IS NULL
		BEGIN
			-- DELETE COACH ROLE
			EXEC [dbo].[sp.OrganizationUserRoles.Update]
				@ActionType  = 'DELETE'
				,@OrganizationRoleId = @OrganizationRoleId
				,@OrganizationId = @OrganizationId
				,@UserId = @CoachUserId
				,@RoleName = NULL
				,@DeletedDate = @CurrentDate
				,@MsgType =	@MsgType OUTPUT
				,@MsgText =	@MsgText OUTPUT
		END;
		ELSE
		BEGIN
			-- UPDATE COACH ROLE
			EXEC [dbo].[sp.OrganizationUserRoles.Update]
				@ActionType  = 'UPDATE'
				,@OrganizationRoleId = @OrganizationRoleId
				,@OrganizationId = @OrganizationId
				,@UserId = @CoachUserId
				,@RoleName = @RoleName
				,@DeletedDate = @CurrentDate
				,@MsgType =	@MsgType OUTPUT
				,@MsgText =	@MsgText OUTPUT

			IF @MsgType  = 'ERROR'
			BEGIN
				ROLLBACK TRANSACTION T1;
				SET @MsgType='ERROR';
				SET @MsgText= @MsgText;				
				RETURN;
			END;
		END;
	END;  -- END OF IF CONDITION HAVING GREATER THAN ZERO COUNT
		

	-- UPDATE Organization Coach Details 
	EXEC [dbo].[sp.OrganizationCoach.Update]
		@ActionType = 'UPDATE'
		,@CoachId = @CoachId
		,@UserId = @UserId
		,@AvailableId = @AvailableId
		,@ContractStatusId = @ContractStatusId
		,@UpdatedBy = @UserId
		,@UpdatedDate = @CurrentDate
		--,@CoachNote = @CoachNote
		,@CoachNote = ''
		,@MsgType = @MsgType OUTPUT
		,@MsgText = @MsgText OUTPUT

	--====== IF COACH IS OrganizationCoach and executive coach =======
	/*IF EXISTS (SELECT 1
				FROM VWUserRolesOrganizationWise VUR
				INNER JOIN
					[dbo].[OrganizationCoach] OC 
					ON VUR.OrganizationId = OC.OrganizationId
					AND VUR.UserId = OC.UserId
				WHERE 
					OC.CoachId = @CoachId
					AND VUR.CategoryType = 'ORGANIZATION'
					AND VUR.ShortName IN ('OA','RC')
					AND OC.DeletedDate IS NULL)
	BEGIN
		IF (SELECT count(*)
				FROM 
					VWUserRolesOrganizationWise VUR
				INNER  JOIN
					VWOrgUserLatestStatus VUL
					ON VUR.OrganizationId = VUL.OrganizationId
					AND VUR.UserId = VUL.UserId
				INNER JOIN 
					ContractStatus CS 
					ON VUL.UserStatusId = CS.StatusId 
					AND CS.DeletedDate IS NULL
				WHERE
					CS.LookupName = 'activeUserstatus'
					--AND @CurDate BETWEEN VLS.EffectiveDate AND EffectiveToDate
					AND VUR.OrganizationId = 2-- @OrganizationId
					AND VUR.CategoryType = 'ORGANIZATION'
					AND VUR.ShortName IN ('OA','RC')) <= 1  -- IF Organization admin is more than 1 then allow to terminate
		AND EXISTS (SELECT 1 FROM [dbo].[ContractStatus] WITH (NOLOCK) 
					WHERE StatusId = @UserStatusId
					AND LookupName = 'releaseduserstatus')
		BEGIN
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Can''t terminate all admin coach'
			ROLLBACK TRANSACTION T1
			RETURN;
		END;
		

	END;*/
	-- Checked Organization admin in parent organization also
	/*IF (SELECT count(*)
		FROM 
			[dbo].[OrganizationCoach] OC 
		WHERE
			([dbo].[Fn.IsOrgExecutive] (OC.UserId,@OrganizationId)) = 1  
			OR ([dbo].[Fn.AdminUserRole.check] (OC.UserId,@OrganizationId,'NAME')) = 'Org_Admin' 
			) <= 1 -- IF Organization admin is more than 1 then allow to terminate
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Can''t terminate all admin coach'
		ROLLBACK TRANSACTION T1
		RETURN;
	END;*/
	
	
	-- UPDATE COACH USER STATUS
	IF NOT EXISTS (SELECT 1 FROM VWOrgUserLatestStatus
					WHERE
						OrganizationId = @OrganizationId
						AND UserId = @CoachUserId
						AND UserStatusId = @UserStatusId)
	BEGIN	
		IF EXISTS (SELECT 1 FROM OrganizationInfo 
					WHERE 
						OrganizationId = @OrganizationId
						AND UserId = @CoachUserId
						AND DeletedDate IS NULL)
			AND EXISTS (SELECT 1 FROM ContractStatus WHERE LookupName = 'releasedUserstatus' AND StatusId = @UserStatusId)
		BEGIN
			ROLLBACK TRANSACTION T1;
			SET @MsgType='ERROR'
			SET @MsgText='Coach is owner of the organization. You can''t terminate him.'
			RETURN;
		END;
		INSERT INTO [dbo].[OrgUserStatus]
		(OrganizationId, UserId, UserStatusId, EffectiveDate, CreatedBy , CreatedDate)
		VALUES
		(@OrganizationId, @CoachUserId, @UserStatusId, @CurrentDate, @UserId, @CurrentDate);
	END;

		--Add Coach Notes BY Sunil 4-22-2015
		--IF(@CoachNote<>NULL AND @CoachNote <>'')
		IF (ISNULL(@CoachNote,'') <> '')
		BEGIN
				EXEC [dbo].[sp.CoachNotes.Update]
				@ActionType  = 'ADD'
				,@CoachId = @CoachId
				,@Note = @CoachNote
				,@IsActive = 1
				,@CreatedBy = @CreatedBy
				,@CreatedDate = @CreatedDate
				,@MsgType =	@MsgType OUTPUT
				,@MsgText =	@MsgText OUTPUT
		END
			
	IF (ISNULL(@MsgType,'') <> 'ERROR')
		BEGIN
		--===== ADDED BY MANOJ ON 26-MAR-2015 ======= BEGIN

		INSERT INTO [dbo].[OrgCoachTitle] 
				([CoachId],[CoachTitleId],[IsActive],[CreatedBy],[CreatedDate])
				SELECT @CoachId, T.CoachTitleId, 1,   @UserId, @CurrentDate
				FROM #tmpCoachTitleList AS T
					WHERE T.CoachTitleId NOT IN (SELECT ISNULL(CoachTitleId,0) FROM [dbo].[OrgCoachTitle] AS CS
												WHERE  CS.CoachId = @CoachId
												AND CS.DeletedDate IS NULL);
				
		UPDATE [dbo].[OrgCoachTitle]
			SET DeletedDate = @CurrentDate
		WHERE CoachId = @CoachId
		AND DeletedDate IS NULL
		AND CoachTitleId NOT IN (SELECT CoachTitleId FROM #tmpCoachTitleList);
		
		--===== ADDED BY MANOJ ON 26-MAR-2015 ======= END 
			/*-- Delete Coach Title and Add New one to the List
			EXEC [dbo].[sp.OrgCoachTitle.Update]
				@ActionType = 'DELETE'
				,@DeletedBy = @UserId
				,@DeletedDate = @CurrentDate
				,@CoachId = @CoachId
				,@MsgType = @MsgType OUTPUT
				,@MsgText  = @MsgText OUTPUT

			IF (ISNULL(@MsgType,'') <> 'ERROR ') AND EXISTS (SELECT 1 FROM #tmpCoachTitleList)
				BEGIN
					DECLaRE @Row_CoachTitleId INT = 0
			

					WHILE EXISTS (SELECT 1 FROM #tmpCoachTitleList WHERE CoachTitleId > @Row_CoachTitleId)
					BEGIN
						SELECT TOP 1
							@Row_CoachTitleId  = CoachTitleId 
						FROM #tmpCoachTitleList 
						WHERE CoachTitleId > @Row_CoachTitleId
						ORDER BY CoachTitleId

						IF NOT EXISTS (SELECT 1 FROM [dbo].[CoachTitle] WHERE [CoachTitleId] = @Row_CoachTitleId AND DeletedDAte IS NULL)
							BEGIN
								CONTINUE;
							END
						IF  EXISTS (SELECT 1 FROM [dbo].[OrgCoachTitle] WHERE [CoachTitleId] = @Row_CoachTitleId AND CoachId = @CoachId AND DeletedDAte IS NULL)
							BEGIN
								CONTINUE;
							END
				
				
						EXEC  [dbo].[sp.OrgCoachTitle.Update]
							@ActionType = 'ADD'
							,@OrgCoachTitleId = 0
							,@CoachId= @CoachId
							,@CoachTitleId = @Row_CoachTitleId
							,@CreatedBy = @UserId
							,@CreatedDate = @CurrentDate
							,@MsgType = @MsgType OUTPUT
							,@MsgText = @MsgText OUTPUT
					
					END

				END*/
		END
	
	-- UPDATING COACH PLAYING CATEGORY -- ADDED BY MANOJ SHRESTHA
	IF (ISNULL(@MsgType,'') <> 'ERROR')
		BEGIN
			INSERT INTO [dbo].[CoachForPlayCategory] 
				([CoachId],[PlayingCategoryId],[IsActive],[CreatedBy],[CreatedDate])
				SELECT @CoachId, T.PlayingCategoryId, 1,   @UserId, @CurrentDate
				FROM #tmpPlayingCategoryList AS T
					WHERE T.PlayingCategoryId NOT IN (SELECT PlayingCategoryId FROM [dbo].[CoachForPlayCategory] AS CP
												WHERE  CP.CoachId = @CoachId
												AND CP.DeletedDate IS NULL);
				
			UPDATE [dbo].[CoachForPlayCategory]
				SET DeletedDate = @CurrentDate
			WHERE CoachId = @CoachId
			AND DeletedDate IS NULL
			AND PlayingCategoryId NOT IN (SELECT PlayingCategoryId FROM #tmpPlayingCategoryList);
		
		END;
	
/*IF (ISNULL(@MsgType,'') <> 'ERROR')
	BEGIN
		-- Delete Play Level and Add New one to the List
		EXEC [dbo].[sp.CoachForPlayLevel.Update]
			@ActionType = 'DELETE'
			,@DeletedBy = @UserId
			,@DeletedDate = @CurrentDate
			,@CoachId = @CoachId
			,@MsgType = @MsgType OUTPUT
			,@MsgText  = @MsgText OUTPUT
				
		IF (ISNULL(@MsgType,'') <> 'ERROR ') AND  EXISTS (SELECT 1 FROM #tmpPlayLevelList)
			BEGIN
				DECLaRE @Row_PlayLevelId INT = 0

				WHILE EXISTS (SELECT 1 FROM #tmpPlayLevelList WHERE PlayLevelId> @Row_PlayLevelId)
				BEGIN
					SELECT TOP 1
						@Row_PlayLevelId  = PlayLevelId 
					FROM #tmpPlayLevelList 
					WHERE PlayLevelId > @Row_PlayLevelId
					ORDER BY PlayLevelId

					IF NOT EXISTS (SELECT 1 FROM [dbo].[PlayLevel] WHERE PlayLevelId = @Row_PlayLevelId AND DeletedDAte IS NULL)
						BEGIN
							CONTINUE;
						END
					IF  EXISTS (SELECT 1 FROM [dbo].[CoachForPlayLevel] WHERE [PlayLevelId] = @Row_PlayLevelId AND CoachId = @CoachId AND DeletedDAte IS NULL)
						BEGIN
							CONTINUE;
						END

					EXEC  [dbo].[sp.CoachForPlayLevel.Update] 
						@ActionType = 'ADD'
						,@CoachPlayId = 0
						,@CoachId= @CoachId
						,@PlayLevelId = @Row_PlayLevelId
						,@CreatedBy = @UserId
						,@CreatedDate = @CurrentDate
						,@MsgType = @MsgType OUTPUT
						,@MsgText = @MsgText OUTPUT
					
				END
			END
		END*/
	
	
IF (ISNULL(@MsgType,'') <> 'ERROR')
	BEGIN

		-- Delete Speciality and Add New one to the List
		
		--===== ADDED BY MANOJ ON 26-MAR-2015 ======= BEGIN 
		DECLARE @Row_Organizationid INT = 0
		SELECT @Row_Organizationid = [OrganizationId] FROM [dbo].[OrganizationCoach] WHERE DeletedDate IS NULL AND CoachId = @CoachId
		
		INSERT INTO [dbo].[CoachWiseSpeciality] 
				([CoachId],[SpecialityId],[SpecialityOrder],[IsActive]
				,[CreatedBy],[CreatedDate],[OrganizationId])
				SELECT @CoachId, T.SpecialityId, 1, 1,  @UserId, @CurrentDate, @Row_Organizationid
				FROM #tmpCoachSpecialityList AS T
					WHERE T.SpecialityId NOT IN (SELECT SpecialityId FROM [dbo].[CoachWiseSpeciality] AS CS
												WHERE  CS.CoachId = @CoachId
												AND CS.DeletedDate IS NULL);
				
		UPDATE [dbo].[CoachWiseSpeciality]
			SET DeletedDate = @CurrentDate
		WHERE CoachId = @CoachId
		AND DeletedDate IS NULL
		AND SpecialityId NOT IN (SELECT SpecialityId FROM #tmpCoachSpecialityList);
		
		--===== ADDED BY MANOJ ON 26-MAR-2015 ======= END 
		
		/*EXEC [dbo].[sp.CoachWiseSpeciality.Update]
			@ActionType = 'DELETE'
			,@DeletedBy = @UserId
			,@DeletedDate = @CurrentDate
			,@CoachId = @CoachId
			,@MsgType = @MsgType OUTPUT
			,@MsgText  = @MsgText OUTPUT*/
		
	/*
		IF (ISNULL(@MsgType,'') <> 'ERROR ') AND  EXISTS (SELECT 1 FROM #tmpCoachSpecialityList)
			BEGIN
				DECLaRE @Row_SpecialityId INT = 0
				DECLARE @Row_Organizationid INT = 0
				SELECT @Row_Organizationid = [OrganizationId] FROM [dbo].[OrganizationCoach] WHERE DeletedDate IS NULL AND CoachId = @CoachId
				DECLARE @SpecialityOrder INT  = 0

				SELECT 
					@SpecialityOrder = COUNT(CoachSpecialityId) 
				FROM [dbo].[CoachWiseSpeciality] WITH(NOLOCK) 
				WHERE 
					DeletedDate IS NULL 
					AND CoachId = @CoachId


				WHILE EXISTS (SELECT 1 FROM #tmpCoachSpecialityList WHERE SpecialityId > @Row_SpecialityId)
			
				BEGIN
					SELECT TOP 1
						@Row_SpecialityId  = SpecialityId 
					FROM #tmpCoachSpecialityList 
					WHERE SpecialityId > @Row_SpecialityId
					ORDER BY SpecialityId

					IF NOT EXISTS (SELECT 1 FROM [dbo].[CoachSpeciality]  WHERE SpecialityId = @Row_SpecialityId AND DeletedDAte IS NULL)
						BEGIN
							CONTINUE;
						END
					IF  EXISTS (SELECT 1 FROM [dbo].[CoachWiseSpeciality] WHERE SpecialityId = @Row_SpecialityId AND CoachId = @CoachId AND DeletedDAte IS NULL)
						BEGIN
							CONTINUE;
						END
					SET @SpecialityOrder  = ISNULL(@SpecialityOrder,0)  + 1

					EXEC [dbo].[sp.CoachWiseSpeciality.Update]
						@ActionType = 'ADD'
						,@CoachSpecialityId = 0
						,@CoachId= @CoachId
						,@SpecialityId = @Row_SpecialityId
						,@SpecialityOrder = @SpecialityOrder
						,@CreatedBy = @UserId
						,@CreatedDate = @CurrentDate
						,@MsgType = @MsgType OUTPUT
						,@MsgText = @MsgText OUTPUT
					
				END

			END  */
		END
	IF (@MsgType <> 'ERROR')
		BEGIN
			COMMIT TRANSACTiON T1
			SET @MsgText =  'Transaction Completed Successfully.'
		END
	ELSE
		BEGIN
			ROLLBACK TRANSACTION T1
		END
	
END



