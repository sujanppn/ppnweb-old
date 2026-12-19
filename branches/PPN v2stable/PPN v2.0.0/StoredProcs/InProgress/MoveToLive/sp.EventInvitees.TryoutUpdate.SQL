
/*if EventType is changed from any other type to 'program' Insert all users to TryOuts table who has already signed up
@Created By: Manoj Kumar Shrestha
Created Date: 08-Dec-2017
Test: 




DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)
EXEC [dbo].[sp.EventInvitees.TryoutUpdate]
	@EventMetaId  = 2550
	,@RequestingUserId = 3
	, @MsgType	 =	@MsgType OUTPUT
	, @MsgText	 =	@MsgText OUTPUT
SELECT @MsgType AS MsgType, @MsgText AS MsgText
*/

/*
Updated By: 	
Change Log Date: 
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.EventInvitees.TryoutUpdate]
(
	@EventMetaId	INT = 0
	, @RequestingUserId INT = 0
	, @MsgType	VARCHAR(10) =	NULL OUTPUT
	, @MsgText	VARCHAR(200) =	NULL OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurrentDate DATETIME = GETUTCDATE()
	DECLARE @Tryoutplayer TABLE (ID INT);
	
	IF @RequestingUserId = 0
		SET @RequestingUserId = NULL;
	
	-- only if eventType is program, players are inserted into Tryouts table
	IF EXISTS (SELECT 1
				FROM
					dbo.EventMeta EM
				INNER JOIN
					dbo.EventType ET
					ON ET.EventTypeId = EM.EventTypeId
				WHERE
					EM.EventMetaId = @EventMetaId
					AND ET.LookUpName = 'program')
	BEGIN
		-- INSERT USER WHOSE HAD SIGNED UP BUT NOT IN TRYOUT TABLE
		INSERT INTO Tryouts (EventMetaId, UserId, TryoutNumber, InviteStatus, CreateDate, CreatedBy , IsInWaitingList)
		OUTPUT Inserted.TryoutId INTO @TryoutPlayer
		SELECT IA.EventMetaId, IA.UserId, NULL, 'J', @CurrentDate, @RequestingUserId, 0
		FROM
			dbo.InviteesAttendance IA
		LEFT JOIN
			dbo.Tryouts T
			ON IA.EventMetaId = T.EventMetaId
			AND IA.UserId = T.UserId
			AND T.DeletedDate IS NULL
		WHERE
			IA.EventMetaId = @EventMetaId
			AND IA.IsSignuped = 1 
			AND T.TryoutId IS NULL
			AND IA.DeletedDate IS NULL;
		
		--INSERT INTO tryoutcontract table
		INSERT INTO [dbo].[TryoutContract] (TryoutId, ContractStatusId, ContractChangedDate, CreatedBy, CreateDate)
		SELECT Id, (SELECT StatusId FROM [dbo].[ContractStatus] WITH (NOLOCK) WHERE LookupName = 'newevaluation')
				,@CurrentDate, @RequestingUserId, @CurrentDate
		FROM @TryoutPlayer;
		
		SET @MsgType = 'OK'
		SET @MsgText = 'Signed up user inserted into Tryout';
		
	END;
	ELSE
	BEGIN
		SET @MsgType = 'OK'
		SET @MsgText = 'Given event is not a ''program'' type'
	END;	
	
	
END;
