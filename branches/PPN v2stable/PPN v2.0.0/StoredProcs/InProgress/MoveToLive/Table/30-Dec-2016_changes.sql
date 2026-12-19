--============ 30-Dec-2016 ==============

CREATE TABLE EventPaymentDtl
(
	EventPaymentDtlId	INT IDENTITY
	,EventPaymentId		INT
	,EventMetaId		BIGINT
);
ALTER TABLE EventPaymentDtl ADD CONSTRAINT PK_EventPaymentDtl PRIMARY KEY (EventPaymentDtlId);
ALTER TABLE EventPaymentDtl ADD CONSTRAINT FK_EventPaymentDtl_EventPayment FOREIGN KEY (EventPaymentId)
	REFERENCES EventPayment(EventPaymentId);
ALTER TABLE EventPaymentDtl ADD CONSTRAINT FK_EventPaymentDtl_EventMeta FOREIGN KEY (EventMetaId)
	REFERENCES EventMeta(EventMetaId);
	
ALTER TABLE EventMeta ADD PayIndividually	BIT; --Pay for each individual event, if false all individual event is treat as one Event and pay for one event only

--===========02-Jan-2017 ================
ALTER TABLE EventPaymentDtl ADD EventFee NUMERIC(17,2);
ALTER TABLE EventPayment ADD IsGroupPayment BIT;

--========== 03-Jan-2017 ============
ALTER TABLE UserLibrary ADD FileTitle VARCHAR(500), FileUrl VARCHAR(MAX), IsUrl BIT;