
/* This Function is used to check user is assigned for the given acivity or not
Created by:      Manoj Kumar Shrestha
Created Date:    17-May-2017
Desc:            To Get Data From [dbo].[ActivityAssign] 


Test: 

SELECT [dbo].[fn.IsActivityAssigned] ( 1, 3) IsAssigned

*/
/*
Updated By: 
Change Log Date:
Desc: 
*/


create FUNCTION [dbo].[fn.IsActivityAssigned]
(
	@ActivityAssignId	INT
	,@UserId	INT
) RETURNS BIT
AS
BEGIN	
	DECLARE @IsAssigned BIT,@AssignedType CHAR(1), @AssignedTo INT;
		
	SELECT @AssignedType = AssignedType, @AssignedTo = AssignedTo
	FROM
		ActivityAssign WITH (NOLOCK)
	WHERE
		ActivityAssignId =  @ActivityAssignId;
	
	-- ASSIGNED TYPE IS PLAYER
	IF @AssignedType = 'P' AND
		EXISTS (SELECT 1 FROM OrgPlayer WITH (NOLOCK)
				WHERE
					PlayerId = @AssignedTo
					AND UserId = @UserId)
	BEGIN
		SET @IsAssigned = 1;
	END;
	-- ASSIGNED TYPE IS TEAM
	ELSE IF  @AssignedType = 'T' AND
		EXISTS (SELECT 1 FROM OrgPlayer OP WITH (NOLOCK)
				INNER JOIN
					OrgSeasonTeamRoster OST WITH (NOLOCK)
					ON OST.PlayerId = OP.PlayerId
				WHERE
					OST.SeasonTeamId = @AssignedTo
					AND OP.UserId = @UserId
					AND OST.DeletedDate IS NULL)
	BEGIN
		SET @IsAssigned = 1;
	END;
	-- ASSIGNED TYPE IS GROUP
	ELSE IF  @AssignedType = 'G' AND
		EXISTS (SELECT 1 FROM OrgGroupMember  WITH (NOLOCK)
				WHERE
					OrgGroupId = @AssignedTo
					AND UserId = @UserId
					AND DeletedDate IS NULL)
	BEGIN
		SET @IsAssigned = 1;
	END;
	
	IF @IsAssigned IS NULL
		SET @IsAssigned = 0;
		
	RETURN (@IsAssigned);

END;