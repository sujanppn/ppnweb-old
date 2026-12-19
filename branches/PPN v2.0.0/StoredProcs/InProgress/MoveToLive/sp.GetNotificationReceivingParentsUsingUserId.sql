
/*
-- Author:		Amrit Nepal	
-- Create date: February 14, 2020
-- Description:	Get the guardians who should get notifications

Test:
EXEC [dbo].[sp.GetNotificationReceivingParentsUsingUserId]
@UserId = 1185

*/
ALTER PROCEDURE [dbo].[sp.GetNotificationReceivingParentsUsingUserId]
(
	@UserId INT = 0
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	SET NOCOUNT ON;

	SELECT FamilyInfoId, UserId, RelationId, FirstName, LastName, PhoneNumber, Email, ReceiveNotification 
	FROM FamilyInfo 
	WHERE UserId = @UserId AND UseAsGuardian=1 AND DeletedDate IS NULL
    
END
GO
