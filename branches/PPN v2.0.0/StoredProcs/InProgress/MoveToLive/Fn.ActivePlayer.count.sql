
/*THIS FUNCTION IS USED TO COUNT THE ACTIVE PLAYERS IN ORGANIZATION ON GIVEN DATE
@Created By: Manoj Kumar Shrestha
Created Date: 27-Jul-2016
Test: 
SELECT  [dbo].[Fn.ActivePlayer.count] (18, '6/30/2016')

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

CREATE FUNCTION [dbo].[Fn.ActivePlayer.count]
(
	@OrganizationId 	INT
	,@OnDate			DATE
)
RETURNS INT 
AS
BEGIN
	
	DECLARE @ActivePlayers INT;
	
	SELECT  @ActivePlayers = COUNT(*)  FROM 
	(SELECT OUS.*
	FROM
		[dbo].[OrgUserStatus] OUS WITH (NOLOCK)
	INNER JOIN	
		[dbo].[OrgPlayer] OP WITH (NOLOCK)
		ON OUS.OrganizationId = OP.OrganizationId
		AND OUS.UserId = OP.userid
	INNER JOIN
		[dbo].[ContractStatus] CS WITH (NOLOCK)
		ON OUS.UserStatusId = CS.StatusId
	INNER JOIN
		(SELECT  OrganizationId, UserId, MAX(Effectivedate) EffectiveDate 
		FROM 
			OrgUserStatus  
		WHERE 
			CAST(EffectiveDate AS DATE) <= @OnDate
		GROUP BY  OrganizationId, UserId) LUS
	ON 
		OUS.OrganizationId = LUS.OrganizationId
		AND OUS.UserId = LUS.UserId
		AND OUS.EffectiveDate = LUS.EffectiveDate
	WHERE 
		OUS.OrganizationId = @OrganizationId
		AND CS.LookupName = 'activeUserstatus') A
		
	RETURN (@ActivePlayers);

END;