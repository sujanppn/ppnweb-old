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
ALTER PROCEDURE [dbo].[AutoRebuildIndexes]
AS
	    BEGIN
		   SET NOCOUNT ON;
		   DECLARE @fragment  DECIMAL(5, 2),
				 @indexname  VARCHAR(200),
				 @tableName  VARCHAR(100),
				 @sql       NVARCHAR(MAX)=''

		   DECLARE Idx_Cursor CURSOR
		   FOR SELECT [a].[avg_fragmentation_in_percent],
				    [i].[name] AS [Index_Name],
				    [o].[name] AS [Table_Name]
			  FROM [sys].[dm_db_index_physical_stats](DB_ID(N'Dev_June42015'), NULL, NULL, NULL, NULL) AS [a]
			  JOIN [sys].[indexes] AS [i] ON [a].object_id = [i].object_id
									   AND [a].[index_id] = [i].[index_id]
			  INNER JOIN [sys].[objects] AS [o] ON [i].object_id = [o].object_id
			  INNER JOIN [sys].[schemas] AS [sc] ON [o].schema_id = [sc].schema_id
			  WHERE [i].[name] IS NOT NULL
				   AND [o].[type] = 'U'
				   AND [o].[name] IN('EventMeta', 'EventInvitees', 'InviteesAttendance', 'Tryouts')
			  ORDER BY [o].[name],
					 [i].[type]

		   OPEN Idx_Cursor

		   FETCH NEXT FROM Idx_Cursor INTO @fragment,
									@indexname,
									@tableName

		   WHILE @@FETCH_STATUS = 0
			  BEGIN
				 IF @fragment > 5.00
				    AND @fragment <= 30.00
					BEGIN
					    SET @sql=@sql+N'ALTER INDEX '+@indexname+' ON '+@tableName+' REORGANIZE;'
					END
					ELSE
					BEGIN
					    IF @fragment > 30.00
						   BEGIN
							  SET @sql=@sql+N'ALTER INDEX '+@indexname+' ON '+@tableName+
							  ' REBUILD WITH (FILLFACTOR = 80, SORT_IN_TEMPDB = ON, STATISTICS_NORECOMPUTE = ON);'
						   END
					END
				 FETCH NEXT FROM Idx_Cursor INTO @fragment,
										   @indexname,
										   @tablename
			  END
		   CLOSE Idx_Cursor
		   DEALLOCATE Idx_Cursor

		   EXECUTE [sp_executesql] @sql
	    END
GO
