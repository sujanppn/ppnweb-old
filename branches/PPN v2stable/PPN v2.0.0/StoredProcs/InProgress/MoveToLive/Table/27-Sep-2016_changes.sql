--================
drop procedure [dbo].[sp.EventInvitees.BulkInsert_v3]
--=====27sept====
update messagetemplate
set
body='<span><i>Do not reply to this message. Your message will not be received.</i></span><br/><br/>
<span>Hello,</span><br/>
<span>%EVENTSTATUSCHANGEDNOTE%</span><br/>
<span>Event "%EVENTPREVIOUSNAME%" %INFORMATION% has changed.</span><br/>
<span><b>Date(s) :</b> %EVENTDATE%</span><br/>
<span><b>Time(s) : </b>%EVENTTIME%</span><br/>
<span><b>Location : </b>%EVENTLOCATION%</span> <br/>
<span><b>Details :</b></span><br/>
<span>%EVENTDESCRIPTION%</span><br/><br/>
<span><b>Note :</b></span><br/>
<span>%CUSTOMMESSAGE%</span><br/><br/>
<span>Don''t want to receive email from us? <a href="%WEBURL%/Unsubscribe?id=%UnsubEmail%" target="_blank">Unsubscribe</a></span>'
where name='EventChangedNotifyMail'

--====27 sept==========
CREATE TABLE PPNTransactionFee
(
ID INT IDENTITY(1,1),
OrgId INT,
UpToCost DECIMAL(10,4),
TransactionFee DECIMAL(10,4)
)

ALTER TABLE PPNTransactionFee
ADD CONSTRAINT PKPPNTransactionFee_ID PRIMARY KEY(ID)

ALTER TABLE PPNTransactionFee
ADD CONSTRAINT FKPPNTransactionFee_OrgId FOREIGN KEY(OrgId) references OrganizationInfo(OrganizationId);

--== 28-Sep-2016 ==============
ALTER TABLE EventPayment ADD  TransactionFee MONEY ,CreditCardFee MONEY, CheckOutPrice MONEY, NetPayAmt MONEY;
EXEC sp_rename 'EventPayment.TotalAmount', 'EventFee', 'COLUMN'; 

ALTER TABLE EventMeta ADD  CreditCardFeesToUser BIT, AbsorbRegFee BIT

---============== 29-Sep-2016 ================

ALTER TABLE PPNTransactionFee ADD OrgCommission MONEY;

ALTER TABLE EventPayment ADD OrgCommission MONEY;

EXEC sp_rename 'OrgPaymentSetting.AbsorbRegFees', 'TrasactionFeeByInvitee', 'COLUMN'; 
EXEC sp_rename 'OrgPaymentSetting.CreditCardFeesToUser', 'CreditCardFeesByInvitee', 'COLUMN'; 


EXEC sp_rename 'EventMeta.AbsorbRegFee', 'TrasactionFeeByInvitee', 'COLUMN'; 
EXEC sp_rename 'EventMeta.CreditCardFeesToUser', 'CreditCardFeesByInvitee', 'COLUMN'; 


--========== 30-Sep-2016 ====================
ALTER TABLE OrganizationInfo ADD EnablePaymentSystem BIT;
ALTER TABLE EventPayment ADD CreditCardFeesByInvitee BIT, TransactionFeesByInvitee BIT;

EXEC sp_rename 'OrgPaymentSetting.TrasactionFeeByInvitee', 'TransactionFeesByInvitee', 'COLUMN'; 
EXEC sp_rename 'EventMeta.TrasactionFeeByInvitee', 'TransactionFeesByInvitee', 'COLUMN'; 

