/* This procedure is used to Move Coach from one organization to another
Created by:     Manoj Kumar Shrestha
Created Date:   31-Jan-2017
Desc:           To Get Data From [dbo].[OrganizationCoach]
Test: 
DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)
EXEC [dbo].[sp.OrgCoach.Move]
	@FromOrgId	 = 45
	,@ToOrgId  = 55
	,@UserIds	 = '908'
	,@RequestingUserId  = 0
	,@MsgType	= @MsgType	 OUTPUT
	,@MsgText	= @MsgText	 OUTPUT

SELECT  @MsgType AS MsgType,@MsgText AS MsgText
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER Procedure [dbo].[sp.OrgCoach.Move]
(
	@FromOrgId	INT = 0
	,@ToOrgId INT = 0
	,@UserIds	VARCHAR(MAX) = ''
	,@RequestingUserId INT = 0
	,@MsgType		VARCHAR(10) =	NULL OUTPUT
	,@MsgText		VARCHAR(200) =	NULL OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurDate DATETIME = GETUTCDATE();
	
	IF ISNULL(@FromOrgId,0) = 0 
	BEGIN
		SET @MsgType= 'ERROR';
		SET @MsgText = 'Source Organization is not selected';
		RETURN;
	END;
	IF ISNULL(@ToOrgId,0) = 0 
	BEGIN
		SET @MsgType= 'ERROR';
		SET @MsgText = 'Destiny Organization is not selected';
		RETURN;
	END;
	
	IF ISNULL(@UserIds,'') = '' 
	BEGIN
		SET @MsgType= 'ERROR';
		SET @MsgText = 'Users are not selected to move';
		RETURN;
	END;
	
	IF ISNULL(@RequestingUserId,0) = 0
		SET @RequestingUserId = NULL;
	
	SELECT 
		items AS UserId
	INTO #Tmp_Users
	FROM [dbo].[SplitBy](@UserIds,',');
	
	-- if coach is already in destiny organization then delete them
	DELETE  T FROM #Tmp_Users T
	INNER JOIN
		[dbo].[OrganizationCoach] OC WITH (NOLOCK)
		ON T.UserId = OC.UserId
	WHERE 
		OC.OrganizationId = @ToOrgId;
	
	
	-- check all coach are from Source Organization
	IF EXISTS (SELECT 1 FROM
					#Tmp_Users T
				LEFT JOIN
					[dbo].[OrganizationCoach] OC WITH (NOLOCK)
					ON T.UserId = OC.UserId
					AND OC.DeletedDate IS NULL
				WHERE
					OC.OrganizationId = @FromOrgId
					AND OC.CoachId IS NULL
					)
	BEGIN
		SET @MsgType= 'ERROR';
		SET @MsgText = 'Some of users are not in given Organization';
		RETURN;
	END;
	
	BEGIN TRANSACTION CoachSave
	-- inserting coach in destiny Organization
	BEGIN TRY
		INSERT INTO [dbo].[OrganizationCoach]
		(UserId,OrganizationId,SportsId,AvailableId,ReportTo,MemberTypeId,ContractStatusId,MemberStatusId
		,JoinDate,IsActive,CreatedBy,CreatedDate)
		SELECT T.UserId,@ToOrgId,OC.SportsId,OC.AvailableId,OC.ReportTo,OC.MemberTypeId,OC.ContractStatusId,OC.MemberStatusId
		,@CurDate,1,@RequestingUserId,@CurDate
		FROM 
			#Tmp_Users T
		INNER JOIN
			[dbo].[OrganizationCoach] OC WITH (NOLOCK)
			ON T.UserId = OC.UserId
		WHERE
			OC.OrganizationId = @FromOrgId
			AND OC.DeletedDate IS NULL;
	END TRY
	BEGIN CATCH
		ROLLBACK TRANSACTION CoachSave;
		SET @MsgTypE = 'ERROR'
		SET @MsgText = 'Error in Coach Trasfer'
		INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
		Values(Error_number(),Error_Message(),'Sp.OrgCoach.Move',
		'Data Insert error in OrganizationCoach', Error_Line(), GetUtcDate(),@RequestingUserId);		
		RETURN;
	END CATCH;
	-- INSERT COACH USER STATUS	WHEN JOINED	
	BEGIN TRY
		INSERT INTO [dbo].[OrgUserStatus]
		(OrganizationId, UserId, UserStatusId, EffectiveDate, CreatedBy , CreatedDate)
		SELECT @ToOrgId, T.UserId, (select StatusId from ContractStatus WHERE LookupName =  'activeuserstatus')
		, @CurDate, NULL, @CurDate
		FROM
			#Tmp_Users T
	END TRY
	BEGIN CATCH
		ROLLBACK TRANSACTION CoachSave;
		SET @MsgTypE = 'ERROR'
		SET @MsgText = 'Error in Updating coach status'
		INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
		Values(Error_number(),Error_Message(),'Sp.OrgCoach.Move',
		'Data Insert error in OrgUserStatus', Error_Line(), GetUtcDate(),@RequestingUserId);		
		RETURN;
	END CATCH;
							
	
	-- ADDING Organization role for coach
	BEGIN TRY
		INSERT INTO [dbo].[OrganizationUserRoles]
		(OrganizationId,UserId,UserRoleId)
		SELECT @ToOrgId, T.UserId, OUR.UserRoleId
		FROM 
			#Tmp_Users T
		INNER JOIN
			[dbo].[OrganizationUserRoles] OUR WITH (NOLOCK)
			ON T.UserId = OUR.UserId
		WHERE
			OUR.OrganizationId = @FromOrgId
			AND OUR.DeletedDate IS NULL;
	END TRY
	BEGIN CATCH
		ROLLBACK TRANSACTION CoachSave;
		SET @MsgTypE = 'ERROR'
		SET @MsgText = 'Error in Updating coach role'
		INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
		Values(Error_number(),Error_Message(),'Sp.OrgCoach.Move',
		'Data Insert error in OrganizationUserRoles', Error_Line(), GetUtcDate(),@RequestingUserId);		
		RETURN;
	END CATCH;
	
	COMMIT TRANSACTION CoachSave;
	
	SET @MsgType= 'OK';
	SET @MsgText = 'OK';
	
END;
	