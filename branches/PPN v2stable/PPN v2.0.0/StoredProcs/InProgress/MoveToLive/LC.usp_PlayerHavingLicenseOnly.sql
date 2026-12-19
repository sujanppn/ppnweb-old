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
CREATE PROCEDURE [dbo].[LC.usp_PlayerHavingLicenseOnly]
AS
	    BEGIN
		   SET NOCOUNT ON;

		   SELECT [UP].[FullName1] AS                       [PlayerName],
				FORMAT([UP].[BirthDate], 'MM/dd/yyyy') AS [DOB],
				[UP].[HighSchoolGraduation] AS            [GraduationYear],
				[LT].[LicenseTypeName] AS                 [LicenseType]
		   FROM [PlayerLicense] AS [PL]
		   INNER JOIN [OrganizationInfo] AS [OI] ON [PL].[ForOrganizationId] = [OI].[OrganizationId]
		   INNER JOIN [LicenseType] AS [LT] ON [PL].[LicenseTypeId] = [LT].[LicenseTypeId]
		   INNER JOIN [VW_UserProfile] AS [UP] ON [PL].[UserId] = [UP].[UserId]
		   GROUP BY [UP].[FullName1],
				  [UP].[BirthDate],
				  [UP].[HighSchoolGraduation],
				  [LT].[LicenseTypeName]

	    END
GO
