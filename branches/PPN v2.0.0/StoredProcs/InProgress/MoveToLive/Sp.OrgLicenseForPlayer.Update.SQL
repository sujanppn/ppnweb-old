
/* THIS PROCEDURE IS USED TO GET ORG License History and detail
Created by:      Manoj Kumar Shrestha
Created Date:    13-Jul-2016
Desc:            get data from [dbo].[OrgLicenseDtl]
Test: 
EXEC [dbo].[sp.OrgLicenseDtl.Get]
	@OrgLicenseDtlId = 0
	,@OrglicenseId = 0
	,@OrganizationId = 13
	,@RequestingUserId	 = 0
	,@PageNumber  = 1
	,@PageSize  = 20
	,@ShowAll  = 0


*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

CREATE PROCEDURE [dbo].[sp.OrgLicenseForPlayer.IssueTerminate]
(
	@ActionType		VARCHAR(60) 
	,@OrgLicenseForPlayerId 	INT = 0
	,@OrgLicenseId		INT = 0
	,@UserId		INT = 0
	,@EffectiveFromDate	DATE = NULL
	,@EffectiveToDate	DATE = NULL
	,@Remarks		VARCHAR(500) = NULL
	,@RequestingUserId		INT = 0
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT	
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @CurDate DATE = GETUTCDATE() ;
	DECLARE @AvailableLicense INT = 0;
	DECLARE @OrgLicenseOUTPUT TABLE (Id INT);
	SET @ReturnPrimaryID = ''
	
	IF @ActionType = 'ISSUE'
	BEGIN
		-- CHECK THE AVAILABLE LICNESE
		SELECT @AvailableLicense = AvailablePlayerLicense FROM VWAvailableOrgPlayerLicense 
			WHERE OrgLicenseId = @OrgLicenseId;
		
		IF @AvailableLicense > 0
		BEGIN
			INSERT INTO [dbo].[OrgLicenseForPlayer]
			(OrgLicenseId, UserId, EffectiveFromDate, EffectiveToDate, Remarks, CreatedDate)
			OUTPUT inserted.OrgLicenseForPlayerId INTO @OrgLicenseOUTPUT
			VALUES
			(@OrgLicenseId, @UserId, @EffectiveFromDate, null, @Remarks, @CurDate);
			
			SELECT @OrgLicenseForPlayerId = Id FROM @OrgLicenseOUTPUT;
			
			SET @ReturnPrimaryID = @OrgLicenseForPlayerId 
			SET @MsgType = 'OK'
			SET @MsgText = 'License provided to Player'
		END;
		ELSE
		BEGIN
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Player License exceeds'
			RETURN;
		END;
				
	END;
		-- expire the player license
	ELSE IF @Actiontype = 'TERMINATE'
	BEGIN
		UPDATE 
			[dbo].[OrgLicenseForPlayer]
		SET
			EffectiveToDate = @EffectiveToDate
			,UpdatedDate = @CurDate
		WHERE
			OrgLicenseId = @OrgLicenseId;
			
		SET @MsgType = 'OK'
		SET @MsgText = 'Player License terminated'
	END;
	
END;
	