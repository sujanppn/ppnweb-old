--==========25-Dec-2018 ==========
CREATE NONCLUSTERED INDEX index_PlayerActivityMeasurement_PBTemplateActivity
ON [dbo].[PlayerActivityMeasurement] ([PBTemplateActivityId])
INCLUDE ([TryoutId],[MeasuredValue],[MeasuredValue2],[MeasuredValue3]);

--=======
ALTER TABLE EventMeta ADD OpponentTeamId INT;
ALTER TABLE GmGameStat ADD OpponentTeamId INT;

ALTER TABLE EventMeta ADD CONSTRAINT FK_EventMeta_OrgSeasonTeam FOREIGN KEY (OpponentTeamId)
	REFERENCES OrgSeasonTeam (SeasonTeamId);
	
ALTER TABLE GmGameStat ADD CONSTRAINT FK_GmGameStat_OrgSeasonTeam FOREIGN KEY (OpponentTeamId)
	REFERENCES OrgSeasonTeam (SeasonTeamId);
	
--========================
