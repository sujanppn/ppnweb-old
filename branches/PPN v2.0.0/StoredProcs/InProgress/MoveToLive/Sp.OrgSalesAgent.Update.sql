

/*THIS PROCEDURE IS USED TO ADD/UPDATE SALES AGENT to Organization
@Created By: Manoj Kumar Shrestha
Created Date: 24-May-2017
Test:

Declare @MsgType VARCHAR(20), @MsgText VARCHAR(300),@ReturnPrimaryID VARCHAR(25)
	Exec [dbo].[Sp.OrgSalesAgent.Update]
	@ActionType	= 'update'
	,@OrgSalesAgentId = 1
	,@OrganizationId = 2
	,@SalesAgentId = 1
	,@RequestingUserId = 3
	,@EffectiveDate = '2017-06-01 00:00:00.000'
	,@EffectiveToDate ='2017-06-24 00:00:00.000'
	,@CommissionXML = '<CommissionArray><Commission><CommissionTypeId>1</CommissionTypeId>
						<CommissionPercent>10</CommissionPercent>
						</Commission> </CommissionArray>'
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
ALTER PROCEDURE [dbo].[Sp.OrgSalesAgent.Update]
(@ActionType          VARCHAR(10),
 @OrgSalesAgentId           [INT],
 @OrganizationId            [INT],
 @SalesAgentId              [INT],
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
	SET @ReturnPrimaryID=''
	
	-- check given sales agent is valid one or not 
	IF NOT EXISTS (SELECT 1
					FROM [dbo].[SalesAgent]
					WHERE [SalesAgentId] = @SalesAgentId 
					AND IsActive = 1)
	BEGIN
		SET @MsgType='ERROR'
		SET @MsgText='Sales Agent not exists'
		RETURN;
	END;
			   
	-- SELECTING commission in tabular form
	SELECT DISTINCT
		T.C.value('CommissionTypeId[1]', 'INT') CommissionTypeId
		,T.C.value('CommissionPercent[1]', 'NUMERIC(5,2)') CommissionPercent 
	INTO 
		#Tmp_Commission
	FROM @CommissionXml.nodes('/CommissionArray/Commission') T(C);	   

	
	-- UPDATE/DELETE CASE
	IF((@ActionType <> 'ADD')
			 AND NOT EXISTS
			(
			    SELECT 1
			    FROM [dbo].[OrgSalesAgent]
			    WHERE [OrgSalesAgentId] = @OrgSalesAgentId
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
			   FROM [OrgSalesAgent]
			   WHERE [OrganizationId] = @OrganizationId
					AND [SalesAgentId] = @SalesAgentId
			)
			BEGIN
				INSERT INTO [dbo].[OrgSalesAgent]
				([SalesAgentId],
				[OrganizationId],
				[EffectiveDate],
				[EffectiveToDate],
				[CreatedDate])
				OUTPUT [inserted].[OrgSalesAgentId]
					INTO @SalesAgentOutput
				VALUES
				(@SalesAgentId,
				@OrganizationId,
				@EffectiveDate,
				@EffectiveToDate,
				@CurDate
				);

				SET @ReturnPrimaryID = ( SELECT CAST([Id] AS VARCHAR(10))
										 FROM @SalesAgentOutput);
										 
			--==== agent detail info ====
				INSERT INTO [OrgSalesAgentDtl]
					([OrgSalesAgentId],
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
				UPDATE [dbo].[OrgSalesAgent]
				SET
					[EffectiveDate] = CASE
								WHEN ISNULL(@EffectiveDate, '') = ''
								THEN [EffectiveDate]
								ELSE @EffectiveDate
								END,
					[EffectiveToDate] = @EffectiveToDate
				WHERE [OrgSalesAgentId] = @OrgSalesAgentId;
				
				--======= update agent detail table
				UPDATE 
					SAD
				SET
					SAD.CommissionPercent = T.CommissionPercent
				FROM
					OrgSalesAgentDtl SAD
				INNER JOIN
					#Tmp_Commission T
					ON SAD.CommissionTypeId = T.CommissionTypeId
				WHERE
					SAD.OrgSalesAgentId = @OrgSalesAgentId;

				--======= insert into agent dtl if new one 
				INSERT INTO [OrgSalesAgentDtl]
				([OrgSalesAgentId],
				[CommissionTypeId],
				CommissionPercent,
				[CreatedDate])
				SELECT 
					@OrgSalesAgentId,
					[T].[CommissionTypeId],
					T.CommissionPercent,
					@CurDate
				FROM 
					[#Tmp_Commission] AS [T]
				LEFT JOIN 
					[OrgSalesAgentDtl] AS [SA] 
					ON [SA].[CommissionTypeId] = [T].[CommissionTypeId]
					AND [SA].[OrgSalesAgentId] = @OrgSalesAgentId
				WHERE [SA].[OrgSalesAgentDtlId] IS NULL;

				--===== delete from agent detail if data not found in temp table
				DELETE [SA]
				FROM 
					[OrgSalesAgentDtl] [SA]
				LEFT JOIN 
					[#Tmp_Commission] [T] 
					ON [SA].[CommissionTypeId] = [T].[CommissionTypeId]
				WHERE 
					[SA].[OrgSalesAgentId] = @OrgSalesAgentId
					AND [T].[CommissionTypeId] IS NULL;
					
					

				SET @ReturnPrimaryID=CONVERT(VARCHAR(25), @OrgSalesAgentId)
				SET @MsgType='OK'
				SET @MsgText='Data edited successfully.'
			END;
		END
	END;
	ELSE
	BEGIN
		DELETE FROM [dbo].[OrgSalesAgentDtl]
		WHERE [OrgSalesAgentId] = @OrgSalesAgentId;

		DELETE FROM [dbo].[OrgSalesAgent]
		WHERE [OrgSalesAgentId] = @OrgSalesAgentId;

		SET @ReturnPrimaryID=CONVERT(VARCHAR(25), @OrgSalesAgentId)
		SET @MsgType='OK'
		SET @MsgText='Data deleted successfully.'
	END;

END;