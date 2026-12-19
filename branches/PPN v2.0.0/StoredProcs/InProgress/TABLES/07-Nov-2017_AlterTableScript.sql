


ALTER TABLE MessageTemplate 
ADD Module VARCHAR(50) NULL, Package VARCHAR(50) NULL, DisplayText VARCHAR(200) NULL, RefCode VARCHAR(20) NULL


ALTER TABLE NotificationTemplate 
ADD Package VARCHAR(50) NULL, DisplayText VARCHAR(200) NULL, RefCode VARCHAR(20) NULL



UPDATE MessageTemplate SET Code = 'RES0002', [Module] = 'Reservation', [Package] = 'rentalreservation', NotificationFor = 'CO' 
WHERE Name = 'ReservationUPDATEd'

UPDATE MessageTemplate SET Code = 'RES0003', [Module] = 'Reservation', [Package] = 'rentalreservation', NotificationFor = 'CO' 
WHERE Name = 'ReservationConfirmation26hr'

UPDATE MessageTemplate SET Code = 'RES0001', [Module] = 'Reservation', [Package] = 'rentalreservation', NotificationFor = 'CO' 
WHERE Name = 'ReservationSuccess'

UPDATE MessageTemplate SET Code = 'RES0005', [Module] = 'Reservation', [Package] = 'rentalreservation', NotificationFor = 'CO' 
WHERE Name = 'ReservationRequestReceived'

UPDATE MessageTemplate SET Code = 'RES0006', [Module] = 'Reservation', [Package] = 'rentalreservation', NotificationFor = 'CO' 
WHERE Name = 'ReservationRequestApproval'

UPDATE MessageTemplate SET Code = 'RES0007', [Module] = 'Reservation', [Package] = 'rentalreservation', NotificationFor = 'CO' 
WHERE Name = 'ReservationPaymentSuccess'

UPDATE MessageTemplate SET Code = 'RES0008', [Module] = 'Reservation', [Package] = 'rentalreservation', NotificationFor = 'CO' 
WHERE Name = 'ReservationCancel'


UPDATE MessageTemplate SET Code = 'CAL0001', NotificationFor = 'PL,CO', Module = 'Scheduler', Package = NULL 
WHERE Name = 'EvaluationInviteesMail'

UPDATE MessageTemplate SET Code = 'CAL0005', NotificationFor = 'PL,CO', Module = 'Scheduler', Package = NULL 
WHERE Name = 'EventSignupResponse'

UPDATE MessageTemplate SET Code = 'CAL0010', NotificationFor = 'PL,CO', Module = 'Scheduler', Package = NULL 
WHERE Name = 'EventChangedNotifyMail'

UPDATE MessageTemplate SET Code = 'CAL0011', NotificationFor = 'PL,CO', Module = 'Scheduler', Package = NULL 
WHERE Name = 'EventDeletedNotifyMail'

UPDATE MessageTemplate SET Code = 'ORG0004', NotificationFor = 'PL,CO', Module = 'Team', Package = NULL 
WHERE Name = 'CoachAssignedToTeamNotifyMail'

UPDATE MessageTemplate SET Code = 'ORG0008', NotificationFor = 'PL,CO', Module = 'Team', Package = NULL 
WHERE Name = 'CoachDeletedFromTeamNotifyMail'

UPDATE MessageTemplate SET Code = 'CAL0002', NotificationFor = 'PL,CO', Module = 'Scheduler', Package = NULL 
WHERE Name = 'EventStatusChangedNotifyMail'

UPDATE MessageTemplate SET Code = 'CAL0005', NotificationFor = 'PL,CO', Module = 'Scheduler', Package = NULL 
WHERE Name = 'EventPaymentResponse'

UPDATE MessageTemplate SET Code = 'CAL0005', NotificationFor = 'PL,CO', Module = 'Scheduler', Package = NULL 
WHERE Name = 'MultipleEventSignupResponse'

UPDATE MessageTemplate SET Code = 'PLLIC001', NotificationFor = 'CO', Module = 'OrgLicense', Package = NULL 
WHERE Name = 'OrgLicensePaymentSuccess'

UPDATE MessageTemplate SET Code = 'ORGMEM002', NotificationFor = 'CO', Module = 'OrgMembership', Package = 'playermembership' 
WHERE Name = 'OrgMembershipBillPaymentFailed'

UPDATE MessageTemplate SET Code = 'ORGMEM003', NotificationFor = 'CO', Module = 'OrgMembership', Package = 'playermembership' 
WHERE Name = 'OrgMemberShipCancelAdmin'

