
/* =============================================
-- Author:		Amrit Nepal
-- Create date: 2019-08-06
-- Description:	Renew the Membership End Dates of Players according to their Membership Type (monthly or yearly)

For example:
	EXEC [dbo].[sp.OrgMembership.AutoRenewMembership]
	@EffectiveToDate DATETIME = '2019-08-10 00:00:00.000'
		,@OrgMembershipRegistrationId = 26114
		,@MembershipTypeName = 'monthly'
		,@MsgType	= NULL
		,@MsgText	= NULL

-- =============================================*/
ALTER PROCEDURE  [dbo].[sp.OrgMembership.AutoRenewMembership]
(
		@EffectiveToDate DATETIME = ''
		,@OrgMembershipRegistrationId INT = 0
		,@MembershipTypeName VARCHAR(10)
		,@MsgType	VARCHAR(10) =	NULL OUTPUT
		,@MsgText	VARCHAR(100) =	NULL OUTPUT	
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	SET NOCOUNT ON;
	IF(@MembershipTypeName ='monthly')
		BEGIN
			UPDATE OrgMembershipRegistration
				SET EffectiveToDate = DATEADD(month, 1, @EffectiveToDate)
			WHERE OrgMembershipRegistrationId = @OrgMembershipRegistrationId

			SET @MsgType='OK'
			SET @MsgText='Monthly membership end date has been updated successfully.'
		END;
	ELSE
	IF(@MembershipTypeName ='annually')
		BEGIN
			UPDATE OrgMembershipRegistration
				SET EffectiveToDate = DATEADD(year, 1, @EffectiveToDate)
			WHERE OrgMembershipRegistrationId = @OrgMembershipRegistrationId

			SET @MsgType='OK'
			SET @MsgText='Yearly membership end date has been updated successfully.'
		END;
	ELSE
		BEGIN
			SET @MsgType='ERROR'
			SET @MsgText='ERROR during auto renewal of membership end date.'
		END

END
