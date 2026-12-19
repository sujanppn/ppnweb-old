
/*
Author:		Manoj Kumar Shrestha
Create date: 10-Jul-2017
Test: 
select  [dbo].[Fn.EventCoachJson.Get] (2184)
		
*/
ALTER FUNCTION [dbo].[Fn.EventCoachJson.Get] 
(
	@EventMetaId	INT = 0
)
RETURNS VARCHAR(MAX)
AS
BEGIN
	
	DECLARE @List VARCHAR(MAX);	

	SET @List = '[' + ISNULL(STUFF(( SELECT ', ' 
		+ '{"CoachId":' + CAST(OC.CoachId AS VARCHAR(10)) + ','
		+ '"CoachName":"' + VUP.FullName + '",'
		+ '"PhoneNumber":"' + ISNULL(VUP.PhoneNumber,'') + '",'
		+ '"UserId":' + CAST(OC.UserId AS VARCHAR(10)) + '}'
	FROM
		EventCoach EC WITH (NOLOCK)
	INNER JOIN
		OrganizationCoach OC WITH (NOLOCK)
		ON OC.CoachId = EC.CoachId
	INNER JOIN
		VW_AllUserProfile VUP
		ON VUP.UserId = OC.UserId
	WHERE
		EC.EventMetaId = @EventMetaId
		AND EC.DeletedDate IS NULL
	FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),1,2,''),'') + ']'
	
	RETURN (ISNULL(@List,''));

END





