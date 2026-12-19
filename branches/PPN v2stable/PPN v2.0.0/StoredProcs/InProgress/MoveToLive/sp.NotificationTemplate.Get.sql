/*
Created by:      Vivek Shrestha
Created Date:    5/12/2015
Desc:            To Get Data From [dbo].[NotificationTemplate] 
Test: 
EXEC [dbo].[sp.NotificationTemplate.Get]
@NotificationTemplateId = 0
,@Code = 'CAL0008'
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.NotificationTemplate.Get]
(
	@NotificationTemplateId INT = NULL
	,@Code VARCHAR(10) = ''
	
) AS 
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	SELECT 
			NT.NotificationTemplateId,
			NT.Title, 
			NT.TriggerCondition, 
			NT.[Text], 
			NT.SelfText, 
			NT.Sender, 
			NT.SendIN, 
			NT.ActionRequired,
			NT.TextMobile, 
		
		ISNULL(STUFF((SELECT DISTINCT ',' + NTR.Recipients
          FROM NotificationTemplateRecipients NTR
          WHERE NotificationTemplateId = NT.NotificationTemplateId
          FOR XML PATH (''))
          , 1, 1, ''),'')  AS Recipients

	FROM NotificationTemplate NT
	
	WHERE
		(ISNULL(@NotificationTemplateId,0) = 0 OR NT.NotificationTemplateId = @NotificationTemplateId)
		AND (ISNULL(@Code,'') = '' OR NT.Code = @Code)
		GROUP BY 
			NT.NotificationTemplateId, 
			NT.Title, 
			NT.TriggerCondition, 
			NT.[Text], 
			NT.SelfText, 
			NT.Sender, 
			NT.SendIN, 
			NT.ActionRequired,
			NT.[TextMobile]
END



