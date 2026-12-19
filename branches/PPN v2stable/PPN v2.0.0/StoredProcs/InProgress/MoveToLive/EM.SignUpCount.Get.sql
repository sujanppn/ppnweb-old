-- ================================================
-- Template generated from Template Explorer using:
-- Create Procedure (New Menu).SQL
--
-- Use the Specify Values for Template Parameters 
-- command (Ctrl-Shift-M) to fill in the parameter 
-- values below.
--
-- This block of comments will not be included in
-- the definition of the procedure.
-- ================================================
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
/*
Test: 
    EXEC [dbo].[EM.SignUpCount.Get] 2, 17060
*/

-- =============================================
CREATE PROCEDURE [dbo].[EM.SignUpCount.Get](@EventMetaId BIGINT, @EventSignUpCount int = 0 output)
AS
	    BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from
-- interfering with SELECT statements.
		   SET NOCOUNT ON;
		   DECLARE @OwnerOrganizationId INT

		   SET @OwnerOrganizationId=
		   (
			  SELECT [OwnerOrganizationId]
			  FROM [EventMeta]
			  WHERE [EventMetaId] = @EventMetaId
				   AND [DeletedDate] IS NULL
		   )
		   SELECT @EventSignUpCount = COUNT(1)
		   FROM [dbo].[InviteesAttendance] AS [IA] WITH (NOLOCK)
		   LEFT JOIN [VWTerminatedUser] AS [VTU] ON [IA].[UserId] = [VTU].[UserId]
										    AND [VTU].[OrganizationId] = @OwnerOrganizationId
		   WHERE([IA].[EventMetaId] = @EventMetaId
			    OR [IA].[EventInviteesId] IN
			   (
				  SELECT [EventInviteesId]
				  FROM [dbo].[EventInvitees] WITH (NOLOCK)
				  WHERE [EventMetaId] = @EventMetaId
					   AND [DeletedDate] IS NULL
			   ))
			   AND ([IA].[IsSignuped] = 1
				   OR [IA].[AcceptEvent] = 1)
			   AND [VTU].[OrgUserStatusId] IS NULL
			   AND [DeletedDate] IS NULL;
	    END
GO
