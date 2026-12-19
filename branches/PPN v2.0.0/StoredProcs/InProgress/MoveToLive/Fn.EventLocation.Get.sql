/*THIS PROCEDURE IS USED TO GET LOCATION TEXT OF THE EVENT
@Created By: Vivek Shrestha
Created Date: 06-Jun-2016
Test: 
SELECT  [dbo].[Fn.EventLocation.Get] (3385)
SELECT  [dbo].[Fn.EventLocation.Get] (3293)
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER FUNCTION [dbo].[Fn.EventLocation.Get]
(
	@EventMetaId	INT = 0
) 
RETURNS VARCHAR(MAX)
AS 
BEGIN
	Declare @location VARCHAR(1000)= ''
	
	SELECT @location = CASE WHEN L.LocationId IS NULL THEN EM.Location 
						ELSE ISNULL(L.LocationName,'') + 
							CASE WHEN L.City IS NULL AND SP.StateName IS NULL THEN '' 
								ELSE ' (' + ISNULL(L.City,'') + 
									CASE WHEN L.City IS NULL OR SP.StateName IS NULL THEN '' ELSE ', ' 
									END 
									+ ISNULL(SP.StateName,'') +')' 
							END
						END
	FROM 
		EventMeta EM WITH (NOLOCK)
	LEFT JOIN
		[dbo].[EventMetaLocation] EML WITH (NOLOCK)
		ON EML.EventMetaId = EM.EventMetaId
		AND EML.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[Location] L WITH (NOLOCK)
		ON L.LocationId = EML.LocationId
		AND L.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[StateProvince] SP WITH (NOLOCK)
		ON SP.StateId = L.StateId
	WHERE 
		EM.EventMetaId = @EventMetaId;
	
	RETURN @location;
	
END;
