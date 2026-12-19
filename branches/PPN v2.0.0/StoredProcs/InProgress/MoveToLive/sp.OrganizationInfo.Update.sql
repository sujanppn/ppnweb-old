/*
Created by: Prashant
Created on: 2/2/2015
DESC: UPDATE DATA TO TABLE [dbo].[OrganizationInfo] & [dbo].[Address]
TEST: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[sp.OrganizationInfo.Update]
@ActionType			= 'UPDATE'
,@OrganizationId	= 2
,@OrganizationName	= '6 Tool University'
,@EmailAddress		= 'testemail@email.com'
,@GoverningId		= null
,@DefaultSportsID	= 1
,@IsActive			= true
,@RequestingUserId	= 3
,@ProfilePHoto		= NULL
,@OrgIntroduction = null
,@BrandImage = NULL
,@TaxID				= ''
,@UserId			= 3
,@PrimaryColor		= '#00ccff'
,@SecondaryColor	= '#000000'
,@AddressOf			= ''
,@AddressType		= null
,@Address1			= 'test address'
,@Address2			= ''
,@City				= 'test city'
,@StateId			= 1
,@CountryId			= 1
,@ZipCode			= '55555'
,@PhoneNumber		= '77777777'
,@ApartmentSuite	= ''
,@GoverningOrganization = 'test Goberning'
,@League			= 'test league'
,@PPNDomain = 'ppnsports_1470806992702'
,@ParentId = 0
,@ReturnPrimaryID	=	@ReturnPrimaryID OUTPUT
,@MsgType			=	@MsgType OUTPUT
,@MsgText			=	@MsgText OUTPUT
,@OrganizationTypeId = 10

SELECT @MsgType, @MsgText, @ReturnPrimaryID

*/


/*
Updated By: Manoj Kumar Shrestha
Change Log Date: 09-Mar-2015
Desc: Procedure 'sp.OrganizationCoach.Update' is added For the ActionType = 'ADD'
*/

