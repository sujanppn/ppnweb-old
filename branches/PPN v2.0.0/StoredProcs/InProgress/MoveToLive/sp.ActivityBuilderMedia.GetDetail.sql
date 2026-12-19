/*THIS PROCEDURE IS USED TO GET THE ACTIVITY MEDIA
Created by:      Manoj Kumar Shrestha
Created Date:   05-OCT-2015

Test:

	DECLARE @MsgText VARCHAR(100), @MsgType VARCHAR(10)
	EXEC [dbo].[sp.ActivityBuilderMedia.GetDetail]
	@PBActivityFileId = 115
	,@RequestingUserId = 335
	,@MsgType =	@MsgType  OUTPUT
	,@MsgText =	@MsgText OUTPUT
	
SELECT @MsgType As MsgType, @MsgText AS MsgText

*/
/*
Updated By:
Change Log Date: 
Desc: 

*/

ALTER PROCEDURE [dbo].[sp.ActivityBuilderMedia.GetDetail]
(
	@PBActivityFileId	INT
	,@RequestingUserId	INT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
)
AS

BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @SecurityType VARCHAR(2), @OwnerUserId INT, @OrganizationId INT, @PBActivityId INT;
	
	IF NOT EXISTS ( SELECT 1 FROM 
							[dbo].[PBActivityFiles] PAF WITH (NOLOCK)
						INNER JOIN
							[dbo].[PBActivity] PA WITH (NOLOCK)
							ON PAF.PBActivityId = PA.PBActivityId
						WHERE PAF.PBActivityFileId = @PBActivityFileId
							AND PAF.DeletedDate IS NULL
							AND PA.DeletedDate IS NULL)
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Media file does not exists';
		RETURN
	END;
	
	SELECT @SecurityType = PA.SecurityType, @OwnerUserId = PA.CreatedBy, @OrganizationId = PA.OrganizationId, @PBActivityId = PA.PBActivityId
	FROM 
		[dbo].[PBActivityFiles] PAF WITH (NOLOCK)
	INNER JOIN
		[dbo].[PBActivity] PA WITH (NOLOCK)
		ON PAF.PBActivityId = PA.PBActivityId
	WHERE PAF.PBActivityFileId = @PBActivityFileId
		AND PAF.DeletedDate IS NULL
		AND PA.DeletedDate IS NULL;
	print cast (@PBActivityId as varchar(10))
	IF @OwnerUserId = @RequestingUserId OR  @SecurityType =  'SY'
	BEGIN	
	print 'aaaa'
		SELECT 
			PBActivityId
			,FileName
			,FileType
			,FileExtension
			,MimeType
			,FilePath
			,ISNULL(FileSizeInBytes, 0) AS FileSizeInBytes
			,FileTitle
			,FileUrl
			,IsUrl
		FROM [dbo].[PBActivityFiles] WITH (NOLOCK) 
		WHERE PBActivityFileId = @PBActivityFileId
		AND DeletedDate IS NULL;		
	END;	
	ELSE IF @SecurityType IN ('OR', 'SY','PR')
		AND (-- Checked Organization admin in parent organization also
			 ([dbo].[Fn.IsOrgExecutive] (@RequestingUserId,@OrganizationId)) = 1 OR 
				([dbo].[Fn.AdminUserRole.check] (@RequestingUserId,@OrganizationId,'NAME')) = 'Org_Admin' 
					OR 
				EXISTS (SELECT 1 FROM 
					TRYOUTS T
					JOIN
					EventMeta EM ON T.EventMetaId = EM.EventMetaId
					JOIN
					PBTemplate PBT ON PBT.PBTemplateId = EM.ProgramTemplateId
					JOIN
					PBTemplateActivityGroup PBTAG ON PBTAG.PBTemplateId = PBT.PBTemplateId
					JOIN
					[dbo].[PBTemplateActivitySection] PTAS ON PTAS.PBTemplateActivityGroupId = PBTAG.PBTemplateActivityGroupId
					JOIN
					PBTemplateActivity PBTA ON PBTA.PBTemplateActivitySectionId = PTAS.PBTemplateActivitySectionId
					JOIN
					PBActivity PBA ON PBA.PBActivityId = PBTA.PBActivityId
					WHERE
					T.UserId = @RequestingUserId
					AND T.DeletedDate IS NULL
					AND EM.DeletedDate IS NULL
					AND PBT.DeletedDate IS NULL
					AND PBTAG.DeletedDate IS NULL
					AND PBTA.DeletedDate IS NULL
					AND PBA.DeletedDate IS NULL
					AND PBA.PBActivityId = @PBActivityId ))
	BEGIN
	print 'ccc'
		SELECT 
			PBActivityId
			,FileName
			,FileType
			,FileExtension
			,MimeType
			,FilePath
			,ISNULL(FileSizeInBytes, 0) AS FileSizeInBytes
			,FileTitle
			,FileUrl
			,IsUrl
		FROM [dbo].[PBActivityFiles] WITH (NOLOCK) 
		WHERE PBActivityFileId = @PBActivityFileId
		AND DeletedDate IS NULL;
	END
	ELSE
	BEGIN
	print 'ddd'
		SET @MsgType = 'ERROR'
		SET @MsgText = 'You are not authorized person';
	END;
	
	

	

END;
