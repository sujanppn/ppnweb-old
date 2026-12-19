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
CREATE PROCEDURE [dbo].[MOD.usp_Module_Delete]
(@ModuleId          INT,
 @MsgType   VARCHAR(10)='' OUTPUT,
 @MsgText  VARCHAR(200)='' OUTPUT
)
AS
	    BEGIN
		   SET NOCOUNT ON;

		   IF EXISTS
		   (
			  SELECT 1
			  FROM [PPNModule]
			  WHERE [Id] = @ModuleId
		   )
			  BEGIN
				 DELETE FROM [PPNModule]
				 WHERE [Id] = @ModuleId
				 SET @MsgType='OK'
				 SET @MsgText='Module deleted successfully.'
			  END
			  ELSE
			  BEGIN
				 SET @MsgType='OK'
				 SET @MsgText='Module not found.'
			  END

	    END
GO
