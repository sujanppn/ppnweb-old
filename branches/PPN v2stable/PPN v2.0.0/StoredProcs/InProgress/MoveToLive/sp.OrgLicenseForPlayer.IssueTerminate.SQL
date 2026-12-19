
/* THIS PROCEDURE IS USED TO GET ORG License History and detail
Created by:      Manoj Kumar Shrestha
Created Date:    13-Jul-2016
Desc:            get data from [dbo].[OrgLicenseDtl]
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)
EXEC [dbo].[sp.OrgLicenseForPlayer.IssueTerminate]
	@ActionType	= 'TERMINATE' 
	,@OrgLicenseForPlayerId  = 3
	,@OrgLicenseId	= 0
	,@UserId	= 0
	,@EffectiveFromDate	 = '7/14/2016'
	,@EffectiveToDate = '08/04/2016'
	,@Remarks		= NULL
	,@RequestingUserId	 = 0
	,@ReturnPrimaryID	 = @ReturnPrimaryID OUTPUT
	,@MsgType  =	@MsgType OUTPUT
	,@MsgText =	@MsgText OUTPUT	

SELECT @MsgType, @MsgText, @ReturnPrimaryID

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.OrgLicenseForPlayer.IssueTerminate]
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
	DECLARE @CurDate DATE = GETUTCDATE(), @CurDateTime DATETIME = GETUTCDATE();
	DECLARE @AvailableLicense INT = 0;
	DECLARE @OrgLicenseOUTPUT TABLE (Id INT);
	SET @ReturnPrimaryID = ''
	
	
	
	
	IF @ActionType = 'ISSUE'
	BEGIN
		-- CHECK, USER IS VALID FOR LICENSE OR NOT
		IF NOT EXISTS (SELECT 1
						FROM 
							[dbo].[OrgPlayer] OP WITH (NOLOCK)
						INNER JOIN
							[dbo].[OrgLicense] OL WITH (NOLOCK)
							ON OP.OrganizationId = OL.OrganizationId
						INNER JOIN
							VWUserActiveOrg VUAO
							ON OP.OrganizationId = VUAO.OrganizationId
							AND OP.UserId = VUAO.UserId
						WHERE
							OP.DeletedDate IS NULL
							AND OP.UserId = @UserId)
		BEGIN
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Not a valid player to issue license'
			RETURN;
		END;
	
		-- check if player already got the orgLicense
		IF EXISTS (SELECT 1
					FROM
						[dbo].[OrgLicenseForPlayer] OLP WITH (NOLOCK)
					WHERE
						OLP.UserId = @UserId
						AND OLP.OrgLicenseId = @OrgLicenseId
						AND @CurDate BETWEEN CAST(@EffectiveFromDate AS DATE) 
										AND CAST(ISNULL(@EffectiveToDate, @Curdate) AS DATE))
		BEGIN
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Player already have a Organization License'
			RETURN;
		END;
		
	
		-- CHECK THE AVAILABLE LICNESE
		SELECT @AvailableLicense = AvailablePlayerLicense FROM VWAvailableOrgPlayerLicense 
			WHERE OrgLicenseId = @OrgLicenseId;
		
		IF @AvailableLicense > 0
		BEGIN
			-- issue the license to the player		
			INSERT INTO [dbo].[OrgLicenseForPlayer]
			(OrgLicenseId, UserId, EffectiveFromDate, EffectiveToDate, Remarks, CreatedDate)
			OUTPUT inserted.OrgLicenseForPlayerId INTO @OrgLicenseOUTPUT
			VALUES
			(@OrgLicenseId, @UserId, @EffectiveFromDate, null, @Remarks, @CurDateTime);
			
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
			,UpdatedDate = @CurDateTime
		WHERE
			OrgLicenseForPlayerId = @OrgLicenseForPlayerId;
			
		SET @MsgType = 'OK'
		SET @MsgText = 'Player License terminated'
	END;
	
END;
	