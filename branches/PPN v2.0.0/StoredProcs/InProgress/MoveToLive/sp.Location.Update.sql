/****** Object:  StoredProcedure [dbo].[sp.Location.Update]    Script Date: 6/22/2017 5:15:40 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

/*
Created by:      Deepshikha Khadgi
Created Date:    5/23/2016
Desc:            Update Data to [dbo].[Location] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[sp.Location.Update]
@ActionType  = 'Add'
,@LocationId = 0
,@OrganizationId = 6
,@LocationName = 'Rangasala'

,@Notes = 'a'

,@Url = null
,@Street1 = null
,@Street2 = null
,@City = null
,@StateId = null
,@CountryId = null
,@ZipCode = '12345'
,@AllowStation = 1
,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
,@MsgType =	@MsgType OUTPUT
,@MsgText =	@MsgText OUTPUT


SELECT @MsgType, @MsgText, @ReturnPrimaryID 
*/
/*
Updated By: Deepshikha Khadgi
Change Log Date:05/30/2016
Desc: Latitude, Longitude Removed, and other fields added in Location table
*/
ALTER PROCEDURE [dbo].[sp.Location.Update] (
  @ActionType       VARCHAR(10)
  ,@LocationId      BIGINT
  ,@OrganizationId  INT
  ,@LocationName    NVARCHAR(2000)
  ,@Notes           VARCHAR(1000) = NULL
  ,@Url             NVARCHAR(2048) = NULL
  ,@Street1         VARCHAR(300) = NULL
  ,@Street2         VARCHAR(300) = NULL
  ,@City            VARCHAR(100) = NULL
  ,@StateId         INT = NULL
  ,@CountryId       INT = NULL
  ,@ZipCode         VARCHAR(10) = NULL
  ,@CreatedBy       INT = NULL
  ,@CreatedDate     DATETIME = NULL
  ,@UpdatedBy       INT = NULL
  ,@UpdatedDate     DATETIME = NULL
  ,@DeletedBy       INT = NULL
  ,@DeletedDate     DATETIME = NULL
  ,@TimeZone        VARCHAR(100)=NULL
  ,@OpeningHour     TIME = NULL
  ,@ClosingHour     TIME = NULL
  ,@AllowStation    BIT = NULL
  ,@FeePerThirtyMinutes DECIMAL(17,2) = NULL
  ,@FeePerDay		DECIMAL(17,2) = NULL
  ,@ReturnPrimaryID VARCHAR(25) = NULL OUTPUT
  ,@MsgType         VARCHAR(10) = NULL OUTPUT
  ,@MsgText         VARCHAR(100) = NULL OUTPUT)
