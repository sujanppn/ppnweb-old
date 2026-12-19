
CREATE TABLE OrgLeaderBoardSetting
(
	OrgLeaderBoardSettingId		INT	IDENTITY
	,OrganizationId				INT
	,IsActiviyOrStat	CHAR(1) -- 'A' For Activity, 'S' For 'Stat' 
	,GameStatisticsId	INT		-- is not null if IsActiviyOrStat ='S'
	,PBActivityId		INT		-- is not null if IsActiviyOrStat ='A'
	,IsActive		     BIT
	,CreatedBy			INT
	,CreatedDate		DATETIME
	,UpdatedBy	    INT
	,UpdatedDate	    DATETIME
)
ALTER TABLE OrgLeaderBoardSetting ADD CONSTRAINT PK_OrgLeaderBoardSetting PRIMARY KEY (OrgLeaderBoardSettingId);
ALTER TABLE OrgLeaderBoardSetting ADD CONSTRAINT FK_OrgLeaderBoardSetting_OrganizationInfo FOREIGN KEY (OrganizationId)
	REFERENCES OrganizationInfo (OrganizationId);
ALTER TABLE OrgLeaderBoardSetting ADD CONSTRAINT FK_OrgLeaderBoardSetting_GameStatistics FOREIGN KEY (GameStatisticsId)
	REFERENCES GameStatistics (GameStatisticsId);
ALTER TABLE OrgLeaderBoardSetting ADD CONSTRAINT FK_OrgLeaderBoardSetting_PBActivity FOREIGN KEY (PBActivityId)
	REFERENCES PBActivity (PBActivityId);
ALTER TABLE OrgLeaderBoardSetting ADD CONSTRAINT FK_OrgLeaderBoardSetting_UserInfo FOREIGN KEY (CreatedBy)
	REFERENCES UserInfo (UserId);
ALTER TABLE OrgLeaderBoardSetting ADD CONSTRAINT FK_OrgLeaderBoardSetting_UserInfo1 FOREIGN KEY (UpdatedBy)
	REFERENCES UserInfo (UserId);
	
	
