
/*
Created by:      RAJ SILWAL
Created Date:    9/9/2016
Desc:            Update Data to [dbo].[OrgGroup] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[sp.OrgGroup.Update]
@ActionType  = 'DELETE'
,@OrgGroupId = 94
,@OrganizationId = 2
,@Name = 'test group'
,@UserIds='71,32,4,3,1,36,25,27,16,331,93,34'
,@ShortName = 'dg'
,@CreatedBy = 3
,@CreatedDate = null
,@DeletedBy = null
,@DeletedDate = null
,@RequestingUserId=3
,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
,@MsgType =	@MsgType OUTPUT
,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText, @ReturnPrimaryID 

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.OrgGroup.Update]
(
	@ActionType VARCHAR(10)
	,@OrgGroupId INT = 0
	,@OrganizationId INT = 0
	,@Name VARCHAR(300) = ''
	,@ShortName VARCHAR(100) = ''
	,@UserIds VARCHAR(MAX)=NULL
	,@GroupGUID VARCHAR(50) = NULL
	,@URLActiveFrom DATETIME = NULL
	,@URLActiveTo DATETIME = NULL
	,@CreatedBy INT = NULL
	,@CreatedDate DATETIME = NULL
	,@DeletedBy INT =NULL
	,@DeletedDate DATETIME = NULL
	,@RequestingUserId INT = NULL
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@ReturnGUID	    VARCHAR(MAX) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN

DECLARE @TempDelUserIds VARCHAR(MAX),@TempInsertUserIds VARCHAR(MAX), @CurDate DATETIME, @Msgtype1 Varchar(10),@Msgtype2 Varchar(10),@AdminCoachId INT;
DECLARE @OrgGroupOutput table ( ID int, GroupGuid VARCHAR(MAX) );
DECLARE @tempOrgGroupId INT;

SET @CurDate=GETUTCDATE();
SELECT  CONVERT(INT, items) as UserId into #temp_UserId FROM    dbo.SplitBy(@UserIds, ',')

SET @URLActiveTo =	 DATEADD(SS,-1,CAST(DATEADD(DD,1,CAST(@URLActiveTo AS DATE) ) AS DATETIME));

SELECT @OrganizationId = O.OrganizationId 
FROM
	OrgGroup O
WHERE
	O.OrgGroupId = @OrgGroupId;

/*SELECT @AdminCoachId = OC.UserId from OrganizationCoach OC
	INNER JOIN OrganizationUserRoles OUR
	ON OC.UserId=OUR.UserId 
	AND OC.OrganizationId=OUR.OrganizationId
	where OUR.OrganizationId=@OrganizationId 
	AND (OUR.UserRoleId IN (SELECT UserRoleId FROM [dbo].[UserRole] WITH (NOLOCK)
			WHERE CategoryType = 'ORGANIZATION'
			AND ShortName IN ('OA','OE')
			AND DeletedDate IS NULL))
	And OC.UserId=@RequestingUserId
	AND OC.DeletedDate is NULL*/

-- Checked Organization admin in parent organization also
/*
IF ([dbo].[Fn.IsOrgExecutive] (@RequestingUserId,@OrganizationId)) <> 1 AND 
	([dbo].[Fn.AdminUserRole.check] (@RequestingUserId,@OrganizationId,'NAME')) <> 'Org_Admin' 
BEGIN
	SET @ReturnPrimaryID = ''
	SET @MsgType='ERROR'
	SET @MsgText='User has no authorization to create/update/delete a group.'
	RETURN;
END
*/

IF (
	(@ActionType <> 'ADD')
	AND NOT EXISTS (SELECT 1 FROM [dbo].[OrgGroup] WHERE [OrgGroupId] = @OrgGroupId)
)
BEGIN
	SET @ReturnPrimaryID = ''
	SET @MsgType='ERROR'
	SET @MsgText='Record does not exist.'
	RETURN;
