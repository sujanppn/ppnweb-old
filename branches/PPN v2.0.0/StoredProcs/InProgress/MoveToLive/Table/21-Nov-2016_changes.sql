--============== 21-Nov-2016 ==============
ALTER TABLE EventPayment ALTER COLUMN  EventFee NUMERIC(17,2);
ALTER TABLE EventPayment ALTER COLUMN TransactionFee NUMERIC(12,2);
ALTER TABLE EventPayment ALTER COLUMN CreditCardFee NUMERIC(12,2);
ALTER TABLE EventPayment ALTER COLUMN  CheckOUtPrice NUMERIC(17,2) ;
ALTER TABLE EventPayment ALTER COLUMN  NetPayAmt NUMERIC(17,2);
ALTER TABLE EventPayment ALTER COLUMN  OrgCommission NUMERIC(12,2);
ALTER TABLE EventPayment ALTER COLUMN  RefundedAmount NUMERIC(17,2);
ALTER TABLE EventPayment ALTER COLUMN  DiscountAmount NUMERIC(17,2);


--=======22-Nov-2016 ============
update eventPayment 
set PaymentMethodSystemName = 'CashCheck' where PaymentMethodSystemName = 'CashCheque';

--==== 23-Nov-2016 =========
ALTER TABLE EventMeta ADD  EventImage VARCHAR(512);
