
GO
/****** Object:  StoredProcedure [dbo].[sp.ReservationNotification.GetReceiverListByCode]    Script Date: 11/13/2017 11:06:58 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

/* 
Created by:     Abin
Created Date:   Nov 8, 2017

TEST: - WIP

Exec [dbo].[sp.ReservationNotification.GetReceiverListByCode]
@NotificationCode = 'RES0007',
@ReservationId = 0,
@OrganizationId = 2,
@ForAdmin = 1

*/

/*
Updated By: 
Change Log Date: 
Desc: 
*/
CREATE PROCEDURE [dbo].[sp.ReservationNotification.GetReceiverListByCode]
(
	@NotificationCode VARCHAR(50),
	@ReservationId BIGINT,
	@ForAdmin BIT = 0,
	@OrganizationId INT
)
AS
BEGIN
	--SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	--IF (ISNULL(@OrganizationId, 0) = 0 AND ISNULL(@ReservationId, 0) = 0) RETURN;
	
	IF (ISNULL(@OrganizationId, 0) = 0 AND ISNULL(@ReservationId, 0) <> 0)
	SELECT @OrganizationId = OrganizationId FROM Reservation WHERE ReservationId = @ReservationId

	CREATE TABLE #Tmp_UserList
	(
		UserId 		INT,
		FullName 	VARCHAR(300),
		UserEmail	VARCHAR(400)
	);
	
	IF (ISNULL(@ForAdmin, 0) = 1)
	BEGIN
		INSERT INTO #Tmp_UserList(UserId, FullName, UserEmail)
		SELECT  OC.UserId AS UserId,
				CONCAT(UI.FirstName, ' ', UI.LastName) AS FullName,
				UI.UserEmail  AS UserEmail
		FROM   
			OrganizationCoach OC
		INNER JOIN 
			UserInfo AS UI ON UI.UserId = OC.UserId			
		WHERE  
			OC.OrganizationId = @OrganizationId
			AND (( [dbo].[Fn.IsOrgExecutive] (OC.UserId, @OrganizationId) ) = 1 OR ( [dbo].[Fn.AdminUserRole.check] (OC.UserId, @OrganizationId, 'NAME') ) = 'Org_Admin')
	END;
	

	--Filter unsubscriber list
	SELECT 
		T.UserId AS UserId,
		T.FullName AS FullName,
		T.UserEmail AS UserEmail,
		ISNULL(U.BlockPushNotification, 0) AS BlockPushNotification, 
		ISNULL(U.BlockEmail, 0) AS BlockEmail
	FROM 
		#Tmp_UserList T
	LEFT JOIN
		UserNotificationUnsubscribe U
		ON T.UserId = U.UserId
		AND U.OrganizationId = @OrganizationId
		AND U.ModuleCode = @NotificationCode
	WHERE
		ISNULL(U.BlockPushNotification,0) <> 1
		OR ISNULL(U.BlockEmail,0) <> 1
	ORDER BY T.FullName;
	
	DROP TABLE #Tmp_UserList;
	
	
END;