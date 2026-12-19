/****** Object:  StoredProcedure [dbo].[sp.StationType.Get]    Script Date: 6/22/2017 5:09:07 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
ALTER PROCEDURE [dbo].[sp.StationType.Get]
  @StationTypeId INT = 0
  ,@IsAdmin      BIT = 0
AS
  BEGIN
      -- SET NOCOUNT ON added to prevent extra result sets from
      -- interfering with SELECT statements.
      SET NOCOUNT ON;

      SELECT StationTypeId,
             StationTypeName,
             IsActive,
             LookupName
      FROM   StationType
      WHERE  ( StationTypeId = @StationTypeId
                OR ISNULL(@StationTypeId, 0) = 0 )
             AND ( ( IsActive = 1
                     AND @IsAdmin = 0 )
                    OR @IsAdmin = 1 )
      ORDER  BY StationTypeName
  END; 