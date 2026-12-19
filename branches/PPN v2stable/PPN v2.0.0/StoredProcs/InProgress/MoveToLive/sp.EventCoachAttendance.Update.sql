/* THIS PROCEDURE IS USED FOR EVENT COACH ATTENDANCE
@Created By: Vivek Shrestha
Created Date: 04-APR-2016 

Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)
Exec  [dbo].[sp.EventCoachAttendance.Update]
	@EventMetaId =1
	,@CoachIds = '18,1045,2341'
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

ALTER PROCEDURE [dbo].[sp.EventCoachAttendance.Update]
(
	@EventMetaId INT
	,@CoachIds VARCHAR(MAX)
	,@RequestingUserId	INT = NULL
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(200) =	NULL OUTPUT
)
AS
BEGIN

	DECLARE @CurrentDate DATETIME = GETUTCDATE();
	
	--INSERTING comma seperated value into the Temp. Table
	Select CAST(Items as int) as Items into #TmpCoachAttendees from [dbo].SplitBy(@CoachIds, ',');
	
	BEGIN TRANSACTION EventCoachAttendance
	-- UPDATING InviteesAttendance
	BEGIN TRY
		--DELETE EVENT COACHES THAT ARE NOT IN CoachIds

		Update ECA 
		SET DeletedDate = @CurrentDate,
			DeletedBy = @RequestingUserId
		FROM EventCoachAttendance ECA
		JOIN
			[dbo].[EventCoach] EC WITH (NOLOCK) ON ECA.EventCoachId = EC.EventCoachId
		JOIN
			[dbo].[EventMeta] EM WITH (NOLOCK) ON EC.EventMetaId = EM.EventMetaId
		LEFT JOIN
			#TmpCoachAttendees T ON T.Items = EC.CoachId
		Where
			T.Items IS NULL
			AND EM.EventMetaId = @EventMetaId
			AND EM.DeletedDate IS NULL
			AND ECA.DeletedDate IS NULL
			AND EC.DeletedDate IS NULL

		--INSERT IF USER IS NOT INSERTED
		INSERT INTO [dbo].[EventCoachAttendance] (EventCoachId, CreatedBy, CreatedDate)
		SELECT EC.EventCoachId, @RequestingUserId, @CurrentDate
		FROM #TmpCoachAttendees T
		INNER JOIN
			[dbo].[EventCoach] EC WITH (NOLOCK)
			ON T.Items = EC.CoachId
		LEFT JOIN
			[dbo].[EventCoachAttendance] ECA WITH (NOLOCK)
			ON ECA.EventCoachId = EC.EventCoachId AND ECA.DeletedDate IS NULL
		WHERE
			ECA.EventCoachAttendanceId IS NULL
			AND EC.EventMetaId = @EventMetaId
			AND EC.DeletedDate IS NULL

		COMMIT TRANSACTION EventCoachAttendance;
		SET @MsgType = 'OK';
		SET @MsgText = 'Transaction Updated Successfully';
	END TRY

	BEGIN CATCH
		SET @MsgType = 'ERROR';
		SET @MsgText = 'Transaction Terminated abnormally';
		ROLLBACK TRANSACTION EventCoachAttendance;
		RETURN;
	END CATCH
END;
-- END OF PROCEDURE



