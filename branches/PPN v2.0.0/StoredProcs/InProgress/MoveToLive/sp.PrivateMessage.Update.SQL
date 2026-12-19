
/* This Procedure is used to Insert, Update the PrivateMessage
Created by: Manoj Kumar Shrestha
Created Date: 28-May-2015


Test: 
DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[sp.PrivateMessage.Update]
	@ActionType = 'ADD'
	,@PrivateMessageGUID	= null
	,@AuthorId	= 3
	,@Subject	= 'test'
	,@Text	= 'message'
	,@MessageState	= 'N'
	,@CreatedOnUtc	= '12/5/2015'
	,@SentOnUtc = '12/5/2015'
	,@DeletedDate = null
	,@ParentGUID	= null
	,@InviteesListXML = '<Invitees> 
				<Invitee> <InviteeId> 1 </InviteeId> <InviteeType> I </InviteeType>  
				</Invitee>
				<Invitee> <InviteeId> 2 </InviteeId> <InviteeType> I </InviteeType>  
				</Invitee>
			</Invitees>'
	,@PrivateMessageAttachment = -- TABLE INPUT
	,@ReturnPrimaryID	 = @ReturnPrimaryID OUTPUT
	,@MsgType	 =	@MsgType OUTPUT
	,@MsgText	 =	@MsgText OUTPUT
	
	SELECT @MsgType, @MsgText, @ReturnPrimaryID 

	 -- 'I' Individual, 'T' Team, 'G' Group
*/


