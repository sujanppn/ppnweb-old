
/*THIS PROCEDURE IS USED TO GET THE ACTIVITY MEDIA
Created by:      Manoj Kumar Shrestha
Created Date:   05-OCT-2015

Test:
	EXEC [dbo].[sp.ActivityBuilderMedia.Get]
	@PBActivityId = 28
	,@RequestingUserId = 3
*/
/*
Updated By:
Change Log Date: 
Desc: 

*/

ALTER PROCEDURE [dbo].[sp.ActivityBuilderMedia.Get]
(
	@PBActivityId			INT
	,@RequestingUserId	INT
	--,@LookupJSON VARCHAR(MAX) OUTPUT
)
AS

BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @VideoPath VARCHAR(MAX), @ImagePath VARCHAR(MAX), @InstructionFilePath VARCHAR(MAX)
	
	--SET @LookupJSON = '';

	SELECT @VideoPath = '[' + ISNULL((SELECT STUFF((SELECT ', ' 
						+'{"ActivityFileId":' + CAST(PAF.PBActivityFileId AS VARCHAR(10)) + ','
						+'"FileName":' + '"' + PAF.FileName  + '" ,'
						+'"FileType":' + '"' + PAF.FileType  + '" ,'
						+'"FileExtension":' + '"' + PAF.FileExtension  + '" ,'
						+'"MimeType":' + '"' + PAF.MimeType  + '" ,'
						+'"FileTitle":' + '"' + ISNULL(PAF.FileTitle,'')  + '" ,'
						+'"FileUrl":' + '"' + ISNULL(PAF.FileUrl,'')  + '" ,'
						+'"IsUrl":' + CASE WHEN ISNULL(PAF.IsUrl, 0) = 1 THEN 'true' ELSE 'false' END  + ' ,'
						+'"FileSizeInBytes":' + CAST(ISNULL(PAF.FileSizeInBytes, 0) AS VARCHAR(10)) + '}'
				FROM [dbo].[PBActivityFiles] PAF WITH (NOLOCK) 
				INNER JOIN [dbo].[PBActivity] PA WITH (NOLOCK)
					ON PAF.PBActivityId = PA.PBActivityId
				WHERE PAF.PBActivityId = @PBActivityId
				AND PAF.FileType = 'V'
				AND PA.CreatedBy = @RequestingUserId
				AND PA.DeletedDate IS NULL
				AND PAF.DeletedDate IS NULL FOR XML PATH (''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),1,2,'')),'')
			+ ']' ;
			
	SELECT @ImagePath = '[' + ISNULL((SELECT STUFF((SELECT ', ' 
						+'{"ActivityFileId":' + CAST(PAF.PBActivityFileId AS VARCHAR(10)) + ','
						+'"FileName":' + '"' + PAF.FileName  + '" ,'
						+'"FileType":' + '"' + PAF.FileType  + '" ,'
						+'"FileExtension":' + '"' + PAF.FileExtension  + '" ,'
						+'"MimeType":' + '"' + PAF.MimeType  + '" ,'
						+'"FileTitle":' + '"' + ISNULL(PAF.FileTitle,'')  + '" ,'
						+'"FileUrl":' + '"' + ISNULL(PAF.FileUrl,'')  + '" ,'
						+'"IsUrl":' + CASE WHEN ISNULL(PAF.IsUrl, 0) = 1 THEN 'true' ELSE 'false' END  + ' ,'
						+'"FileSizeInBytes":' + CAST(ISNULL(PAF.FileSizeInBytes, 0) AS VARCHAR(10)) + '}'
				FROM [dbo].[PBActivityFiles] PAF WITH (NOLOCK)
				INNER JOIN [dbo].[PBActivity] PA WITH (NOLOCK)
					ON PAF.PBActivityId = PA.PBActivityId
				WHERE PAF.PBActivityId = @PBActivityId
				AND PAF.FileType = 'I'
				AND PA.CreatedBy = @RequestingUserId
				AND PA.DeletedDate IS NULL
				AND PAF.DeletedDate IS NULL FOR XML PATH (''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),1,2,'')),'')
			+ ']' ;
			
	SELECT @InstructionFilePath = '[' + ISNULL((SELECT STUFF((SELECT ', ' 
						+'{"ActivityFileId":' + CAST(PAF.PBActivityFileId AS VARCHAR(10)) + ','
						+'"FileName":' + '"' + PAF.FileName  + '" ,'
						+'"FileType":' + '"' + PAF.FileType  + '" ,'
						+'"FileExtension":' + '"' + PAF.FileExtension  + '" ,'
						+'"MimeType":' + '"' + PAF.MimeType  + '" ,'
						+'"FileTitle":' + '"' + ISNULL(PAF.FileTitle,'')  + '" ,'
						+'"FileUrl":' + '"' + ISNULL(PAF.FileUrl,'')  + '" ,'
						+'"IsUrl":' + CASE WHEN ISNULL(PAF.IsUrl, 0) = 1 THEN 'true' ELSE 'false' END  + ' ,'
						+'"FileSizeInBytes":' + CAST(ISNULL(PAF.FileSizeInBytes, 0) AS VARCHAR(10)) + '}'
				FROM [dbo].[PBActivityFiles] PAF WITH (NOLOCK) 
				INNER JOIN [dbo].[PBActivity] PA WITH (NOLOCK)
					ON PAF.PBActivityId = PA.PBActivityId
				WHERE PAF.PBActivityId = @PBActivityId
				AND PAF.FileType = 'D'
				AND PA.CreatedBy = @RequestingUserId
				AND PA.DeletedDate IS NULL
				AND PAF.DeletedDate IS NULL FOR XML PATH (''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),1,2,'')),'')
			+ ']' ;
			
	SELECT @VideoPath  AS VideoPath , @ImagePath AS ImagePath , @InstructionFilePath AS InstructionFilePath

END;
