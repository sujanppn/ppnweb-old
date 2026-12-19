/*THIS PROCEDURE IS USED TO REMOVE THE TRYOUT PLAYER'S ACTIVITY EVALUATION ATTACHED TO AN EVENT
@Created By: Vivek Shrestha
Created Date: 1-JUL-2016
Test:

Declare @MsgType VARCHAR(20), @MsgText VARCHAR(300)
	Exec [dbo].[sp.EventMetaActivityMeasurement.Delete]
	@EventMetaId = 2865
	,@RequestingUserId = 3
	,@MsgType = @MsgType OUTPUT
	,@MsgText = @MsgText OUTPUT

Select @MsgType, @MsgText

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

CREATE PROCEDURE [dbo].[sp.EventMetaActivityMeasurement.Delete]
(
	@EventMetaId					BIGINT
	,@RequestingUserId				INT
	,@MsgType						VARCHAR(20) OUTPUT
	,@MsgText						VARCHAR(300) OUTPUT
)
AS
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @currentDate DATETIME = GETUTCDATE();

	BEGIN TRANSACTION TryoutMeasurementsDelete
	BEGIN TRY
		Update PlayerActivityGroupNote Set DeletedBy = @RequestingUserId, DeletedDate = @currentDate
		WHERE TryOutId IN (
			SELECT TryOutId FROM Tryouts WHERE EventMetaId = @EventMetaId
		)
		Update PlayerActivitySet Set DeletedBy = @RequestingUserId, DeletedDate = @currentDate
		WHERE TryOutId IN (
			SELECT TryOutId FROM Tryouts WHERE EventMetaId = @EventMetaId
		)
		Update PlayerActivityMeasurement Set DeletedBy = @RequestingUserId, DeletedDate = @currentDate
		WHERE TryOutId IN (
			SELECT TryOutId FROM Tryouts WHERE EventMetaId = @EventMetaId
		)
		Update PlayerActivityAccuracy Set DeletedBy = @RequestingUserId, DeletedDate = @currentDate
		WHERE TryOutId IN (
			SELECT TryOutId FROM Tryouts WHERE EventMetaId = @EventMetaId
		)

		COMMIT TRANSACTION TryoutMeasurementsDelete
		SET @MsgType='OK'
		SET @MsgText='Data removed successfully.'
	END TRY
	BEGIN CATCH
		ROLLBACK TRANSACTION TryoutMeasurementsDelete
		SET @MsgType='ERROR'
		SET @MsgText='An error occurred.'
	END CATCH
END