UPDATE MessageTemplate SET Code = 'ORGLIC005', NotificationFor = 'CO', Module = 'OrgLicense', Package = NULL 
WHERE Name = 'OrgLicenseCancel'

UPDATE MessageTemplate SET Code = 'ORGLIC006', NotificationFor = 'CO', Module = 'OrgLicense', Package = NULL 
WHERE Name = 'OrgLicenseToBeDowngrade'

UPDATE MessageTemplate SET Code = 'ORGLIC007', NotificationFor = 'CO', Module = 'OrgLicense', Package = NULL 
WHERE Name = 'OrgLicenseDowngraded'

UPDATE MessageTemplate SET Code = 'EVNT001', NotificationFor = 'PL,CO', Module = 'EventMeta', Package = NULL 
WHERE Name = 'EventRefundNotify'

UPDATE MessageTemplate SET Code = 'ORGLIC001', NotificationFor = 'CO', Module = 'OrgLicense', Package = NULL 
WHERE Name = 'OrgLicenseBILLReady'

UPDATE MessageTemplate SET Code = 'ORGMEM002', NotificationFor = 'CO', Module = 'OrgMembership', Package = 'playermembership'  
WHERE Name = 'OrgMembershipPaymentSuccess"'

UPDATE MessageTemplate SET Code = 'ORGLIC002', NotificationFor = 'CO', Module = 'OrgMembership', Package = NULL 
WHERE Name = 'OrgLicensePaymentConfirmation'

UPDATE MessageTemplate SET Code = 'ORGMEM004', NotificationFor = 'CO', Module = 'OrgMembership', Package = NULL 
WHERE Name = 'OrgMembershipBillReadyNotify'

UPDATE MessageTemplate SET Code = 'ORGMEM005', NotificationFor = 'CO', Module = 'OrgMembership', Package = 'playermembership' 
WHERE Name = 'OrgMembershipBillDueNotify'

UPDATE MessageTemplate SET Code = 'ORGLIC001', NotificationFor = 'CO', Module = 'OrgLicense', Package = NULL 
WHERE Name = 'OrgLicenseBillReadyNotify'

UPDATE MessageTemplate SET Code = 'ORGLIC004', NotificationFor = 'CO', Module = 'OrgLicense', Package = NULL 
WHERE Name = 'OrgLicenseBillDueNotify'

UPDATE MessageTemplate SET Code = 'ORGLIC003', NotificationFor = 'CO', Module = 'OrgLicense', Package = NULL 
WHERE Name = 'OrgLicenseBillPaymentFailed'

UPDATE MessageTemplate SET Code = 'CAL0015', NotificationFor = 'PL', Module = 'Tryout', Package = NULL 
WHERE Name = 'TryoutStatusChangedNotifyMail'



UPDATE NotificationTemplate
SET NotificationFor = 'PL,CO', Module= 'Team'
Where code = 'ORG0004'

UPDATE NotificationTemplate
SET NotificationFor = 'PL,CO', Module= 'Scheduler'
Where code = 'CAL0001'

UPDATE NotificationTemplate
SET NotificationFor = 'PL,CO', Module= 'Scheduler'
Where code = 'CAL0002'

UPDATE NotificationTemplate
SET NotificationFor = 'PL,CO', Module= 'Scheduler'
Where code = 'CAL0010'

UPDATE NotificationTemplate
SET NotificationFor = 'PL,CO', Module= 'Scheduler'
Where code = 'CAL0011'

UPDATE NotificationTemplate
SET NotificationFor = 'PL', Module= 'Tryout'
Where code = 'CAL0015'

UPDATE NotificationTemplate
SET NotificationFor = 'PL,CO', Module= 'Scheduler'
Where code = 'CAL0005'

UPDATE NotificationTemplate
SET NotificationFor = 'PL,CO', Module= 'Team'
Where code = 'ORG0008'

Update NotificationTemplate
Set NotificationFor='CO', Module='OrgMembership'
Where Code='ORGMEM002'

Update NotificationTemplate
Set NotificationFor='CO', Module='Reservation'
Where Code='RES0002'

Update NotificationTemplate
Set NotificationFor='CO', Module='Reservation'
Where Code='RES0001'

Update NotificationTemplate
Set NotificationFor='CO', Module='OrgMembership'
Where Code='ORGMEM003'

Update NotificationTemplate
Set NotificationFor='PL,CO', Module='EventMeta', Package='' 
Where Code='EVNT001'

Update NotificationTemplate
Set NotificationFor='CO', Module='OrgLicense'
Where Code='ORGLIC007'

Update NotificationTemplate
Set NotificationFor='CO', Module='OrgLicense'
Where Code='ORGLIC006'

