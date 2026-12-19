INSERT INTO NotificationTemplate 
(
	Code, 
	TriggerCondition, 
	Title, 
	[Text], 
	SendIN, 
	Sender, 
	CreatedDate, 
	TextMobile, 
	Module
)
VALUES 
(
	'SUR0002', 
	'Injury case submitted in survey', 
	'Injury case in survey', 
	'%USERFULLNAME% has been injured according to his/her survey on %SURVEYDATE% with event titled as %EVENTTITLE%.', 
	'web', 
	'System', 
	GETUTCDATE(),
	'%USERFULLNAME% has been injured according to his/her survey on %SURVEYDATE% with event titled as %EVENTTITLE%.', 
	'SURVEY'
)