ALTER PROCEDURE [dbo].[sp.OrganizationInfo.Update]
(
	@ActionType			VARCHAR(10)
	--Start of Organization Info
	,@OrganizationId	INT = 0
	-- ,@OrganizationCode	VARCHAR(5) = NULL
	,@OrganizationName	VARCHAR(200) = NULL
	,@PPNDomain			VARCHAR(200) = NULL
	,@EmailAddress		VARCHAR(150) = NULL
	,@GoverningId		INT  = NULL
	,@DefaultSportsID	INT  = 0
	,@IsActive			BIT = NULL
	,@RequestingUserId			INT = 0
	,@ProfilePHoto		VARCHAR(MAX) = NULL
	,@BrandImage		VARCHAR(MAX) = NULL
	,@OrgIntroduction	VARCHAR(MAX) = NULL
	,@OrgFooter		VARCHAR(MAX) = NULL
	,@TaxID				VARCHAR(60) = NULL
	,@UserId			INT
	,@PrimaryColor		VARCHAR(10) = NULL
	,@SecondaryColor	VARCHAR(10) = NULL
	-- Start of Address Table
	-- ,@AddressId			INT = 0
	-- ,@UserId			INT = 0
	-- ,@OrganizationId	INT = 0
	,@AddressOf			VARCHAR(100) = NULL
	,@AddressType		INT = NULL
	,@Address1			VARCHAR(300) = NULL
	,@Address2			VARCHAR(300) = NULL
	,@City				VARCHAR(100) = NULL
	,@StateId			INT  = 0
	,@CountryId			INT = 0
	,@ZipCode			VARCHAR(10) = NULL
	,@PhoneNumber		VARCHAR(20) = NULL
	,@Website		VARCHAR(250) = NULL
	,@GoverningOrganization		VARCHAR(100) = NULL
	,@League		VARCHAR(100) = NULL
	,@OrganizationTypeId INT =0
	,@ParentId			INT = NULL
	,@TimeZone VARCHAR(100) = 'Central Standard Time'
	,@AllowPlayerInMultipleTeam BIT = 0
	-- ,@IsActive		BIT = NULL
	-- ,@CreatedDate	DATETIME = NULL
	-- ,@UpdatedDate	DATETIME = NULL
	-- ,@DeletedDate	DATETIME = NULL
	,@ApartmentSuite	VARCHAR(60) = NULL
	,@ReturnPrimaryID	VARCHAR(25) =	NULL OUTPUT
	,@MsgType			VARCHAR(10) =	NULL OUTPUT
	,@MsgText			VARCHAR(100) =	NULL OUTPUT
)
AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @OrganizationOutput TABLE (Id INT);
	
	SET @ReturnPrimaryID = ''
	
	/*INSERT INTO SPParameterLog
	(SPName, ParameterName, ParameterValue, CreatedDate)
	VALUES
	('sp.OrganizationInfo.Update','@ActionType', CAST(@ActionType AS VARCHAR(MAX)), GETUTCDATE()),
	('sp.OrganizationInfo.Update','@OrganizationId',CAST(@OrganizationId AS VARCHAR(MAX)), GETUTCDATE()),
	('sp.OrganizationInfo.Update','@OrganizationName',CAST(@OrganizationName AS VARCHAR(MAX)), GETUTCDATE()),
	('sp.OrganizationInfo.Update','@EmailAddress',CAST(@EmailAddress AS VARCHAR(MAX)), GETUTCDATE()),
	('sp.OrganizationInfo.Update','@GoverningId',CAST(@GoverningId AS VARCHAR(MAX)), GETUTCDATE()),
	('sp.OrganizationInfo.Update','@DefaultSportsID',CAST(@DefaultSportsID AS VARCHAR(MAX)), GETUTCDATE()),
	('sp.OrganizationInfo.Update','@IsActive',CAST(@IsActive AS VARCHAR(MAX)), GETUTCDATE()),
	('sp.OrganizationInfo.Update','@RequestingUserId',CAST(@RequestingUserId AS VARCHAR(MAX)), GETUTCDATE()),
	('sp.OrganizationInfo.Update','@ProfilePHoto',CAST(@ProfilePHoto AS VARCHAR(MAX)), GETUTCDATE()),
	('sp.OrganizationInfo.Update','@TaxID',CAST(@TaxID AS VARCHAR(MAX)), GETUTCDATE()),
	('sp.OrganizationInfo.Update','@UserId',CAST(@UserId AS VARCHAR(MAX)), GETUTCDATE()),
	('sp.OrganizationInfo.Update','@PrimaryColor',CAST(@PrimaryColor AS VARCHAR(MAX)), GETUTCDATE()),
	('sp.OrganizationInfo.Update','@SecondaryColor',CAST(@SecondaryColor AS VARCHAR(MAX)), GETUTCDATE()),
	('sp.OrganizationInfo.Update','@AddressOf',CAST(@AddressOf AS VARCHAR(MAX)), GETUTCDATE()),
	('sp.OrganizationInfo.Update','@Address1',CAST(@Address1 AS VARCHAR(MAX)), GETUTCDATE()),
	('sp.OrganizationInfo.Update','@Address2',CAST(@Address2 AS VARCHAR(MAX)), GETUTCDATE()),
	('sp.OrganizationInfo.Update','@City',CAST(@City AS VARCHAR(MAX)), GETUTCDATE()),
	('sp.OrganizationInfo.Update','@StateId',CAST(@StateId AS VARCHAR(MAX)), GETUTCDATE()),
	('sp.OrganizationInfo.Update','@CountryId',CAST(@CountryId AS VARCHAR(MAX)), GETUTCDATE()),
	('sp.OrganizationInfo.Update','@ZipCode',CAST(@ZipCode AS VARCHAR(MAX)), GETUTCDATE()),
	('sp.OrganizationInfo.Update','@PhoneNumber',CAST(@PhoneNumber AS VARCHAR(MAX)), GETUTCDATE()),
	('sp.OrganizationInfo.Update','@Website',CAST(@Website AS VARCHAR(MAX)), GETUTCDATE()),
	('sp.OrganizationInfo.Update','@GoverningOrganization',CAST(@GoverningOrganization AS VARCHAR(MAX)), GETUTCDATE()),
	('sp.OrganizationInfo.Update','@League',CAST(@League AS VARCHAR(MAX)), GETUTCDATE()),
	('sp.OrganizationInfo.Update','@OrganizationTypeId',CAST(@OrganizationTypeId AS VARCHAR(MAX)), GETUTCDATE()),
	('sp.OrganizationInfo.Update','@TimeZone',CAST(@TimeZone AS VARCHAR(MAX)), GETUTCDATE()),
	('sp.OrganizationInfo.Update','@ApartmentSuite',CAST(@ApartmentSuite AS VARCHAR(MAX)), GETUTCDATE()),
	('sp.OrganizationInfo.Update','@ReturnPrimaryID',CAST(@ReturnPrimaryID AS VARCHAR(MAX)), GETUTCDATE()),
	('sp.OrganizationInfo.Update','@MsgText',CAST(@MsgText AS VARCHAR(MAX)), GETUTCDATE()),
	('sp.OrganizationInfo.Update','@MsgType',CAST(@MsgType AS VARCHAR(MAX)), GETUTCDATE())
	*/
	IF (@ParentId = 0)
		SET @ParentId = NULL
	IF (@GoverningId = 0)
		SET @GoverningId = NULL

	IF (
		@ActionType <> 'ADD' 
		AND NOT EXISTS (SELECT 1 FROM [dbo].[OrganizationInfo] WITh(NOLOCK) WHERE [OrganizationId] = @OrganizationId)
	)
	BEGIN
		

		SET @ReturnPrimaryID = ''
		SET @MsgType='ERROR'
		SET @MsgText='Record does not exist.'
		RETURN
	END

	

	-- CHECK IF CURRENT USER MATCHES WITH USERID FROM ORGANIZATIONINFO TABLE WHILE UPDATING/DELETING
	-- IF NOT RETURN PERMISSION NOT ALLOWED
	-- VALIDATION RULES SHALL BE ADDED LATER


	-- VALIDATE ORGANIZATION TYPE DATA.. IF RECORD EXISTS WITH PLAYING CATEGORY, DO NOT LET SAVE THE ORGANIZATION AFTER MODIFICATION IN ORGANIZATION TYPE.

	DECLARE @HasAgeGroupEnabled_Prev SMALLINT = -1;
	DECLARE @HasAgeGroupEnabled_New SMALLINT = -1;
	DECLARE @CurDate DATETIME = GETUTCDATE()
	
	IF(@ActionType = 'UPDATE' OR @ActionType  = 'DELETE')
	BEGIN
		DECLARE @IsAdmin BIT
		EXEC [dbo].[sp.OrganizationInfo.IfAdmin]
		@OrganizationId	= @OrganizationId
		,@RequestingUserId	= @RequestingUserId
		,@IsAdmin = @IsAdmin OUTPUT

		IF @IsAdmin = 0
		BEGIN
			SET @ReturnPrimaryID = ''
			SET @MsgType='ERROR'
			SET @MsgText='Permission denied: User not allowed to perform current transaction.'
			RETURN
		END
		
		-- PPNDomain should be unique 
		IF EXISTS (SELECT 1 FROM OrganizationInfo OI WITH (NOLOCK)
					WHERE
						PPNDomain = @PPNDomain
						AND OrganizationId <> @OrganizationId)
		BEGIN
			SET @ReturnPrimaryID = ''
			SET @MsgType='ERROR'
			SET @MsgText='Organization public URL "'+@PPNDomain+'" already exists in database.'			
			RETURN
		END;
		
		SET @HasAgeGroupEnabled_Prev = 
		(SELECT  TOP 1
			CASE WHEN ISNULL(OT.AgeLevelDisplay,0) = 1 THEN 1 ELSE 0 END
		FROM  [dbo].[OrganizationInfo] OI WITH(NOLOCK)
		INNER JOIN [dbo].[OrganizationType] OT WITH(NOLOCK) ON OT.OrganizationTypeId  = OI.OrganizationTypeId
 		WHERE [OrganizationId] = @OrganizationId)

		IF (@OrganizationTypeId <> 0)
		BEGIN
			SELECT 
				@HasAgeGroupEnabled_New = CASE WHEN ISNULL(OT.AgeLevelDisplay,0) = 1 THEN 1 ELSE 0 END
			FROM [dbo].[OrganizationType] OT WITH(NOLOCK)
			WHERE OT.OrganizationTypeId = @OrganizationTypeId

		END
	
	END

	DECLARE @CurrentOrganizationID INT = @OrganizationId
	
	IF @PPNDomain  = ''
		SET @PPNDomain = NULL;
		

	IF (@ActionType = 'ADD')
	BEGIN
		-- CHECK IF USERID IS NULL OR NOT
		IF (ISNULL(@UserId,0) = 0)
		BEGIN
			SET @ReturnPrimaryID = ''
			SET @MsgType='ERROR'
			SET @MsgText='Missing user information.'				
			RETURN
		END
		
		-- PPNDomain should be unique 
		IF EXISTS (SELECT 1 FROM OrganizationInfo OI WITH (NOLOCK)
					WHERE
						PPNDomain = @PPNDomain)
		BEGIN
			SET @ReturnPrimaryID = ''
			SET @MsgType='ERROR'
			SET @MsgText='Organization public URL "'+@PPNDomain+'" already exists in database.'				
			RETURN
		END;
		
		IF EXISTS (SELECT 1 FROM [dbo].[OrganizationInfo] WITH (NOLOCK)
					WHERE
						 OrganizationName = @OrganizationName)
		BEGIN
			SET @ReturnPrimaryID = ''
			SET @MsgType='ERROR'
			SET @MsgText= ''''+ @OrganizationName +''' Organization already exists.'
			RETURN		
		END;
		
	END;

