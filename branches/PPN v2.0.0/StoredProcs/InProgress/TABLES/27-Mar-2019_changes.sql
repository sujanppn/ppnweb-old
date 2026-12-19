--========== 27-Mar-2019 ==============
ALTER TABLE OrgSeasonTeam ADD CutoffDate DATE;

ALTER TABLE OrgSeasonTeam DROP COLUMN CutoffDay;
ALTER TABLE OrgSeasonTeam DROP COLUMN CutoffMonth;

