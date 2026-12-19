/*THIS PROCEDURE IS USED TO GET LOCATION TEXT OF THE EVENT (redirect to google map)
@Created By: Manoj Kumar Shrestha
Created Date: 26-Apr-2018
Test: 
SELECT  [dbo].[Fn.EventLocationForMap.Get] (3385)
SELECT  [dbo].[Fn.EventLocationForMap.Get] (3293)
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER FUNCTION [dbo].[Fn.EventLocationForMap.Get]
(
	@EventMetaId	INT = 0

) 
RETURNS VARCHAR(MAX)
AS 
BEGIN
	Declare @location VARCHAR(1000)= ''
	
	BEGIN
		SELECT @location =STUFF(((CASE WHEN ISNULL(L.Street1,'') = '' THEN '' ELSE ',' + L.Street1  END)
					+ (CASE WHEN ISNULL(L.Street2,'') = '' THEN '' ELSE ',' + L.Street2   END)
					+ (CASE WHEN ISNULL(L.City,'') = '' THEN '' ELSE ',' + L.City END)
					+ (CASE WHEN ISNULL(SP.StateName,'') = '' THEN '' ELSE ',' + SP.StateName END)
					),1,1,'')		
		FROM 
			EventMeta EM WITH (NOLOCK)
		INNER JOIN
			[dbo].[EventMetaLocation] EML WITH (NOLOCK)
			ON EML.EventMetaId = EM.EventMetaId
			AND EML.DeletedDate IS NULL
		INNER JOIN
			[dbo].[Location] L WITH (NOLOCK)
			ON L.LocationId = EML.LocationId
			AND L.DeletedDate IS NULL
		LEFT JOIN
			[dbo].[StateProvince] SP WITH (NOLOCK)
			ON SP.StateId = L.StateId
		WHERE 
			EM.EventMetaId = @EventMetaId;		
		
	END;
	RETURN @location;
END;
