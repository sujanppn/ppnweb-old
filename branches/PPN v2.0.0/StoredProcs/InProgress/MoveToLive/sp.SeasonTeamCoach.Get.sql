/*
Created by:      Vivek Shrestha
Created Date:    6/4/2015
Desc:            Get Data for sending notification to coaches from [dbo].[SeasonTeamCoach] 
Test: 

EXEC [dbo].[sp.SeasonTeamCoach.Get]
@SeasonTeamId = 90


*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.SeasonTeamCoach.Get]
(
	@SeasonTeamId INT
	,@RequestingUserId INT
) AS 
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	Select UI.UserId, STC.CoachId AS CoachId, UI.FirstName + ' ' + UI.LastName as FullName, UI.UserEmail as UserEmail, OST.SeasonTeamName, PC.PlayingCategoryName 
	from SeasonTeamCoach STC 
		JOIN
	OrgSeasonTeam OST ON OST.SeasonTeamId = STC.SeasonTeamId
		JOIN
	OrganizationCoach OC ON OC.CoachId = STC.CoachId
		JOIN
	UserInfo UI ON UI.UserId = OC.UserId
		JOIN
	PlayingCategory PC ON PC.PlayingCategoryId = OST.PlayingCategoryId
	where STC.SeasonTeamId = @SeasonTeamId 
	AND OST.Rosterstatus ='A'
	AND STC.IsActive = 1
	AND STC.DeletedDate is null
	AND OST.DeletedDate is null
	AND OC.DeletedDate is null
	AND UI.DeletedDate is null
	AND PC.DeletedDate is null
END



