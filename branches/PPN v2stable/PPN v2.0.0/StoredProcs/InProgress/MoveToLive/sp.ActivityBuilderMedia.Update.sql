


/* This procedure is used to add/DELETE PBActivityMedia files
Created by:      Manoj Kumar Shrestha
Created Date:    05-OCT-2015
Desc:            Update Data to [dbo].[PBActivityMedia.Update] 
Test: 
EXEC [dbo].[sp.ActivityBuilderMedia.Update]
@ActionType = 'INSERT'
,@ActivityFiles = '<ActivityFiles>
						<ActivityFile>
							<ActivityId> </ActivityId>
							<ActivityFileId></ActivityFileId>
							<FileName> </FileName>
							<FileType> </FileType>
							<FileExtension> </FileExtension>
							<MimeType></MimeType>
							<FilePath> </FilePath>
							<FileSizeInBytes> </FileSizeInBytes>
							<FileTitle></FileTitle>
							<FileUrl> </FileUrl>
							<IsUrl> </IsUrl>
						</ActivityFile>
					</ActivityFiles>
,RequestingUserId = null

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.ActivityBuilderMedia.Update]
(
	@ActionType VARCHAR(10)
	,@ActivityFiles XML
	,@RequestingUserId INT = NULL
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
)
AS

BEGIN
	
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurrentDate DATETIME = GETUTCDATE(), @IsSystemUser BIT;
	
	/*IF NOT EXISTS (SELECT 1
					FROM
						[dbo].[SystemUser] WITH (NOLOCK)
					WHERE
						UserId = @RequestingUserId
						AND @CurrentDate BETWEEN EffectiveDate AND ISNULL(EffectiveToDate, @CurrentDate))
	BEGIN
		SET @MsgType='ERROR'
		SET @MsgText='Only System admin can add/edit the Activity'
		RETURN;
	END*/
	
	-- CONVERTING XML DATA INTO TABULAR FORM
	SELECT
		ROW_NUMBER() OVER(ORDER BY T.C.value('ActivityId[1]','int')) AS ID
		,T.C.value('ActivityId[1]','INT') AS ActivityId
		,T.C.value('ActivityFileId[1]','INT') AS ActivityFileId
		,T.C.value('FileName[1]','VARCHAR(200)') AS FileName
		,T.C.value('FileType[1]','CHAR(1)') AS FileType
		,T.C.value('FileExtension[1]','VARCHAR(10)') AS FileExtension
		,T.C.value('MimeType[1]','VARCHAR(100)') AS MimeType
		,T.C.value('FilePath[1]','VARCHAR(200)') AS FilePath
		,T.C.value('FileSizeInBytes[1]','INT') AS FileSizeInBytes
		,T.C.value('FileTitle[1]','VARCHAR(3000)') AS FileTitle
		,T.C.value('FileUrl[1]','VARCHAR(MAX)') AS FileUrl
		,T.C.value('IsUrl[1]','BIT') AS IsUrl
	INTO
		#Tmp_ActivityFiles
	FROM
		@ActivityFiles.nodes('/ActivityFiles/ActivityFile') T(C)
		
		
	IF @ActionType = 'INSERT'
	-- ACTION Mode in 'INSERT'
	BEGIN
		-- INSERTING DATA
		BEGIN TRY
			INSERT INTO [dbo].[PBActivityFiles]
			(
				PBActivityId
				,FileName
				,FileType
				,FileExtension
				,MimeType
				,FilePath
				,FileSizeInBytes
				,FileTitle
				,FileUrl
				,IsUrl
				,CreatedDate
			)
			SELECT ActivityId, FileName, FileType, FileExtension, MimeType, FilePath, FileSizeInBytes
			,FileTitle, FileUrl, IsUrl, @CurrentDate
			FROM #Tmp_ActivityFiles;
			
			SET @MsgType='OK'
			SET @MsgText='Data added successfully.'
		END TRY
		BEGIN CATCH
			SET @MsgType='ERROR'
			SET @MsgText='Error in inserting media file';
			INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual, ErrorDate,ErrorLine, ErrorWhenUsedBy)
			Values(Error_Number(),Error_Message(),'SP.PBActivityBuilderMedia.Update','Error in inserting media file.', GetUtcDate()
				,Error_line(),@RequestingUserId);
			RETURN;
		END CATCH
	END;
	
	IF @ActionType = 'DELETE'
	-- IF ACTION MODE IN 'DELETE'
	BEGIN
		--DELETING THE MEDIA FILE
		BEGIN TRY
			UPDATE 
				AF 
			SET
				AF.DeletedDate = @CurrentDate
			FROM
				[dbo].[PBActivityFiles] AF WITH (NOLOCK)
			INNER JOIN
				#Tmp_ActivityFiles T
				ON AF.PBActivityFileId = T.ActivityFileId
				AND AF.PBActivityId = T.ActivityId
			WHERE
				AF.DeletedDate IS NULL;
				
			SET @MsgType='OK'
			SET @MsgText='Data deleted successfully.'
		END TRY
		BEGIN CATCH
			SET @MsgType='ERROR'
			SET @MsgText='Error in deleting media file';
			INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual, ErrorDate,ErrorLine, ErrorWhenUsedBy)
			Values(Error_Number(),Error_Message(),'SP.PBActivityBuilderMedia.Update','Error in deleting media file.', GetUtcDate()
				,Error_line(),@RequestingUserId);
			RETURN;
		END CATCH
	
	END;


END;

