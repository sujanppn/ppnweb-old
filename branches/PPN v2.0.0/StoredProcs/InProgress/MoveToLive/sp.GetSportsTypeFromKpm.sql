/* To Get SportsType from Kpm Id
Created by:     Deepshikha Khadgi
Created Date:    6-June-2016
Desc:            To Get SportsTYpe from Kpm Id
Test: 

EXEC [dbo].[sp.GetSportsTypeFromKpm]
@KpmId = 24

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.GetSportsTypeFromKpm]
(
	 @KpmId	INT = 0
	,@RequestinguserId INT = 0
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	
Select DefSportsId as sportsType From SportsType 
Where 
SportsId = (Select SportsId From Kpm
	where KpmId = @KpmId and DeletedDate is null)
END;

