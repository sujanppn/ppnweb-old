/* This procedure is used to take attendance of invitees
CreatedBy : Anjana
CreatedDate : 25-Aug-2015

TEST:
Declare @MsgType VARCHAR(10), @MsgText VARCHAR(100)
Exec [dbo].[sp.EventMeta.SaveAttendancelist]
@EventMetaId = 1207
,@RequestingUserId = 383
,@AttendeesXML = '<ArrayOfEventAttendance>
					<EventAttendance>
						<UserId>384</UserId>
						<EventInviteesId>3420</EventInviteesId>
					</EventAttendance>
				</ArrayOfEventAttendance>'
,@MsgType = @MsgType OUTPUT
,@MsgText = @MsgText OUTPUT

Select @MsgType, @MsgText
*/

/*
Updated By: 
Change Log Date: 26-Aug-2015
Desc: 
*/
 

ALTER procedure [dbo].[sp.EventMeta.SaveAttendancelist]
(
	@EventMetaId INT,
	@RequestingUserId INT,
	@AttendeesXML XML,
	@MsgType  VARCHAR(10)  = NULL OUTPUT,
	@MsgText VARCHAR(100) = NULL OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @CurrentDate DATETIME = GETUTCDATE(), @IsSignupRequired  BIT = 0
	DECLARE @AttendeesCnt INT, @QuotaLimit INT,@AttendedCnt INT
	
	SELECT @IsSignupRequired = IsSignupRequired 
	FROM 
		[dbo].[EventMeta] WITH (NOLOCK)
	WHERE 
		EventMetaId = @EventMetaId
		AND DeletedDate IS NULL;
	
	-- Converting XML value into Tabular Form
	SELECT
		doc.col.value('UserId [1]','INT') AS UserId,
		--doc.col.value('EventInviteesId [1]','INT') AS EventInviteesId,
		@EventMetaId AS EventMetaId
	INTO #SaveAttendanceList
	FROM @AttendeesXML.nodes ('/ArrayOfEventAttendance/EventAttendance') doc(col)
	
	
	--=== TO CHECK QUOTA LIMIT 
	SELECT @AttendeesCnt = count(*) 
	FROM 
		#SaveAttendanceList T
	LEFT JOIN
		InviteesAttendance IA
		ON T.UserId = IA.UserId
		AND T.EventMetaId = IA.EventMetaId
		AND (ISNULL(IA.IsSignUped,0) = 1 OR ISNULL(IA.AcceptEvent,0) = 1)
		AND IA.DeletedDate IS NULL
	WHERE
		IA.InviteesAttendanceId IS NULL	;
	
	SELECT @QuotaLimit = ISNULL(MaxMemberAllowed,0) FROM EventMeta WHERE EventMetaId = @EventMetaId;
	
	SELECT @AttendedCnt = COUNT(*) 
	FROM 
		[dbo].[InviteesAttendance] WITH (NOLOCK)
	WHERE 
		(EventInviteesId IN (SELECT EventInviteesId FROM [dbo].[EventInvitees] WITH (NOLOCK)
									WHERE EventMetaId = @EventMetaId AND InviteeType IN ('P','U') AND DeletedDate IS NULL)
			OR EventMetaId = @EventMetaId)
		AND (ISNULL(IsSignUped,0) = 1 OR ISNULL(AcceptEvent,0) = 1)
		AND DeletedDate IS NULL;
		
	IF @QuotaLimit < (@AttendeesCnt+@AttendedCnt)
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Event quota limit will be exceed. Please choose lesser attendees checking you quota limit';
		RETURN;
	END;
	
	
		 
	--Update #SaveAttendanceList Set EventInviteesId = NULL WHERE EventInviteesId = 0
	--Select * from #SaveAttendanceList
		
	BEGIN TRANSACTION EventAttendance
	IF EXISTS (Select 1 FROM #SaveAttendanceList SA WITH (NOLOCK)
				INNER JOIN
					[dbo].[InviteesAttendance] IA
					ON IA.EventMetaId = SA.EventMetaId
					AND SA.UserId = IA.userID
				WHERE
					IA.AttendanceFlag = 0
					AND IA.EventMetaId = @EventMetaId
					AND IA.DeletedDate IS NULL)
	BEGIN
		print 'update - 1'
		BEGIN TRY
			Update IA
			SET
				IA.AttendanceFlag = 1,
				IA.IsSignuped = (CASE WHEN @IsSignupRequired = 1 THEN 1 ELSE 0 END),
				IA.AcceptEvent = (CASE WHEN @IsSignupRequired <> 1 THEN 1 ELSE 0 END),
				IA.SignupBy = (CASE WHEN IA.SignupBy IS NULL THEN @RequestingUserId ELSE IA.SignupBy END),
				IA.SignupDate = (CASE WHEN IA.SignupDate IS NULL THEN @CurrentDate ELSE IA.SignupDate END),
				IA.AttendanceDate = @CurrentDate,
				IA.EventMetaId = @EventMetaId,
				IA.UpdatedBy = @RequestingUserId,
				IA.UpdatedDate = @CurrentDate			
			FROM 
				[dbo].[InviteesAttendance] IA
			Inner Join
				#SaveAttendanceList SA
				ON IA.EventMetaId = SA.EventMetaId
				AND SA.UserId = IA.userID
			WHERE
				IA.AttendanceFlag = 0
				AND IA.EventMetaId = @EventMetaId
				AND	IA.DeletedDate IS NULL;
		END TRY
		BEGIN CATCH
			ROLLBACK TRANSACTION EventAttendance
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Error in updating InviteesAttendance';
			RETURN;
		END CATCH
	END
	IF EXISTS (Select 1 FROM [dbo].[InviteesAttendance] IA WITH (NOLOCK)
				LEFT JOIN
					#SaveAttendanceList SA
					ON IA.EventMetaId = SA.EventMetaId
					and SA.UserId = IA.userID
				WHERE
					IA.EventMetaId = @EventMetaId
					AND IA.AttendanceFlag = 1
					AND IA.DeletedDate IS NULL
					AND SA.UserId IS NULL)
	BEGIN
		print 'update - 2'
		BEGIN TRY
			Update IA
			SET
				IA.AttendanceFlag = 0,
				IA.UpdatedBy = @RequestingUserId,
				IA.UpdatedDate = @CurrentDate			
			FROM 
				[dbo].[InviteesAttendance] IA WITH (NOLOCK)
			LEFT JOIN
				#SaveAttendanceList SA
					ON IA.EventMetaId = SA.EventMetaId
					and SA.UserId = IA.userID
			WHERE
			IA.EventMetaId = @EventMetaId 
			AND IA.AttendanceFlag = 1
			AND IA.DeletedDate IS NULL
			AND SA.UserId IS NULL
		END TRY
		BEGIN CATCH
			ROLLBACK TRANSACTION EventAttendance
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Error in updating InviteesAttendance';
			RETURN;
		END CATCH
	END

	ELSE IF EXISTS (Select 1 FROM #SaveAttendanceList SA WITH (NOLOCK)
					LEFT JOIN
						[dbo].[InviteesAttendance] IA
						ON IA.EventMetaId = SA.EventMetaId
						AND SA.EventMetaId = @EventMetaId
						AND SA.UserId = IA.userID
						AND IA.DeletedDate IS NULL
					WHERE
						IA.InviteesAttendanceId IS NULL)
	BEGIN
		print 'Insert - 1'
		BEGIN TRY
		INSERT INTO[dbo].[InviteesAttendance]
			(
					[EventMetaId],
					[UserId],
					[IsSignUped],
					[AcceptEvent],
					[AttendanceFlag],						
					[AttendanceDate],
					[SignupBy],
					[SignupDate],
					[UpdatedBy],
					[UpdatedDate]
				)
				select T.EventMetaId, T.UserId,(CASE WHEN @IsSignupRequired = 1 THEN 1 ELSE 0 END)
				,(CASE WHEN @IsSignupRequired <> 1 THEN 1 ELSE 0 END)
				,1,@CurrentDate,@RequestingUserId,@CurrentDate, @RequestingUserId,@CurrentDate
				 from 
					#SaveAttendanceList  T 						
				LEFT JOIN  
					[dbo].[InviteesAttendance] IA WITH (NOLOCK)
					ON IA.EventMetaId = T.EventMetaId
					AND T.EventMetaId = @EventMetaId
					AND IA.UserID = T.UserId
					AND IA.DeletedDate IS NULL
				WHERE 
					IA.InviteesAttendanceId IS NULL
		END TRY
		BEGIN CATCH
			ROLLBACK TRANSACTION EventAttendance
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Error in Inserting InviteesAttendance';
			RETURN;
		END CATCH
					
	END;

	-- ADDED ON 26-Jul-2017 ======== INSERTING INTO TRYOUT IF Event's Program Type is Like Evaluation, tryouts etc.
	IF EXISTS(Select 1 from EventMeta EM WITH (NOLOCK) 
			JOIN
		ProgramType PT WITH (NOLOCK) ON EM.ProgramTypeCode = PT.ProgramTypeCode
		Where EM.EventMetaId = @EventMetaId
		AND PT.IsEvaluationRequired = 1
		AND EM.DeletedDate IS NULL) 
	BEGIN
	
		-- ONLY PLAYERS ARE SELECTED
		SELECT  DISTINCT S.UserId, S.EventMetaId
		INTO #PlayerOnly
		FROM
			#SaveAttendanceList S 
		INNER JOIN
			UserInfo UI WITH (NOLOCK) 
			ON S.UserId = UI.UserId
		INNER JOIN 
			EditionCategory EC 
			ON UI.EditionCategoryId = EC.EditionCategoryId 
		WHERE
			EC.ShortName = 'PL'
			AND UI.DeletedDate IS NULL
			
			
		MERGE Tryouts AS T
		USING #PlayerOnly P
			ON T.UserId = P.UserId
			AND T.EventMetaId = P.EventMetaId
		WHEN MATCHED THEN
			UPDATE SET T.InviteStatus = 'J'
				, T.IsInWaitingList = 0
				, T.UpdatedDate = @CurrentDate
				, T.UpdatedBy	= @RequestingUserId
		WHEN NOT MATCHED THEN
			INSERT(EventMetaId, UserId, TryoutNumber, InviteStatus, CreateDate, CreatedBy, IsInWaitingList)
			VALUES(P.EventMetaId, P.UserId, NULL, 'J', @CurrentDate, @RequestingUserId, 0);
		
		
		
		
	END
	
	/*
	BEGIN TRY
		IF EXISTS(SELECT  1 FROM Tryouts WHERE EventMetaId = @EventMetaId AND DeletedDate IS NULL)
		BEGIN
			UPDATE T SET T.InviteStatus = 'J', UpdatedBy = @RequestingUserId, UpdatedDate = @CurrentDate 
				FROM Tryouts T 
				JOIN InviteesAttendance IA 
				ON T.EventMetaId = IA.EventMetaId AND T.UserId = IA.UserID 
				WHERE
					T.EventMetaId = @EventMetaId
					AND IA.AttendanceFlag = 1	
					AND IA.DeletedDate IS NULL
					AND T.DeletedDate IS NULL
		END
	END TRY
	BEGIN CATCH
		INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
		Values(Error_number(),Error_Message(),'sp.EventMeta.SaveAttendancelist',
		'Error in updating InviteStatus in Tryouts', Error_Line(), GetUtcDate(),@RequestingUserId);
	END CATCH*/
	
	
	COMMIT TRANSACTION EventAttendance
	SET @MsgType ='OK'
	SET @MsgText ='Transaction Sucessful'
END