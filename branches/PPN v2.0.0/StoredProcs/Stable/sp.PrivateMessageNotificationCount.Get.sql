
/* This Procedure is used GET THE COUNT OF UNREAD MESSAGE OF USER
Created by: Manoj Kumar Shrestha
Created Date: 09-JUN-2015


Test: 
DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)

EXEC [dbo].[sp.PrivateMessageNotificationCount.Get]
	@RequestingUserId = 373
	,@InviteesListXML = '<Invitees> 
				<Invitee> <InviteeId> 54 </InviteeId> <InviteeType>I</InviteeType>  
				</Invitee>
				<Invitee> <InviteeId> 2 </InviteeId> <InviteeType>I</InviteeType>   
				</Invitee>
			</Invitees>'
	,@MsgType	 =	@MsgType OUTPUT
	,@MsgText	 =	@MsgText OUTPUT
	
	SELECT @MsgType, @MsgText

	 -- 'I' Individual, 'T' Team, 'G' Group
*/


/*
Updated By: 	
Change Log Date: 
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.PrivateMessageNotificationCount.Get]
(
	@RequestingUserId INT
	,@InviteesListXML 		XML
	,@MsgType	VARCHAR(30) = NULL	 OUTPUT
	,@MsgText	VARCHAR(200) = NULL OUTPUT
)
AS
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	--Initialize XML Pointer
	DECLARE @XmlPtr AS INT;
		SELECT
			ROW_NUMBER() OVER(ORDER BY doc.col.value('InviteeId[1]','int')) AS ID
			,doc.col.value('InviteeId[1]','int')InviteeId
			,doc.col.value('InviteeType[1]','Char(1)')InviteeType
		INTO #tmpInviteesList
		FROM @InviteesListXML.nodes('/Invitees/Invitee') doc(col)

	--select * from #tmpInviteesList
	-- INSERTING XML DATA INTO TEMPORARY TABLE
	/*EXECUTE sp_xml_preparedocument @XmlPtr OUTPUT, @InviteesListXML;	
	SELECT ROW_NUMBER() OVER(ORDER BY InviteeId) AS ID, * INTO #tmpInviteesList FROM
		OPENXML (@XmlPtr, '/Invitees/Invitee', 2) WITH
		(
			InviteeId INT,
			InviteeType CHAR(1)
		);

	EXECUTE sp_xml_removedocument @XmlPtr;*/
	
	CREATE TABLE #Tmp_UnreadMessageCount
	( UserId INT, UserName VARCHAR(100), UnreadCount INT);
	
	-- SELECTING FROM INDIVIDUAL GIVEN
	INSERT INTO #Tmp_UnreadMessageCount
	(UserId, UserName, UnreadCount)
	SELECT UI.UserId,UI.UserName, COUNT(PMI.UserId) AS UnReadCount
	FROM
		#tmpInviteesList T
	INNER JOIN
		[dbo].[UserInfo] UI WITH (NOLOCK)
		ON T.InviteeId = UI.UserId
	LEFT JOIN
		[dbo].[PrivateMessageIndividual] PMI WITH (NOLOCK)
		ON PMI.UserId = T.InviteeId
		AND PMI.ReadOnUtc IS NULL
		AND PMI.DeletedDate IS NULL
	WHERE 
		T.Inviteetype = 'I'		
	GROUP BY UI.UserId, UI.UserName;
	
	-- SELECTING FROM TEAM GIVEN
	INSERT INTO #Tmp_UnreadMessageCount
	(UserId,UserName, UnreadCount)
	SELECT UI.UserId, UI.UserName, COUNT(PMI.UserId) AS UnReadCount
	FROM
		#tmpInviteesList T
	LEFT JOIN
		[dbo].[PrivateMessageIndividual] PMI WITH (NOLOCK)
		ON PMI.TeamGroupId = T.InviteeId
		AND PMI.ReadOnUtc IS NULL
		AND PMI.DeletedDate IS NULL
	INNER JOIN
		[dbo].[UserInfo] UI WITH (NOLOCK)
		ON PMI.UserId = UI.UserId
	WHERE 
		T.Inviteetype = 'T'		
	GROUP BY UI.UserId, UI.UserName;
		
	SELECT * FROM #Tmp_UnreadMessageCount;
	
	-- DROP THE TEMPORARY TABLE
	DROP TABLE #Tmp_UnreadMessageCount;
	
	DROP TABLE #tmpInviteesList;

END;