/*
Updated By: 	
Change Log Date: 
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.PrivateMessage.Update]
(
	@ActionType 		VARCHAR(10)
	,@PrivateMessageGUID	VARCHAR(MAX) = NULL				-- value will come at update and Delete state only
	,@AuthorId			INT
	,@Subject			VARCHAR(200)
	,@Text				VARCHAR(MAX)
	,@MessageState		CHAR(1)
	,@CreatedOnUtc		DATETIME
	,@SentOnUtc			DATETIME
	,@IsPartnerEmail	BIT
	,@DeletedDate		DATETIME
	,@ParentGUID 		VARCHAR(MAX) = NULL
	,@InviteesListXML 		XML
	,@PrivateMessageAttachment AS [dbo].[PrivateMessageAttachmentType]  READONLY
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@ReturnPrimaryGUID	VARCHAR(50) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
)
AS
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @CurrentDate DATETIME = GETUTCDATE();
	DECLARE @PrivateMessageOutput table ( ID int );
	DECLARE @PrivateMessageTeamOutput table ( ID int );
	DECLARE @PrivateId	INT, @PrivateTeamId INT;
	DECLARE @InviteeId INT, @InviteeType VARCHAR(4);
	DECLARE @ParentId INT
	
	
	
	
	IF (@ActionType <> 'ADD'
		AND NOT EXISTS (SELECT 1 FROM [dbo].[PrivateMessage] WITH (NOLOCK) WHERE [GUID] = @PrivateMessageGUID))
	BEGIN
		SET @ReturnPrimaryGUID = ''
		SET @ReturnPrimaryID = ''
		SET @MsgType='ERROR'
		SET @MsgText='Record does not exist.'
		RETURN;		
	END;
		
	IF ISNULL(@ParentGUID,'') <> ''
	BEGIN
		SELECT @ParentId = Id FROM [dbo].[PrivateMessage] WITH (NOLOCK) WHERE [GUID] = @ParentGUID;
	END;
	
		
	IF (@ActionType <> 'DELETE' )
	BEGIN
		IF @ActionType = 'ADD' 
		BEGIN
			IF @CreatedOnUtc IS NOT NULL 
				SET @CurrentDate = @CreatedOnUtc;
			
		
			-- INSERT DATA INTO PRIVATE MESSAGE (MAIN TABLE)
			INSERT INTO [dbo].[PrivateMessage]
			(AuthorId, Subject, Text, IsDeletedByAuthor, MessageState, CreatedOnUtc,SentOnUtc, ParentId, IsPartnerEmail)
			Output inserted.Id into @PrivateMessageOutput
			VALUES
			(@AuthorId, @Subject, @Text, 0, @MessageState, @CurrentDate, @CurrentDate, @ParentId, @IsPartnerEmail);
			
			SELECT @PrivateId = ID from @PrivateMessageOutput;
			
			--=== INSERT ATTACHED FILE DATA (INFO)
			IF EXISTS (SELECT 1 FROM @PrivateMessageAttachment WHERE FileName IS NOT NULL)
			BEGIN
				INSERT INTO dbo.PrivateMessageAttachment
				(PrivateMessageId,FileName,FileType,FileExtension,MimeType,Codec,FilePath,FileSizeInBytes)
				SELECT @PrivateId,FileName,FileType,FileExtension,MimeType,Codec,FilePath,FileSizeInBytes
				FROM @PrivateMessageAttachment
				WHERE FileName IS NOT NULL;
			END;
			
		END;	
			
		ELSE IF @ActionType = 'UPDATE'
		BEGIN
			UPDATE
				[dbo].[PrivateMessage]
			SET 
				Subject = CASE WHEN ISNULL(@Subject,'') = '' THEN Subject ELSE @Subject END
				,Text = CASE WHEN ISNULL(@Text,'') = '' THEN Text ELSE @Text END
				,MessageState = CASE WHEN ISNULL(@MessageState,'') = '' THEN MessageState ELSE @MessageState END
				,SentOnUtc = CASE WHEN ISNULL(@SentOnUtc,'') = '' THEN SentOnUtc ELSE @SentOnUtc END
			WHERE
				GUID = @PrivateMessageGUID
				AND ISNULL(IsDeletedByAuthor,0) = 0
				AND MessageState = 'D';
													
			SELECT @PrivateId =  Id FROM [dbo].[PrivateMessage] WITH (NOLOCK) WHERE [GUID] = @PrivateMessageGUID;
			
			--=== INSERT ATTACHED FILE DATA (INFO)
			IF EXISTS (SELECT 1 FROM @PrivateMessageAttachment WHERE FileName IS NOT NULL)
			BEGIN
				INSERT INTO dbo.PrivateMessageAttachment
				(PrivateMessageId,FileName,FileType,FileExtension,MimeType,Codec,FilePath,FileSizeInBytes)
				SELECT @PrivateId,FileName,FileType,FileExtension,MimeType,Codec,FilePath,FileSizeInBytes
				FROM @PrivateMessageAttachment
				WHERE FileName IS NOT NULL;
			END;

			IF @MessageState <> 'D'
			BEGIN
				DELETE FROM [dbo].[PrivateMessageDraft]
				WHERE PrivateMessageId = @PrivateId;
			END;



		END;
					
		--Initialize XML Pointer
		DECLARE @XmlPtr AS INT;
		DECLARE @TeamCnt INT;
		SELECT
			ROW_NUMBER() OVER(ORDER BY doc.col.value('InviteeId[1]','int')) AS ID
			,doc.col.value('InviteeId[1]','int') InviteeId
			,doc.col.value('InviteeType[1]','CHAR(1)') InviteeType
		INTO #tmpInviteesList
		FROM @InviteesListXML.nodes('/Invitees/Invitee') doc(col)

		-- INSERTING XML DATA INTO TEMPORARY TABLE
		/*EXECUTE sp_xml_preparedocument @XmlPtr OUTPUT, @InviteesListXML;	
		SELECT ROW_NUMBER() OVER(ORDER BY InviteeId) AS ID, * INTO #tmpInviteesList FROM
			OPENXML (@XmlPtr, '/Invitees/Invitee', 2) WITH
			(
				InviteeId INT,
				InviteeType CHAR(1)
			);

		EXECUTE sp_xml_removedocument @XmlPtr;*/
				
			--Message is not drafted
		IF @MessageState <> 'D' 
		BEGIN
			/*UPDATE
				[dbo].[PrivateMessage]
			SET 
				Subject = CASE WHEN ISNULL(@Subject,'') = '' THEN Subject ELSE @Subject END
				,Text = CASE WHEN ISNULL(@Text,'') = '' THEN Text ELSE @Text END
				,MessageState = CASE WHEN ISNULL(@MessageState,'') = '' THEN MessageState ELSE @MessageState END
				,SentOnUtc = CASE WHEN ISNULL(@SentOnUtc,'') = '' THEN SentOnUtc ELSE @SentOnUtc END
			WHERE
				GUID = @PrivateMessageGUID
				AND ISNULL(IsDeletedByAuthor,0) = 0
				AND MessageState = 'D';*/
		
			-- INVITATION FOR TEAM
			DECLARE TeamCursor CURSOR FOR
			SELECT InviteeId, InviteeType 
			FROM  
				#tmpInviteesList 
			WHERE 
				InviteeType = 'T' OR InviteeType = 'G';
			
			-- OPENING CURSOR
			OPEN TeamCursor;
			--FETCHING CURSOR
			FETCH NEXT FROM TeamCursor INTO @InviteeId, @InviteeType;
			
			-- STARTING LOOP
			WHILE @@FETCH_STATUS = 0
				BEGIN
					-- INSERTING INTO TEAMGROUP
					INSERT INTO [dbo].[PrivateMessageTeamGroup]
					(TeamGroupId, TeamGroupType, PrivateMessageId)
						OUTPUT Inserted.Id INTO @PrivateMessageTeamOutput
					VALUES (@InviteeId, @InviteeType, @PrivateId);
					
					-- CURRENTLY GENERATED ID
					--SELECT @PrivateTeamId = ID from @PrivateMessageTeamOutput;
					SET @PrivateTeamId = (select  MAX(ID) from @PrivateMessageTeamOutput)
					--FOR THE TEAM AND GROUP TYPE INVITEEE
					IF(@InviteeType='T')
					BEGIN
						--INSERTING INTO INDIVIDUAL (PLAYER OF THE TEAM)
						INSERT INTO [dbo].[PrivateMessageIndividual]
						(UserId, TeamGroupId, PrivateMessageId, ReadOnUtc, IsDeletedByReceiver)
						SELECT OP.UserId, @PrivateTeamId, @PrivateId, NULL, NULL
						FROM 
							[dbo].[OrgSeasonTeamRoster] OSTR WITH (NOLOCK)
						INNER JOIN
							[dbo].[OrgPlayer] OP WITH (NOLOCK)
							ON OSTR.PlayerId = OP.PlayerId
						INNER  JOIN
							VWOrgUserLatestStatus VUL
							ON OP.OrganizationId = VUL.OrganizationId
							AND OP.UserId = VUL.UserId
						INNER JOIN 
							ContractStatus CS WITH (NOLOCK) 
							ON VUL.UserStatusId = CS.StatusId 
							AND CS.DeletedDate IS NULL
						LEFT JOIN
							[dbo].[PrivateMessageIndividual] PMI WITH (NOLOCK)
							ON OP.UserId = PMI.UserId
							AND PMI.PrivateMessageId = @PrivateId
							AND PMI.DeletedDate IS NULL 
						WHERE 
							OSTR.SeasonTeamId = @InviteeId
							AND CS.LookupName = 'activeUserstatus'
							--AND @CurDate BETWEEN VLS.EffectiveDate AND EffectiveToDate
							AND OSTR.DeletedDate IS NULL
							AND PMI.Id IS NULL;
						
						-- INSERTING COACH OF THE TEAM
						INSERT INTO [dbo].[PrivateMessageIndividual]
						(UserId, TeamGroupId, PrivateMessageId, ReadOnUtc, IsDeletedByReceiver)
						SELECT OC.UserId, @PrivateTeamId, @PrivateId, NULL, NULL
						FROM 
							[dbo].[SeasonTeamCoach] STC WITH (NOLOCK)
						INNER JOIN
							[dbo].[OrganizationCoach] OC WITH (NOLOCK)
							ON STC.CoachId = OC.CoachId
						LEFT JOIN
							[dbo].[PrivateMessageIndividual] PMI WITH (NOLOCK)
							ON OC.UserId = PMI.UserId
							AND PMI.PrivateMessageId = @PrivateId
							AND PMI.DeletedDate IS NULL 
						WHERE 
							STC.SeasonTeamId = @InviteeId
							AND STC.DeletedDate IS NULL
							AND PMI.Id IS NULL;
					END
					ELSE IF( @InviteeType='G')
					BEGIN
						INSERT INTO [dbo].[PrivateMessageIndividual]
						(UserId, TeamGroupId, PrivateMessageId, ReadOnUtc, IsDeletedByReceiver)
						 SELECT OGM.UserId, @PrivateTeamId, @PrivateId, NULL, NULL
						FROM 
							[dbo].OrgGroupMember OGM WITH (NOLOCK)
						WHERE OGM.OrgGroupId=@InviteeId
						   
					END
					-- FETCHING THE CURSOR
					FETCH NEXT FROM TeamCursor INTO @InviteeId, @InviteeType;
			
				END;
				-- END OF WHILE LOOP
			
			CLOSE TeamCursor;
			DEALLOCATE TeamCursor;
			
			-- INVITATION IS FOR INDIVIDUAL
			-- HERE TeamGroup Is NULL, cause User is directly Invited
			INSERT INTO [dbo].[PrivateMessageIndividual]
			(UserId, TeamGroupId, PrivateMessageId, ReadOnUtc, IsDeletedByReceiver)			
			SELECT T.InviteeId, NULL, @PrivateId, NULL , NUll
			FROM #tmpInviteesList T
			LEFT JOIN
				[dbo].[PrivateMessageIndividual] PMI WITH (NOLOCK)
				ON T.InviteeId = PMI.UserId
				AND PMI.PrivateMessageId = @PrivateId
				AND PMI.DeletedDate IS NULL
			WHERE 
				InviteeType = 'I'
				AND PMI.Id IS NULL;
				
			DELETE FROM [dbo].[PrivateMessageDraft]
			WHERE PrivateMessageId = @PrivateId;
			
		END;
		ELSE   -- MESSAGE IS DRAFTED
		BEGIN
			IF NOT EXISTS (SELECT 1 FROM [dbo].[PrivateMessageDraft] WHERE PrivateMessageId = @PrivateId)
			BEGIN
				INSERT INTO [dbo].[PrivateMessageDraft]
				(PrivateMessageId, ReceiverId, ReceiverType)
				SELECT @PrivateId, InviteeId, InviteeType
				FROM #tmpInviteesList;
			END;
			ELSE
			BEGIN
				DELETE FROM [dbo].[PrivateMessageDraft]
				WHERE PrivateMessageId = @PrivateId;
				
				INSERT INTO [dbo].[PrivateMessageDraft]
				(PrivateMessageId, ReceiverId, ReceiverType)
				SELECT @PrivateId, InviteeId, InviteeType
				FROM #tmpInviteesList;
				
			END;
		
		END;		
		
		SELECT @ReturnPrimaryGUID = GUID FROM [dbo].[PrivateMessage] WITH (NOLOCK) WHERE Id = @PrivateId;	
		SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@PrivateId)
		SET @MsgType='OK'
		SET @MsgText='Transaction successful.'
			
	END;
	ELSE
	BEGIN
		IF @DeletedDate IS NOT NULL 
			SET @CurrentDate = @DeletedDate
			
		UPDATE
			[dbo].[PrivateMessage]
		SET 
			IsDeletedByAuthor = 1
			,DeletedDate = @CurrentDate
		WHERE 
			GUID = @PrivateMessageGUID;
		
		SET @ReturnPrimaryGUID = @PrivateMessageGUID;
		SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@PrivateId)
		SET @MsgType='OK'
		SET @MsgText='Data Deleted successfully.'
	
	END;
		-- END OF 'DELETE' ACTION TYPE
		
	DROP TABLE #tmpInviteesList;

END;