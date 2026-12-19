/*THIS PROCEDURE IS USED TO GET LOCATION TEXT OF THE EVENT
@Created By: Vivek Shrestha
Created Date: 06-Jun-2016
Test: 
Declare @Location VARCHAR(1000) = ''
EXEC [dbo].[sp.EventLocation.Get]	
 @EventMetaId = 3293
 ,@Location = @Location OUTPUT
SELECT  @Location
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROC [dbo].[sp.EventLocation.Get]
(
	@EventMetaId	INT
	,@Location VARCHAR(1000) = '' OUTPUT
) 
AS 
BEGIN
	Select @Location = dbo.[fn.EventLocation.Get] (@EventMetaId)
END;





