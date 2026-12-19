--=========== 23-Jan-2017 ==============
-- Amount paid back to Organization by PPN 
CREATE TABLE OrgPaymentDtl
(
	OrgPaymentDtlId		INT IDENTITY
	,OrgPaymentId		INT
	,EventPaymentId		INT
	,PaidAmount			NUMERIC(15,2)
);
ALTER TABLE OrgPaymentDtl ADD CONSTRAINT PK_OrgPaymentDtl PRIMARY KEY (OrgPaymentDtlId);
ALTER TABLE OrgPaymentDtl ADD CONSTRAINT FK_OrgPaymentDtl_OrgPayment FOREIGN KEY (OrgPaymentId)
	REFERENCES OrgPayment(OrgPaymentId);
ALTER TABLE OrgPaymentDtl ADD CONSTRAINT FK_OrgPaymentDtl_EventPayment FOREIGN KEY (EventPaymentId)
	REFERENCES EventPayment(EventPaymentId);	

ALTER TABLE EventPayment ADD IsSettled BIT;

--===========25-Jan-2017 ==========
-- ALREADY INSERTED INTO LIVE 
INSERT INTO TeamSkillLevel 
(SportsId, TeamSkillName, DisplayOrder, ShortName, IsActive, CreatedDate)
values
(null,'Professional',1,'Pro',1,GETUTCDATE());
-- ALREADY INSERTED INTO LIVE 
INSERT INTO TeamSkillLevel 
(SportsId, TeamSkillName, DisplayOrder, ShortName, IsActive, CreatedDate)
values
(1,'Professional',1,'Pro',1,GETUTCDATE())
,(3,'Professional',1,'Pro',1,GETUTCDATE())
,(20,'Professional',1,'Pro',1,GETUTCDATE());

--========== 30-Jan-2017 =====
ALTER TABLE OrganizationUserRoles ADD RoleFromParent BIT;

ALTER TABLE OrganizationCoach ADD CoachFromParent BIT;