
/*Created by:    sundar 
Created Date:    06/09/2015
Desc:            To Get Data From [dbo].[sp.UserDocValidation.Get]
		THIS PROCEDURE IS USED TO CHECK WHETHER USER CAN UPLOAD DOCUENT IN PPN OR NOT
		TABLE USED : 'DocumentType'
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)
EXEC [dbo].[sp.UserDocValidation.Get]
     @UserId =374
	,@DocumentTypeId =17
	,@MsgType	 =	@MsgType OUTPUT
    ,@MsgText	 =	@MsgText OUTPUT	
    select @MsgType, @MsgText

--== FOR NOW MaxNumber of document can upload is made null ( in this sp 150 limited)
Later we have to check on it
	
*/

ALTER PROCEDURE [dbo].[sp.UserDocValidation.Get]	
	 @UserId int =0
	,@DocumentTypeId int =0
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =NULL OUTPUT--	NULL OUTPUT
AS
BEGIN	
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	SET NOCOUNT ON; 
	DECLARE @MaxNumber INT, @LicenseCost MONEY,  @DocUploadCnt INT, @TotUploadCnt INT;
	DECLARE @CurrentDate DATETIME =  GETUTCDATE();
	
	IF ISNULL(@DocumentTypeId,0) = 0
	BEGIN
		SET @MsgType= 'ERROR'
		SET @MsgText = 'Valid document type is required';
		RETURN;
	END;
	
	-- SELECTING THE MAXIMUM NUMBER OF DOCUMENT UPLOAD ALLOWED (GIVEN DOCUMENT TYPE)
	SELECT @MaxNumber = ISNULL(MaxNumber,150) 
	FROM 
		[dbo].[DocumentType] WITH (NOLOCK)
	WHERE 
		DocumentTypeId = @DocumentTypeId;
		
	-- CHECKING FOR NUMBER OF DOCUMENT UPLOADED (GIVEN DOCUMENT TYPE)
	SELECT @DocUploadCnt = COUNT(*)
	FROM 
		[dbo].[UserDoc] UD WITH (NOLOCK)
	WHERE	
		UD.UserId = @UserId
		AND UD.DocumentTypeId = @DocumentTypeId
		AND UD.DeletedDate IS NULL
	
	-- TOTAL NUMBER OF DOCUMENT UPLOADED BY USER
	SELECT @TotUploadCnt = COUNT(*)
	FROM 
		[dbo].[UserDoc] UD WITH (NOLOCK)
	WHERE	
		UD.UserId = @UserId
		AND UD.DeletedDate IS NULL
		
	
		
	
	IF @DocUploadCnt >= @MaxNumber
		BEGIN	
			SET @MsgType= 'ERROR'
			SET @MsgText = 'You have already uploaded Maximum number of this document';
			RETURN;
		END;
	/*ELSE
		BEGIN
			SET @MessageText = 'You can upload this document';
		END;*/
		
	-- FOR PAID LICENSE
	IF @LicenseCost > 0
		BEGIN
			IF @TotUploadCnt >= 500 
				BEGIN
					SET @MsgType= 'ERROR'
					SET @MsgText = 'Your Document upload quota is already full';
					RETURN;
				END;
		END;
	ELSE -- FOR FREE LICENSE
		BEGIN
			IF @TotUploadCnt >= 100 
				BEGIN
					SET @MsgType= 'ERROR'
					SET @MsgText = 'Your Document upload quota is already full';
					RETURN;
				END;
		END;
	
	SET @MsgType= 'OK'
	SET @MsgText = 'You can upload the document';
	
		
		
END;

