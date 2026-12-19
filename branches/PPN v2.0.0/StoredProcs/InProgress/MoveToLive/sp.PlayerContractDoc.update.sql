/*THIS PROCEDURE IS USED TO UPLOAD CONTRACT DOCUMENT
@Created By: Manoj Kumar Shrestha
Created Date: 18-Feb-2016

Test: 

		DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(200)

	EXEC [dbo].[sp.PlayerContractDoc.update] 
		 @OrgPlayerContractStatusId = 3
		,@ContractFile = ''
		,@Note = ''
		,@RequestingUserId = 3
		,@MsgType = @MsgType OUTPUT
		,@MsgText = @MsgText OUTPUT

	SELECT @MsgType, @MsgText
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

CREATE PROCEDURE [dbo].[sp.PlayerContractDoc.update]
(
	@OrgPlayerContractStatusId 	INT 
	,@ContractFile				VARCHAR(1000)
	,@Note					VARCHAR(1000)
	,@RequestingUserId		INT
	,@MsgType				VARCHAR(10) =	NULL OUTPUT
	,@MsgText				VARCHAR(200) =	NULL OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurrentDate DATETIME = GETUTCDATE(), @EditionCategory VARCHAR(10);
	
	-- find out requesting user is player or coach
	SELECT @EditionCategory = EC.ShortName
	FROM 
		UserInfo UI WITH (NOLOCK)
	INNER JOIN
		EditionCategory EC WITH (NOLOCK)
		ON UI.EditionCategoryId = EC.EditionCategoryId
	WHERE
		UI.UserId = @RequestingUserId
		AND EC.DeletedDate IS NULL;
		
	-- Requesting User is player but doc last update is done by coach
	IF @EditionCategory = 'PL' 
			AND EXISTS (SELECT 1 FROM [dbo].[OrgPlayerContractStatus] WITH (NOLOCK)
							WHERE OrgPlayerContractStatusId = @OrgPlayerContractStatusId
							AND UserId = @RequestinguserId
							AND DeletedDate IS NULL)
			AND EXISTS (SELECT 1 FROM VWPlayerLatestContractDoc VPLCD
						INNER JOIN
							[dbo].[UserInfo] UI_A WITH (NOLOCK)
							ON VPLCD.CreatedBy = UI_A.UserId
						INNER JOIN
							[dbo].[EditionCategory] EC WITH (NOLOCK)
							ON UI_A.EditioncategoryId = EC.EditionCategoryId
						WHERE
							VPLCD.OrgPlayerContractStatusId = @OrgPlayerContractStatusId
							AND EC.ShortName = 'CO'
							AND UI_A.DeletedDate IS NULL
							AND EC.DeletedBy IS NULL)
	BEGIN
		INSERT INTO OrgPlayerContractDoc
		(OrgPlayerContractStatusId, ContractFile, Notes, CreatedBY, CreatedOnUtc)
		VALUES
		(@OrgPlayerContractStatusId, @ContractFile, @Note, @RequestingUserId, @CurrentDate);
		
		SET @MsgType = 'OK'
		SET @MsgText = 'Document uploaded sucessfully'	
	END;
	-- Requesting user is coach of player
	ELSE IF @EditionCategory = 'CO' 
			AND EXISTS (SELECT 1 FROM [dbo].[OrgPlayerContractStatus] OPC WITH (NOLOCK)
						INNER JOIN	[dbo].[OrganizationCoach] OC WITH (NOLOCK)
							ON OPC.OrganizationId = OC.OrganizationId
						WHERE
							OPC.OrgPlayerContractStatusId = @OrgPlayerContractStatusId
							AND OC.UserId = @RequestingUserId
							AND OPC.DeletedDate IS NULL
							AND OC.DeletedDate IS NULL)
	BEGIN
		INSERT INTO OrgPlayerContractDoc
		(OrgPlayerContractStatusId, ContractFile, Notes, CreatedBY, CreatedOnUtc)
		VALUES
		(@OrgPlayerContractStatusId, @ContractFile, @Note, @RequestingUserId, @CurrentDate);
		
		SET @MsgType = 'OK'
		SET @MsgText = 'Document uploaded sucessfully'	
	END;
	
	ELSE -- Document upload not allowed
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'You can''t upload the document'	
	END;
	
	

END;