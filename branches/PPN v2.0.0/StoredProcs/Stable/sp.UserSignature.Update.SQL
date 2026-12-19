/*THIS Procedure is used to update the User Signature
Created by:      Manoj Kumar Shrestha
Created Date:    12-Jan-2016
Desc:            Update Data to [dbo].[UserSignature] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[sp.UserSignature.Update]
@OrganizationId = 0
,@UserId = 0
,@Signature = ''
,@UseSignature  = 0
,@RequestingUserId = 0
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

ALTER PROCEDURE [dbo].[sp.UserSignature.Update]
(
	@OrganizationId INT = 0
	,@UserId INT = 0
	,@Signature NVARCHAR(2000) = ''
	,@UseSignature BIT = 0
	,@RequestingUserId INT = 0
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurrentDate DATETIME = GETUTCDATE();
	DECLARE @UserSignatureId INT;
	
	IF @RequestingUserId <> @UserId 
	BEGIN
		SET @ReturnPrimaryID = ''
		SET @MsgType='ERROR'
		SET @MsgText='You are not authorized person'
	END;
	
	-- IF ALREADY EXISTS THEN UPDATE
	IF EXISTS (SELECT 1 FROM [dbo].[UserSignature]
				WHERE UserId = @UserId
				AND ISNULL(OrganizationId,0) = ISNULL(@OrganizationId,0)
				AND DeletedDate IS NULL)
	BEGIN
		UPDATE [dbo].[UserSignature]
		SET
			[Signature] = CASE WHEN ISNULL(@Signature,'') = '' THEN [Signature] ELSE @Signature END
			,UseSignature =  CASE WHEN @UseSignature IS NULL THEN UseSignature ELSE @UseSignature END
			,[UpdatedDate] = @CurrentDate
		WHERE UserId = @UserId
		AND ISNULL(OrganizationId,0) = ISNULL(@OrganizationId,0)
		AND DeletedDate IS NULL;
		
		SELECT @UserSignatureId = UserSignatureId
		FROM [dbo].[UserSignature]
		WHERE UserId = @UserId
		AND ISNULL(OrganizationId,0) = ISNULL(@OrganizationId,0)
		AND DeletedDate IS NULL;
		
		SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@UserSignatureId)
		SET @MsgType='OK'
		SET @MsgText='Data edited successfully.'
	END;
	ELSE
	-- IF NO DATA FOUND THEN INSERT NEW
	BEGIN
		INSERT INTO [dbo].[UserSignature]
		(
			[OrganizationId]
			,[UserId]
			,[Signature]
			,[UseSignature]
			,[CreatedDate]
		)
		VALUES
		(
			(CASE WHEN @OrganizationId = 0 THEN NULL ELSE @OrganizationId END)
			,@UserId
			,@Signature
			,@UseSignature
			,@CurrentDate
		);
		
		SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@@IDENTITY)
		SET @MsgType='OK'
		SET @MsgText='Data added successfully.'
	END;
	
END
