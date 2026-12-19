--====== 12-Feb-2019 =============
INSERT INTO QuestionType
(QuestionTypeName,LookupName, DisplayOrder, CreatedDate)
values
('Decimal','decimal', 1, getutcdate());


ALTER TABLE OrgMembershipBill ADD IsManualBill BIT;