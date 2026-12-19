/*
Created by:      Sunil
Created Date:    4/3/2015
Desc:            Update Data to [dbo].[UserUnavailableNote] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[sp.UserUnavailableNote.Update]
@ActionType  = 'UPDATE'
,@UserId = 0
,@AvailableId = ''
,@FromDate = ''
,@ToDate = ''
,@Remarks = ''
,@OrganizationId  = 0
,@AvailableDate  = '2017-03-22'
,@RequestingUserId 	 = 0
,@CreatedBy = 0
,@CreatedDate = '4/5/2017'
,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
,@MsgType =	@MsgType OUTPUT
,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText, @ReturnPrimaryID 

*/

/*
Updated By: Vivek Shrestha
Change Log Date: 5/6/2015
Desc: Single unavailable note set from profile page. Update same if present or future unavailability
*/

ALTER PROCEDURE [dbo].[sp.UserUnavailableNote.Update]
(
	@ActionType VARCHAR(10)= NULL
	,@UserUnavailableId INT = 0
	,@UserId INT = 0
	,@AvailableId SMALLINT = ''
	,@FromDate DATETIME = ''
	,@ToDate DATETIME = ''
	,@TimeZoneIdentifier VARCHAR(200) = 'Central Standard Time'
	,@Remarks VARCHAR(200) = ''
	,@OrganizationId INT = NULL
	,@SportsId		INT = NULL
	,@AvailableDate DATETIME = ''
	,@InjuryStatusId	INT = null
	,@InjuryTypeId		INT = null
	,@CreatedBy INT = NULL
	,@CreatedDate DATETIME = NULL
	,@RequestingUserId 	INT = 0
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	SET @ReturnPrimaryID = ''
	DECLARE @CurDateTime DATETIME = GETUTCDATE();
	
	SET @RequestingUserId = @UserId
	
	IF @InjuryStatusId <= 0
		SET @InjuryStatusId = NULL
	IF @InjuryTypeId <= 0
		SET @InjuryTypeId = NULL
	IF @AvailableId <= 0
		SET @AvailableId = NULL
		
	IF (ISNULL(@TimeZoneIdentifier,'') = '')
	BEGIN
		SELECT @TimeZoneIdentifier = 'Central Standard Time';
	END
	ELSE -- To change offset time into TimezoneIdentifier
		SET @TimeZoneIdentifier = [TSqlToolbox].[DateTimeUtil].[Fn.CheckTimeZone](@TimeZoneIdentifier);
		
	IF ISNULL(@OrganizationId,0) <> 0
	BEGIN
		SELECT @SportsId = DefaultSportsId FROM OrganizationInfo WITH (NOLOCK) WHERE OrganizationId = @OrganizationId;
	END;
		
	-- CHANGE PLAYER STATE TO AVAILABLE 
	IF ISNULL(@AvailableDate,'') <> ''
	BEGIN
	
		IF ISNULL(@UserUnavailableId,0) <> 0
		BEGIN
			SELECT @UserId = UserId FROM UserUnavailableNote WHERE UserUnavailableId = @UserUnavailableId;
			SET @RequestingUserId = @UserId
		END;
	
		-- CAN EDIT ONLY BY Organization Admin and himself/herself only
		IF @RequestingUserId = @UserId OR
			EXISTS (SELECT 1 FROM [dbo].[OrganizationUserRoles] WITH (NOLOCK)
					WHERE OrganizationId = @OrganizationId
					AND UserId = @RequestingUserId
					AND UserRoleId IN (SELECT UserRoleId FROM [dbo].[UserRole] WITH (NOLOCK)
										WHERE CategoryType = 'ORGANIZATION'
										AND ShortName IN ('OA','RC')
										AND DeletedDate IS NULL)
					AND DeletedDate IS NULL)
		BEGIN
			
			-- get the last unavailableId of user
			SET @UserUnavailableId =(SELECT TOP 1 UserUnavailableId
									FROM 
										[dbo].[UserUnavailableNote] WITH (NOLOCK)
									WHERE
										UserId = @UserId
										/*AND @CurDateTime BETWEEN 
						[TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (ISNULL(BaseTimeZoneIdentifier,'Central Standard Time'),FromDate) AND [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (ISNULL(BaseTimeZoneIdentifier,'Central Standard Time'),DATEADD(DAY,1,ToDate))*/
										AND (ISNULL(SportsId,0) = (CASE WHEN ISNULL(SportsId,0) = 0 THEN ISNULL(SportsId,0) ELSE @SportsId END)
										OR ISNULL(OrganizationId,0) = (CASE WHEN ISNULL(OrganizationId,0) = 0 THEN ISNULL(OrganizationId,0) ELSE @OrganizationId END))
									ORDER BY ToDate Desc);
			
			print @UserUnavailableId
			
			IF @UserUnavailableId IS NULL
			BEGIN			
				SET @MsgType='ERROR'
				SET @MsgText='User is already available'
				RETURN;
			END;
			
			-- ON SAME DAY WHEN USER IS UNAVAILABLE TRY TO MAKE AVAILABLE
			IF EXISTS (SELECT 1 FROM [dbo].[UserUnavailableNote] WITH (NOLOCK)
						WHERE UserUnavailableId  = @UserUnavailableId
						AND CAST(FromDate AS DATE) >= CAST(@AvailableDate AS DATE))
			BEGIN
				DELETE FROM [dbo].[UserUnavailableNote]
				WHERE 
				UserUnavailableId  = @UserUnavailableId; 
			END;
			ELSE
			BEGIN	
				print 'manoj'
				--set unavailable state to Available State
				UPDATE [dbo].[UserUnavailableNote]
				SET ToDate = DATEADD(DAY,-1,@AvailableDate)
				WHERE 
					UserUnavailableId  = @UserUnavailableId; 
			END;
				
			SET @ReturnPrimaryID = @UserUnavailableId;
			SET @MsgType= 'OK'
			SET @MsgText= 'Available'	
		END;
		ELSE
		BEGIN
			SET @MsgType= 'ERROR'
			SET @MsgText= 'Not allowed to change Available state'	
		END;
	END;
	
	ELSE
	BEGIN
		IF (
			(@ActionType <> 'ADD')
			AND NOT EXISTS (SELECT 1 FROM [dbo].[UserUnavailableNote] WHERE [UserUnavailableId] = @UserUnavailableId)
		)
		BEGIN
			SET @ReturnPrimaryID = ''
			SET @MsgType='ERROR'
			SET @MsgText='Record does not exist.'
			RETURN;
		END

		IF (@ActionType <> 'DELETE')
		BEGIN
		--Update Avaliable State in User Profile if current unavailability
		--IF ( @FromDate >= @CreatedDate AND @ToDate >= @CreatedDate)
		--	UPDATE UserProfile SET AvailableId =@AvailableId, UnAvailableNote=@Remarks Where UserId=@UserId
		--IF(@FromDate IS NULL OR @ToDate IS NULL) {ON PROGRESS}  FOR Event Calendar 
			---Set @ToDate = (SELECT DATEADD(mi, 24 * 60 - 1 , @ToDate))
			SET @ToDate = DATEADD(DAY,-1,@ToDate);
			
			
			Set @UserUnavailableId = (Select TOP 1 UserUnavailableId from [UserUnavailableNote] Where 			
										UserId = @UserId
										AND ToDate >= CONVERT(DATE,@CreatedDate)
										AND (ISNULL(SportsId,0) = (CASE WHEN ISNULL(SportsId,0) = 0 THEN ISNULL(SportsId,0) ELSE @SportsId END)
										OR ISNULL(OrganizationId,0) = (CASE WHEN ISNULL(OrganizationId,0) = 0 THEN ISNULL(OrganizationId,0) ELSE @OrganizationId END))
										ORDER BY FromDate Desc)
			--IF (@ActionType = 'ADD')
			
			-- for injured used, injured status and injuredType should be passed
			IF EXISTS (SELECT  1 FROM AvailableState WITH (NOLOCK)
						WHERE AvailableId = @AvailableId
						AND LookUpName = 'injured')
			BEGIN
				IF ISNULL(@InjuryStatusId,0) <= 0 OR ISNULL(@InjuryTypeId,0) <= 0
				BEGIN
					SET @ReturnPrimaryID = ''
					SET @MsgType='ERROR'
					SET @MsgText='InjuryStatus or InjuryType value is not found. '
					RETURN;
				END;			
			END;
			
			IF (@UserUnavailableId IS NULL)
			BEGIN
				INSERT INTO [dbo].[UserUnavailableNote]
				(
					 [UserId]
					,[AvailableId]
					,[FromDate]
					,[ToDate]
					,BaseTimeZoneIdentifier
					,[Remarks]
					,InjuryStatusId
					,InjuryTypeId
					,SportsId
					,OrganizationId
					,[CreatedBy]
					,[CreatedDate]
				)
				VALUES
				(
					 @UserId
					,@AvailableId
					,@FromDate
					,@ToDate
					,@TimeZoneIdentifier
					,@Remarks
					,@InjuryStatusId
					,@InjuryTypeId
					,@SportsId
					,@OrganizationId
					,@CreatedBy
					,@CreatedDate
				)

				SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@@IDENTITY)
				SET @MsgType='OK'
				SET @MsgText='Data added successfully.'
			END
			ELSE --IF (@ActionType = 'UPDATE')
			BEGIN
				UPDATE [dbo].[UserUnavailableNote]
				SET
					 [UserId] = CASE WHEN ISNULL(@UserId,0) = 0 THEN [UserId] ELSE @UserId END
					,[AvailableId] = CASE WHEN ISNULL(@AvailableId,'') = '' THEN [AvailableId] ELSE @AvailableId END
					,[FromDate] = CASE WHEN ISNULL(@FromDate,'') = '' THEN [FromDate] ELSE @FromDate END
					,[ToDate] = CASE WHEN ISNULL(@ToDate,'') = '' THEN [ToDate] ELSE @ToDate END
					,BaseTimeZoneIdentifier = @TimeZoneIdentifier
					,[Remarks] = CASE WHEN ISNULL(@Remarks,'') = '' THEN [Remarks] ELSE @Remarks END
					,InjuryStatusId = @InjuryStatusId
					,InjuryTypeId = @InjuryTypeId
					,SportsId = @SportsId
					,OrganizationId = @OrganizationId
					,[CreatedBy] = CASE WHEN ISNULL(@CreatedBy,0) = 0 THEN [CreatedBy] ELSE @CreatedBy END
					,[CreatedDate] = CASE WHEN ISNULL(@CreatedDate,'') = '' THEN [CreatedDate] ELSE @CreatedDate END
				WHERE UserUnavailableId = @UserUnavailableId


				SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@UserUnavailableId)
				SET @MsgType='OK'
				SET @MsgText='Data edited successfully.'
			END
		END
		ELSE
		BEGIN
			Delete [dbo].[UserUnavailableNote] 
			WHERE UserUnavailableId = @UserUnavailableId
			SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@UserUnavailableId)
			SET @MsgType='OK'
			SET @MsgText='Data deleted successfully.'
		END
	END;
END



