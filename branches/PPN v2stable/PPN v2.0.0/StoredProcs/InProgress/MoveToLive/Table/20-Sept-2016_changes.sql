CREATE TABLE OrgPaymentSetting
(
	OrgPaymentSettingId INT IDENTITY(1,1),
	OrganizationId INT,
	CreditCardFeestoUser BIT,
	AbsorbRegFees BIT
)

Alter table OrgPaymentSetting 
Add constraint  PKOrgPaymentSetting_OrgPaymentSettingId Primary key(OrgPaymentSettingId)

Alter table OrgPaymentSetting
Add constraint FKOrgPaymentSetting_OrganizationId foreign key(OrganizationId) references OrganizationInfo(OrganizationId)

--======= 19-Sep-2016 ==========

ALTER TABLE EventPayment ADD PaymentGUID UNIQUEIDENTIFIER DEFAULT NEWID();

--====== 20-Sep-2016 ===========
ALTER TABLE EventMeta ADD PlayerCanExecute BIT;

--=======21-sep-2016=============
update messagetemplate
set
body='<span><i>Do not reply to this message. Your message will not be received.</i></span><br/><br/>
<span>Hello <strong>%FULLNAME%</strong>,</span><br/>

<span>&nbsp; &nbsp; &nbsp; &nbsp; &nbsp; You have been invited to the&nbsp; <b>"%EVENTNAME%"</b></span><br/>
<span><b>Date(s) :</b> %EVENTDATE%</span><br/>
<span><b>Time(s) : </b>%EVENTTIME%</span><br/>
<span><b>Location : </b>%EVENTLOCATION%</span> <br/>
<span><b>Details :</b></span><br/>
<span>%EVENTDESCRIPTION%</span><br/><br/>
<span><b>To join the event</b>, please click <a href="%WEBURL%/WEB/JoinEvent?confirm=%ConfirmGuid%&guid=%EventGuid%&&iid=%EventId%" target="_blank"><b>here</b></a>.</span><br/><br/>
<span><b>Note :</b></span><br/>
<span>%CUSTOMMESSAGE%</span><br/><br/>
<span>%FROMNAME%</span><br/>
<span>%ORGNAME%</span><br/><br/>
<span>Don''t want to receive email from us? <a href="%WEBURL%/Unsubscribe?id=%UnsubEmail%" target="_blank">Unsubscribe</a></span>'
where 
name='EvaluationInviteesMail'

--======= 21-Sep-2016 ==============
ALTER TABLE InviteesAttendance ADD IsInterested BIT;

ALTER TABLE InviteesAttendance ADD WaitingPriority INT;

--==== 22-Sep-2016 ==============

ALTER TABLE InviteesAttendance ADD WaitedDate DATETIME, InterestedDate DATETIME;