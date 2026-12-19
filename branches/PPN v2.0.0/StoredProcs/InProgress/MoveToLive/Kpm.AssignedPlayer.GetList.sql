
/* List Of Player Assigned for the Given KPM
Created by:      Manoj Kumar Shrestha
Created Date:    15-Dec-2017
Desc:            To Get Data From [dbo].[Kpm] 
Test: 
EXEC [dbo].[Kpm.AssignedPlayer.GetList]
@KpmId = 2
,@RootURL	= 'http://localhost'
,@RequestingUserId = null
,@PageNumber = 1
,@PageSize = 2
,@ShowAll = 1
*/

/*
Updated By:
Change Log Date: 
Desc: 
*/

create PROCEDURE [dbo].[Kpm.AssignedPlayer.GetList]
(
	@KpmId INT = 0
	,@RequestingUserId INT = NULL
	,@RootURL	VARCHAR(200) = 'http://localhost'
	,@PageNumber INT = 1
	,@PageSize INT = 20
	,@ShowAll INT = 0
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @TotalRecords INT;
	
	SELECT ROW_NUMBER() OVER(ORDER BY PlayerName) AS RowNumber
		,UserId,  PlayerName, Email, PhoneNumber,BirthDate, UserProfileImage
	INTO #Tmp_Player
	FROM
	(SELECT 
		U.UserId AS UserId
		,U.FullName AS PlayerName
		,U.UserEmail AS Email
		,U.PhoneNumber AS PhoneNumber
		,U.BirthDate AS BirthDate
		,(CASE WHEN U.[UserProfileImage] IS NOT NULL AND U.[UserProfileImage] <> '' THEN @RootURL + U.[UserProfileImage] ELSE '' END) AS UserProfileImage
	FROM
		KpmDtl KD
	INNER JOIN
		dbo.VW_UserProfile U
		ON U.UserId = KD.InviteeCode
	WHERE
		KD.KpmId = @KpmId
		AND KD.InviteeType = 'I'
	UNION	
	SELECT 
		U.UserId AS UserId
		,U.FullName AS PlayerName
		,U.UserEmail AS Email
		,U.PhoneNumber AS PhoneNumber
		,U.BirthDate AS BirthDate
		,(CASE WHEN U.[UserProfileImage] IS NOT NULL AND U.[UserProfileImage] <> '' THEN @RootURL + U.[UserProfileImage] ELSE '' END) AS UserProfileImage
	FROM
		KpmDtl KD
	INNER JOIN
		dbo.OrgSeasonTeamRoster OSTR 
		ON OSTR.SeasonTeamId = KD.InviteeCode
	INNER JOIN OrgPlayer OP
		ON OP.PlayerId = OSTR.PlayerId
	INNER JOIN dbo.VW_UserProfile U
		ON U.UserId = OP.UserId
	WHERE
		KD.KpmId = @KpmId
		AND KD.InviteeType = 'T'
		AND OSTR.DeletedDate IS NULL
	UNION
	SELECT 
		U.UserId AS UserId
		,U.FullName AS PlayerName
		,U.UserEmail AS Email
		,U.PhoneNumber AS PhoneNumber
		,U.BirthDate AS BirthDate
		,(CASE WHEN U.[UserProfileImage] IS NOT NULL AND U.[UserProfileImage] <> '' THEN @RootURL + U.[UserProfileImage] ELSE '' END) AS UserProfileImage
	FROM
		KpmDtl KD
	INNER JOIN
		dbo.OrgGroupMember G
		ON G.OrgGroupId = KD.InviteeCode
	INNER JOIN dbo.VW_UserProfile U
		ON U.UserId = G.UserId
	WHERE
		KD.KpmId = @KpmId
		AND KD.InviteeType = 'G'
		AND G.DeletedDate IS NULL) A;
		
	SELECT *
	FROM #Tmp_Player
	WHERE 
		(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
		AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize));
		
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #Tmp_Player

	IF (ISNULL(@ShowAll,0) <> 1)
	BEGIN
		 SELECT
			 @PageNumber AS PageNumber
			 ,@PageSize AS PageSize
			 ,@TotalRecords AS TotalRecords
			 ,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END
	
	DROP TABLE #Tmp_Player;
		
END;