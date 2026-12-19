--=========== 30-Oct-2017 ============
DROP TABLE SalesAgentDtl;
DROP TABLE SalesAgentDtl_V2;

CREATE TABLE [dbo].[SalesAgentDtl]
(
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[AgentId] [int] NULL,
	[CommissionTypeId] [int] NULL,
	[CreatedDate] [datetime] NULL,
	[UpdatedDate] [datetime] NULL
)	
ALTER TABLE SalesAgentDtl ADD CONSTRAINT PK_SalesAgentDtl PRIMARY KEY (Id);
ALTER TABLE SalesAgentDtl ADD CONSTRAINT FK_SalesAgentDtl_SalesAgent FOREIGN KEY (AgentId)
	REFERENCES SalesAgent(SalesAgentId);
ALTER TABLE SalesAgentDtl ADD CONSTRAINT FK_SalesAgentDtl_CommissionType FOREIGN KEY (CommissionTypeId)
	REFERENCES CommissionType(Id);
	
--===
DROP PROCEDURE [Sp.SalesAgent.Update]

DROP PROCEDURE [Sp.SalesAgent.Update_V2]
-- CREATE NEW PROC [Sp.SalesAgent.Update]

--=====31-Oct-2017 ==========
ALTER TABLE SalesAgent DROP COLUMN CommissionPercent
ALTER TABLE SalesAgentDtl ADD CommissionPercent NUMERIC(5,2);
 
--====== 01-Nov-2017 ===============
Insert into ContractStatus
(StatusName, IsActive, CreatedDate, UseFor, LookupName)
values
('30 days trial',1, GETUTCDATE() ,'userstatus', '3odaystrialUserstatus');

--======= 02-Nov-2017 ============
alter table ParentPlayerMap ADD CancelledBy INT, CancelledDate DATETIME, Remarks VARCHAR(500);


