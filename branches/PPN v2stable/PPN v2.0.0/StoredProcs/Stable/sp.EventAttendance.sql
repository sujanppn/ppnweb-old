

/* THIS PROCEDURE IS USED FOR PLAYER TRACKER
@Created By: Manoj Kumar Shrestha
Created Date: 09-APR-2015 

Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)
Exec  [dbo].[sp.EventAttendance]
	@EventMetaId =1
	,@UserId = '18,1045,2341'
	,@RequestingUserId = NULL
	,@MsgType	 =  @MsgType OUTPUT
	,@MsgText	 =	@MsgText OUTPUT
	
SELECT @MsgType MsgType, @MsgText MsgText

*/
/*	
@Updated By :
Updated Date :
Changed Remarks :
*/

ALTER PROCEDURE [dbo].[sp.EventAttendance]
(
	@EventMetaId INT
	,@UserId VARCHAR(MAX)
	,@RequestingUserId	INT = NULL
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(200) =	NULL OUTPUT
)
AS
BEGIN

	DECLARE @CurrentDate DATETIME = GETUTCDATE();
	
	--INSERTING comma seperated value into the Temp. Table
	Select CAST(Items as int) as Items into #TmpAttendees from [dbo].SplitBy(@UserId, ',');
	
	BEGIN TRANSACTION EventAttendance
	-- UPDATING InviteesAttendance
	BEGIN TRY
		-- UPDATE USER IF ALREADY EXISTS
		UPDATE
			IA
		SET 
			IA.AttendanceFlag = 1
			, IA.AttendanceDate = @CurrentDate
		FROM 
			[dbo].[InviteesAttendance] IA
		INNER JOIN 
			#TmpAttendees T
			ON IA.UserId = T.Items
		WHERE 
			(IA.EventInviteesId IN (SELECT EventInviteesId FROM [dbo].[EventInvitees]
									WHERE EventMetaId = @EventMetaId
									AND DeletedDate IS NULL)
			OR EventMetaId = @EventMetaId)
			AND IA.DeletedDate IS NULL;
									
		--INSERT IF USER IS NOT INSERTED
		INSERT INTO [dbo].[InviteesAttendance] 
		(UserId, EventMetaId, AttendanceFlag, AttendanceDate, UpdatedBy, UpdatedDate)
		SELECT Iteams, @EventMetaId, 1, @CurrentDate, @RequestingUserId, @CurrentDate
		FROM #TmpAttendees T
		LEFT JOIN
			[dbo].[InviteesAttendance] IA WITH (NOLOCK)
			ON T.Items = IA.UserId
			AND (IA.EventInviteesId IN (SELECT EventInviteesId FROM [dbo].[EventInvitees]
									WHERE EventMetaId = @EventMetaId
									AND DeletedDate IS NULL)
					OR EventMetaId = @EventMetaId)
		WHERE
			IA.UserId IS NULL
			AND IA.DeletedDate IS NULL
	
		UPDATE 
			[dbo].[InviteesAttendance] 
		SET 
			AttendanceFlag = 0
			, AttendanceDate = NULL
		WHERE 
			(EventInviteesId IN (SELECT EventInviteesId FROM [dbo].[EventInvitees]
									WHERE EventMetaId = @EventMetaId
									AND DeletedDate IS NULL)
			
			OR EventMetaId = @EventMetaId)
			AND UserId NOT IN (SELECT Items FROM #TmpAttendees);
	END TRY
			
			
	BEGIN CATCH
		SET @MsgType = 'ERROR';
		SET @MsgText = 'Transaction Terminated abnormally';
		ROLLBACK TRANSACTION EventAttendance;
		RETURN;
	END CATCH

	COMMIT TRANSACTION EventAttendance;
	SET @MsgType = 'OK';
	SET @MsgText = 'Transaction Updated Successfully';
END;
-- END OF PROCEDURE



