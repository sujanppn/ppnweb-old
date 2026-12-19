
/*
Created by:      Prashant
Created Date:    9/15/2016
Desc:            Update Data to [dbo].[OrgPaymentSetting] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[sp.OrgPaymentSetting.Update]
@ActionType  = 'UPDATE'
,@OrgPaymentSettingId = 1
,@OrganizationId = 2
,@CreditCardFeesByInvitee = 1
,@TransactionFeesByInvitee = 0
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

ALTER PROCEDURE [dbo].[sp.OrgPaymentSetting.Update]
(
	@ActionType VARCHAR(10)
	,@OrgPaymentSettingId INT = 0
	,@OrganizationId INT = 0
	,@EnableCashNCheque  BIT = 0
	,@CreditCardFeesByInvitee BIT = 1
	,@TransactionFeesByInvitee BIT = 1
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	/*IF (
		(@ActionType <> 'ADD')
		AND NOT EXISTS (SELECT 1 FROM [dbo].[OrgPaymentSetting] WHERE [OrgPaymentSettingId] = @OrgPaymentSettingId)
	)
	BEGIN
		SET @ReturnPrimaryID = ''
		SET @MsgType='ERROR'
		SET @MsgText='Record does not exist.'
		RETURN;
	END*/

	IF EXISTS (SELECT 1 FROM [dbo].[OrgPaymentSetting] WITH (NOLOCK) WHERE OrganizationId = @OrganizationId)
	BEGIN
		IF @ActionType <> 'DELETE'
			SET @ActionType = 'UPDATE'
	END;
	ELSE
		SET @ActionType = 'ADD'
	

	IF (@ActionType <> 'DELETE')
	BEGIN
		IF (@ActionType = 'ADD')
		BEGIN
			INSERT INTO [dbo].[OrgPaymentSetting]
			(
				[OrganizationId]
				,[CreditCardFeesByInvitee]
				,[TransactionFeesByInvitee]
				,[EnableCashNCheque]
			)
			VALUES
			(
				@OrganizationId
				,@CreditCardFeesByInvitee
				,@TransactionFeesByInvitee
				,@EnableCashNCheque
			)
						

			SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@@IDENTITY)
			SET @MsgType='OK'
			SET @MsgText='Data added successfully.'
		END
		ELSE IF (@ActionType = 'UPDATE')
			BEGIN
				UPDATE [dbo].[OrgPaymentSetting]
				SET
					[CreditCardFeesByInvitee] = @CreditCardFeesByInvitee --CASE WHEN ISNULL(@CreditCardFeesByInvitee,0) = 0 THEN [CreditCardFeesByInvitee] ELSE @CreditCardFeesByInvitee END
					,[TransactionFeesByInvitee] = @TransactionFeesByInvitee --CASE WHEN ISNULL(@TransactionFeesByInvitee,0) = 0 THEN [TransactionFeesByInvitee] ELSE @TransactionFeesByInvitee END
					,EnableCashNCheque = @EnableCashNCheque
				WHERE OrganizationId = @OrganizationId
				
				


				SET @ReturnPrimaryID = (SELECT OrgPaymentSettingId FROM [dbo].[OrgPaymentSetting] WITH (NOLOCK)
										WHERE OrganizationId = @OrganizationId)
				SET @MsgType='OK'
				SET @MsgText='Data edited successfully.'

			END
		-- 
		IF EXISTS (SELECT 1 FROM OrgPaymentSettingByPPN
					WHERE OrganizationId = @OrganizationId)
		BEGIN
		
			UPDATE [dbo].[OrgPaymentSettingByPPN]
				SET
					EnableCashNCheque = @EnableCashNCheque
				WHERE OrganizationId = @OrganizationId;
		END
		ELSE
		BEGIN
			INSERT INTO [dbo].[OrgPaymentSettingByPPN]
			(OrganizationId, EnableCashNCheque, CreatedDate)
			VALUES
			(@OrganizationId, @EnableCashNCheque, GETUTCDATE());
		END;
		
	END
		
	
	ELSE
	BEGIN
		DELETE FROM [dbo].[OrgPaymentSetting]
		WHERE OrgPaymentSettingId = @OrgPaymentSettingId

		SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@OrgPaymentSettingId)
		SET @MsgType='OK'
		SET @MsgText='Data deleted successfully.'
	END
END