END
IF (@ActionType <> 'DELETE')
	BEGIN
		IF (@ActionType = 'ADD')
			BEGIN
			  BEGIN TRANSACTION Group_Insert
			 -- SAVE TRANSACTION Group_Insert
			  INSERT INTO [dbo].[OrgGroup]
				(
					[OrganizationId]
					,[Name]
					,[ShortName]
					,GroupGUID
					,URLActiveFrom
					,URLActiveTo
					,[CreatedBy]
					,[CreatedDate]
					,[DeletedBy]
					,[DeletedDate]
				)
				Output inserted.OrgGroupId, inserted.GroupGuid into @OrgGroupOutput -- this will insert the currently inserted identity OrgGroupId value into @OrgGroupOutput Table
				VALUES
				(
					@OrganizationId
					,@Name
					,@ShortName
					,@GroupGUID
					,@URLActiveFrom
					,@URLActiveTo
					,@CreatedBy
					,@CreatedDate
					,@DeletedBy
					,@DeletedDate
				)
				
				SELECT @tempOrgGroupId = id, @ReturnGuid = GroupGuid FROM @OrgGroupOutput ;

				EXEC [dbo].[sp.OrgGroupMember.Update]
					@ActionType  = @ActionType
					,@OrgGroupMemberId = 0
					,@OrgGroupId = @tempOrgGroupId
					,@UserIds = @UserIds
					,@CreatedBy = @CreatedBy
					,@CreatedDate = @CreatedDate
					,@DeletedBy = NULL
					,@DeletedDate = NULL
					,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
					,@MsgType = @MsgType OUTPUT
					,@MsgText =	@MsgText OUTPUT

				/*IF @@TRANCOUNT = 0
					ROLLBACK TRANSACTION Group_Insert*/
				
				IF(@MsgType<>'OK')
				BEGIN
				
					ROLLBACK TRANSACTION Group_Insert
					SET @MsgType='ERROR'
					SET @MsgText='Error in adding groups and member'
					RETURN;
				END
				ELSE
				BEGIN
				--print @MsgType
					COMMIT TRANSACTION Group_Insert
					SET @ReturnPrimaryID = @tempOrgGroupId
					SET @MsgType='OK'
					SET @MsgText='Data added successfully.'
				END


		  END
		ELSE IF (@ActionType = 'UPDATE')
		BEGIN
		 BEGIN TRANSACTION Group_Update
			UPDATE [dbo].[OrgGroup]
			SET
				 [Name] = CASE WHEN ISNULL(@Name,'') = '' THEN [Name] ELSE @Name END
				,[ShortName] = CASE WHEN ISNULL(@ShortName,'') = '' THEN [ShortName] ELSE @ShortName END
			--	,GroupGUID = @GroupGUID
				,URLActiveFrom = @URLActiveFrom
				,URLActiveTo = @URLActiveTo
				--,[CreatedBy] = CASE WHEN ISNULL(@CreatedBy,0) = 0 THEN [CreatedBy] ELSE @CreatedBy END
				--,[CreatedDate] = CASE WHEN ISNULL(@CreatedDate,'') = '' THEN [CreatedDate] ELSE @CreatedDate END
				--,[DeletedBy] = CASE WHEN ISNULL(@DeletedBy,0) = 0 THEN [DeletedBy] ELSE @DeletedBy END
				--,[DeletedDate] = CASE WHEN ISNULL(@DeletedDate,'') = '' THEN [DeletedDate] ELSE @DeletedDate END
			WHERE OrgGroupId = @OrgGroupId
			

			SET @TempInsertUserIds=STUFF((SELECT ',' + CAST(UserId AS VARCHAR) FROM #temp_UserId 
								 WHERE Userid NOT IN (SELECT  UserId FROM OrgGroupMember WHERE OrgGroupId =@OrgGroupId AND DeletedDate IS NULL)
								FOR XML PATH ('')
								),1,1,'')


			IF(@TempInsertUserIds IS NOT NULL)
			BEGIN
				EXEC [dbo].[sp.OrgGroupMember.Update]
				@ActionType  = 'ADD'
				,@OrgGroupMemberId = 0
				,@OrgGroupId = @OrgGroupId
				,@UserIds = @TempInsertUserIds
				,@CreatedBy = @RequestingUserId
				,@CreatedDate = @CurDate
				,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
				,@MsgType = @MsgType OUTPUT
				,@MsgText =	@MsgText OUTPUT
				SET @MsgType1=@MsgType
			END
			ELSE
			SET @MsgType1='OK'

			--SELECT UserId from OrgGroupMember WHERE Userid NOT IN (SELECT  UserId FROM #temp_UserId)

			SET @TempDelUserids=STUFF((SELECT ',' + CAST(UserId AS VARCHAR) FROM OrgGroupMember 
								 WHERE Userid NOT IN (SELECT  UserId FROM #temp_UserId) AND OrgGroupId =@OrgGroupId AND DeletedDate IS NULL
								FOR XML PATH ('')
								),1,1,'')

			IF(@TempDelUserids IS NOT NULL)
			BEGIN
				EXEC [dbo].[sp.OrgGroupMember.Update]
				@ActionType  = 'DELETE'
				,@OrgGroupMemberId = 0
				,@OrgGroupId = @OrgGroupId
				,@UserIds = @TempDelUserids
				,@DeletedBy = @RequestingUserId
				,@DeletedDate = @CurDate
				,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
				,@MsgType = @MsgType OUTPUT
				,@MsgText =	@MsgText OUTPUT
				SET @MsgType2=@MsgType
			END

			ELSE
			SET @MsgType2='OK'

			IF @MsgType1='OK' AND @MsgType2='OK'
			BEGIN
				SET @ReturnPrimaryID = CONVERT(VARCHAR(50),@OrgGroupId)
				SET @ReturnGuid = (SELECT GroupGuid FROM OrgGroup WHERE OrgGroupId = @OrgGroupId)
				SET @MsgType='OK'
				SET @MsgText='Data edited successfully.'
				COMMIT TRANSACTION Group_Update
			END
			ELSE
			BEGIN
				ROLLBACK TRANSACTION Group_Update
				SET @MsgType='ERROR'
				SET @MsgText='Error in updating groups and member'
				RETURN;
			END
		END
		ELSE IF @ActionType = 'URLUPDATE'
		BEGIN
			UPDATE [dbo].[OrgGroup]
			SET
				 GroupGUID = @GroupGUID
				,URLActiveFrom = @URLActiveFrom
				,URLActiveTo = @URLActiveTo
				
			WHERE OrgGroupId = @OrgGroupId
			
			SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@OrgGroupId)
			SET @ReturnGuid = (SELECT GroupGuid FROM OrgGroup WHERE OrgGroupId = @OrgGroupId)
			SET @MsgType='OK'
			SET @MsgText='Url updated successfully.'
		END;
	END
ELSE
	BEGIN

		DELETE FROM [dbo].[OrgGroupMember]
		WHERE 
		OrgGroupId = @OrgGroupId

		DELETE FROM [dbo].[OrgGroup]
		WHERE 
		OrgGroupId = @OrgGroupId

		SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@OrgGroupId)
		SET @MsgType='OK'
		SET @MsgText='Data deleted successfully.'
		
	END
END
