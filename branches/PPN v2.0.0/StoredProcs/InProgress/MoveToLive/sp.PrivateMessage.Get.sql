
/* This Procedure is used to Get list of PrivateMessage 
Created by: Manoj Kumar Shrestha
Created Date: 02-Jun-2015


Test: 
EXEC [dbo].[sp.PrivateMessage.Get]
	--@GUID = '0bf0c982-e477-4d04-9867-a223300acf0a'
	@AuthorId	 = 483
--	,@MessageState = 'A'
--	,@IsDeletedByAuthor = 0
	,@RequestingUserId= 483
	,@PageNumber	 = 1
	,@PageSize		 = 20
	,@ShowAll		 = 0
*/


/*
Updated By: 	
Change Log Date: 
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.PrivateMessage.Get]
(
	@GUID	VARCHAR(MAX) = NULL
	,@AuthorId		INT = 0
	,@MessageState	CHAR(1) = NULL
	,@IsDeletedByAuthor BIT = 0
	,@RequestingUserId INT = NULL
	,@PageNumber		INT = 1
	,@PageSize			INT = 20
	,@ShowAll			INT = 1
)
AS
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @TotalRecords INT = 0;
	
	CREATE TABLE #Tmp_PrivateMessage
	(RowNumber INT, GUID VARCHAR(MAX),Id INT, AuthorId INT, Subject VARCHAR(200), Message VARCHAR(55), IsDeletedByAuthor BIT
	, MessageState CHAR(1), CreatedOnUtc DATETIME ,SentOnUtc DATETIME, DeletedDate DATETIME ,  InviteesList VARCHAR(MAX));
	
	-- IF DRAFT MESSAGE IS SELECTING
	IF @MessageState = 'D' 
		BEGIN
			INSERT INTO #Tmp_PrivateMessage
			(RowNumber, GUID, Id, AuthorId, Subject, Message, IsDeletedByAuthor
			,MessageState, CreatedOnUtc, SentOnUtc, DeletedDate)
			SELECT (ROW_NUMBER() OVER (ORDER BY PM.ID DESC)) AS RowNumber,PM.GUID
			,PM.Id,PM.AuthorId, PM.Subject
			, (SUBSTRING(LTRIM(RTRIM([dbo].[fn_RemoveHTMLFromText](SUBSTRING(PM.Text,1,200)))),1,50)+ '...') AS Message
			, PM.IsDeletedByAuthor
			, PM.MessageState, PM.CreatedOnUtc,PM.SentOnUtc, PM.DeletedDate
			FROM 
				[dbo].[PrivateMessage] PM WITH (NOLOCK)
			WHERE 
				PM.GUID = CASE WHEN ISNULL(@GUID,'') = '' THEN PM.GUID ELSE @GUID END
				AND PM.AuthorId = CASE WHEN ISNULL(@AuthorId,0) = 0 THEN PM.AuthorId ELSE @AuthorId END
				AND ISNULL(PM.IsDeletedByAuthor,0) = ISNULL(@IsDeletedByAuthor,0)
				AND PM.MessageState = 'D';
		END;
	ELSE
		BEGIN
			INSERT INTO #Tmp_PrivateMessage
			(RowNumber, GUID, Id, AuthorId, Subject, Message, IsDeletedByAuthor
			,MessageState, CreatedOnUtc, SentOnUtc, DeletedDate)
			SELECT (ROW_NUMBER() OVER (ORDER BY PM.ID DESC)) AS RowNumber,PM.GUID
			,PM.Id,PM.AuthorId, PM.Subject
			, (SUBSTRING(LTRIM(RTRIM([dbo].[fn_RemoveHTMLFromText](SUBSTRING(PM.Text,1,200)))),1,50)+ '...') AS Message
			, PM.IsDeletedByAuthor
			, PM.MessageState, PM.CreatedOnUtc,PM.SentOnUtc, PM.DeletedDate
			FROM 
				[dbo].[PrivateMessage] PM WITH (NOLOCK)
			WHERE 
				PM.GUID = CASE WHEN ISNULL(@GUID,'') = '' THEN PM.GUID ELSE @GUID END
				AND PM.AuthorId = CASE WHEN ISNULL(@AuthorId,0) = 0 THEN PM.AuthorId ELSE @AuthorId END
				AND ISNULL(PM.MessageState,'') = CASE WHEN ISNULL(@MessageState,'') ='' THEN ISNULL(PM.MessageState,'')ELSE MessageState END
				AND PM.MessageState <> 'D'
				AND ISNULL(PM.IsDeletedByAuthor,0) = ISNULL(@IsDeletedByAuthor,0)
				AND ISNULL(PM.IsPartnerEmail,0)  = 0
		END;
		
		--select * from #Tmp_PrivateMessage

	--ALTER TABLE #Tmp_PrivateMessage ADD InviteesList VARCHAR(MAX);
	
	-- FOR SEND MESSAGE, REPLY AND FORWARD
	IF EXISTS (SELECT 1 FROM #Tmp_PrivateMessage WHERE MessageState <> 'D' )
		BEGIN
			UPDATE
				T
			SET InviteesList =  
					CASE WHEN A.TeamList IS NOT NULL AND B.IndividualList IS NOT NULL  AND  C.GroupList IS NOT NULL THEN
					(ISNULL(A.TeamList,'')+','+ ISNULL(B.IndividualList,'') +','+ ISNULL( C.GroupList,''))
					ELSE (ISNULL(A.TeamList,'')+ ISNULL(B.IndividualList,'')+ ISNULL(C.GroupList,'')) END 
			FROM
				#Tmp_PrivateMessage T
			LEFT JOIN
			(
				SELECT 
					T_A.Id,
					TeamList = 
					STUFF((SELECT 
							--', '+'{"InviteeId":' + '"' + CAST(TG.TeamGroupId AS VARCHAR(10)) 
							--+'",' + '"InviteeName":' + '"' + ST.SeasonTeamName
							--+'",' + '"InviteeType":' + '"' + TG.TeamGroupType +  '"}'
							', '+ ST.SeasonTeamName 
						FROM
							#Tmp_PrivateMessage T_B
						INNER JOIN
							[dbo].[PrivateMessageTeamGroup] TG WITH (NOLOCK)
							ON T_B.Id = TG.PrivateMessageId
						INNER JOIN
							[dbo].[OrgSeasonTeam] ST WITH (NOLOCK)
							ON TG.TeamGroupId = ST.SeasonTeamId AND TG.TeamGroupType='T'
						WHERE 
							T_B.Id = T_A.Id
						FOR XML PATH ('') , root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),1,2,'')
				FROM 
					#Tmp_PrivateMessage T_A
					GROUP BY T_A.Id
				) A
			ON T.Id = A.Id
			LEFT JOIN
			(
				SELECT
					Id,
					IndividualList =
					STUFF((SELECT 
							--', '+'{"InviteeId":' + '"' + CAST(I.UserId AS VARCHAR(10)) 
							--+'",' + '"InviteeName":' + '"' + UI.FirstName + ' ' + Ui.LastName
							--+'",' + '"InviteeType":' + '"I"}'
							', '+ UI.FullName 
						FROM
							#Tmp_PrivateMessage T_B
						INNER JOIN
							[dbo].[PrivateMessageIndividual] I WITH (NOLOCK)
							ON T_B.Id = I.PrivateMessageId
						INNER JOIN
							[dbo].[VW_UserProfile] UI WITH (NOLOCK)
							ON I.UserId = UI.UserId
						WHERE 
							T_A.Id = T_B.Id
							AND I.TeamGroupId IS NULL
						FOR XML PATH('') , root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),1,2,'')
				FROM 
					#Tmp_PrivateMessage T_A
				GROUP BY T_A.Id
				
			)B
			ON T.Id = B.Id
			LEFT JOIN
			(
				SELECT 
					T_A.Id,
					GroupList = 
					STUFF((SELECT 
							--', '+'{"InviteeId":' + '"' + CAST(TG.TeamGroupId AS VARCHAR(10)) 
							--+'",' + '"InviteeName":' + '"' + ST.SeasonTeamName
							--+'",' + '"InviteeType":' + '"' + TG.TeamGroupType +  '"}'
							', '+ OG.Name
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
				
			
			
			
		
		END;
		
	-- FOR DRAFT MESSAGE
	ELSE
		BEGIN
			UPDATE
				T
			SET InviteesList = 
					CASE WHEN A.TeamList IS NOT NULL AND B.IndividualList IS NOT NULL AND C.GroupList IS NOT NULL THEN
					(ISNULL(A.TeamList,'')+','+ ISNULL(B.IndividualList,'')+','+ ISNULL(C.GroupList,''))
					ELSE (ISNULL(A.TeamList,'')+ ISNULL(B.IndividualList,'')+ ISNULL(C.GroupList,'')) END 
			FROM
				#Tmp_PrivateMessage T
			LEFT JOIN
			(
				SELECT 
					T_A.Id,
					TeamList = 
					STUFF((SELECT 
							--', '+'{"InviteeId":' + '"' + CAST(TG.TeamGroupId AS VARCHAR(10)) 
							--+'",' + '"InviteeName":' + '"' + ST.SeasonTeamName
							--+'",' + '"InviteeType":' + '"' + TG.TeamGroupType +  '"}'
							', '+  ST.SeasonTeamName 
						FROM
							#Tmp_PrivateMessage T_B
						INNER JOIN
							[dbo].[PrivateMessageDraft] D WITH (NOLOCK)
							ON T_B.Id = D.PrivateMessageId
						INNER JOIN
							[dbo].[OrgSeasonTeam] ST WITH (NOLOCK)
							ON D.ReceiverId = ST.SeasonTeamId AND D.ReceiverType='T'
						WHERE
							T_A.Id = T_B.Id
							AND D.ReceiverType = 'T'
						FOR XML PATH ('') , root('MyString'), type 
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
							--', '+'{"InviteeId":' + '"' + CAST(I.UserId AS VARCHAR(10)) 
							--+'",' + '"InviteeName":' + '"' + UI.FirstName + ' ' + Ui.LastName
							--+'",' + '"InviteeType":' + '"I"}'
							', '+ UI.FullName 
						FROM
							#Tmp_PrivateMessage T_B
						INNER JOIN
							[dbo].[PrivateMessageDraft] D WITH (NOLOCK)
							ON T_B.Id = D.PrivateMessageId
						INNER JOIN
							[dbo].[VW_UserProfile] UI WITH (NOLOCK)
							ON D.ReceiverId = UI.UserId
						WHERE 
							T_A.Id = T_B.Id
							AND D.ReceiverType = 'I'
						FOR XML PATH('') , root('MyString'), type 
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
							--', '+'{"InviteeId":' + '"' + CAST(TG.TeamGroupId AS VARCHAR(10)) 
							--+'",' + '"InviteeName":' + '"' + ST.SeasonTeamName
							--+'",' + '"InviteeType":' + '"' + TG.TeamGroupType +  '"}'
							', '+ OG.Name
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
	
		
	SELECT RowNumber, GUID
	,AuthorId, Subject,  Message, IsDeletedByAuthor
	, MessageState, CreatedOnUtc,SentOnUtc, DeletedDate, InviteesList FROM #Tmp_PrivateMessage
	WHERE 
		(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
		AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
		
	 

	--Finally Bind Pagination Info	 
	SELECT @TotalRecords = COUNT(1) FROM #Tmp_PrivateMessage

	 IF (@ShowAll <> 1)
		BEGIN
			 SELECT
				 @PageNumber AS PageNumber
				 ,@PageSize AS PageSize
				 ,@TotalRecords AS TotalRecords
			 ,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
		END;
	
	DROP TABLE #Tmp_PrivateMessage;
END;

