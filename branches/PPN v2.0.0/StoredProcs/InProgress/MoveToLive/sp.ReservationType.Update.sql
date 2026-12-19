/****** Object:  StoredProcedure [dbo].[sp.ReservationType.Update]    Script Date: 6/22/2017 5:01:52 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- =============================================
-- Author:		Suraj Raj Shrestha
-- Create date: <Create Date,,>
-- Description:	Create, Update or delete Reservation type
-- =============================================
ALTER PROCEDURE [dbo].[sp.ReservationType.Update]
  @ActionType           VARCHAR(6)
  ,@ReservationTypeId   INT = 0
  ,@ReservationTypeName VARCHAR(60) = ''
  ,@LookupName          VARCHAR(60) = ''
  ,@IsActive            BIT = 1
  ,@ReturnPrimaryID     VARCHAR(25) = NULL OUTPUT
  ,@MsgType             VARCHAR(10) = NULL OUTPUT
  ,@MsgText             VARCHAR(100) = NULL OUTPUT
AS
  BEGIN
      -- SET NOCOUNT ON added to prevent extra result sets from
      -- interfering with SELECT statements.
      SET NOCOUNT ON;

      IF( @ActionType <> 'D'
           OR @ActionType <> 'Delete' )
        BEGIN
            IF EXISTS (SELECT ReservationTypeId
                       FROM   ReservationType
                       WHERE  ReservationTypeName = @ReservationTypeName
                              AND ReservationTypeId <> @ReservationTypeId)
              BEGIN
                  SET @ReturnPrimaryID = '';
                  SET @MsgType = 'ERROR';
                  SET @MsgText = 'Reservation Type already exists.';

                  RETURN;
              END;
        END;

      DECLARE @CurrentUTCDate DATETIME= GETUTCDATE();

      -- Create Block
      IF( @ActionType = 'Create'
           OR @ActionType = 'C' )
        BEGIN
            INSERT INTO ReservationType
                        (ReservationTypeName,
                         LookupName,
                         IsActive)
            VALUES      (@ReservationTypeName,
                         @LookupName,
                         @IsActive );

            SET @ReturnPrimaryID = CONVERT(VARCHAR(25), @@IDENTITY);
            SET @MsgType = 'OK';
            SET @MsgText = 'Reservation Type created successfully.';
        END
      -- Update Block;;;
      ELSE IF( @ActionType = 'Update'
           OR @ActionType = 'U' )
        BEGIN
            IF NOT EXISTS (SELECT ReservationTypeId
                           FROM   ReservationType
                           WHERE  ReservationTypeId = @ReservationTypeId)
              BEGIN
                  SET @ReturnPrimaryID = '';
                  SET @MsgType = 'ERROR';
                  SET @MsgText = 'Reservation Type does not exists.';
              END;
            ELSE
              BEGIN
                  UPDATE ReservationType
                  SET    ReservationTypeName = @ReservationTypeName,
                         LookUpName = @LookupName,
                         IsActive = @IsActive
                  WHERE  ReservationTypeId = @ReservationTypeId;

                  SET @ReturnPrimaryID = '';
                  SET @MsgType = 'OK';
                  SET @MsgText = 'Reservation Type modified successfully.';
              END;
        END
      -- Delete Block
      ELSE IF( @ActionType = 'Delete'
           OR @ActionType = 'D' )
        BEGIN
            IF EXISTS (SELECT ReservationTypeId
                       FROM   Reservation
                       WHERE  ReservationTypeId = @ReservationTypeId)
              BEGIN
                  SET @ReturnPrimaryID = '';
                  SET @MsgType = 'OK';
                  SET @MsgText = 'Reservation Type is in use. Can not delete Reservation Type.';
              END;
            ELSE
              BEGIN
                  DELETE FROM ReservationType
                  WHERE  ReservationTypeId = @ReservationTypeId

                  --UPDATE ReservationType
                  --SET    IsActive = @IsActive
                  --WHERE  ReservationTypeId = @ReservationTypeId;
                  SET @ReturnPrimaryID = '';
                  SET @MsgType = 'OK';
                  SET @MsgText = 'Reservation Type deleted successfully.';
              END;
        END;
  END;