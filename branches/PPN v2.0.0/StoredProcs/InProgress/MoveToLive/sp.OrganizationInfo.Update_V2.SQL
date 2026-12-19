
/*
Created by: Prashant
Created on: 2/2/2015
DESC: UPDATE DATA TO TABLE [dbo].[OrganizationInfo] & [dbo].[Address]
TEST: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[sp.OrganizationInfo.Update]
@ActionType			= 'UPDATE'
,@OrganizationId	= 1060
--,@OrganizationName	= 'TesOrg1'
--,@EmailAddress		= 'prashantchalise@hotmail.com'
--,@GoverningId		= 0
--,@DefaultSportsID	= 1
--,@IsActive			= true
--,@RequestingUserId			= 31
--,@CreatedDate		= '2/3/2015 7:41:49 AM'
,@UpdatedBy			= 43
,@UpdatedDate		= '2/3/2015 7:41:49 AM'
--,@DeletedBy			= 31
--,@DeletedDate		= '2/3/2015 7:41:49 AM'
--,@ProfilePHoto		= ''
--,@BrandImage = ''
--,@OrgIntroduction = NULL
--,@TaxID				= '2121'
,@UserId			= 43
--,@PrimaryColor		= ''Per
--,@SecondaryColor	= ''
--,@AddressOf			= ''
--,@AddressType		= ''
--,@Address1			= ''
--,@Address2			= ''
--,@City				= ''
--,@StateId			= 3
--,@CountryId			= 1
--,@ZipCode			= ''
--,@PhoneNumber		= ''
--,@ApartmentSuite	= ''
--,@ReturnPrimaryID	=	@ReturnPrimaryID OUTPUT
,@MsgType			=	@MsgType OUTPUT
,@MsgText			=	@MsgText OUTPUT
,@OrganizationTypeId = 9

SELECT @MsgType, @MsgText, @ReturnPrimaryID

*/


/*
Updated By: Manoj Kumar Shrestha
Change Log Date: 09-Mar-2015
Desc: Procedure 'sp.OrganizationCoach.Update' is added For the ActionType = 'ADD'
*/

