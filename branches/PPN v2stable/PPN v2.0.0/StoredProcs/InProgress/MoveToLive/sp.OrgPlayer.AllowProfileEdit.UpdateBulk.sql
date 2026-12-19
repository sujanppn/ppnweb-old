/* To update 'AllowEditPlayerProfile' by Player.
Created by:      Manoj Kumar Shrestha
Created Date:    21-Nov-2016
Desc:            Update Data to [dbo].[OrgPlayer] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)

	EXEC [dbo].[sp.OrgPlayer.AllowProfileEdit.UpdateBulk]
	@AllowPlayerProfileEditXML = <ArrayOfOrganization>
									<Organizations>
										<OrganizationId>2</Organization>
										<AllowEdit>1</AllowEdit>
									</Organizations>
								</ArrayOfOrganization>
	,@RequestingUserId = 0
	,@MsgType =	@MsgType OUTPUT
	,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText 

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.OrgPlayer.AllowProfileEdit.UpdateBulk]
(
	@AllowPlayerProfileEditXML XML = ''
	,@RequestingUserId INT = 0
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurDate DATETIME = GETUTCDATE();
	DECLARE @Tmp_Discount TABLE (Id INT);
	
	SELECT
		ROW_NUMBER() OVER(ORDER BY doc.col.value('OrganizationId[1]','int')) AS ID
		,@RequestingUserId AS UserId
		, doc.col.value('OrganizationId[1]','INT') As OrganizationId
		, doc.col.value('AllowEdit[1]','BIT') As AllowEdit
	INTO #Tmp_Organization
	FROM @AllowPlayerProfileEditXML.nodes('/ArrayOfOrganization/Organizations') doc(col);
	

	--============
	MERGE INTO [dbo].[OrgPlayer] OP 
	USING 
		#Tmp_Organization T
		ON OP.OrganizationId = T.OrganizationId
		AND OP.UserId = T.UserId
	WHEN MATCHED THEN 
		UPDATE
			SET OP.AllowEditPlayerProfile = T.AllowEdit;
		
	SET @MsgType = 'OK'
	SET @MsgText = 'OK'
END;
	