Update NotificationTemplate
Set NotificationFor='CO', Module='OrgLicense'
Where Code='ORGLIC005'

Update NotificationTemplate
Set NotificationFor='CO', Module='OrgLicense'
Where Code='PLLIC001'

Update NotificationTemplate
Set NotificationFor='CO', Module='OrgLicense'
Where Code='ORGLIC004'

Update NotificationTemplate
Set NotificationFor='CO', Module='OrgLicense'
Where Code='ORGLIC003'

Update NotificationTemplate
Set NotificationFor='CO', Module='OrgMembership'
Where Code='ORGMEM005'

Update NotificationTemplate
Set NotificationFor='CO', Module='OrgMembership'
Where Code='ORGMEM004'

Update NotificationTemplate
Set NotificationFor='CO', Module='OrgMembership'
Where Code='ORGLIC002'

Update NotificationTemplate
Set NotificationFor='CO', Module='Reservation'
Where Code='RES0008'

Update NotificationTemplate
Set NotificationFor='CO', Module='Reservation'
Where Code='RES0007'

Update NotificationTemplate
Set NotificationFor='CO', Module='Reservation'
Where Code='RES0006'

Update NotificationTemplate
Set NotificationFor='CO', Module='Reservation'
Where Code='RES0005'

Update NotificationTemplate
Set NotificationFor='CO', Module='Reservation'
Where Code='RES0003'



-- UPDATE DisplayText for NotificationTemplate

UPDATE NotificationTemplate 
SET DisplayText = 'Signed up in PPN' 
where Code = 'RG001'; 

UPDATE NotificationTemplate 
SET DisplayText = 'Document added in player profile by Coach' 
where Code = 'UP0003'; 

UPDATE NotificationTemplate 
SET DisplayText = 'Upload required documents after 30 days of player active status' 
where Code = 'UP0004'; 

UPDATE NotificationTemplate 
SET DisplayText = 'Player availability updated' 
where Code = 'UP0006'; 

UPDATE NotificationTemplate 
SET DisplayText = 'Team fees dues' 
where Code = 'UP0008'; 

UPDATE NotificationTemplate 
SET DisplayText = 'Coach has been added in the organization' 
where Code = 'ORG0001'; 

UPDATE NotificationTemplate 
SET DisplayText = 'Coach''s coaching level has changed' 
where Code = 'ORG0002';

UPDATE NotificationTemplate 
SET DisplayText = 'Coach''s speciality has changed' 
where Code = 'ORG0003';

UPDATE NotificationTemplate 
SET DisplayText = 'Coach has been assigned to team' 
where Code = 'ORG0004';

UPDATE NotificationTemplate 
SET DisplayText = 'Fees for the season has been changed' 
where Code = 'ORG0005';

UPDATE NotificationTemplate 
SET DisplayText = 'Organization sponsor has been added' 
where Code = 'ORG0006';

UPDATE NotificationTemplate 
SET DisplayText = 'Organization sponsor has been dropped' 
where Code = 'ORG0007';

UPDATE NotificationTemplate 
SET DisplayText = 'Availability changed' 
where Code = 'CAL0008';

UPDATE NotificationTemplate 
SET DisplayText = 'Invitaion to join event' 
where Code = 'CAL0001';

UPDATE NotificationTemplate 
SET DisplayText = 'Event status has been changed' 
where Code = 'CAL0002';

UPDATE NotificationTemplate 
SET DisplayText = 'Player is available' 
where Code = 'CAL0009';

UPDATE NotificationTemplate 
SET DisplayText = 'Player/Coach is attending the event' 
where Code = 'MSG0001';

UPDATE NotificationTemplate 
SET DisplayText = 'Player/Coach isn''t attending the event' 
where Code = 'MSG0002';

UPDATE NotificationTemplate 
SET DisplayText = 'Team Roster is submitted by joined coache(s) for Admin''s approval' 
where Code = 'RST0010';

UPDATE NotificationTemplate 
SET DisplayText = 'Team Roster is approved by Admin coach' 
where Code = 'RST0011';

UPDATE NotificationTemplate 
SET DisplayText = 'Team Roster is rejected by Admin coach' 
where Code = 'RST0012';

UPDATE NotificationTemplate 
SET DisplayText = 'Email notification on event updates' 
where Code = 'CAL0010'

UPDATE NotificationTemplate 
SET DisplayText = 'Event has been removed' 
where Code = 'CAL0011'


UPDATE NotificationTemplate 
SET DisplayText = 'Tryout contract status has been changed' 
where Code = 'CAL0015'

UPDATE NotificationTemplate 
SET DisplayText = 'Team event has been scheduled by coach' 
where Code = 'CAL0012'