ALTER PROCEDURE [dbo].[sp.OrganizationInfo.Update_V2]
(
	@ActionType			VARCHAR(10)
	--Start of Organization Info
	,@OrganizationId	INT = 0
	-- ,@OrganizationCode	VARCHAR(5) = NULL
	,@OrganizationName	VARCHAR(200) = NULL
	,@EmailAddress		VARCHAR(150) = NULL
	,@GoverningId		INT  = NULL
	,@DefaultSportsID	INT  = 0
	,@IsActive			BIT = NULL
	,@RequestingUserId			INT = 0
	,@ProfilePHoto		VARCHAR(MAX) = NULL
	,@BrandImage		VARCHAR(MAX) = NULL
	,@OrgIntroduction	VARCHAR(MAX) = NULL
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
	,@TimeZone VARCHAR(100) = 'Central Standard Time'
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

		IF NOT EXISTS( 
			SELECT 1 
			FROM [dbo].[OrganizationInfo] WITh(NOLOCK)  
			WHERE UserId = @RequestingUserId AND OrganizationId = @OrganizationId
			)
			BEGIN
				SET @ReturnPrimaryID = ''
				SET @MsgType='ERROR'
				SET @MsgText='Permission denied: User not allowed to perform current transaction.'
				RETURN
			END
		SELECT  TOP 1
			@HasAgeGroupEnabled_Prev = CASE WHEN ISNULL(OT.AgeLevelDisplay,0) = 1 THEN 1 ELSE 0 END
		FROM  [dbo].[OrganizationInfo] OI WITH(NOLOCK)
		INNER JOIN [dbo].[OrganizationType] OT WITH(NOLOCK) ON OT.OrganizationTypeId  = OI.OrganizationTypeId
 		WHERE [OrganizationId] = @OrganizationId

		IF (@OrganizationTypeId <> 0)
			BEGIN
				SELECT 
					@HasAgeGroupEnabled_New = CASE WHEN ISNULL(OT.AgeLevelDisplay,0) = 1 THEN 1 ELSE 0 END
				FROM [dbo].[OrganizationType] OT WITH(NOLOCK)
				WHERE OT.OrganizationTypeId = @OrganizationTypeId

			END


	END

DECLARE @CurrentOrganizationID INT = @OrganizationId

BEGIN TRANSACTION ADD_UPDATE_INFO

IF (@ActionType <> 'DELETE')
	BEGIN
		IF (@ActionType = 'ADD')
			BEGIN
				-- CHECK IF USERID IS NULL OR NOT
				IF (ISNULL(@UserId,0) = 0)
				BEGIN
					SET @ReturnPrimaryID = ''
						SET @MsgType='ERROR'
						SET @MsgText='Missing user information.'						
						ROLLBACK TRANSACTION ADD_UPDATE_INFO
						RETURN
				END

				-- CHECK IF ORGANIZATION EXISTS FOR SAME USER
				IF EXISTS (SELECT 1 FROM [dbo].[OrganizationInfo] WHERE DefaultSportsId = @DefaultSportsID AND DeletedDate IS NULL AND UserId = @UserId AND @ActionType = 'ADD')
				BEGIN
					SET @ReturnPrimaryID = ''
					SET @MsgType='ERROR'
					SET @MsgText='An organization for same sports already exists for same user.'
					ROLLBACK TRANSACTION ADD_UPDATE_INFO
					RETURN
				END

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
						,[EmailAddress]
						,[GoverningId]
						,[DefaultSportsId]
						,[IsActive]
						,[CreatedBy]
						,[CreatedDate]
						,[ProfilePhoto]
						,BrandImage
						,OrgIntroduction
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
					)
					VALUES
					(
						@OrganizationCode
						,@OrganizationName
						,@EmailAddress
						,@GoverningId
						,@DefaultSportsId
						,@IsActive
						,@RequestingUserId
						,@CurDate
						,@ProfilePhoto
						,@BrandImage
						,@OrgIntroduction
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
					)
					
					SET @CurrentOrganizationID = @@IDENTITY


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
					INSERT INTO OrgUserStatus
					(OrganizationId, UserId, UserstatusId, EffectiveDate, CreatedDate)
					VALUES
					(@CurrentOrganizationID, @UserId, @UserStatusId, GetUTCDate(), GetUTCDate());
					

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
					SET @MsgType='ERROR'
					SET @MsgText='Transaction not completed.'						
					ROLLBACK TRANSACTION ADD_UPDATE_INFO
					RETURN
				END CATCH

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
						,[GoverningId]		= CASE WHEN ISNULL(@GoverningId,0) = 0 THEN [GoverningId] ELSE @GoverningId END
						,[DefaultSportsId]	= CASE WHEN ISNULL(@DefaultSportsId,0) = 0 THEN [DefaultSportsId] ELSE @DefaultSportsID END
						,[IsActive]			= @IsActive
						,[UpdatedBy]		= @RequestingUserId
						,[UpdatedDate]		= @CurDate
						,[ProfilePhoto]		= CASE WHEN ISNULL(@ProfilePhoto,'') = '' THEN [ProfilePhoto] ELSE @ProfilePhoto END
						,BrandImage	= CASE WHEN ISNULL(@BrandImage,'') = '' THEN BrandImage ELSE @BrandImage END
						,OrgIntroduction = @OrgIntroduction
						,[PhoneNumber]		= CASE WHEN ISNULL(@PhoneNumber,'') = '' THEN [PhoneNumber] ELSE @PhoneNumber END					
						,[Website]		= CASE WHEN ISNULL(@Website,'') = '' THEN [Website] ELSE @Website END
						,[GoverningOrganization]		= CASE WHEN ISNULL(@GoverningOrganization,'') = '' THEN [GoverningOrganization] ELSE @GoverningOrganization END
						,[League]		= CASE WHEN ISNULL(@League,'') = '' THEN [League] ELSE @League END
						,[TimeZone] = @TimeZone
						,[TaxID]			= @TaxID
						,[PrimaryColor]		= @PrimaryColor
						,[SecondaryColor]	= @SecondaryColor
						,[OrganizationTypeId] = CASE WHEN ISNULL(@OrganizationTypeId,0) = 0 THEN [OrganizationTypeId] ELSE @OrganizationTypeId END
					WHERE OrganizationId = @OrganizationId
				END TRY
				BEGIN CATCH
					SET @MsgType='ERROR'
					SET @MsgText='Transaction not completed.'						
					ROLLBACK TRANSACTION ADD_UPDATE_INFO
					RETURN
				END CATCH 
				

				SET @MsgType='OK'
				SET @MsgText='Data edited successfully.'
			END

		DECLARE	@Address_ActionType VARCHAR(10) = @ActionType
		DECLARE @ReturnID_Address VARCHAR(25) = ''
		DECLARE @AddressId INT
		
		
		BEGIN TRY
			SELECT @AddressId = AddressId FROM [dbo].[Address] WITH(NOLOCK) WHERE OrganizationId = @CurrentOrganizationID AND DeletedDate IS NULL

			SET @AddressId = ISNULL(@AddressId,0)

			SELECT 
				@Address_ActionType = CASE WHEN @AddressId = 0 THEN 'ADD' ELSE 'UPDATE' END
			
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






