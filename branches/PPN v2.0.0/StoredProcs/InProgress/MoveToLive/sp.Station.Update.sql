/****** Object:  StoredProcedure [dbo].[sp.Station.Update]    Script Date: 6/29/2017 12:33:40 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- =============================================
-- Author:		Suraj Raj Shrestha
-- Create date: <Create Date,,>
-- Description:	CRUD operation for Station
-- =============================================
ALTER PROCEDURE [dbo].[sp.Station.Update]
  @ActionType           VARCHAR(6)
  ,@StationId           INT = 0
  ,@StationName         NVARCHAR(255) = NULL
  ,@LocationId          VARCHAR(255) = 0
  ,@OpeningHour         DATETIME = NULL
  ,@ClosingHour         DATETIME = NULL
  ,@StationTypeId       INT = 0
  ,@FeePerThirtyMinutes DECIMAL(18, 2) = NULL
  ,@TimeZone            VARCHAR(250) = NULL
  ,@Description         VARCHAR(2000) = ''
  ,@OrganizationID      INT = NULL
  ,@IsActive            BIT = 1
  ,@ImagePath           VARCHAR(500) = NULL
  ,@ThumbnailPath       VARCHAR(500) = NULL
  ,@IsPublic            BIT = NULL
  ,@StationImageRemove  BIT = 0
  ,@RequestingUserId    INT = NULL
  ,@ReturnPrimaryID     VARCHAR(25) = NULL OUTPUT
  ,@MsgType             VARCHAR(10) = NULL OUTPUT
  ,@MsgText             VARCHAR(100) = NULL OUTPUT
AS
  BEGIN
      -- @Image represents the ImagePath
      SET NOCOUNT ON;

      -- Check for duplicate name
      IF EXISTS (SELECT StationId
                 FROM   Station
                 WHERE  StationName = @StationName
                        AND OrganizationId = @OrganizationID
                        AND StationId <> @StationId)
        BEGIN
            SET @ReturnPrimaryID = '';
            SET @MsgType = 'ERROR';
            SET @MsgText = 'Duplicate Name: Station name already exists.';

            RETURN;
        END;

      IF ( ISNULL(@TimeZone, '') = '' )
        SELECT @TimeZone = Location.TimeZone
        FROM   Location
        WHERE  LocationId = @LocationId

      DECLARE @CurrentUtcDate DATETIME= Getutcdate();

      -- Create Block
      IF( @ActionType = 'Create'
           OR @ActionType = 'C' )
        BEGIN
            INSERT INTO Station
                        (StationName,
                         LocationId,
                         OpeningHour,
                         ClosingHour,
                         StationTypeId,
                         FeePerThirtyMinutes,
                         [Description],
                         [IsActive],
                         [ImagePath],
                         [ThumbnailPath],
                         OrganizationId,
                         StationTimeZone,
                         IsPublic,
                         CreatedBy,
                         CreatedDate)
            VALUES      (@StationName,
                         @LocationId,
                         TSqlToolBox.DateTimeUtil.Udf_convertlocaltoutcbytimezoneidentifier(@TimeZone, @OpeningHour),
                         TSqlToolBox.DateTimeUtil.Udf_convertlocaltoutcbytimezoneidentifier(@TimeZone, @ClosingHour),
                         @StationTypeId,
                         @FeePerThirtyMinutes,
                         @Description,
                         @IsActive,
                         @ImagePath,
                         @ThumbnailPath,
                         @OrganizationId,
                         @TimeZone,
                         ISNULL(@IsPublic, 0),
                         @RequestingUserId,
                         @CurrentUtcDate );

            SET @ReturnPrimaryID = CONVERT(VARCHAR(25), @@IDENTITY);
            SET @MsgType = 'OK';
            SET @MsgText = 'Station added successfully.';
        END
      -- Update Block
      ELSE IF( @ActionType = 'Update'
           OR @ActionType = 'U' )
        BEGIN
            IF EXISTS (SELECT StationId
                       FROM   Station
                       WHERE  StationId = @StationId)
              BEGIN
                  UPDATE Station
                  SET    StationName = @StationName,
                         LocationId = @LocationId,
                         OpeningHour = TSqlToolBox.DateTimeUtil.Udf_convertlocaltoutcbytimezoneidentifier(@TimeZone, @OpeningHour),
                         ClosingHour = TSqlToolBox.DateTimeUtil.Udf_convertlocaltoutcbytimezoneidentifier(@TimeZone, @ClosingHour),
                         StationTypeId = @StationTypeId,
                         FeePerThirtyMinutes = @FeePerThirtyMinutes,
                         [Description] = @Description,
                         StationTimeZone = @TimeZone,
                         IsActive = @IsActive,
                         IsPublic = @IsPublic,
                         [ImagePath] = CASE
                                         WHEN @StationImageRemove = 0
                                              AND @ImagePath IS NULL THEN [ImagePath]
                                         ELSE @ImagePath
                                       END,
                         [ThumbnailPath] = CASE
                                             WHEN @StationImageRemove = 0
                                                  AND @ImagePath IS NULL THEN [ImagePath]
                                             ELSE @ThumbnailPath
                                           END,
                         UpdatedBy = @RequestingUserId,
                         UpdatedDate = @CurrentUtcDate
                  WHERE  StationId = @StationId;

                  SET @ReturnPrimaryID = '';
                  SET @MsgType = 'OK';
                  SET @MsgText = 'Station modified successfully.';
              END;
            ELSE
              BEGIN
                  SET @ReturnPrimaryID = '';
                  SET @MsgType = 'ERROR';
                  SET @MsgText = 'Station not found.';
              END;
        END
      -- Delete Block
      ELSE IF( @ActionType = 'Delete'
           OR @ActionType = 'D' )
        BEGIN
            IF EXISTS (SELECT StationId
                       FROM   Reservation
                       WHERE  StationId = @StationId)
              BEGIN
                  SET @ReturnPrimaryID = '';
                  SET @MsgType = 'ERROR';
                  SET @MsgText = 'Station cannot be deleted. Already in use.';
              END;
            ELSE
              BEGIN
                  UPDATE Station
                  SET    DeletedBy = @RequestingUserId,
                         DeletedDate = @CurrentUtcDate,
                         [ImagePath] = @ImagePath,
                         ThumbnailPath = @ThumbnailPath,
                         IsActive = 0
                  WHERE  StationId = @StationId;

                  SET @ReturnPrimaryID = '';
                  SET @MsgType = 'OK';
                  SET @MsgText = 'Station deleted successfully.';
              END;
        END;
  END; 
