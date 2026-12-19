

/*THIS PROCEDURE IS USED TO GET Player joined Organization and its team
@Created By: Manoj Kumar Shrestha
Created Date: 17-Mar-2017
Test: 
DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)  
EXEC  [dbo].[sp.OrgPlayer.OrganizationAndTeam] 
	@UserId	 = 335
	,@SportsId   =1
	,@OrganizationId  = 0
	,@RootUrl  = 'https://api.ppnsports.com'
	,@RequestingUserId	= 3
	,@MsgType =	@MsgType OUTPUT
	,@MsgText =	@MsgText OUTPUT	

SELECT @MsgType, @MsgText
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.OrgPlayer.OrganizationAndTeam]
(
	@UserId	INT = 0
	,@SportsId INT  = 0
	,@OrganizationId INT = 0
	,@RootUrl VARCHAR(300) = 'https://api.ppnsports.com'
	,@RequestingUserId	INT = NULL
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT	
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurDate DATETIME = GETUTCDATE();
	
	IF ISNULL(@UserId,0) = 0
	BEGIN
		SET @MsgType = 'Error'
		SET @MsgText = 'Please choose the User'
		RETURN;
	END;
	
	IF ISNULL(@OrganizationId,0) <> 0
	BEGIN
		SELECT @SportsId = DefaultSportsId FROM [dbo].[OrganizationInfo] WITH (NOLOCK) 
		WHERE
			OrganizationId = @OrganizationId;
	END;
	
	IF ISNULL(@SportsId,0) = 0 
	BEGIN
		SET @MsgType = 'Error'
		SET @MsgText = 'Sports not selected'
		RETURN;
	END;
	
	
	SELECT OI.OrganizationId, OI.OrganizationName , OP.PlayerRank
		,ISNULL(A.[Address1],'') AS StreetAdderss
		,ISNULL(A.[Address2],'') AS StreetNumber
		, (CASE WHEN ISNULL(OI.ProfilePhoto,'') <> '' THEN @RootUrl + OI.ProfilePhoto ELSE '' END) AS OrganizationLogo
		,ISNULL(A.[City],'') AS City
		,ISNULL(S.StateName,'') AS StateName
		,CS.StatusName AS UserStatus
		,CAST((CASE WHEN CS.LookUPName = 'activeUserstatus' THEN 1 ELSE 0 END) AS BIT) AS UserStatusIsActive
		, '[' + ISNULL((STUFF((SELECT ', ' +  '{"SeasonTeamId":'+ CAST(ST.SeasonTeamId AS VARCHAR(10)) + ','
			+ '"SeasonTeamName":"' + ST.SeasonTeamName + '",'
			+ '"RosterPhoto":"' + (CASE WHEN ISNULL(ST.RosterPhoto,'') <> '' THEN @RootUrl + ST.RosterPhoto ELSE '' END)  + '",'
			+ '"PlayerPosition":"' 
				+ ISNULL((STUFF((SELECT ', '+ P.ShortName
					FROM 
						[dbo].[OrgSeasonTeamRosterPlayerPosition] RPP WITH (NOLOCK)						
					INNER JOIN
						[dbo].[Position] P WITH (NOLOCK)
						ON P.PositionId = RPP.PositionId
					WHERE 
						RPP.TeamRosterId = STR.TeamRosterId
						AND RPP.DeletedDate IS NULL
						AND P.DeletedDate IS NULL 
					FOR XML PATH (''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),1,2,'')),'') + '",'
			+ '"SeasonName":"' + OS.SeasonName + '"}'
				FROM 
					[dbo].[OrgSeasonTeam] ST WITH (NOLOCK)
				INNER JOIN 
					[dbo].[OrgSeason] OS WITH (NOLOCK)
					ON OS.SeasonId = ST.SeasonId
				INNER JOIN
					[dbo].[OrgSeasonTeamRoster] STR WITH (NOLOCK)
					ON STR.SeasonTeamId = ST.SeasonTeamId
				WHERE ST.OrganizationId = OI.OrganizationId
				AND OS.IsActive = 1
				AND ST.RosterStatus = 'A'
				AND @CurDate BETWEEN OS.SeasonStartDate AND OS.SeasonEndDate
				AND STR.PlayerId = OP.PlayerId
				AND ST.DeletedDate IS NULL
				AND STR.DeletedDate IS NULL
				AND OS.DeletedDate IS NULL FOR XML PATH (''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),1,2,'')),'')
		 + ']' AS TeamJson
	FROM
		[dbo].[OrgPlayer] OP WITH (NOLOCK)
	INNER JOIN
		[dbo].[OrganizationInfo] OI WITH (NOLOCK)
		ON OI.OrganizationId = OP.OrganizationId
	INNER  JOIN
		VWOrgUserLatestStatus VUL
		ON OP.OrganizationId = VUL.OrganizationId
		AND OP.UserId = VUL.UserId
	INNER JOIN 
		ContractStatus CS 
		ON VUL.UserStatusId = CS.StatusId 
		AND CS.DeletedDate IS NULL
	LEFT JOIN 
		[dbo].[Address] A WITH(NOLOCK) 
		ON A.OrganizationId = OI.OrganizationId 
		AND A.AddressType IS NULL
		AND A.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[StateProvince] S WITH (NOLOCK)
		ON A.StateId = S.StateId
	WHERE
		OP.OrganizationId = (CASE WHEN ISNULL(@OrganizationId,0) = 0 THEN OP.OrganizationId ELSE @OrganizationId END)
		AND OP.UserId = @UserId
		AND OI.DefaultSportsId = @SportsId
		AND CS.LookUpName <> 'releasedUserstatus'
		AND OP.DeletedDate IS NULL
		AND OI.DeletedDate IS NULL
		AND CS.DeletedDate IS NULL
	
	
		
	SET @MsgType = 'OK'
	SET @MsgText = 'OK'
	
END;