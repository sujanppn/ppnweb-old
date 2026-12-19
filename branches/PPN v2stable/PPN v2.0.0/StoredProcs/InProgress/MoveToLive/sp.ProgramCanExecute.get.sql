/* This procedure is used to know can user execute the Event assigned or not
Created by:      Manoj Kumar Shrestha
Created Date:    17-Jun-2016

Test:
declare @CanExecute BIT
EXEC [dbo].[sp.ProgramCanExecute.get]
@EventMetaId = 3840
,@RequestingUserId = 335
,@CanExecute = @CanExecute OUTPUT

SELECT @CanExecute AS CanExecute

*/

/*
Updated By:
Change Log Date: 
Desc: 

*/

ALTER PROCEDURE [dbo].[sp.ProgramCanExecute.get]
(
	@EventMetaId	BIGINT
	,@RequestingUserId	INT	
	,@CanExecute BIT = NULL OUTPUT
)
AS
BEGIN

	DECLARE @OrganizationId INT,  @UserId INT, @RecurrenceRule VARCHAR(MAX), @ProgramTypeName VARCHAR(60);
	DECLARE @HasAccess BIT, @HasReadAccess BIT, @IsSignUpRequired BIT, @PlayercanExecute BIT
	DECLARE @Signuped INT = 0,@Accepted INT = 0,@EventTypeId INT,@ProgramTypeCode VARCHAR(30), @EventFee NUMERIC(12,2),@IsPaid INT = 0
		,@SingleFeeForGroupEvent BIT, @ParentEventId BIGINT, @PBTemplateId INT,@EditionCategoryType VARCHAR(20) ;
		
	IF NOT EXISTS (SELECT 1 FROM EventMeta E
				INNER JOIN
					EventType ET
					ON ET.EventTypeId = E.EventTypeId
				WHERE
					E.EventMetaId = @EventMetaId
					AND  ET.LookupName = 'program')
	BEGIN
		RETURN;
	END;
	
	
	
	SELECT @OrganizationId = E.OwnerOrganizationId, @UserId = E.OwnerUserId, @IsSignUpRequired = E.IsSignUpRequired
		,@RecurrenceRule = E.RecurrenceRule, @ProgramTypeName = PT.ProgramTypeName, @PlayercanExecute = E.PlayercanExecute
		,@EventTypeId = E.EventTypeId, @ProgramTypeCode = E.ProgramTypeCode, @EventFee = E.FeeAmount
		,@PBTemplateId = E.ProgramTemplateId
		, @SingleFeeForGroupEvent = E.SingleFeeForGroupEvent, @ParentEventId = ISNULL(E.ParentEventId,E.EventMetaId)
	FROM 
		[dbo].[EventMeta] E WITH (NOLOCK)
	LEFT JOIN
			[dbo].[ProgramType] PT WITH(NOLOCK) 
			ON E.EventTypeId = PT.EventTypeId 
			AND E.ProgramTypeCode = PT.ProgramTypeCode
			AND PT.DeletedDate IS NULL
	WHERE
		E.EventMetaId = @EventMetaId
		AND E.DeletedDate IS NULL
		
	-- find out requesting user is coach or player
	SELECT @EditionCategoryType = EC.ShortName
	FROM	
		UserInfo UI WITH (NOLOCK)
	INNER JOIN
		EditionCategory EC WITH (NOLOCK)
		ON EC.EditionCategoryId = UI.EditionCategoryId
	WHERE 
		UI.UserId = @RequestingUserId
		
	IF @EditionCategoryType = 'CO'
	BEGIN
		SET @PlayercanExecute = 0 ;
	END;
	
		
	-- only Event which has Program	attached 
	IF @ProgramTypeCode IS NULL 
		AND EXISTS (SELECT 1 FROM [dbo].[EventType] WHERE EventTypeId = @EventTypeId AND LookUpName = 'program')
	BEGIN
		SET @CanExecute = 0;
		RETURN;
	END;
	
	-- Private Program is allowed only for created users
	IF EXISTS( SELECT 1 FROM [dbo].[PBTemplate] P WITH (NOLOCK)
				WHERE 
					P.PBTemplateId = @PBTemplateId
					AND P.SecurityType = 'PR')
	BEGIN
	
		IF NOT EXISTS( SELECT 1 FROM [dbo].[PBTemplate] P WITH (NOLOCK)
				WHERE 
					P.PBTemplateId = @PBTemplateId
					AND P.CreatedBy = @RequestingUserId)
		BEGIN
			SET @CanExecute = 0
			RETURN;
		END;
	END;
					
		
	-- IF signup is not required
	IF @IsSignupRequired = 0
	BEGIN
		IF @PlayercanExecute = 1 
		BEGIN
			SET @CanExecute = 1
			RETURN;
		END;
	END;
	ELSE -- if signup is required
	BEGIN
		-- Player Case for Signup Required 'Yes'
		-- check if player is signuped for event or not
		SELECT 
			@Signuped = 1
		FROM 
			[dbo].[InviteesAttendance] IA WITH (NOLOCK)
		WHERE
			IA.EventMetaId = @EventMetaId
			AND IA.UserId = @RequestingUserId
			AND IA.IsSignUped = 1
			AND IA.DeletedDate IS NULL;
		
		-- Event require to Pay
		IF @EventFee > 0
		BEGIN
			--Single fee payment for group event
			IF @SingleFeeForGroupEvent = 1
			BEGIN
				SELECT @IsPaid = 1
				FROM
					[dbo].[EventPayment] EP WITH (NOLOCK)
				INNER JOIN
					[dbo].[PaymentStatus] PS WITH (NOLOCK)
					ON EP.PaymentStatusId = PS.PaymentStatusId
				WHERE
					EP.PaidBy = @RequestingUserId
					AND  EP.EventMetaId = @ParentEventId
					AND PS.LookupName = 'paid';
			END;
			ELSE
			BEGIN
				SELECT @IsPaid = 1
				FROM
					[dbo].[EventPayment] EP WITH (NOLOCK)
				INNER JOIN
					[dbo].[PaymentStatus] PS WITH (NOLOCK)
					ON EP.PaymentStatusId = PS.PaymentStatusId
				LEFT JOIN
					[dbo].[EventPaymentDtl] EPD WITH (NOLOCK)
					ON EP.EventPaymentId = EPD.EventPaymentId
				WHERE
					EP.PaidBy = @RequestingUserId
					AND ISNULL(EPD.EventMetaId, EP.EventMetaId) = @EventMetaId
					AND PS.LookupName = 'paid';
			END;
				
			-- If invitees had paid and signuped and Player Execute flag is on
			IF @PlayercanExecute = 1 AND @Signuped = 1 AND @IsPaid = 1
			BEGIN
				SET @CanExecute = 1
				RETURN;
			END;
		
		END;
		ELSE
		BEGIN			
			-- If invitees had signuped and Player Execute flag is on
			IF @PlayercanExecute = 1 AND @Signuped = 1 
			BEGIN
				SET @CanExecute = 1
				RETURN;
			END;
		END;
	END;
	
	
	
	
	-- checking for the access for the event Edit
	EXEC [dbo].[sp.EventMeta.CheckPermission]
	@EventMetaId = @EventMetaId
	,@UserID = @RequestingUserID
	,@OwnerOrganizationId = @OrganizationId
	,@HasPermission  = @HasAccess OUTPUT
	,@HasReadPermission = @HasReadAccess OUTPUT
	
	
	IF @HasAccess = 1
	BEGIN
		SET @CanExecute = 1
		RETURN;
	END
	
	-- IN CASE OF TRYOUT, ONLY COACH RUNS THE EVENT, NO NEED TO EXECUTE PROGRAM
	IF ISNULL(@ProgramTypeName,'') IN ('','TRYOUT')
	BEGIN
		SET @CanExecute = 0
		RETURN;
	END;
	
	-- IN CASE OF RECURRENCE EVENT
	IF ISNULL(@RecurrenceRule,'') <> ''
	BEGIN
		SET @CanExecute = 0
		RETURN;
	END;
	
	-- Event Coach and Organization Admin coach 
	IF  ISNULL(@ProgramTypeName,'') NOT IN ('','TRYOUT') 
		AND ISNULL(@RecurrenceRule,'') = ''
		AND @HasAccess = 1
	BEGIN
		SET @CanExecute = 1
		RETURN;
	END
	
	/*-- Event not having signup Required 'Yes'
	IF  ISNULL(@ProgramTypeName,'') NOT IN ('','TRYOUT') 
		AND ISNULL(@RecurrenceRule,'') = ''
		AND @IsSignUpRequired = 0
	BEGIN
		SET @CanExecute = 1
		RETURN;
	END*/
	/*IF @Signuped <> 1
	BEGIN
		SELECT 
			@Signuped = 1
		FROM 
			[dbo].[InviteesAttendance] IA WITH (NOLOCK)
		INNER JOIN
			[dbo].[EventInvitees] EI WITH (NOLOCK)
			ON IA.EventInviteesId = EI.EventInviteesId
		WHERE
			EI.EventMetaId = @EventMetaId
			AND IA.UserId = @RequestingUserId
			AND IA.IsSignUped = 1
			AND IA.DeletedDate IS NULL
			AND EI.DeletedDate IS NULL;
	END;*/
		
	/*-- User Signuped for Event
	IF  ISNULL(@ProgramTypeName,'') NOT IN ('','TRYOUT') 
		AND ISNULL(@RecurrenceRule,'') = ''
		AND @Signuped = 1
	BEGIN
		SET @CanExecute = 1
		RETURN;
	END*/
	
	-- User do not signup for event
	IF  ISNULL(@ProgramTypeName,'') NOT IN ('','TRYOUT') 
		AND ISNULL(@RecurrenceRule,'') = ''
		AND @Signuped = 0
	BEGIN
		SET @CanExecute = 0
		RETURN;
	END
	
	

END;