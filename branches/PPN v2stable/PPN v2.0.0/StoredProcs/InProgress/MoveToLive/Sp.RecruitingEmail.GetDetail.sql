
/* This procedure is used to Get recruiting email detail and list of attached member
Created by:      Manoj Kumar Shrestha
Created Date:    02-Nov-2016
Desc:            Update Data to [dbo].[RecruitingEmail] 
Test:

EXEC	[dbo].[Sp.RecruitingEmail.GetDetail]
	@RecruitingEmailId = 1
	,@MailGUID = ''
	,@TimeZoneIdentifier = '345'
	,@RequestingUserId	= 3
	


*/
/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[Sp.RecruitingEmail.GetDetail]
(
	@RecruitingEmailId	INT
	,@MailGUID		VARCHAR(70) = ''
	,@TimeZoneIdentifier NVARCHAR(100) = 'Central Standard Time'
	,@RequestingUserId INT = 0
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @EmailAttachment XML, @ToCoachIds VARCHAR(MAX)
	
	SET @TimeZoneIdentifier = [TSqlToolbox].[DateTimeUtil].[Fn.CheckTimeZone](@TimeZoneIdentifier);
	
	IF ISNULL(@MailGUID,'') <> ''
	BEGIN
		SELECT @RecruitingEmailId = RecruitingEmailId FROM [dbo].[RecruitingEmail]
			WHERE MailGUID = @MailGUID;
	END;
	
	-- IF REQUESTING USER IS UNKNOWN
	IF ISNULL(@RecruitingEmailId,0) = 0 
	BEGIN
		--SET @MsgType = 'ERROR';
		--SET @MsgText = 'Data not found'
		RETURN;
	END;
	
	SELECT @EmailAttachment= EmailAttachment, @ToCoachIds = ToCoachIds
	FROM
		[dbo].[RecruitingEmail] RE WITH (NOLOCK)
	WHERE
		RecruitingEmailId = @RecruitingEmailId;	
	
	-- SELECTING Email Details
	SELECT RE.OrganizationId, RE.EmailSubject
	,[dbo].[fn_RemoveHTMLFromText] (RE.EmailText) AS EmailText
	, RE.SendBy, (UI.FirstName + ' ' + UI.LastName) AS SendByName
	,  [TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,RE.SendDate) AS SendDate 
	FROM
		[dbo].[RecruitingEmail] RE WITH (NOLOCK)
	INNER JOIN
		[dbo].[UserInfo] UI WITH (NOLOCK)
		ON RE.SendBy = UI.UserId
	WHERE
		RecruitingEmailId = @RecruitingEmailId;
		
	--======== to select attached member list
	
	SELECT
		ROW_NUMBER() OVER(ORDER BY doc.col.value('InviteeId[1]','int')) AS ID
		,doc.col.value('MemberId[1]','int') MemberId
		,doc.col.value('MemberType[1]','Char(1)') MemberType
	INTO #tmpMemberList
	FROM @EmailAttachment.nodes('/Members/Member') doc(col);

	--select * from  #tmpMemberList
	
	SELECT MemberId, (UI.FirstName + ' ' + UI.LastName) AS MemberName, MemberType, 'Individual' AS MemberTypeFullName
	FROM
		#tmpMemberList T
	INNER JOIN
		[dbo].[UserInfo] UI WITH (NOLOCK)
		ON T.MemberId = UI.UserId
	WHERE
		T.MemberType = 'I'
	UNION ALL	-- selecting Player
	SELECT MemberId, (UI.FirstName + ' ' + UI.LastName) AS MemberName, MemberType, 'Player' AS MemberTypeFullName
	FROM
		#tmpMemberList T
	INNER JOIN
		[dbo].[OrgPlayer] OP WITH (NOLOCK)
		ON T.MemberId = OP.PlayerId
	INNER JOIN
		[dbo].[UserInfo] UI WITH (NOLOCK)
		ON OP.UserId = UI.UserId
	WHERE
		T.MemberType = 'P'
	UNION ALL	-- selecting coach
	SELECT MemberId, (UI.FirstName + ' ' + UI.LastName) AS MemberName, MemberType, 'Coach' AS MemberTypeFullName
	FROM
		#tmpMemberList T
	INNER JOIN
		[dbo].[OrganizationCoach] OC WITH (NOLOCK)
		ON T.MemberId = OC.CoachId
	INNER JOIN
		[dbo].[UserInfo] UI WITH (NOLOCK)
		ON OC.UserId = UI.UserId
	WHERE
		T.MemberType = 'C'
	UNION ALL	-- selecting Group
	SELECT MemberId, OG.Name AS MemberName, MemberType, 'Group' AS MemberTypeFullName
	FROM
		#tmpMemberList T
	INNER JOIN
		[dbo].[OrgGroup] OG WITH (NOLOCK)
		ON T.MemberId = OG.OrgGroupId
	WHERE
		T.MemberType = 'G'
	UNION ALL		-- selecting Team
	SELECT MemberId, OST.SeasonTeamName AS MemberName, MemberType, 'Team' AS MemberTypeFullName
	FROM
		#tmpMemberList T
	INNER JOIN
		[dbo].[OrgSeasonTeam] OST WITH (NOLOCK)
		ON T.MemberId = OST.SeasonTeamId
	WHERE
		T.MemberType = 'T'
	UNION ALL	-- selecting from game roster
	SELECT MemberId, GR.RosterName AS MemberName, MemberType, 'GameRoster' AS MemberTypeFullName
	FROM
		#tmpMemberList T
	INNER JOIN
		[dbo].[GameRoster] GR WITH (NOLOCK)
		ON T.MemberId = GR.GameRosterId
	WHERE
		T.MemberType = 'GR'
		
	
	-- SELECTING Coaches
	SELECT Items AS CoachId INTO #TmpCoach FROM  dbo.SplitBy(@ToCoachIds,',');
	
	SELECT T.CoachId AS RecruitingCoachId, RC.CoachName AS RecruitingCoachName
	FROM
		#TmpCoach T
	INNER JOIN
		[dbo].[RecruitingCoach] RC WITH (NOLOCK)
		ON T.CoachId = RC.RecruitingCoachId
	
	
	
		
	
	
	
	
END;