AS
  BEGIN
      -- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
      SET NOCOUNT ON;

      DECLARE @CurrentDate DATETIME = GETUTCDATE();

      IF ( ( @ActionType <> 'ADD' )
           AND NOT EXISTS (SELECT 1
                           FROM   [dbo].[Location]
                           WHERE  [LocationId] = @LocationId) )
        BEGIN
            SET @ReturnPrimaryID = ''
            SET @MsgType='ERROR'
            SET @MsgText='Record does not exist.'

            RETURN;
        END

      IF ( @ActionType <> 'DELETE' )
        BEGIN
            IF ( @ActionType = 'ADD' )
              BEGIN
                  IF ISNULL(@CreatedDate, '') <> ''
                    BEGIN
                        SET @CurrentDate = @CreatedDate
                    END;

                  BEGIN TRY
                      INSERT INTO [dbo].[Location]
                                  ([OrganizationId],
                                   [LocationName],
                                   [Notes],
                                   [Url],
                                   [Street1],
                                   [Street2],
                                   [City],
                                   [StateId],
                                   [CountryId],
                                   [ZipCode],
                                   TimeZone,
                                   OpeningHour,
                                   ClosingHour,
                                   AllowStation,
								   FeePerThirtyMinutes,
								   FeePerDay,
                                   [CreatedBy],
                                   [CreatedDate])
                      VALUES      ( @OrganizationId,
                                    @LocationName,
                                    ISNULL(@Notes, ''),
                                    @Url,
                                    @Street1,
                                    @Street2,
                                    @City,
                                    CASE
                                      WHEN @StateId = 0 THEN NULL
                                      ELSE @StateId
                                    END,
                                    CASE
                                      WHEN @CountryId = 0 THEN NULL
                                      ELSE @countryId
                                    END,
                                    @ZipCode,
                                    @TimeZone,
                                    TSqlToolbox.DateTimeUtil.UDF_ConvertLocalToUtcByTimezoneIdentifier(@TimeZone, @OpeningHour),
                                    TSqlToolbox.DateTimeUtil.UDF_ConvertLocalToUtcByTimezoneIdentifier(@TimeZone, @ClosingHour),
                                    @AllowStation,
									@FeePerThirtyMinutes,
									@FeePerDay,
                                    @CreatedBy,
                                    @CurrentDate );
                  END TRY
                  BEGIN CATCH
                      SET @ReturnPrimaryID = ''
                      SET @MsgType='ERROR'
                      SET @MsgText='Issue in Inserting location data.'
                  END CATCH

                  SET @ReturnPrimaryID = CONVERT(VARCHAR(25), @@IDENTITY)
                  SET @MsgType='OK'
                  SET @MsgText='Data added successfully.'
              END
            ELSE IF ( @ActionType = 'UPDATE' )
              BEGIN
                  IF ISNULL(@UpdatedDate, '') <> ''
                    BEGIN
                        SET @CurrentDate = @UpdatedDate
                    END;

                  IF NOT EXISTS(SELECT StationId
                                FROM   Station
                                WHERE  LocationId = @LocationId
                                       AND DeletedDate IS NULL)
                    BEGIN
                        UPDATE [dbo].[Location]
                        SET    [OrganizationId] = @OrganizationId,
                               [LocationName] = @LocationName,
                               [Notes] = ISNULL(@Notes, ''),
                               [Url] = @Url,
                               [Street1] = @Street1,
                               [Street2] = @Street2,
                               [City] = @City,
                               [StateId] = CASE
                                             WHEN @StateId = 0 THEN NULL
                                             ELSE @StateId
                                           END,
                               [CountryId] = CASE
                                               WHEN @CountryId = 0 THEN NULL
                                               ELSE @countryId
                                             END,
                               [ZipCode] = @ZipCode,
                               TimeZone = @TimeZone,
                               OpeningHour = TSqlToolbox.DateTimeUtil.UDF_ConvertLocalToUtcByTimezoneIdentifier(@TimeZone, @OpeningHour),
                               ClosingHour = TSqlToolbox.DateTimeUtil.UDF_ConvertLocalToUtcByTimezoneIdentifier(@TimeZone, @ClosingHour),
                               AllowStation = @AllowStation,
							   FeePerThirtyMinutes = @FeePerThirtyMinutes,
							   FeePerDay = @FeePerDay,
                               [UpdatedBy] = @UpdatedBy,
                               [UpdatedDate] = @CurrentDate
                        WHERE  LocationId = @LocationId

                        SET @ReturnPrimaryID = CONVERT(VARCHAR(25), @LocationId)
                        SET @MsgType='OK'
                        SET @MsgText='Data updated successfully.'
                    END
                  ELSE
                    BEGIN
                        UPDATE [dbo].[Location]
                        SET    --[OrganizationId] = @OrganizationId,
                        [LocationName] = @LocationName,
                        [Notes] = ISNULL(@Notes, ''),
                        [Url] = @Url,
                        [Street1] = @Street1,
                        [Street2] = @Street2,
                        [City] = @City,
                        [StateId] = CASE
                                      WHEN @StateId = 0 THEN NULL
                                      ELSE @StateId
                                    END,
                        [CountryId] = CASE
                                        WHEN @CountryId = 0 THEN NULL
                                        ELSE @countryId
                                      END,
                        [ZipCode] = @ZipCode,
                        --TimeZone = @TimeZone,
                        --OpeningHour = TSqlToolbox.DateTimeUtil.UDF_ConvertLocalToUtcByTimezoneIdentifier(@TimeZone, @OpeningHour),
                        --ClosingHour = TSqlToolbox.DateTimeUtil.UDF_ConvertLocalToUtcByTimezoneIdentifier(@TimeZone, @ClosingHour),
                        AllowStation = @AllowStation,
						FeePerThirtyMinutes = @FeePerThirtyMinutes,
						FeePerDay = @FeePerDay,
                        [UpdatedBy] = @UpdatedBy,
                        [UpdatedDate] = @CurrentDate
                        WHERE  LocationId = @LocationId

                        SET @ReturnPrimaryID = CONVERT(VARCHAR(25), @LocationId)
                        SET @MsgType='OK'
                        SET @MsgText='Data updated successfully.'
                    --SET @ReturnPrimaryID = ''
                    --SET @MsgType='ERROR'
                    --SET @MsgText='Location already in use by Station.'
                    END
              END
        END
      ELSE
        BEGIN
            IF ISNULL(@DeletedDate, '') <> ''
              BEGIN
                  SET @CurrentDate = @DeletedDate
              END;

            UPDATE [dbo].[Location]
            SET    [DeletedBy] = @DeletedBy,
                   [DeletedDate] = @CurrentDate
            WHERE  LocationId = @LocationId

            --UPDATE [dbo].EventMetaLocation
            --SET
            --	[DeletedBy] = @DeletedBy
            --	,[DeletedDate] = @CurrentDate
            --WHERE LocationId = @LocationId
            DELETE FROM dbo.EventMetaLocation
            WHERE  LocationId = @LocationId

            SET @ReturnPrimaryID = CONVERT(VARCHAR(25), @LocationId)
            SET @MsgType='OK'
            SET @MsgText='Data deleted successfully.'
        END
  END 