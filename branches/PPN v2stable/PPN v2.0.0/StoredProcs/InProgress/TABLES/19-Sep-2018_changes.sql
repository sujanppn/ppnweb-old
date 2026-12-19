--========= 19-Sep-2018 ==========
ALTER TABLE CardNumber ADD CardExpireDate DATETIME, CardExpireNotificationCnt INT;

--========20-Sep-2018 =========
--ALTER TABLE OrgMembershipRegistration ADD GenerateBillOnFirstDayOfMonth BIT;
ALTER TABLE OrgMembershipRegistration ADD GenerateNextBillOn DATE;
