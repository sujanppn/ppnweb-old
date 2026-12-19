/*
Created by:      Deepshikha Khadgi
Created Date:    5/23/2016
Desc:            Update Data to [dbo].[EventMetaLocation] 
Test: 


DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[sp.EventMetaLocation.Update]
@ActionType  = 'Delete'

,@EventMetaId = 3066
,@LocationId = 3

,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
,@MsgType =	@MsgType OUTPUT
,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText, @ReturnPrimaryID 
*/

/*
Updated By: Vivek Shrestha
Change Log Date: 7/4/2016
Desc: removed unnecessary params and outputs and optimized
*/

ALTER PROCEDURE [dbo].[sp.EventMetaLocation.Update]
(
	@ActionType VARCHAR(10)
	,@EventMetaId BIGINT 
	,@LocationId BIGINT 
	,@RequestingUserId INT = NULL
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
	
) AS 
BEGIN

-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @CurrentDate DATETIME = GETUTCDATE();
IF (
	(@ActionType <> 'ADD')
	AND NOT EXISTS (SELECT 1 FROM [dbo].[EventMetaLocation] WHERE [EventMetaId] = @EventMetaId and DeletedDate is null)
)
	BEGIN
		SET @MsgType='ERROR'
		SET @MsgText='Record does not exist.'
		RETURN;
	END

IF (@ActionType <> 'DELETE')
	BEGIN
		IF (@ActionType = 'ADD')
			BEGIN
				INSERT INTO [dbo].[EventMetaLocation]
				(	
					[EventMetaId]
					,[LocationId]
					,[CreatedBy]
					,[CreatedDate]
					
				)
				VALUES
				(	@EventMetaId
					,@LocationId
					,@RequestingUserId
					,@CurrentDate
					
				)

				SET @MsgType='OK'
				SET @MsgText='Data added successfully.'
			END
		ELSE IF (@ActionType = 'UPDATE')
			BEGIN
				UPDATE [dbo].[EventMetaLocation]
				SET
					[LocationId] = @LocationId
					,[UpdatedBy]= @RequestingUserId
					,[UpdatedDate]= @CurrentDate
				WHERE EventMetaId = @EventMetaId
				and DeletedDate is null

				SET @MsgType='OK'
				SET @MsgText='Data edited successfully.'
			END
	END
ELSE
	BEGIN	
		DELETE [dbo].[EventMetaLocation] WHERE EventMetaId = @EventMetaId

		SET @MsgType='OK'
		SET @MsgText='Data deleted successfully.'
	END
END