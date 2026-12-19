--=== 07-Jun-20185 ==========
CREATE TABLE EventDocument
(
    EventDocumentId	    INT IDENTITY
    ,EventMetaId	    BIGINT
    ,DocumentSizeInBytes	   BIGINT
    ,DocumentPath		   VARCHAR(MAX)
    ,DocumentName		   VARCHAR(500)  
    ,DocumentGuid		   UNIQUEIDENTIFIER
);
ALTER TABLE EventDocument ADD CONSTRAINT PK_EventDocument PRIMARY KEY (EventDocumentId);
ALTER TABLE EventDocument ADD CONSTRAINT FK_EventDocument_EventMeta FOREIGN KEY (EventMetaId)
    REFERENCES EventMeta(EventMetaId);
	
--======== 22-Jun-2018 ========
ALTER TABLE pbactivity ADD DefaultRankingMeasurement VARCHAR(10);

--==== 29-Jun-2018 ==============
--ALTER TABLE  OrgMembershipRegistration ADD BaseAmount NUMERIC(12,2), TAandCCPaidByPlayer BIT;

ALTER TABLE  OrgMembershipFeeCategory ADD MonthlyBaseAmount NUMERIC(12,2), YearlyBaseAmount NUMERIC(12,2), TCandCCPaidByPlayer BIT;