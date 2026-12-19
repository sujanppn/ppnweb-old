
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
ALTER PROCEDURE [dbo].[PER.usp_Group_Update]
(@OrganizationId            INT,
 @GroupId                   INT=0,
 @GroupName         VARCHAR(80)='',
 @IsActive                  BIT=0,
 @RequestingUserId          INT=0,
 @ReturnPrimaryId   VARCHAR(25)='' OUTPUT,
 @MsgType           VARCHAR(10)='' OUTPUT,
 @MsgText          VARCHAR(200)='' OUTPUT
)
AS
	    BEGIN
		   SET NOCOUNT ON;
		   DECLARE @CurDate DATETIME=GETUTCDATE()
		   DECLARE @tblOutput TABLE([GroupId] INT)
		   IF NOT EXISTS
		   (
			  SELECT 1
			  FROM [OrganizationInfo]
			  WHERE [OrganizationId] = @OrganizationId
		   )
			  BEGIN
				 SET @ReturnPrimaryId='0'
				 SET @MsgType='ERROR'
				 SET @MsgText='Unable to create permission group.'
				 RETURN
			  END

		   IF EXISTS
		   (
			  SELECT 1
			  FROM [PermissionGroup]
			  WHERE [GroupName] = @GroupName
				   AND [OrganizationId] = @OrganizationId
				   AND [GroupId] <> @GroupId
		   )
			  BEGIN
				 SET @ReturnPrimaryId='0'
				 SET @MsgType='ERROR'
				 SET @MsgText='Duplicate Group: Permission group already exists.'
				 RETURN
			  END

		   IF(@GroupId > 0)
			  BEGIN
				 UPDATE [PermissionGroup]
				 SET
					[GroupName]=@GroupName,
					[IsActive]=@IsActive
				 WHERE [OrganizationId] = @OrganizationId
					  AND [GroupId] = @GroupId

				 SET @ReturnPrimaryId=@GroupId
				 SET @MsgType='OK'
				 SET @MsgText='Permission group updated successfully.'
			  END
			  ELSE
			  BEGIN
				 INSERT INTO [PermissionGroup]
				 ([GroupName],
				  [IsActive],
				  [OrganizationId],
				  [CreatedBy],
				  [CreatedDate])
				 OUTPUT [inserted].[GroupId]
					   INTO @tblOutput([GroupId])
				 VALUES
				 (@GroupName,
				  @IsActive,
				  @OrganizationId,
				  @RequestingUserId,
				  @CurDate
				 )

				 SET @ReturnPrimaryId=
				 (
					SELECT [GroupId]
					FROM @tblOutput
				 )
				 SET @MsgType='OK'
				 SET @MsgText='Permission group created successfully.'
			  END

	    END
