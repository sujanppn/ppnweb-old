
/*
Created by:      Amrit Nepal
Created Date:    February 10, 2020
Desc:            Update the GenerateNextBillOn of [dbo].[OrgMembershipRegistration]. This allows coach to update next invoice date for
				 those members who have fixed date like 1st of each month

Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)
EXEC [dbo].[sp.OrgMemberShipRegistration.UpdateNextInvoiceDate]
@OrgMembershipRegistrationId = 26168
,@GenerateNextBillOn = '2020-05-10'
,@RequestingUserId = 1517
,@MsgType =	@MsgType OUTPUT
,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.OrgMemberShipRegistration.UpdateNextInvoiceDate]
(
	@OrgMembershipRegistrationId INT = 0
	,@GenerateNextBillOn DATETIME = ''
	,@RequestingUserId INT = 0
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN

	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
		SET NOCOUNT ON;
	DECLARE @CurDate DATE = GETUTCDATE(),@BillFromDate DATE , @BillToDate DATE,  @EffectiveDate DATE,  @EffectiveToDate DATE
		,@CurDateTime DATETIME = GETUTCDATE(), @AutoCancelMembership BIT;
	SET @MsgType= 'OK'
	SET @MsgText = 'OK'

	IF ISNULL(@OrgMembershipRegistrationId,0) = 0
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Invalid membership registration id.'
		RETURN;
	END;

	IF EXISTS (SELECT 1 FROM OrgMembershipBill 
							WHERE 
								OrgMembershipRegistrationId = @OrgMembershipRegistrationId
								AND FromDate BETWEEN @GenerateNextBillOn AND DATEADD(DD,-1,DATEADD(MM,1,@GenerateNextBillOn)))
				BEGIN
					SET @MsgType = 'ERROR'
					SET @MsgText = 'Bill already exists for given date range'
					RETURN;
				END;

	
	-- Get details of the current OrgMembershipRegistrationId
	SELECT @EffectiveDate = EffectiveDate, @EffectiveToDate = EffectiveToDate, @AutoCancelMembership = AutoCancelMembership
	FROM
		OrgMemberShipRegistration
	WHERE
		OrgMembershipRegistrationId = @OrgMembershipRegistrationId;
		
	-- Next invoice cannot be past date
	IF @GenerateNextBillOn < @CurDate
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Next invoice date cannot be past date.'
		RETURN;
	END;
	
	-- Next invoice cannot be today's date
	IF @GenerateNextBillOn = @CurDate
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Next invoice date cannot be today. Select a future date.'
		RETURN;
	END

	-- Next invoice cannot be more than 30 days ahead
	IF @GenerateNextBillOn > DATEADD(day, 30, @CurDate)
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Next invoice date should be within next 30 days'
		RETURN;
	END
	

	IF EXISTS(SELECT 1 FROM [OrgMembershipRegistration] WHERE OrgmembershipRegistrationId = @OrgMembershipRegistrationId)
	BEGIN
			-- If AutoCancelMembership is OFF, then allow to update Invoice date
		IF ISNULL(@AutoCancelMembership,0) = 0
		BEGIN
			UPDATE [dbo].[OrgMembershipRegistration]
			SET	GenerateNextBillOn = @GenerateNextBillOn
			WHERE
				OrgMembershipRegistrationId = @OrgMembershipRegistrationId;

			SET @MsgType = 'OK'
			SET @MsgText = 'Successfully updated Next Invoice date.'
			RETURN;
		END

		-- If AutoCancelMembership is ON, then allow Next invoice date only upto effective date i.e within membership period only
		ELSE IF @AutoCancelMembership = 1
		BEGIN
			
			IF @GenerateNextBillOn > @EffectiveToDate
			BEGIN
				SET @MsgType = 'ERROR'
				SET @MsgText = 'Auto Cancel Membership is ON and membership is going to expire from ' + CONVERT(VARCHAR(20),@EffectiveToDate,101) +' date. Bill Invoice date cannot be after Membership End Date'
			RETURN;
			END

			UPDATE [dbo].[OrgMembershipRegistration]
			SET	GenerateNextBillOn = @GenerateNextBillOn
			WHERE
				OrgMembershipRegistrationId = @OrgMembershipRegistrationId;

			SET @MsgType = 'OK'
			SET @MsgText = 'Successfully updated Next Invoice date.'
			RETURN;
		END
	END
	ELSE
			
	BEGIN
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Invalid Registration Id.'
			RETURN;
	END
END
