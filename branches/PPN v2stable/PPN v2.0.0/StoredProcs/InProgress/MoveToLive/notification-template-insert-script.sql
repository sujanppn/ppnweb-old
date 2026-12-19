
INSERT INTO [NotificationTemplate]
([Code],
 [TriggerCondition],
 [Title],
 [Text],
 [SendIN],
 [Sender],
 [CreatedDate],
 [TextMobile],
 [Module])
VALUES
('ORGLIC005',
 'OrgLicenseCancel',
 'License Cancelled',
 'Your PPN license will be inactivated on %DATE%',
 'web',
 'System',
 GETUTCDATE(),
 'Your PPN license will be inactivated on %DATE%',
 'OrgLicense'
)

insert into MessageTemplate (Name, [Subject], IsActive, EmailAccountId)
values('OrgLicenseCancel', 'License Cancelled', 1, 2)

insert into NotificationTemplate(Code, TriggerCondition, Title, [Text], SendIn, Sender, CreatedDate, TextMobile, Module)
values('ORGLIC006', 'License BillToDate exceeds', 'License downgrade', 'Your license for organization (%ORGNAME%) will be downgraded from %DATE%.',
'web', 'System', GETUTCDATE(), 'Your license for organization (%ORGNAME%) will be downgraded from %DATE%.', 'OrgLicense')

insert into MessageTemplate(Name, [Subject], IsActive, EmailAccountId)
values('OrgLicenseToBeDowngrade', 'License downgrade', 1, 1)

insert into MessageTemplate(Name, [Subject], IsActive, EmailAccountId)
values ('OrgLicenseDowngraded', 'License downgraded to basic', 1, 1)


insert into NotificationTemplate (Code, TriggerCondition, [Title], [Text], SendIn, Sender, CreatedDate, TextMobile, Module)
values('ORGLIC007', 'License Downgraded to Basic Plan', 'License Downgraded',
'Your license for organization (%ORGNAME%) is downgraded to basic plan.', 'web', 'System', GETUTCDATE(), 'Your license for organization (%ORGNAME%) is downgraded to basic plan.',
'OrgLicense')