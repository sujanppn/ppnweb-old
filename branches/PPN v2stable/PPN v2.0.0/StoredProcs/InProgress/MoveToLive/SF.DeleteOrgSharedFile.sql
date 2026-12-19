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
ALTER PROCEDURE [dbo].[SF.DeleteOrgSharedFile]
(@FileId                  INT,
 @OrganizationId          INT,
 @MsgType         VARCHAR(10),
 @MsgText        VARCHAR(200)
)
AS
	    BEGIN
		   SET NOCOUNT ON;
		   IF EXISTS
		   (
			  SELECT 1
			  FROM [OrgSharedFile]
			  WHERE [FileId] = @FileId
		   )
			  BEGIN

				 DELETE FROM [OrgSharedFile]
				 WHERE [FileId] = @FileId
					  AND [OrganizationId] = @OrganizationId
				 SET @MsgType='OK'
				 SET @MsgText='File removed successfully.'
			  END
			  ELSE
			  BEGIN
				 SET @MsgType='ERROR'
				 SET @MsgText='File not found.'
			  END
	    END
GO