UPDATE NotificationTemplate 
SET DisplayText = 'Coach has been assigned in an event' 
where Code = 'CAL0013'

UPDATE NotificationTemplate 
SET DisplayText = 'Coach has been removed from assigned coach in an event' 
where Code = 'CAL0014'

UPDATE NotificationTemplate 
SET DisplayText = 'Invitee has signed up for event and is waitlisted' 
where Code = 'CAL0006'

UPDATE NotificationTemplate 
SET DisplayText = 'Invitee has signed up for the event' 
where Code = 'CAL0005'

UPDATE NotificationTemplate 
SET DisplayText = 'Coach has been removed from team' 
where Code = 'ORG0008'

UPDATE NotificationTemplate 
SET DisplayText = 'Evaluation is set as completed' 
where Code = 'CAL0017'

UPDATE NotificationTemplate 
SET DisplayText = 'Coach has been assigned to team' 
where Code = 'ORG0009'

UPDATE NotificationTemplate 
SET DisplayText = 'Invitee has cancelled sign up for the event' 
where Code = 'CAL0016'

UPDATE NotificationTemplate 
SET DisplayText = 'Team has been removed' 
where Code = 'RST0001'

UPDATE NotificationTemplate 
SET DisplayText = 'Player changes availability' 
where Code = 'UP0009'


--ORGMEM001, CAL0018, RES0003 Not entered -- done

Update NotificationTemplate
Set DisplayText='Reminder for an event'
Where Code='CAL0018'

Update NotificationTemplate
Set DisplayText='Reminder for a reservation', Title = 'Reservation Reminder'
Where Code='RES0003'

Update NotificationTemplate
Set DisplayText='Player has been injured in the Survey'
Where Code='SUR0002'

Update NotificationTemplate
Set DisplayText='Organization License has been cancelled'
Where Code='ORGLIC008'

Update NotificationTemplate
Set DisplayText='Event fee has been refunded'
Where Code='EVNT001'

Update NotificationTemplate
Set DisplayText='Player Availability Status has been changed'
Where Code='UP0012'

Update NotificationTemplate
Set DisplayText='Organization License downgraded to Basic Plan'
Where Code='ORGLIC007'

Update NotificationTemplate
Set DisplayText='Organization License will be downgraded to Basic Plan'
Where Code='ORGLIC006'


Update NotificationTemplate
Set DisplayText='Organization License will be inactivated'
Where Code='ORGLIC005'

Update NotificationTemplate
Set DisplayText='License Payment Successful'
Where Code='PLLIC001'

Update NotificationTemplate
Set DisplayText='Organization License Invoice Due'
Where Code='ORGLIC004'

Update NotificationTemplate
Set DisplayText='Organization License Payment processing failed'
Where Code='ORGLIC003'


Update NotificationTemplate
Set DisplayText='Organization Membership Payment processing failed'
Where Code='ORGMEM006'

Update NotificationTemplate
Set DisplayText='Organization Membership Invoice Due'
Where Code='ORGMEM005'


Update NotificationTemplate
Set DisplayText='Organization Membership invoice is Ready'
Where Code='ORGMEM004'

Update NotificationTemplate
Set DisplayText='Organization License Payment Successful'
Where Code='ORGLIC002'

Update NotificationTemplate
Set DisplayText='Organization License Invoice is Ready'
Where Code='ORGLIC001'

Update NotificationTemplate
Set DisplayText='Reservation has been Cancelled'
Where Code='RES0008'


Update NotificationTemplate
Set DisplayText='Reservation Payment Successful'
Where Code='RES0007'


Update NotificationTemplate
Set DisplayText='Reservation has been accepted or rejected'
Where Code='RES0006'


Update NotificationTemplate
Set DisplayText='Reservation Request was received by Admin'
Where Code='RES0005'

Update NotificationTemplate
Set DisplayText='Reservation Payment made Before 24 hour Successful'
Where Code='RES0004'


Update NotificationTemplate
Set DisplayText='Reservation Detail was modified'
Where Code='RES0002'


Update NotificationTemplate
Set DisplayText='Successfully Reserved'
Where Code='RES0001'


Update NotificationTemplate
Set DisplayText='Organization Membership has been Cancelled'
Where Code='ORGMEM003'


Update NotificationTemplate
Set DisplayText='Organization Membership Payment Successful'
Where Code='ORGMEM002'


Update NotificationTemplate
Set DisplayText='Assigned as an Organization Membership'
Where Code='ORGMEM001'


Update NotificationTemplate
Set DisplayText='Player Shared Document with an Organization'
Where Code='UP0011'


