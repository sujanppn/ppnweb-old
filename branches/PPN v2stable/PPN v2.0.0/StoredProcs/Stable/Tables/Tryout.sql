Alter Table Tryouts
Add IsComplete BIT

Update ProgramType Set IsEvaluationRequired = 1

Insert into NotificationTemplate (Code, TriggerCondition, Title, Text, TextMobile, SendIN, Sender, ActionRequired, CreatedDate)
Values
('CAL0017','When evaluation is set completed','Program completed','%USERNAME% has set the measurements and completed "%EVENTNAME%"','%USERNAME% has set the measurements and completed "%EVENTNAME%"','Web','Player',0,GETUTCDATE())


Insert into MessageTemplate (Name, Subject, Body, IsActive, EmailAccountId)
Values
	('EventStatusChangedNotifyMail','%EVENTNAME% status changed','<p>Hi,</p>

<p>The status for "%EVENTNAME%" has been changed to %EVENTSTATUS%</p>

<p>%ORGNAME%</p>
', 1, (Select Id from EmailAccount where DisplayName = 'PPN Sports'))