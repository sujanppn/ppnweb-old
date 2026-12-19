
/*THIS PROCEDURE IS USED TO ADD/UPDATE SALES AGENT
@Created By: Manoj Kumar Shrestha
Created Date: 24-May-2017
Test:

Declare @MsgType VARCHAR(20), @MsgText VARCHAR(300),@ReturnPrimaryID VARCHAR(25)
	Exec [dbo].[Sp.SalesAgent.Update]
	@ActionType	= 'update'
	,@SalesAgentId = 10
	,@OrganizationId = 2
	,@UserId = 918
	,@RequestingUserId = 3
	,@EffectiveDate = '2017-06-01 00:00:00.000'
	,@EffectiveToDate ='2017-06-24 00:00:00.000'
	,@CommissionXML = '<CommissionArray><Commission><CommissionTypeId></CommissionTypeId>
						<CommissionPercent></CommissionPercent>
						</Commission> </CommissionArray>'
	,@PPNPackageIds = '4'
	,@MsgType = @MsgType OUTPUT
	,@MsgText = @MsgText OUTPUT

Select @MsgType, @MsgText, @ReturnPrimaryID 

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

--Select * from PlayerActivityMeasurement
ALTER PROCEDURE [dbo].[Sp.SalesAgent.Update]
(@ActionType          VARCHAR(10),
 @SalesAgentId              [INT],
 @OrganizationId            [INT],
 @UserId                    [INT],
 @EffectiveDate          DATETIME,
 @EffectiveToDate        DATETIME,
 @CommissionXml 		XML,
 @RequestingUserId          [INT],
 @ReturnPrimaryID     VARCHAR(25)=NULL OUTPUT,
 @MsgType             VARCHAR(20) OUTPUT,
 @MsgText            VARCHAR(300) OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @CurDate DATETIME=GETUTCDATE();
	DECLARE @SalesAgentOutput TABLE([Id] [INT]);
	SET @MsgType='ERROR'
	SET @MsgText='An error occurred.'
			   
	-- SELECTING commission in tabular form
	SELECT DISTINCT
		T.C.value('CommissionTypeId[1]', 'INT') CommissionTypeId
		,T.C.value('CommissionPercent[1]', 'NUMERIC(5,2)') CommissionPercent 
	INTO 
		#Tmp_Commission
	FROM @CommissionXml.nodes('/CommissionArray/Commission') T(C);	   

		   

	IF((@ActionType <> 'ADD')
			 AND NOT EXISTS
			(
			    SELECT 1
			    FROM [dbo].[SalesAgent]
			    WHERE [SalesAgentId] = @SalesAgentId
			))
	BEGIN
		SET @ReturnPrimaryID=''
		SET @MsgType='ERROR'
		SET @MsgText='Record does not exist.'
		RETURN;
	END

	IF @ActionType <> 'DELETE'
	BEGIN
		IF @ActionType = 'ADD'
		BEGIN
			IF NOT EXISTS
			(
			   SELECT 1
			   FROM [SalesAgent]
			   WHERE [OrganizationId] = @OrganizationId
					AND [UserId] = @UserId
			)
			BEGIN
				INSERT INTO [dbo].[SalesAgent]
				([UserId],
				[OrganizationId],
				[EffectiveDate],
				[EffectiveToDate],
				[CreatedDate])
				OUTPUT [inserted].[SalesAgentId]
					INTO @SalesAgentOutput
				VALUES
				(@UserId,
				@OrganizationId,
				@EffectiveDate,
				@EffectiveToDate,
				@CurDate
				);

				SET @ReturnPrimaryID = ( SELECT [Id]
										 FROM @SalesAgentOutput);
										 
			--==== agent detail info ====
				INSERT INTO [SalesAgentDtl]
					([AgentId],
					[CommissionTypeId],
					CommissionPercent,
					[CreatedDate])
				SELECT @ReturnPrimaryID,
					 [CommissionTypeId],
					 CommissionPercent,
					 @CurDate
				FROM #Tmp_Commission;

				SET @MsgType='OK'
				SET @MsgText='Data added successfully.'
			END
			ELSE
			BEGIN
				SET @ReturnPrimaryID='0'
				SET @MsgType='Error'
				SET @MsgText='Agent already added for the organization.'
			END
		END;
		ELSE
		BEGIN
			IF @ActionType = 'UPDATE'
			BEGIN
				UPDATE [dbo].[SalesAgent]
				SET
					[EffectiveDate]=CASE
								 WHEN ISNULL(@EffectiveDate, '') = ''
								 THEN [EffectiveDate]
								 ELSE @EffectiveDate
								 END,
					[EffectiveToDate]=CASE
								   WHEN ISNULL(@EffectiveToDate, '') = ''
								   THEN [EffectiveToDate]
								   ELSE @EffectiveToDate
								   END,
					[UpdatedDate]=@CurDate
				WHERE [SalesAgentId] = @SalesAgentId;
				
				--======= update agent detail table
				UPDATE 
					SAD
				SET
					SAD.CommissionPercent = T.CommissionPercent
				FROM
					SalesAgentDtl SAD
				INNER JOIN
					#Tmp_Commission T
					ON SAD.CommissionTypeId = T.CommissionTypeId
				WHERE
					SAD.AgentId = @SalesAgentId;

				--======= insert into agent dtl if new one 
				INSERT INTO [SalesAgentDtl]
				([AgentId],
				[CommissionTypeId],
				CommissionPercent,
				[CreatedDate])
				SELECT 
					@SalesAgentId,
					[T].[CommissionTypeId],
					T.CommissionPercent,
					@CurDate
				FROM 
					[#Tmp_Commission] AS [T]
				LEFT JOIN 
					[SalesAgentDtl] AS [SA] 
					ON [SA].[CommissionTypeId] = [T].[CommissionTypeId]
					AND [SA].[AgentId] = @SalesAgentId
				WHERE [SA].[Id] IS NULL;

				--===== delete from agent detail if data not found in temp table
				DELETE [SA]
				FROM 
					[SalesAgentDtl] [SA]
				LEFT JOIN 
					[#Tmp_Commission] [T] 
					ON [SA].[CommissionTypeId] = [T].[CommissionTypeId]
				WHERE 
					[SA].[AgentId] = @SalesAgentId
					AND [T].[CommissionTypeId] IS NULL;
					
					

				SET @ReturnPrimaryID=CONVERT(VARCHAR(25), @SalesAgentId)
				SET @MsgType='OK'
				SET @MsgText='Data edited successfully.'
			END;
		END
	END;
	ELSE
	BEGIN
		DELETE FROM [dbo].[SalesAgentDtl]
		WHERE [AgentId] = @SalesAgentId;

		DELETE FROM [dbo].[SalesAgent]
		WHERE [SalesAgentId] = @SalesAgentId;

		SET @ReturnPrimaryID=CONVERT(VARCHAR(25), @SalesAgentId)
		SET @MsgType='OK'
		SET @MsgText='Data deleted successfully.'
	END;

END;