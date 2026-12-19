update NotificationTemplate 
SET [Text] = 'Your PPN license for %ORGNAME% will be inactivated on %DATE%',
TextMobile = 'Your PPN license for %ORGNAME% will be inactivated on %DATE%'
WHERE Code = 'ORGLIC005'

update NotificationTemplate 
SET [Text] = 'Your PPN license for %ORGNAME% has been downgraded to basic plan from %DATE%',
TextMobile = 'Your PPN license for %ORGNAME% has been downgraded to basic plan from %DATE%'
WHERE Code = 'ORGLIC008'

CREATE NONCLUSTERED INDEX Idx_OrgPlayer_OrganizationId_DeletedDate
ON [dbo].[OrgPlayer] ([OrganizationId],[DeletedDate])
INCLUDE ([PlayerId],[UserId])

CREATE NONCLUSTERED INDEX Idx_UserInfo_DeletedDate_UserId_FirstName_LastName
ON [dbo].[UserInfo] ([DeletedDate])
INCLUDE ([UserId],[FirstName],[LastName])

CREATE NONCLUSTERED INDEX Idx_OrgUserStatus_DeletedDate
ON [dbo].[OrgUserStatus] ([DeletedDate])
INCLUDE ([OrganizationId],[UserId],[UserStatusId],[EffectiveDate])