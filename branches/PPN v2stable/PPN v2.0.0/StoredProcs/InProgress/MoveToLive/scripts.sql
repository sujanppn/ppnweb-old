Alter table PlayerLicense
Add CancelledDate datetime null


INSERT INTO [NotificationTemplate]
([Code],
 [TriggerCondition],
 [Title],
 [Text],
 [SelfText],
 [SendIn],
 [Sender],
 [CreatedDate],
 [TextMobile],
 [Module])
VALUES
('PLLIC001',
 'Player License Payment Success',
 'License Payment Successful',
 'Your payment of %AMOUNT% for License was successfully received.',
 '',
 'web',
 'System',
 GETUTCDATE(),
 'Payment successful.',
 'License-Player'
)