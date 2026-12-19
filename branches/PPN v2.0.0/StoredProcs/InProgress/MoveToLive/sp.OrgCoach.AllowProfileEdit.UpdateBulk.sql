/*
-- Author:		Amrit Nepal
-- Create date: August 19, 2019
-- Description:	
-- Description:	Player saves the list of coaches of any particular organization who are allowed to view/edit his/her profile

Test:
DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100);

	EXEC [dbo].[sp.OrgCoach.AllowProfileEdit.UpdateBulk]
	@AllowPlayerProfileEditXML = '<ArrayOfOrganizationCoaches>
									<Organizations>
										<OrganizationId>2</OrganizationId>
										<CoachUserId>3</CoachUserId>
										<PlayerUserId>1336</PlayerUserId>
										<CoachIsChecked>0</CoachIsChecked>
									</Organizations>
								</ArrayOfOrganizationCoaches>'
	,@RequestingUserId = 1336
	,@MsgType =	@MsgType OUTPUT
	,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText 
*/
ALTER PROCEDURE [dbo].[sp.OrgCoach.AllowProfileEdit.UpdateBulk]
(
	@AllowPlayerProfileEditXML XML = ''
	,@RequestingUserId INT = 0
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
)	
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	SET NOCOUNT ON;

	DECLARE @Tmp_Discount TABLE (Id INT);
	
	SELECT
		ROW_NUMBER() OVER(ORDER BY doc.col.value('OrganizationId[1]','int')) AS ID
		,@RequestingUserId AS UserId
		, doc.col.value('OrganizationId[1]','INT') As OrganizationId
		, doc.col.value('CoachUserId[1]','INT') As CoachUserId
		, doc.col.value('PlayerUserId[1]','INT') As PlayerUserId
		, doc.col.value('CoachIsChecked[1]','BIT') As CoachIsChecked
	INTO #Tmp_Organization
	FROM @AllowPlayerProfileEditXML.nodes('/ArrayOfOrganizationCoaches/Organizations') doc(col);
	

	--============
	MERGE INTO [dbo].[PermissionCheckPlayerProfileEdit] PC
	USING 
		#Tmp_Organization T
		ON PC.OrganizationId = T.OrganizationId
		AND PC.PlayerUserId = T.PlayerUserId
		AND PC.CoachUserId = T.CoachUserId
	WHEN MATCHED THEN
		UPDATE
			SET PC.CoachIsChecked = T.CoachIsChecked

	WHEN NOT MATCHED THEN
		INSERT (OrganizationId, CoachUserId, PlayerUserId, CoachIsChecked)
		VALUES (T.OrganizationId, T.CoachUserId, T.PlayerUserId, T.CoachIsChecked);
		
	SET @MsgType = 'OK'
	SET @MsgText = 'OK'
END