BEGIN TRANSACTION ADD_UPDATE_INFO

	IF (@ActionType <> 'DELETE')
	BEGIN
		IF (@ParentId IS NOT NULL AND @OrganizationId IS NOT NULL AND @OrganizationId != 0 AND @ParentId = @OrganizationId)
		BEGIN
			SET @ReturnPrimaryID = ''
				SET @MsgType='ERROR'
				SET @MsgText='Organization cannot be parent of itself.'
				ROLLBACK TRANSACTION ADD_UPDATE_INFO
				RETURN
		END
		/*
		-- User can be owner for only one parent organization
		IF (@ParentId IS NULL )
		BEGIN
			DECLARE @mainOrgId INT = (SELECT Top 1 OrganizationId FROM [dbo].[OrganizationInfo] WHERE DefaultSportsId = @DefaultSportsID AND ParentId IS NULL AND DeletedDate IS NULL AND UserId = @RequestingUserId Order by OrganizationId)

			DECLARE @owner INT = (Select UserId from OrganizationInfo WHERE OrganizationId = @OrganizationId)
			IF (@mainOrgId IS NOT NULL AND ISNULL(@mainOrgId,0) != ISNULL(@OrganizationId,0) AND ISNULL(@owner,0) = @RequestingUserId)
			BEGIN
				SET @ReturnPrimaryID = ''
				SET @MsgType='ERROR'
				SET @MsgText='A main organization for same sports already exists for same user.'
				ROLLBACK TRANSACTION ADD_UPDATE_INFO
				RETURN
			END
		END*/
		
		/*-- owner of child should be same as parent organization
		IF ISNULL(@ParentId,0)  <> 0
		BEGIN
			SELECT @UserId = UserId FROM
				[dbo].[OrganizationInfo] 
			WHERE
				OrganizationId = @ParentId;
		END;*/
		
		IF (@ActionType = 'ADD')
		BEGIN
			
			

			--USER CAN HAVE MULTIPLE ORGANIZATION NOW (Update: 2nd Aug 2016)
			---- CHECK IF ORGANIZATION EXISTS FOR SAME USER
			--IF EXISTS (SELECT 1 FROM [dbo].[OrganizationInfo] WHERE DefaultSportsId = @DefaultSportsID AND DeletedDate IS NULL AND UserId = @UserId AND @ActionType = 'ADD')
			--BEGIN
			--	SET @ReturnPrimaryID = ''
			--	SET @MsgType='ERROR'
			--	SET @MsgText='An organization for same sports already exists for same user.'
			--	ROLLBACK TRANSACTION ADD_UPDATE_INFO
			--	RETURN
			--END

			DECLARE @OrganizationCode VARCHAR(5) = ''
			DECLARE @UserStatusId INT ;
			
			BEGIN TRY
				SET @OrganizationCode  = [dbo].[FnGenerateOrgCode]('OrganizationInfo')
				
				SELECT @UserStatusId = StatusId 
				FROM 
					[dbo].[ContractStatus]  WITH (NOLOCK)
				WHERE 
					LookupName = 'activeuserstatus' 
					AND UseFor = 'userstatus' 
					AND DeletedDate IS NULL;

				INSERT INTO [dbo].[OrganizationInfo]
				(
					[OrganizationCode]
					,[OrganizationName]
					,[PPNDomain]
					,[EmailAddress]
					,[GoverningId]
					,[DefaultSportsId]
					,[IsActive]
					,[CreatedBy]
					,[CreatedDate]
					,[ProfilePhoto]
					,BrandImage
					,OrgIntroduction
					,OrgFooter
					,[TaxID]
					,[UserId]
					,[PrimaryColor]
					,[SecondaryColor]
					,[PhoneNumber]
					,[Website]
					,[GoverningOrganization]
					,[League]
					,[OrganizationTypeId]
					,[TimeZone]
					,[ParentId]
					,AllowPlayerInMultipleTeam
				)
				OUTPUT inserted.OrganizationId INTO @OrganizationOutput
				VALUES
				(
					@OrganizationCode
					,@OrganizationName
					,@PPNDomain
					,@EmailAddress
					,@GoverningId
					,@DefaultSportsId
					,@IsActive
					,@RequestingUserId
					,@CurDate
					,@ProfilePhoto
					,@BrandImage
					,@OrgIntroduction
					,@OrgFooter
					,@TaxID
					,@UserId
					,@PrimaryColor
					,@SecondaryColor
					,@PhoneNumber
					,@Website
					,@GoverningOrganization
					,@League
					,@OrganizationTypeId
					,@TimeZone
					,@ParentId
					,@AllowPlayerInMultipleTeam
					
				)
				
				SELECT @CurrentOrganizationID = Id FROM @OrganizationOutput;
				
				
				-- copy all the setting of Parent to child organization
				IF ISNULL(@ParentId,0) <> 0
				BEGIN
					-- copy payment settting
					INSERT INTO OrgPaymentSettingByPPN
					(OrganizationId, EnableLicenseFee, EnableOrgMembershipFee, EnableEventFee
					, EnableStationReservation, EnableCashNCheque,CreatedDate)
					SELECT @CurrentOrganizationId, EnableLicenseFee, EnableOrgMembershipFee, EnableEventFee
					, EnableStationReservation, EnableCashNCheque, @CurDate
					FROM 
						OrgPaymentSettingByPPN
					WHERE
						OrganizationId = @ParentId;
						
					-- Copy Score Setting
					INSERT INTO EvaluationScoreSettings
					(OrganizationId, BestScore, WorstScore, CreatedDate, UseColorCode)
					SELECT @CurrentOrganizationId, BestScore, WorstScore,  @CurDate, UseColorCode
					FROM
						EvaluationScoreSettings
					WHERE
						OrganizationId = @ParentId;
						
					-- Leader Board Setting	(TOP 5 Activity to measure )
					INSERT INTO OrgLeaderBoardSetting
					(OrganizationId, IsActivityOrStat, GameStatisticsId, PBActivityId, CreatedDate)
					SELECT @CurrentOrganizationId,  IsActivityOrStat, GameStatisticsId, PBActivityId, @CurDate
					FROM
						OrgLeaderBoardSetting
					WHERE
						OrganizationId = @ParentId;
					
					-- Bio Setting
					INSERT INTO OrgBioSettings
					(OrganizationId, SportsId, PlayingCategoryId, BioCategoryId, TargetMeasure, MeasurementUnitId,IsActive, CreatedDate)
					SELECT @CurrentOrganizationId,  SportsId, PlayingCategoryId, BioCategoryId, TargetMeasure, MeasurementUnitId,IsActive, @CurDate
					FROM
						OrgBioSettings
					WHERE
						OrganizationId = @ParentId;
						
					-- Organization Notification setting
					INSERT INTO OrgNotificationSettings
					(OrganizationId, NotificationSettingsId, IsActive, CreatedDate)
					SELECT @CurrentOrganizationId,  NotificationSettingsId, IsActive, @CurDate
					FROM
						OrgNotificationSettings
					WHERE
						OrganizationId = @ParentId;
			
				END;


				DECLARE @MemberType INT;
			--	DECLARE @CurDate Date;
				SELECT @MemberType = MemberTypeId FROM MemberType WHERE ShortName = 'CO';

				--SET @CurDate = CAST(@CreatedDate AS DATE)	
				
		
				
				EXEC [dbo].[sp.OrganizationCoach.Update]
													@ActionType = 'ADD'
													,@UserId = @UserId
													,@OrganizationId = @CurrentOrganizationID
													,@SportsId = @DefaultSportsId
													,@AvailableId = 1
													--,@CoachRoleId = NULL
													,@ReportTo = NULL
													--,@CoachType = @Row_JoinType
													,@ContractStatusId = NULL
													,@MemberStatusId = NULL
													,@MemberTypeId = @MemberType
													--,@CoachTitleId = NULL
													,@JoinDate =  @CurDate
													,@JoinStatus = NULL
													,@LastStatus = NULL
													,@IsActive = 1
													,@CreatedDate = @CurDate
													,@ReturnPrimaryID = ''
													,@MsgType = @MsgType OUTPUT
													,@MsgText = @MsgText OUTPUT
				
				
				-- inserting user Status as Active
				/*INSERT INTO OrgUserStatus
				(OrganizationId, UserId, UserstatusId, EffectiveDate, CreatedDate)
				VALUES
				(@CurrentOrganizationID, @UserId, @UserStatusId, GetUTCDate(), GetUTCDate());
					*/

				EXEC [dbo].[sp.OrganizationUserRoles.Update]
					@ActionType = 'ADD',
					@OrganizationRoleId = 0,
					@OrganizationId = @CurrentOrganizationID,
					@UserId = @UserId,
					@RoleName = 'Org_Admin',
					@ReturnPrimaryID = '',
					@MsgType = '',
					@MsgText = ''

					
			END TRY
			BEGIN CATCH
				SET @ReturnPrimaryID = ''
				SET @MsgType='ERROR'
				SET @MsgText='Transaction not completed.'						
				ROLLBACK TRANSACTION ADD_UPDATE_INFO
				RETURN
			END CATCH

			SET @ReturnPrimaryID = ''
			SET @MsgType='OK'
			SET @MsgText='Data added successfully.'
		END
		ELSE IF (@ActionType = 'UPDATE')
		BEGIN
			-- Validate for Sports type such that any  Organization Team added already should stop from updating new sports 
			DECLARE @CurrentSportsID INT
			SELECT @CurrentSportsID = DefaultSportsId, @UserId = UserId
			FROM [dbo].[OrganizationInfo] WITh(NOLOCK) WHERE OrganizationId =  @OrganizationId
			AND DeletedDate IS NULL
			
			IF EXISTS (SELECT 1 FROM [dbo].[OrganizationInfo] WITH (NOLOCK)
						WHERE
							OrganizationId <> @OrganizationId
							AND OrganizationName = @OrganizationName)
			BEGIN
				SET @ReturnPrimaryID = ''
				SET @MsgType='ERROR'
				SET @MsgText= ''''+ @OrganizationName +''' Organization already exists.'
				ROLLBACK TRANSACTION ADD_UPDATE_INFO
				RETURN		
			END;
			
			

			CREATE TABLE #Tmp_ChildOrgs
			(
				OrganizationId INT
			)

			Insert into #Tmp_ChildOrgs
			EXEC [dbo].[sp.OrganizationInfo.GetChildOrgs] @OrganizationId = @OrganizationId

			IF EXISTS(SELECT 1 FROM #Tmp_ChildOrgs WHERE OrganizationId = @ParentId)
			BEGIN
				SET @ReturnPrimaryID = ''
				SET @MsgType='ERROR'
				SET @MsgText='Child organization cannot be made parent.'
				ROLLBACK TRANSACTION ADD_UPDATE_INFO
				RETURN
			END

			IF EXISTS(
				SELECT 1 
				FROM [dbo].[OrgSeasonTeam] 
				WHERE OrganizationID = @OrganizationId AND DeletedDate IS NULL) AND (@DefaultSportsID <> @CurrentSportsID AND @DefaultSportsID <> 0)
			BEGIN
				ROLLBACK TRANSACTION ADD_UPDATE_INFO
				SET @MsgType = 'ERROR'
				SET @MsgText = 'Organization teams is already in use.'
				SET @ReturnPrimaryID = ''

				RETURN
			END

			
			IF ((@HasAgeGroupEnabled_New <> @HasAgeGroupEnabled_Prev) AND (@HasAgeGroupEnabled_New <> -1) 
					AND EXISTS (SELECT 1 FROM [dbo].[PlayingCategory] WHERE OrganizationId = @OrganizationId AND DeletedDate IS NULL)
				)
			BEGIN
				ROLLBACK TRANSACTION ADD_UPDATE_INFO
				SET @MsgType = 'ERROR'
				SET @MsgText = 'Playing category exists for selected organization type.'
				SET @ReturnPrimaryID = ''

				RETURN;
			END
			
			BEGIN TRY
				UPDATE [dbo].[OrganizationInfo]
				SET 
					[OrganizationName] = @OrganizationName
					,[EmailAddress]		= @EmailAddress
					,[GoverningId]		= @GoverningId 
					,[DefaultSportsId]	= @DefaultSportsID
					,[IsActive]			= @IsActive
					,[UpdatedBy]		= @RequestingUserId
					,[UpdatedDate]		= @CurDate
					,[ProfilePhoto]		= (CASE WHEN ISNULL(@ProfilePhoto,'') = '' THEN  [ProfilePhoto]	ELSE @ProfilePhoto END)
					,BrandImage = (CASE WHEN ISNULL(@BrandImage,'') = '' THEN  [BrandImage]	ELSE @BrandImage END)
					,OrgIntroduction = @OrgIntroduction
					,OrgFooter = @OrgFooter
					,[PhoneNumber]		= @PhoneNumber		
					,[Website]		= @Website 
					,[GoverningOrganization]		= @GoverningOrganization 
					,[League]		= @League 
					,[TimeZone] = @TimeZone
					,[TaxID]			= @TaxID
					,[PrimaryColor]		= @PrimaryColor
					,[SecondaryColor]	= @SecondaryColor
					,[OrganizationTypeId] =  @OrganizationTypeId 
					,[ParentId]	= @ParentId
					,AllowPlayerInMultipleTeam = @AllowPlayerInMultipleTeam
					,PPNDomain = @PPNDomain
				WHERE OrganizationId = @OrganizationId
				
			END TRY
			BEGIN CATCH
				SET @ReturnPrimaryID = ''
				SET @MsgType='ERROR'
				SET @MsgText='Transaction not completed.'						
				ROLLBACK TRANSACTION ADD_UPDATE_INFO
				RETURN
			END CATCH

			SET @ReturnPrimaryID = ''
			SET @MsgType='OK'
			SET @MsgText='Data edited successfully.'
		END

		DECLARE	@Address_ActionType VARCHAR(10) = @ActionType
		DECLARE @ReturnID_Address VARCHAR(25) = ''
		DECLARE @AddressId INT

		BEGIN TRY
		
			
			SET @AddressId = ISNULL((SELECT TOP 1 AddressId FROM [dbo].[Address] WITH(NOLOCK) 
							WHERE 
								OrganizationId = @CurrentOrganizationID 
								AND AddressType IS NULL
								AND DeletedDate IS NULL),0);
			SELECT 
				@Address_ActionType = CASE WHEN @AddressId = 0 THEN 'ADD' ELSE 'UPDATE' END
			
			SELECT @AddressId, @UserId,@CurrentOrganizationID,@AddressOf,@AddressType,@Address1,@Address2,@City,@StateId,@CountryId
			,@ZipCode, 1, @CurDate,@RequestingUserId,@RequestingUserId,@CurDate,@ApartmentSuite
			EXEC [dbo].[sp.Address.Update]
				@ActionType			= @Address_ActionType
				,@AddressId			= @AddressId
				,@UserId			= @UserId
				,@OrganizationId	= @CurrentOrganizationID
				,@AddressOf			= @AddressOf
				,@AddressType		= @AddressType
				,@Address1			= @Address1
				,@Address2			= @Address2
				,@City				= @City
				,@StateId			= @StateId
				,@CountryId			= @CountryId
				,@ZipCode			= @ZipCode
				--,@PhoneNumber		= @PhoneNumber
				,@IsActive			= 1
				,@CreatedDate		= @CurDate
				,@CreatedBy			= @RequestingUserId
				,@UpdatedBy			= @RequestingUserId
				,@UpdatedDate		= @CurDate
				,@ApartmentSuite	= @ApartmentSuite
				,@ReturnPrimaryID   = @ReturnID_Address OUTPUT
				,@MsgType			= @MsgType			OUTPUT
				,@MsgText			= @MsgText			OUTPUT
				
			
		END TRY
		BEGIN CATCH
			SET @ReturnPrimaryID = ''
			SET @MsgType='ERROR'
			SET @MsgText='Transaction not completed.'						
			ROLLBACK TRANSACTION ADD_UPDATE_INFO
			RETURN
		END CATCH
	END
	ELSE
	BEGIN
		BEGIN TRY
			UPDATE [dbo].[OrganizationInfo]
			SET 
				[IsActive]	= 0
				,[DeletedBy] = @RequestingUserId
				,[DeletedDate] = @CurDate
			WHERE OrganizationId = @OrganizationId
		END TRY
		BEGIN CATCH
			SET @ReturnPrimaryID = ''
			SET @MsgType='ERROR'
			SET @MsgText='Transaction not completed.'						
			ROLLBACK TRANSACTION ADD_UPDATE_INFO
			RETURN
		END CATCH
		SET @MsgType='OK'
		SET @MsgText='Data deleted successfully.'
	END

	SET @ReturnPrimaryID  = CAST(@CurrentOrganizationID AS VARCHAR(25))

	IF @MsgType = 'ERROR' 
	BEGIN
		
		ROLLBACK TRANSACTION ADD_UPDATE_INFO
		RETURN
	END

	SET @MsgText='Transaction completed successfully.'
	--SELECT @MsgType, @MsgText, @ReturnPrimaryID

	COMMIT TRANSACTION ADD_UPDATE_INFO

END;