Update NotificationTemplate
Set DisplayText='Player has been added to the Organization'
Where Code='ORG0011'


Update NotificationTemplate
Set DisplayText='Player Status changed to Terminated'
Where Code='UP0010'


Update NotificationTemplate
Set DisplayText='Survey is pending for the Event'
Where Code='SUR0001'


Update NotificationTemplate
Set DisplayText='Player has been assigned to Team'
Where Code='ORG0010'


Update NotificationTemplate
Set DisplayText='Game Roster has been submitted for approval'
Where Code='RST0015'


Update NotificationTemplate
Set DisplayText='Coach has been assigned to Game Roster'
Where Code='RST0014'


Update NotificationTemplate
Set DisplayText='Player has been added in the Game Roster For the Event'
Where Code='RST0013'

update MessageTemplate set Code = 'CAL0003', DisplayText = 'Invitee has paid for the event' where Name = 'EventPaymentResponse'
update MessageTemplate set Code = 'CAL0004', DisplayText = 'Invitee has paid for multiple events' where Name = 'MultipleEventSignupResponse'


UPDATE NotificatioNtemplate set NotificationFor = NULL where Code IN ('UP0009', 'UP0012')
update MessageTemplate set DisplayText = 'After a event refund' where  Name = 'EventRefundNotify';


UPDATE NotificationTemplate set NotificationFor = NULL WHERE 
ISNULL(Code, '') <> '' AND ISNULL(NotificationFor, '') <> ''
AND CODE NOT IN
(
'ORG0004',
'CAL0001',
'CAL0002',
'CAL0010',
'CAL0011',
'CAL0005',
'ORG0008',
'ORGMEM002',
'ORGMEM003',
'RES0001',
'RES0002',
'RES0003',
'RES0005',
'RES0006',
'RES0007',
'RES0008',
'EVNT001'
);

UPDATE NotificationTemplate 
SET NotificationFor = 'CO', Module = 'UserProfile'
where Code = 'UP0003';

delete  from Notificationtemplate where Code IN (
'UP0004 ',
'UP0008 ',
'ORG0002',
'ORG0005',
'CAL0008',
'CAL0009',
'CAL0012'

);


update NotificationTemplate set NotificationFor = NULL where Code = 'RES0003'

UPDATE NotificationTemplate SET DisplayText = 'Facility booking or reservation successful'
WHERE Code = 'RES0001'

update MessageTemplate set NotificationFor = NULl WHERE Code = 'RES0003'

UPDATE MT
SET MT.NotificationFor = NT.NotificationFor
FROM 
	MessageTemplate MT 
INNER JOIN
	NotificationTemplate NT ON MT.Code = NT.Code
WHERE 
	ISNULL(NT.Code, '') <> '' AND ISNULL(NT.NotificationFor, '') <> '';
	

	
UPDATE NotificationTemplate SET NotificationFor = NULL WHERE Code IN ('ORGMEM002','ORGMEM003');

UPDATE NotificationTemplate SET NotificationFor = NULL
WHERE Code IN ('ORGMEM002', 'ORGMEM003');


UPDATE MessageTemplate SET NotificationFor = NULL
WHERE Code IN ('ORGMEM002', 'ORGMEM003');
UPDATE MessageTemplate SET NotificationFor = NULL
WHERE Code IN ('CAL0003', 'CAL0004');

UPDATE NotificationTemplate SET NotificationFor = NULL
WHERE Code IN ('EVNT001');
UPDATE MessageTemplate SET NotificationFor = NULL
WHERE Code IN ('EVNT001');
UPDATE NotificationTemplate SET NotificationFor = NULL
WHERE Code = 'CAL0001';

UPDATE MessageTemplate SET NotificationFor = NULL
WHERE Code = 'CAL0001';
UPDATE NotificationTemplate SET NotificationFor = NULL, RefCode = 'CAL0002'
WHERE Code IN ('CAL0010', 'CAL0011');
UPDATE MessageTemplate SET NotificationFor = NULL, RefCode = 'CAL0002'
WHERE Code IN ('CAL0010', 'CAL0011');
UPDATE NotificationTemplate SET DisplayText = 'Event has been updated or deleted', NotificationFor = NULL
WHERE Code IN ('CAL0002');

update NotificationTemplate set DisplayText = 'Document added in player profile' where Code = 'UP0003';
UPDATE NotificationTemplate SET TextMobile = 'Reservation %TITLE% was modified.'
WHERE Code = 'RES0002';


update NotificationTemplate set NotificationFor = NULL where Code IN ('ORG0008', 'ORG0009')
update MessageTemplate set NotificationFor = NULL where Code IN ('ORG0008', 'ORG0009')




