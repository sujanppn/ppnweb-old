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
-- =============================================
ALTER PROCEDURE [dbo].[MOD.usp_Module_GetList](@ModuleId INT=0)
AS
	    BEGIN
		   SET NOCOUNT ON;
		   SELECT [Id] AS   [ModuleId],
				[Name] AS [ModuleName],
				[LookupName],
				[IsActive]
		   FROM [PPNModule]
		   WHERE [Id] = @ModuleId
			    OR @ModuleId = 0
	    END
GO
