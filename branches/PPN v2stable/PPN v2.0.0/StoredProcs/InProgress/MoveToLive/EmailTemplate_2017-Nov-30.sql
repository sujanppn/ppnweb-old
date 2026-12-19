
INSERT INTO [dbo].[NotificationTemplate]
(
   [Code],
   [TriggerCondition],
   [Title],
   [Text],
   [SelfText],
   [SendIN],
   [Sender],
   [CreatedDate],
   [TextMobile],
   [Module],
   [NotificationFor],
   [DisplayText]
)
VALUES
(
	'GRP001',
	'When player joins a group from public url of that group',
	'Joined a group',
	'%FULLNAME% is added to the group "%GROUPNAME%" (%ORGNAME%)',
	'You have been added to the group "%GROUPNAME%" (%ORGNAME%)',
	'Web',
	'Organization',
	GETUTCDATE(),
	'%FULLNAME% is added to the group "%GROUPNAME%" (%ORGNAME%)',
	'OrgGroup',
	'PL,CO',
	'When player joins a group from public url.'
)
 
 
INSERT INTO [dbo].[MessageTemplate]
(
   [Name],
   [Subject],
   [IsActive],
   [EmailAccountId],
   [Code],
   [NotificationFor],
   [Module],
   [DisplayText]
)
VALUES
(
	'JoinGroupSuccess',
	'Joined a group',
	1,
	1,
	'GRP001',
	'PL,CO',
	'OrgGroup',
	'When player joins a group from public url.'
)
           
           