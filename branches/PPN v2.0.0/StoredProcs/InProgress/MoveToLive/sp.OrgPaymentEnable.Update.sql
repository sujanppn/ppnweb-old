/* THIS PROCEDURE IS USED TO update Organization name, domain and paymentsystem only
Created by:      Manoj Kumar Shrestha
Created Date:    30-Sep-2016
Desc:             [dbo].[OrganizationInfo] 
Test: 

EXEC [dbo].[sp.OrgPaymentEnable.Update]
@OrganizationId  = 2
	,@OrganizationName	 = '6 Toots org'
	,@OrgDomain	 = '6tools'
	,@EnablePaymentSystem	= 1
	,@RequestingUserId	= 0


*/

/*
Updated By:
Change Log Date: 
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.OrgPaymentEnable.Update]
(
	@OrganizationId INT = 0
	,@OrganizationName	VARCHAR(200) = NULL
	,@OrgDomain		VARCHAR(200) = NULL
	,@EnableLicenseFee	BIT = 0
	,@EnableOrgMembershipFee BIT = 0
	,@EnableEventFee BIT = 0
	,@EnableStationReservation BIT = 0
	,@EnableCashNCheque BIT = 0 
	,@EnableOrgAccessToken BIT = NULL
	,@RequestingUserId	INT = 0
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurDate DATETIME = GETUTCDATE();
	
	BEGIN TRANSACTION SaveSettings
	
	BEGIN TRY
		UPDATE
			[dbo].[OrganizationInfo] 
		SET
			OrganizationName = (CASE WHEN ISNULL(@OrganizationName,'') = '' THEN OrganizationName ELSE @OrganizationName END)
			,PPNDomain	= (CASE WHEN ISNULL(@OrgDomain,'') = '' THEN PPNDomain ELSE @OrgDomain END)
			
		WHERE
			OrganizationId = @OrganizationId;
	END TRY
	BEGIN CATCH
		ROLLBACK TRANSACTION SaveSettings;
		SET @MsgType = 'ERROR';
		SET @MsgText = 'Error in updating OrganizationInfo';
		RETURN;
	END CATCH
	
	--Admin enable access token
	IF @EnableOrgAccessToken IS NOT NULL
	BEGIN
		IF EXISTS (SELECT 1 FROM dbo.OrgAccessToken
					WHERE OrganizationId = @OrganizationId)
		BEGIN
			UPDATE
				dbo.OrgAccessToken
			SET
				IsActive = @EnableOrgAccessToken
			WHERE
				OrganizationId = @OrganizationId;				
		END;
		ELSE IF @EnableOrgAccessToken = 1
		BEGIN
			INSERT INTO dbo.OrgAccessToken
			(OrganizationId, IsActive, CreatedDate)
			VALUES
			(@OrganizationId, @EnableOrgAccessToken, @CurDate);
		END;
	END;
		
	
	IF EXISTS (SELECT 1 FROM [dbo].[OrgPaymentSettingByPPN] WHERE OrganizationId = @OrganizationId)
	BEGIN
		BEGIN TRY
			UPDATE [dbo].[OrgPaymentSettingByPPN]
			SET
				[EnableLicenseFee] =  @EnableLicenseFee 
				,[EnableOrgMembershipFee] =  @EnableOrgMembershipFee
				,[EnableEventFee] = @EnableEventFee
				,[EnableStationReservation] = @EnableStationReservation
				,[EnableCashNCheque] = @EnableCashNCheque 
				--,[EnableOrgAccessToken] = @EnableOrgAccessToken
			WHERE OrganizationId = @OrganizationId;
		END TRY
		BEGIN CATCH
			ROLLBACK TRANSACTION SaveSettings;
			SET @MsgType = 'ERROR';
			SET @MsgText = 'Error in updating payment setting';
			RETURN;
		END CATCH		
	END;
	ELSE
	BEGIN
		BEGIN TRY
			INSERT INTO [dbo].[OrgPaymentSettingByPPN]
			(
				[OrganizationId]
				,[EnableLicenseFee]
				,[EnableOrgMembershipFee]
				,[EnableEventFee]
				,[EnableStationReservation]
				,[EnableCashNCheque]
				,[CreatedBy]
				,[CreatedDate]
				--,[EnableOrgAccessToken]
			)
			VALUES
			(
				@OrganizationId
				,@EnableLicenseFee
				,@EnableOrgMembershipFee
				,@EnableEventFee
				,@EnableStationReservation
				,@EnableCashNCheque
				,@RequestingUserId
				,@CurDate
				--,@EnableOrgAccessToken
			);
		END TRY
		BEGIN CATCH
			ROLLBACK TRANSACTION SaveSettings;
			SET @MsgType = 'ERROR';
			SET @MsgText = 'Error in inserting payment setting';
			RETURN;
		END CATCH
	END;
		
	COMMIT TRANSACTION SaveSettings;
	SET @MsgType = 'OK'
	SET @MsgText = 'Transaction Successful';
	
END;