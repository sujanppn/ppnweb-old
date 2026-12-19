/*
Created by:      Sunil
Created Date:    8/16/2017
Desc:            Update Data to [dbo].[PlayerDailyActivityLog] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[sp.PlayerDailyActivityLog.Update]
@ActionType  = 'UPDATE'
,@Id = 73
,@OrgId = 2
,@UserId = 335
,@Date = ''
,@Description = ''
,@MeasurementRep = ''
,@CreatedBy = 1046
,@UpdatedBy = 1046
,@RequestingUserId = 1046
,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
,@MsgType =	@MsgType OUTPUT
,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText, @ReturnPrimaryID 

*/

/*
Updated By: Manoj Kumar Shrestha
Change Log Date: 15-May-2018
Desc:  log the Players Activity (activity template used) Measurement
*/

ALTER PROCEDURE [dbo].[sp.PlayerDailyActivityLog.Update]
(
	@ActionType VARCHAR(10)
	,@Id INT = 0
	,@OrgId INT = 0
	,@UserId INT = 0
	,@Date DATETIME = ''
	,@Description VARCHAR(2000) = ''
	,@MeasurementRep VARCHAR(100) = ''
	,@PBActivityId	INT = 0
	,@MeasuredValue1 NUMERIC(12,2) = NULL
	,@MeasuredValue2 NUMERIC(12,2) = NULL
	,@MeasuredValue3 NUMERIC(12,2) = NULL
	,@CreatedBy INT = 0
	,@UpdatedBy NCHAR(10) = ''
	,@RequestingUserId INT = 0
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @IsParent BIT = 0, @CanEdit BIT = 0;
	DECLARE @Tmptbl AS TABLE (Id INT);
	
	IF @PBActivityId = 0
		SET @PBActivityId = NULL
	IF @CreatedBy  = 0
		SET @CreatedBy  = NULL
		
	IF @OrgId  = 0
		SET @OrgId  = NULL
	IF @UserId  = 0
		SET @UserId  = NULL	
		
	IF EXISTS (SELECT 1 FROM OrganizationCoach OC 
			WHERE
				OC.OrganizationId = @OrgId
				AND OC.UserId = @RequestingUserId
				AND OC.DeletedDate IS NULL)
		OR (([dbo].[Fn.IsOrgExecutive] (@RequestingUserId,@OrgId)) = 1 OR ([dbo].[Fn.AdminUserRole.check] (@RequestingUserId,@OrgId,'NAME')) = 'Org_Admin')
	BEGIN
		SET @CanEdit = 1;
	END;
	ELSE
	BEGIN
		SET @CanEdit = 0;
	END;
	
	
	
	-- check requesting User is parent of given user or not
	EXEC [dbo].[sp.IsParent.check]
	 @UserId  = @UserId
	,@RequestingUserId = @RequestingUserId
	,@IsParent = @IsParent OUTPUT

	IF (
		(@ActionType <> 'ADD')
		AND EXISTS (SELECT 1 FROM [dbo].[PlayerDailyActivityLog] WHERE [Id] = @Id AND UserId = @UserId)
		AND  @UserId <> @RequestingUserId 
		AND @IsParent <> 1
		AND @CanEdit <> 1
	)
		BEGIN
		SET @ReturnPrimaryID = ''
		SET @MsgType='ERROR'
		SET @MsgText='You don''t have permission to perform this action.'
		RETURN;
	END



-- CHECK PERMISSION

IF (
	(@ActionType <> 'ADD')
	AND NOT EXISTS (SELECT 1 FROM [dbo].[PlayerDailyActivityLog] WHERE [Id] = @Id AND UserId=@UserId)
)
BEGIN
	SET @ReturnPrimaryID = ''
	SET @MsgType='ERROR'
	SET @MsgText='Record does not exist.'
	RETURN;
END
IF (@ActionType <> 'DELETE')
	BEGIN
		IF (@ActionType = 'ADD')
			BEGIN
				INSERT INTO [dbo].[PlayerDailyActivityLog]
				(
					[OrgId]
					,[UserId]
					,[Date]
					,[Description]
					,[MeasurementRep]
					,PBActivityId
					,MeasuredValue1
					,MeasuredValue2
					,MeasuredValue3
					,[CreatedBy]
					,[UpdatedBy]
				)
				OUTPUT inserted.Id INTO @Tmptbl (Id)
				VALUES
				(
					@OrgId
					,@UserId
					,@Date
					,@Description
					,@MeasurementRep
					,@PBActivityId
					,@MeasuredValue1
					,@MeasuredValue2
					,@MeasuredValue3
					,@CreatedBy
					,@UpdatedBy
				)

				SET @ReturnPrimaryID = (SELECT Id from @Tmptbl)
				SET @MsgType='OK'
				SET @MsgText='Data added successfully.'
			END
		ELSE IF (@ActionType = 'UPDATE')
			BEGIN
				UPDATE [dbo].[PlayerDailyActivityLog]
				SET
					PBActivityId = @PBActivityId
					,[OrgId] = @OrgId
					,[UserId] = @UserId
					,[Date] = @Date
					,[Description] = @Description
					,[MeasurementRep] = @MeasurementRep
					,MeasuredValue1 = @MeasuredValue1
					,MeasuredValue2 = @MeasuredValue2
					,MeasuredValue3 = @MeasuredValue3
					,[CreatedBy] = CreatedBy
					,[UpdatedBy] = @UpdatedBy
				WHERE Id = @Id;


				SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@Id)
				SET @MsgType='OK'
				SET @MsgText='Data edited successfully.'
			END
	END
ELSE
	BEGIN
		DELETE FROM  [dbo].[PlayerDailyActivityLog]		
		WHERE Id = @Id;
		
		SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@Id)
		SET @MsgType='OK'
		SET @MsgText='Data deleted successfully.'
	END
END
