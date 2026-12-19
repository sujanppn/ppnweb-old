

/* THIS PROCEDURE IS USED For Bulk Issue/Terminate OrgLicense License to the Player
Created by:      Manoj Kumar Shrestha
Created Date:    09-Aug-2016
Desc:            get data from [dbo].[OrgLicenseForPlayer]
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)
EXEC [dbo].[Lc.OrgLicenseForPlayer.BulkAction]
	@ActionType = 'ISSUE'
	,@OrgLicenseId	= 24
	,@UserIdsXML	= 
		'<ArrayOfUsers>
			<Users>
				<UserId>10</UserId>
				<Remarks>License</Remarks>
				<OrgLicenseForPlayerId></OrgLicenseForPlayerId>
			</Users>
			<Users>
				<UserId>11</UserId>
				<Remarks>License</Remarks>
				<OrgLicenseForPlayerId></OrgLicenseForPlayerId>
			</Users>
			<Users>
				<UserId>18</UserId>
				<Remarks>License</Remarks>
				<OrgLicenseForPlayerId></OrgLicenseForPlayerId>
			</Users>
		</ArrayOfUsers>'		
	,@EffectiveFromDate	 = '8/01/2016'
	,@EffectiveToDate = '08/04/2016'
	,@RequestingUserId	 = 0
	,@MsgType  =	@MsgType OUTPUT
	,@MsgText =	@MsgText OUTPUT	

SELECT @MsgType, @MsgText

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[Lc.OrgLicenseForPlayer.BulkAction]
(
	@ActionType		VARCHAR(60) 
	,@OrgLicenseId		INT = 0
	,@UserIdsXML		XML = ''
	,@EffectiveFromDate	DATE = NULL
	,@EffectiveToDate	DATE = NULL
	,@RequestingUserId		INT = 0
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT	
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @CurDate DATE = GETUTCDATE(), @CurDateTime DATETIME = GETUTCDATE();
	DECLARE @AvailableLicense INT = 0,@PlayerCnt INT;
	DECLARE @OrgLicenseOUTPUT TABLE (Id INT);
	
	IF @EffectiveFromDate IS NULL
		SET @EffectiveFromDate = @CurDateTime
	IF @EffectiveToDate IS NULL
		SET @EffectiveToDate = @CurDateTime
	
	SELECT
			doc.col.value('UserId[1]','INT') As UserId
			,doc.col.value('Remarks[1]','VARCHAR(MAX)') As Remarks
			,doc.col.value('OrgLicenseForPlayerId[1]','INT') As OrgLicenseForPlayerId
		INTO #Tmp_Users
		FROM @UserIdsXML.nodes('/ArrayOfUsers/Users') doc(col)
	
	
	IF @ActionType = 'ISSUE'
	BEGIN
	
	-- CHECK THE AVAILABLE LICNESE FOR PLAYER
		SELECT @AvailableLicense = AvailablePlayerLicense FROM VWAvailableOrgPlayerLicense 
			WHERE OrgLicenseId = @OrgLicenseId;
		
		-- COUNT TOTAL PLAYER TO ISSUE LICENSE
		SELECT @PlayerCnt = COUNT(*) FROM #Tmp_Users;
		
		-- IF NUMBER OF PLAYER IS GREATER THAN AVAILABLE LICENSE
		IF @PlayerCnt > @AvailableLicense
		BEGIN
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Player License exceeds. Your available License = ' + CAST(@AvailableLicense AS VARCHAR(10));
			RETURN;
		END;
		
		-- check if given organization license is active or not
		IF EXISTS (SELECT 1 FROM [dbo].[VWOrgLicense]
					WHERE OrgLicenseId = @OrgLicenseId
					AND @CurDateTime BETWEEN EffectiveFromDate AND EffectiveToDate)
		BEGIN
			-- CHECK, USER IS VALID FOR LICENSE OR NOT
			IF EXISTS (SELECT 1
							FROM 
								[dbo].[OrgPlayer] OP WITH (NOLOCK)
							INNER JOIN
								[dbo].[OrgLicense] OL WITH (NOLOCK)
								ON OP.OrganizationId = OL.OrganizationId
								AND OL.OrgLicenseId = @OrgLicenseId
								AND OP.DeletedDate IS NULL
							INNER JOIN
								VWUserActiveOrg VUAO
								ON OP.OrganizationId = VUAO.OrganizationId
								AND OP.UserId = VUAO.UserId
							RIGHT JOIN
								#Tmp_Users T
								ON OP.UserId = T.UserId
							WHERE
								OP.UserId IS NULL)
			BEGIN
				SET @MsgType = 'ERROR'
				SET @MsgText = 'Not a valid player list to issue license'
				RETURN;
			END;
			
			-- check if player already got the orgLicense
			IF EXISTS (SELECT 1
						FROM
							[dbo].[OrgLicenseForPlayer] OLP WITH (NOLOCK)
						INNER JOIN
							#Tmp_Users T
							ON OLP.UserId = T.UserId
						WHERE
							OLP.OrgLicenseId = @OrgLicenseId
							AND @CurDate BETWEEN CAST(OLP.EffectiveFromDate AS DATE) 
											AND CAST(ISNULL(OLP.EffectiveToDate, @Curdate) AS DATE))
			BEGIN
				SET @MsgType = 'ERROR'
				SET @MsgText = 'Some of players already has a Organization License'
				RETURN;
			END;
			
			
			INSERT INTO [dbo].[OrgLicenseForPlayer]
			(OrgLicenseId, UserId, EffectiveFromDate, EffectiveToDate, Remarks, CreatedDate)
			SELECT @OrgLicenseId, UserId, @EffectiveFromDate, NULL, Remarks, @CurDateTime
			FROM #Tmp_Users;				
		
		END;
		
		SET @MsgType = 'OK'
		SET @MsgText = 'Successfully issued'
	END;
	
	ELSE IF @ActionType = 'TERMINATE'
	BEGIN
		-- CHECK LIST OF PLAYES TO TERMINATE IS CORRECT FOR OrgLicense or NOT
		IF EXISTS (SELECT 1
					FROM 
						#Tmp_Users T
					LEFT JOIN
						[dbo].[OrgLicenseForPlayer] OLP WITH (NOLOCK)
						ON OLP.OrgLicenseForPlayerId = T.OrgLicenseForPlayerId
						AND OLP.OrgLicenseId = @OrgLicenseId
						AND OLP.EffectiveToDate IS NULL
					WHERE
						OLP.OrgLicenseForPlayerId IS NULL)
		BEGIN
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Not a valid player list'
			RETURN;
		END;
		
		UPDATE 
			OLP
		SET
			OLP.EffectiveToDate = @EffectiveToDate
			,OLP.UpdatedDate = @CurDateTime
		FROM
			[dbo].[OrgLicenseForPlayer] OLP
		INNER JOIN
			#Tmp_Users T
			ON OLP.OrgLicenseForPlayerId = T.OrgLicenseForPlayerId
		WHERE
			OLP.OrgLicenseId = @OrgLicenseId;
	
		SET @MsgType = 'OK'
		SET @MsgText = 'Successfully terminated'
	END;
	
	
END;
	