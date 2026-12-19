/*to get EventType Lookup filter by SportsId
@Created By: Manoj Kumar Shrestha
Created Date: 28-Jan-2019
Test: 


EXEC [dbo].[sp.EventType.Lookup.GET]
	@OrganizationId		 = 29
	, @SportsId  = 1
	,@RequestingUserId = 1517

*/

/*
Updated By:
Change Log Date: 
Desc: 
*/
ALTER PROCEDURE [dbo].[sp.EventType.Lookup.GET]
(
	@OrganizationId		INT = NULL
	,@SportsId			INT = NULL
	,@RequestingUserId		INT = NULL
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @IsCoach BIT = 0, @MsgType VARCHAR(10), @MsgText VARCHAR(200);
	
	/*IF EXISTS (SELECT 1 FROM UserInfo UI
				INNER JOIN EditionCategory E
				ON UI.EditionCategoryId = E.EditionCategoryId
				WHERE 
					UI.UserId = @RequestingUserId
					AND E.ShortName = 'CO')
	BEGIN
		SET @IsCoach = 1;
	END;*/
	
	IF ISNULL(@OrganizationId,0) = 0 AND ISNULL(@SportsId,0) = 0
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Please choose the Organization OR Sports';
		SELECT @MsgType AS MsgType, @MsgText AS MsgText;
		RETURN;
	END;
	ELSE IF ISNULL(@OrganizationId,0) <> 0 
	BEGIN
		SELECT @SportsId = DefaultSportsId 
		FROM
			OrganizationInfo
		WHERE	
			OrganizationId = @OrganizationId;
			
		SET @IsCoach = 1
	END;
	/*ELSE IF ISNULL(@SportsId,0) = 0
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Please choose the Sports';
		SELECT @MsgType AS MsgType, @MsgText AS MsgText;
		RETURN;
	END;*/
	
	SELECT ET.EventTypeId, ET.EventTypeName, ET.Color, ET.LookUpName
	FROM	
		VW_EventTypeSports ET
	WHERE
		@SportsId = ISNULL(ET.SportsId,@SportsId)
		AND ET.IsActive = 1
		AND ISNULL(ET.IsForCoach,0) = (CASE WHEN @IsCoach = 1 THEN 1 ELSE ISNULL(ET.IsForCoach,0) END)
		AND ISNULL(ET.IsForPlayer,0) = (CASE WHEN @IsCoach = 0 THEN 1 ELSE ISNULL(ET.IsForPlayer,0) END)
		ANd ET.DeletedDate IS NULL
	ORDER BY
		ET.DisplayOrder, ET.EventTypeName;
		
END;
