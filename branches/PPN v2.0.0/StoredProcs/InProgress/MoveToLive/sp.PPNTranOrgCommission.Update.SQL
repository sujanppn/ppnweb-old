
/* this procedure is used to add/update orgcommission for given organization
Created by:      Manoj Kumar Shrestha
Created Date:    04-Oct-2016
Desc:            Update Data to [dbo].[PPNTranOrgCommission] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[sp.PPNTranOrgCommission.Update]
	@OrganizationId = 2
	,@PPNTransactionFeeId = 0
	,@PPNTranOrgCommissionId = 0
	,@OrgCommissionPercent = 0.00
	,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
	,@MsgType =	@MsgType OUTPUT
	,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText, @ReturnPrimaryID 

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.PPNTranOrgCommission.Update]
(
	@OrganizationId	INT 
	,@PPNTransactionFeeId INT = 0	
	,@PPNTranOrgCommissionId INT = 0	
	,@OrgCommissionPercent NUMERIC(5,2) = 0.00
	,@ReturnPrimaryId	VARCHAR(25) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurDate DATETIME = GETUTCDATE();
	
	SET @ReturnPrimaryId = '';
	
	IF ISNULL(@OrganizationId,0) = 0
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Organization Id should not be null'
		RETURN;
	END;

	-- IF PPNTranOrgCommissionId IS GIVEN, SINGLE RECORD WANT TO EDIT (because PPNTranOrgCommissionId idicates record already exist in the table PPNTranOrgCommission)
	IF ISNULL(@PPNTranOrgCommissionId,0) <> 0
	BEGIN
		UPDATE 
			[dbo].[PPNTranOrgCommission]
		SET
			OrgCommissionPercent = @OrgCommissionPercent
		WHERE
			PPNTranOrgCommissionId = @PPNTranOrgCommissionId;
			
		SET @ReturnPrimaryId = @PPNTranOrgCommissionId
	END;
	ELSE
	BEGIN
		-- IF PPNTransactionFeeId is given, ADD/EDIT one record for the organization
		IF ISNULL(@PPNTransactionFeeId,0) <> 0
		BEGIN
			-- if record not found insert
			IF NOT EXISTS(SELECT 1 FROM [dbo].[PPNTranOrgCommission] WITH (NOLOCK)
							WHERE PPNTransactionFeeId = @PPNTransactionFeeId
							AND OrganizationId = @OrganizationId)
			BEGIN
				DECLARE @PPNTranOrgCommissionIdOUTPUT TABLE (Id INT);
				
				INSERT INTO [dbo].[PPNTranOrgCommission]
					(PPNTransactionFeeId, OrganizationId, OrgCommissionPercent, CreatedDate)
				OUTPUT inserted.PPNTranOrgCommissionId INTO @PPNTranOrgCommissionIdOUTPUT
				SELECT PPNTransactionFeeId, @OrganizationId, OrgCommissionPercent, @CurDate
				FROM
					[dbo].[PPNTransactionFee] WITH (NOLOCK)
				WHERE
					PPNTransactionFeeId = @PPNTransactionFeeId;
					
				SELECT @ReturnPrimaryId = Id FROM @PPNTranOrgCommissionIdOUTPUT;
			END;
			ELSE -- if not found update
			BEGIN
				UPDATE 
					[dbo].[PPNTranOrgCommission]
				SET
					OrgCommissionPercent = @OrgCommissionPercent
				WHERE
					PPNTransactionFeeId = @PPNTransactionFeeId
					AND OrganizationId = @OrganizationId;
				
				SELECT @ReturnPrimaryId = PPNTranOrgCommissionId
				FROM
					[dbo].[PPNTranOrgCommission] WITH (NOLOCK)
				WHERE
					PPNTransactionFeeId = @PPNTransactionFeeId
					AND OrganizationId = @OrganizationId;
					
			END;	
		END;
		ELSE -- want bulk operation for organization
		BEGIN
			-- first update the OrgCommission for the existing records
			UPDATE 
				[dbo].[PPNTranOrgCommission]
			SET
				OrgCommissionPercent = @OrgCommissionPercent
			WHERE
				OrganizationId = @OrganizationId;
				
			
			-- if record not found, do bulk insert
			INSERT INTO [dbo].[PPNTranOrgCommission]
				(PPNTransactionFeeId, OrganizationId, OrgCommissionPercent, CreatedDate)
			SELECT PTF.PPNTransactionFeeId, @OrganizationId, @OrgCommissionPercent, @CurDate
			FROM
				[dbo].[PPNTransactionFee] PTF WITH (NOLOCK)
			LEFT JOIN
				(SELECT PPNTransactionFeeId
					FROM
						[dbo].[PPNTranOrgCommission] WITH (NOLOCK)
					WHERE
						OrganizationId = @OrganizationId) PTC
				ON PTF.PPNTransactionFeeId = PTC.PPNTransactionFeeId
			WHERE
				PTC.PPNTransactionFeeId IS NULL;
		
		END;
		
		SET @MsgType='OK'
		SET @MsgText='Trasaction successful.'
	END;
	
	
END
