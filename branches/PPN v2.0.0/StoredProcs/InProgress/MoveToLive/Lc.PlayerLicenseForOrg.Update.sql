
/*
Created by:      Manoj Kumar Shrestha
Created Date:    05-Jul-2016
Desc:            get data from [dbo].[PlayerLicenseForOrg] 
Test: 
EXEC [dbo].[Lc.PlayerLicenseForOrg.Update]
@EditionCategoryId = 2


*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[Lc.PlayerLicenseForOrg.Update]
(
	@ActionType VARCHAR(10)
	,@PlayerLicenseForOrgId		INT = 0
	,@PlayerLicenseId		INT = 0 
	,@OrganizationId		INT = 0
	,@EffectiveFromDate		DATETIME = NULL
	,@EffectiveToDate		DATETIME = NULL
	,@Remarks				VARCHAR(500) = ''
	,@RequestingUserId		INT = 0
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT	
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @CurDate DATETIME = GETUTCDATE();
	DECLARE @PlayerLicenseOUTPUT TABLE (Id INT);
	DECLARE @UserId INT;
	
	SET @ReturnPrimaryID = ''
	
	IF @EffectiveFromDate IS NULL
		SET @EffectiveFromDate = @CurDate
	IF @EffectiveToDate IS NULL
		SET @EffectiveToDate = @CurDate
	
	-- ATTACH THE PLAYER LICENSE WITH ORGANIZATION
	IF @ActionType = 'INSERT'
	BEGIN
		SELECT @UserId = UserId FROM [dbo].[PlayerLicense] WITH (NOLOCK)
		WHERE PlayerLicenseId = @PlayerLicenseId;
	
		-- check selected organization is valid one or not
		IF NOT EXISTS (SELECT 1
					FROM 
						[dbo].[OrgPlayer] OP WITH (NOLOCK)
					INNER JOIN
						[dbo].[PlayerLicense] PL WITH (NOLOCK)
						ON OP.UserId = PL.UserId
					INNER JOIN
						VWUserActiveOrg VUAO
						ON OP.OrganizationId = VUAO.OrganizationId
						AND OP.UserId = VUAO.UserId
					WHERE
						PL.PlayerLicenseId = @PlayerLicenseId
						AND OP.OrganizationId = @OrganizationId
						AND OP.DeletedDate IS NULL)
		BEGIN
			SET @MsgType = 'ERROR'
			SET @MsgText = 'You are not a member of selected organization'
			RETURN;
		END; 
		
		-- check if license is in use or not
		IF EXISTS (SELECT 1 FROM [dbo].[PlayerLicenseForOrg] WITH (NOLOCK)
					WHERE
						PlayerLicenseId = @PlayerLicenseId
						AND @CurDate  BETWEEN EffectiveFromDate  AND ISNULL(EffectiveToDate, @CurDate))
		BEGIN
			SET @MsgType = 'ERROR'
			SET @MsgText = 'This License is in use'
			RETURN;
		END;
		
		-- check if user attached the license for organization
		IF EXISTS (SELECT 1 FROM [dbo].[PlayerLicense] PL WITH (NOLOCK)
					INNER JOIN [dbo].[PlayerLicenseForOrg] PLO WITH (NOLOCK)
						ON PL.PlayerLicenseId = PLO.PlayerLicenseId
					WHERE
						PL.UserId = @UserId
						AND PLO.OrganizationId = @OrganizationId
						AND @CurDate  BETWEEN PLO.EffectiveFromDate AND ISNULL(PLO.EffectiveToDate, @CurDate))
		BEGIN
			SET @MsgType = 'ERROR'
			SET @MsgText = 'License is already attached with selected Organization'
			RETURN;
		END;
		
		INSERT INTO [dbo].[PlayerLicenseForOrg]
		(
			PlayerLicenseId
			,OrganizationId
			,EffectiveFromDate
			,EffectiveToDate
			,Remarks
			,CreatedDate
		)
		OUTPUT inserted.PlayerLicenseId INTO @PlayerLicenseOUTPUT
		VALUES
		(
			@PlayerLicenseId
			,@OrganizationId
			,@EffectiveFromDate
			,NULL
			,@Remarks
			,@CurDate
		);
		
		SELECT @ReturnPrimaryID = Id FROM @PlayerLicenseOUTPUT;
		SET @MsgType = 'OK'
		SET @MsgText = 'Transaction successful'
		
	END;
	-- RELEASE THE PLAYER LICENSE FROM ORGANIZATION
	ELSE IF @ActionType = 'UPDATE'
	BEGIN
		UPDATE
			[dbo].[PlayerLicenseForOrg]
		SET
			EffectiveToDate = @EffectiveToDate 
			,UpdatedDate = @CurDate
			,Remarks = @Remarks
		WHERE
			PlayerLicenseForOrgId = @PlayerLicenseForOrgId;

		SET  @ReturnPrimaryID = @PlayerLicenseForOrgId;
		SET @MsgType = 'OK'
		SET @MsgText = 'Transaction successful'
		
	END;
	
	/*
	IF @ActionType <> 'DELETE'
	BEGIN
		IF @ActionType = 'INSERT'
		BEGIN
			
			BEGIN TRANSACTION PlayerLicense
			IF EXISTS (SELECT 1 FROM [dbo].[PlayerLicenseForOrg] 
						WHERE
							PlayerLicenseId = @PlayerLicenseId)
			BEGIN
				BEGIN TRY
				UPDATE
					[dbo].[PlayerLicenseForOrg]
				SET
					EffectiveToDate = @EffectiveFromDate - 1
				WHERE
					PlayerLicenseId = @PlayerLicenseId
					AND EffectiveFromDate = (SELECT MAX(EffectiveFromDate) FROM [dbo].[PlayerLicenseForOrg]
												WHERE 
													PlayerLicenseId = @PlayerLicenseId)
				END TRY
				BEGIN CATCH
					SET @MsgType = 'ERROR'
					SET @MsgText = 'Error in inserting player licence for organization');
					ROLLBACK TRANSACTION PlayerLicense
				END CATCH
			
			END;
		
			BEGIN TRY
			INSERT INTO [dbo].[PlayerLicenseForOrg]
			(
				PlayerLicenseId
				,OrganizationId
				,EffectiveFromDate
				,EffectiveToDate
				,Remarks
			)
			VALUES
			(
				@PlayerLicenseId
				,@OrganizationId
				,@EffectiveFromDate
				,@EffectiveToDate
				,@Remarks
			);
			END TRY
			BEGIN CATCH
				SET @MsgType = 'ERROR'
				SET @MsgText = 'Error in inserting player licence for organization');
				ROLLBACK RANSACTION PlayerLicense
			END CATCH
			
			COMMIT TRANSACTION PlayerLicense
			
			
				
		END;
	
	END;*/

END;