
/* THIS PROCEDURE IS USED TO UPDATE USER STATUS
@Created By: Manoj Kumar Shrestha
Created Date: 16-Feb-2016

Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)
Exec  [dbo].[sp.OrgPlayerStatus.Update]
	@PlayerId = 373
	,@UserStatusId = 1
	,@RequestingUserId = 3
	,@MsgType = @MsgType OUTPUT
	,@MsgText = @MsgText OUTPUT
	
SELECT @MsgType, @MsgText
	

*/
/*	
@Updated By : 
Updated Date : 
Changed Remarks : 
*/


ALTER PROCEDURE [dbo].[sp.OrgPlayerStatus.Update]
(
	@PlayerId			INT
	,@UserStatusId		INT
	,@RequestingUserId 	INT
	,@MsgType	VARCHAR(10) = NULL OUTPUT
	,@MsgText	VARCHAR(200) = NULL OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @OrganizationId INT, @UserId INT;
	
	DECLARE @CurrentDate DATETIME = GETUTCDATE();
	
	IF ISNULL(@PlayerId,0) = 0
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Player should not be null';
		RETURN;
	END;
	
	IF ISNULL(@UserStatusId,0) = 0
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'User status should not be null';
		RETURN;
	END;
	
	IF NOT EXISTS (SELECT 1 FROM [dbo].[ContractStatus] WITH (NOLOCK)
					WHERE StatusId = @UserStatusId
					AND UseFor = 'userstatus'
					AND DeletedDate IS NULL)
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Not a valid user status';
		RETURN;
	END;
	
	-- selecting Oragnization and user id 
	SELECT @OrganizationId = OrganizationId , @UserId = UserId
	FROM 
		[dbo].[OrgPlayer]
	WHERE
		PlayerId = @PlayerId
		AND DeletedDate IS NULL;
	
	IF NOT EXISTS (SELECT 1 FROM VWOrgUserLatestStatus
					WHERE
						OrganizationId = @OrganizationId
						AND UserId = @UserId
						AND UserStatusId = @UserStatusId)
	BEGIN	
		UPDATE 
			OUS
		SET
			OUS.EffectiveToDate = @CurrentDate
		FROM
			[dbo].[OrgUserStatus] OUS WITH (NOLOCK)
		INNER JOIN
			VWOrgUserLatestStatus VOUS
			ON OUS.OrgUserStatusId = VOUS.OrgUserStatusId
		WHERE 
			VOUS.OrganizationId = @OrganizationId
			AND VOUS.UserId = @UserId
			AND OUS.EffectiveToDate IS NULL;
								
		INSERT INTO [dbo].[OrgUserStatus]
		(OrganizationId, UserId, UserStatusId, EffectiveDate, CreatedBy , CreatedDate)
		VALUES
		(@OrganizationId, @UserId, @UserStatusId, @CurrentDate, @RequestingUserId, @CurrentDate);

		
	END;
	
	SET @MsgType = 'OK'
	SET @MsgText = 'DATA UPDATED';

END;