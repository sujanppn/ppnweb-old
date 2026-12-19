/****** Object:  StoredProcedure [dbo].[sp.StationType.Update]    Script Date: 6/22/2017 5:10:28 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- =============================================
-- Author:		Suraj Raj Shrestha
-- Create date: <Create Date,,>
-- Description:	Create, Update and Delete StationType
-- =============================================
ALTER PROCEDURE [dbo].[sp.StationType.Update]
  @ActionType       VARCHAR(6)
  ,@StationTypeId   INT = 0
  ,@StationTypeName VARCHAR(60) = NULL
  ,@LookupName      VARCHAR(60) = NULL
  ,@IsActive        BIT = 1
  ,-- 1 is active
  @ReturnPrimaryID  VARCHAR(25) = NULL OUTPUT
  ,@MsgType         VARCHAR(10) = NULL OUTPUT
  ,@MsgText         VARCHAR(100) = NULL OUTPUT
AS
  BEGIN
      -- SET NOCOUNT ON added to prevent extra result sets from
      -- interfering with SELECT statements.
      SET NOCOUNT ON;

      IF( @ActionType <> 'Delete'
           OR @ActionType <> 'D' )
        BEGIN
            IF EXISTS (SELECT StationTypeName
                       FROM   StationType
                       WHERE  StationTypeId <> @StationTypeId
                              AND StationTypeName = @StationTypeName)
              BEGIN
                  SET @ReturnPrimaryID = '';
                  SET @MsgType = 'ERROR';
                  SET @MsgText = 'Station Type already exists.';

                  RETURN;
              END;
        END;

      -- Create Block
      IF( @ActionType = 'Create'
           OR @ActionType = 'C' )
        BEGIN
            INSERT INTO StationType
                        (StationTypeName,
                         LookupName,
                         IsActive)
            VALUES      (@StationTypeName,
                         @LookupName,
                         @IsActive );

            SET @ReturnPrimaryID = CAST(@@IDENTITY AS VARCHAR);
            SET @MsgType = 'OK';
            SET @MsgText = 'Station Type created successfully.';
        END;

      -- Update Block
      IF( @ActionType = 'Update'
           OR @ActionType = 'U' )
        BEGIN
            IF NOT EXISTS (SELECT StationTypeId
                           FROM   StationType
                           WHERE  StationTypeId = @StationTypeId)
              BEGIN
                  SET @ReturnPrimaryID = '';
                  SET @MsgType = 'ERROR';
                  SET @MsgText = 'Station Type does not exists.';
              END;
            ELSE
              BEGIN
                  UPDATE StationType
                  SET    StationTypeName = @StationTypeName,
                         LookupName = @LookupName,
                         IsActive = @IsActive
                  WHERE  StationTypeId = @StationTypeId;

                  SET @ReturnPrimaryID = '';
                  SET @MsgType = 'OK';
                  SET @MsgText = 'Station Type modified successfully.';
              END;
        END;

      -- Delete Block
      IF( @ActionType = 'Delete'
           OR @ActionType = 'U' )
        BEGIN
            IF EXISTS (SELECT StationTypeId
                       FROM   Station
                       WHERE  StationTypeId = @StationTypeId)
              BEGIN
                  SET @ReturnPrimaryID = '';
                  SET @MsgType = 'OK';
                  SET @MsgText = 'Unable to delete. Already in use.';
              END;
            ELSE
              BEGIN
                  DELETE FROM StationType
                  WHERE  StationTypeId = @StationTypeId

                  --UPDATE StationType
                  --SET    IsActive = 0
                  --WHERE  StationTypeId = @StationTypeId;
                  SET @ReturnPrimaryID = '';
                  SET @MsgType = 'OK';
                  SET @MsgText = 'Station Type deleted successfully.';
              END;
        END;
  END; 