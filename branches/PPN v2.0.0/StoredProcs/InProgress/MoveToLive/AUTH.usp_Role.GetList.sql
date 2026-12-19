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
-- Author:		Suraj R. Shrestha
-- Create date: 
-- Description:	Listing Of Roles
-- =============================================
CREATE PROCEDURE [dbo].[AUTH.usp_Role.GetList](@UserRoleId INT=0)
AS
	    BEGIN
		   SET NOCOUNT ON;
		   SELECT [UserRoleId],
				[RoleName],
				[DisplayName],
				[IsActive],
				[DisplayOrder]
		   FROM [UserRole]
		   WHERE([UserRoleId] = @UserRoleId
			    OR @UserRoleId = 0)
			   AND [IsActive] = 1
		   ORDER BY [DisplayOrder]
	    END
GO
