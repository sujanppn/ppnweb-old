/* This Procedure is used to Get detail of PrivateMessage 
Created by: Manoj Kumar Shrestha
Created Date: 02-Jun-2015


Test: 
EXEC [dbo].[sp.PrivateMessageDetail.Get]
	@GUID = '77952E96-B64F-4C9E-BBF5-2F0565CE6035'
	,@RequestingUserId = 3
*/
--Select * from PrivateMessage 
--Where Subject = 'test unread msg'
--order by 1 desc
--Select * from [PrivateMessageTeamGroup] Where PrivateMessageId = 96
--Select * from [PrivateMessageIndividual] Where PrivateMessageId = 96
--Select * from [PrivateMessageDraft] Where PrivateMessageId = 96

/*
Updated By:Manoj Kumar Shrestha 	
Change Log Date: 16-May-2018	
Desc: Attached file list selected
*/
ALTER PROCEDURE [dbo].[sp.PrivateMessageDetail.Get]
(
	@GUID	VARCHAR(MAX) = NULL
	,@RequestingUserId INT = NULL
	,@IsReceiver BIT = 0
)
AS
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	IF @GUID IS NULL
		BEGIN
			RETURN;
		END;
		
	SELECT PM.Id, PM.GUID, PM.AuthorId
	,(UI.FirstName + ' '+UI.LastName) As AuthorName
	, PM.Subject, PM.Text AS Message, PM.IsDeletedByAuthor, PM.MessageState, PM.CreatedOnUtc,PM.SentOnUtc, PM.DeletedDate
	,'[' +
		ISNULL((STUFF((SELECT 	', '
					+'{"FileName":' + '"' + ISNULL(PA.FileName,'') + '",' 
					+ '"FileType":' + '"' + ISNULL(PA.FileType,'') + '",' 
					+ '"FileExtension":' + '"' + ISNULL(PA.FileExtension,'') + '",' 
					+ '"FileGuid":' + '"' + ISNULL(CAST(PA.FileGuid AS VARCHAR(100)),'') + '",' 
					+ '"FilePath":' + '"' + ISNULL(PA.FilePath,'') +  '"}'
				FROM
					PrivateMessageAttachment PA
				WHERE
					PA.PrivateMessageId = PM.Id
				FOR XML PATH (''), root('MyString'), type 
		 ).value('/MyString[1]','varchar(max)'),1,2,'')),'')
		+']' AS AttachedFile
	Into #Tmp_PrivateMessage
	FROM 
		[dbo].[PrivateMessage] PM WITH(NOLOCK)
	INNER JOIN
		[dbo].[UserInfo] UI WITH (NOLOCK)
		ON PM.AuthorId = UI.UserId
	WHERE
		PM.GUID = @GUID;
		
	ALTER TABLE #Tmp_PrivateMessage ADD InviteesList VARCHAR(MAX);
	
	-- FOR SEND MESSAGE, REPLY AND FORWARD
	IF EXISTS (SELECT 1 FROM #Tmp_PrivateMessage WHERE MessageState <> 'D' )
		BEGIN
			IF (SELECT AuthorId FROM #Tmp_PrivateMessage) != @RequestingUserId
			BEGIN
				UPDATE #Tmp_PrivateMessage
				SET InviteesList = (SELECT '[{"InviteeId":' + '"'  + CAST(UI.UserId AS VARCHAR(10)) 
								+'",' + '"InviteeName":' + '"' + [dbo].[JSONEscaped](UI.FirstName) + ' ' + [dbo].[JSONEscaped](Ui.LastName)
								+'",' + '"InviteeType":' + '"I"}]'
					FROM UserInfo UI WHERE UserId = @RequestingUserId)
			END 
			ELSE
			BEGIN
				UPDATE
					T
				SET InviteesList = '['+
						CASE WHEN A.TeamList IS NOT NULL AND B.IndividualList IS NOT NULL  AND C.GroupList IS NOT NULL THEN
						(ISNULL(A.TeamList,'')+','+ ISNULL(B.IndividualList,'')+','+ ISNULL(C.GroupList,''))
						WHEN A.TeamList IS NOT NULL AND B.IndividualList IS NOT NULL  THEN
							(ISNULL(A.TeamList,'')+','+ ISNULL(B.IndividualList,''))
						WHEN B.IndividualList IS NOT NULL  AND C.GroupList IS NOT NULL THEN
							(ISNULL(B.IndividualList,'')+','+ ISNULL(C.GroupList,''))
						WHEN A.TeamList IS NOT NULL AND C.GroupList IS NOT NULL  THEN
							(ISNULL(A.TeamList,'')+','+ ISNULL(C.GroupList,'')) 
						ELSE (ISNULL(A.TeamList,'')+ ISNULL(B.IndividualList,'')+ ISNULL(C.GroupList,'')) END + ']'
				FROM
					#Tmp_PrivateMessage T
				LEFT JOIN
				(
					SELECT 
						Id,
						TeamList = 
						STUFF((SELECT 
								', '+'{"InviteeId":' + '"' + CAST(TG.TeamGroupId AS VARCHAR(10)) 
								+'",' + '"InviteeName":' + '"' + [dbo].[JSONEscaped](ST.SeasonTeamName)
								+'",' + '"InviteeType":' + '"' + TG.TeamGroupType +  '"}'
							FROM
								#Tmp_PrivateMessage T_B
							INNER JOIN
								[dbo].[PrivateMessageTeamGroup] TG WITH (NOLOCK)
								ON T_B.Id = TG.PrivateMessageId
							INNER JOIN
								[dbo].[OrgSeasonTeam] ST WITH (NOLOCK)
								ON TG.TeamGroupId = ST.SeasonTeamId AND TG.TeamGroupType='T'
							FOR XML PATH (''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),1,2,'')
					FROM 
						#Tmp_PrivateMessage T_A
					) A
				ON T.Id = A.Id
				LEFT JOIN
				(
					SELECT
						Id,
						IndividualList =
						STUFF((SELECT 
								', '+'{"InviteeId":' + '"' + CAST(I.UserId AS VARCHAR(10)) 
								+'",' + '"InviteeName":' + '"' + [dbo].[JSONEscaped](UI.FirstName) + ' ' + [dbo].[JSONEscaped](Ui.LastName)
								+'",' + '"InviteeType":' + '"I"}'
							FROM
								#Tmp_PrivateMessage T_B
							INNER JOIN
								[dbo].[PrivateMessageIndividual] I WITH (NOLOCK)
								ON T_B.Id = I.PrivateMessageId
							INNER JOIN
								[dbo].[UserInfo] UI WITH (NOLOCK)
								ON I.UserId = UI.UserId
							WHERE 
								I.TeamGroupId IS NULL
							FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),1,2,'')
					FROM 
						#Tmp_PrivateMessage T_A
				
				)B
				ON T.Id = B.Id

				LEFT JOIN
			  (
				SELECT 
					T_A.Id,
					GroupList = 
					STUFF((SELECT 
							', '+'{"InviteeId":' + '"' + CAST(TG.TeamGroupId AS VARCHAR(10)) 
							+'",' + '"InviteeName":' + '"' + [dbo].[JSONEscaped](OG.Name)
							+'",' + '"InviteeType":' + '"' + TG.TeamGroupType +  '"}'
							--', '+ OG.Name
						FROM
							#Tmp_PrivateMessage T_B
						INNER JOIN
							[dbo].[PrivateMessageTeamGroup] TG WITH (NOLOCK)
							ON T_B.Id = TG.PrivateMessageId
						INNER JOIN
							[dbo].[OrgGroup] OG WITH (NOLOCK)
							ON TG.TeamGroupId = OG.OrgGroupId AND TG.TeamGroupType='G'
						WHERE 
							T_B.Id = T_A.Id
						FOR XML PATH ('') , root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),1,2,'')
				FROM 
					#Tmp_PrivateMessage T_A
					GROUP BY T_A.Id
				) C
			ON T.Id = C.Id
			END
		END;
		
	-- FOR DRAFT MESSAGE
	ELSE
		BEGIN
			UPDATE
				T
			SET InviteesList = '['+ 
					CASE WHEN A.TeamList IS NOT NULL AND B.IndividualList IS NOT NULL AND C.GroupList IS NOT NULL THEN
					(ISNULL(A.TeamList,'')+','+ ISNULL(B.IndividualList,'')+','+ ISNULL(C.GroupList,''))
					ELSE (ISNULL(A.TeamList,'')+ ISNULL(B.IndividualList,'')+ ISNULL(C.GroupList,'')) END +']'
			FROM
				#Tmp_PrivateMessage T
			LEFT JOIN
			(
				SELECT 
					Id,
					TeamList = 
					STUFF((SELECT 
							', '+'{"InviteeId":' + '"' + CAST(D.ReceiverId AS VARCHAR(10)) 
							+'",' + '"InviteeName":' + '"' + [dbo].[JSONEscaped](ST.SeasonTeamName)
							+'",' + '"InviteeType":' + '"' + D.ReceiverType +  '"}'
						FROM
							#Tmp_PrivateMessage T_B
						INNER JOIN
							[dbo].[PrivateMessageDraft] D WITH (NOLOCK)
							ON T_B.Id = D.PrivateMessageId
						INNER JOIN
							[dbo].[OrgSeasonTeam] ST WITH (NOLOCK)
							ON D.ReceiverId = ST.SeasonTeamId AND D.ReceiverType='T'
						WHERE
							D.ReceiverType = 'T'
						FOR XML PATH (''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),1,2,'')
				FROM 
					#Tmp_PrivateMessage T_A
				) A
			ON T.Id = A.Id
			LEFT JOIN
			(
				SELECT
					Id,
					IndividualList =
					STUFF((SELECT 
							', '+'{"InviteeId":' + '"' + CAST(D.ReceiverId AS VARCHAR(10)) 
							+'",' + '"InviteeName":' + '"' + [dbo].[JSONEscaped](UI.FirstName) + ' ' + [dbo].[JSONEscaped](Ui.LastName)
							+'",' + '"InviteeType":' + '"I"}'
						FROM
							#Tmp_PrivateMessage T_B
						INNER JOIN
							[dbo].[PrivateMessageDraft] D WITH (NOLOCK)
							ON T_B.Id = D.PrivateMessageId
						INNER JOIN
							[dbo].[UserInfo] UI WITH (NOLOCK)
							ON D.ReceiverId = UI.UserId
						WHERE 
							D.ReceiverType = 'I'
						FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),1,2,'')
				FROM 
					#Tmp_PrivateMessage T_A
				
			)B
			ON T.Id = B.Id

		LEFT JOIN
			(
				SELECT 
					T_A.Id,
					GroupList = 
					STUFF((SELECT 
							', '+'{"InviteeId":' + '"' + CAST(D.ReceiverId AS VARCHAR(10)) 
							+'",' + '"InviteeName":' + '"' + [dbo].[JSONEscaped](OG.Name)
							+'",' + '"InviteeType":' + '"' + D.ReceiverType +  '"}'
							--', '+ OG.Name
						FROM
							#Tmp_PrivateMessage T_B
						INNER JOIN
							[dbo].[PrivateMessageDraft] D WITH (NOLOCK)
							ON T_B.Id = D.PrivateMessageId
						INNER JOIN
							[dbo].[OrgGroup] OG WITH (NOLOCK)
							ON D.ReceiverId = OG.OrgGroupId AND D.ReceiverType='G'
						WHERE 
							T_B.Id = T_A.Id
						FOR XML PATH ('') , root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),1,2,'')
				FROM 
					#Tmp_PrivateMessage T_A
					GROUP BY T_A.Id
				) C
			ON T.Id = C.Id
		   
		END;
		
	SELECT GUID, AuthorId, AuthorName, Subject,  Message, IsDeletedByAuthor, MessageState
	, CreatedOnUtc,SentOnUtc, DeletedDate,AttachedFile, InviteesList	
	FROM #Tmp_PrivateMessage;
	
	IF @IsReceiver = 1
		BEGIN
			DECLARE @ReadOnUtc DATETIME;
			DECLARE @CurrentDate DATETIME = GETUTCDATE();
			
			-- CHECK OF MESSAGE ALREADY READ OR NOT
			SELECT @ReadOnUtc = ReadOnUtc 
			FROM
				[dbo].[PrivateMessageIndividual] PMI WITH (NOLOCK)
			INNER JOIN
				#Tmp_PrivateMessage T
				ON PMI.PrivateMessageId = T.Id
			WHERE PMI.UserId = @RequestingUserId
			AND PMI.DeletedDate IS NULL
			
			IF @ReadOnUtc IS NULL
				BEGIN
					UPDATE 
						PMI
					SET ReadOnUtc = @CurrentDate
					FROM
						[dbo].[PrivateMessageIndividual] PMI WITH (NOLOCK)
					INNER JOIN
						#Tmp_PrivateMessage T
						ON PMI.PrivateMessageId = T.Id
					WHERE 
						PMI.UserId = @RequestingUserId
						AND PMI.DeletedDate IS NULL
				
				END;
			
		END;
	
	DROP TABLE #Tmp_PrivateMessage;
	
	
END;



