--======= 02-May-2018 ===========
-- INDEX CREATED ON LIVE ALSO

CREATE INDEX idx_EventMeta_AgeGroupId ON EventMeta(AgeGroupId);
CREATE INDEX idx_EventMeta_SeasonId ON EventMeta(SeasonId);
CREATE INDEX idx_EventMeta_SeasonTeamId ON EventMeta(SeasonTeamId);
CREATE INDEX idx_EventMeta_ReservationId ON EventMeta(ReservationId);
CREATE INDEX idx_EventMeta_SurveyId ON EventMeta(SurveyId);
CREATE INDEX idx_EventMeta_EventTypeId ON EventMeta(EventTypeId);
CREATE INDEX idx_EventMeta_EventStatusId ON EventMeta(EventStatusId);

CREATE INDEX idx_EventInvitees_EventMetaId ON EventInvitees(EventMetaId);

CREATE INDEX idx_EventMetaLocation_EventMetaId ON EventMetaLocation(EventMetaId);
CREATE INDEX idx_EventMetaLocation_LocationId ON EventMetaLocation(LocationId);


CREATE INDEX idx_InviteesAttendance_EventMetaId ON InviteesAttendance(EventMetaId);
CREATE INDEX idx_InviteesAttendance_SeasonTeamId ON InviteesAttendance(SeasonTeamId);

CREATE INDEX idx_EventCoach_EventMetaId ON EventCoach(EventMetaId);
CREATE INDEX idx_EventCoach_CoachId ON EventCoach(CoachId);

CREATE INDEX idx_OrgSeasonTeamRoster_SeasonTeamId ON OrgSeasonTeamRoster(SeasonTeamId);
CREATE INDEX idx_OrgSeasonTeamRoster_PlayerId ON OrgSeasonTeamRoster(PlayerId);

CREATE INDEX idx_Location_CountryId ON Location(CountryId);
CREATE INDEX idx_Location_StateId ON Location(StateId);
CREATE INDEX idx_Location_OrganizationId ON Location(OrganizationId);

CREATE INDEX idx_EventMeta_ProgramTypeCode ON EventMeta(ProgramTypeCode);

CREATE INDEX idx_ProgramType_ProgramTypeCode ON ProgramType(ProgramTypeCode);

--============= 09-May-2018 ==============
CREATE INDEX idx_SeasonPlayer_PlayerId ON SeasonPlayer(PlayerId);
CREATE INDEX idx_SeasonPlayer_SeasonId ON SeasonPlayer(SeasonId);

CREATE INDEX idx_UserInfo_EditionCategoryId ON UserInfo(EditionCategoryId);
CREATE INDEX idx_UserInfo_WeightUnitId ON UserProfile(WeightUnitId);

CREATE INDEX idx_OrgPlayer_UserId ON OrgPlayer(UserId);
CREATE INDEX idx_OrgPlayer_OrganizationId ON OrgPlayer(OrganizationId);
CREATE INDEX idx_OrgPlayer_SportsId ON OrgPlayer(SportsId);

CREATE INDEX idx_OrgUserStatus_UserId ON OrgUserStatus(UserId);
CREATE INDEX idx_OrgUserStatus_OrganizationId ON OrgUserStatus(OrganizationId);
CREATE INDEX idx_OrgUserStatus_UserStatusId ON OrgUserStatus(UserStatusId);

CREATE INDEX idx_Tryouts_UserId ON Tryouts(UserId);
CREATE INDEX idx_Tryouts_EventMetaId ON Tryouts(EventMetaId);

CREATE INDEX idx_OrgPlayerContractStatus_UserId ON OrgPlayerContractStatus(UserId);
CREATE INDEX idx_OrgPlayerContractStatus_OrganizationId ON OrgPlayerContractStatus(OrganizationId);
CREATE INDEX idx_OrgPlayerContractStatus_ContractStatusId ON OrgPlayerContractStatus(ContractStatusId);

CREATE INDEX idx_OrgMembershipRegistration_UserId ON OrgMembershipRegistration(UserId);
CREATE INDEX idx_OrgMembershipRegistration_OrganizationId ON OrgMembershipRegistration(OrganizationId);
CREATE INDEX idx_OrgMembershipRegistration_OrgMembershipFeeCategoryId ON OrgMembershipRegistration(OrgMembershipFeeCategoryId);

--============= 10-May-2018 ==============
CREATE INDEX idx_OrgMembershipFeeCategory_OrganizationId ON OrgMembershipFeeCategory(OrganizationId);
CREATE INDEX idx_OrgMembershipPayment_OrgMembershipBillId ON OrgMembershipPayment(OrgMembershipBillId);
CREATE INDEX idx_OrgMembershipPayment_PaymentStatusId ON OrgMembershipPayment(PaymentStatusId);
CREATE INDEX idx_OrgMembershipPayment_PaidBy ON OrgMembershipPayment(PaidBy);

CREATE INDEX idx_OrgMembershipBill_OrgMembershipRegistrationId ON OrgMembershipBill(OrgMembershipRegistrationId);

CREATE INDEX idx_OrgSeasonTeam_SeasonId ON OrgSeasonTeam(SeasonId);
CREATE INDEX idx_OrgSeasonTeam_OrganizationId ON OrgSeasonTeam(OrganizationId);
CREATE INDEX idx_OrgSeasonTeam_SportsId ON OrgSeasonTeam(SportsId);
CREATE INDEX idx_OrgSeasonTeam_PlayingCategoryId ON OrgSeasonTeam(PlayingCategoryId);

CREATE INDEX idx_OrgSeason_OrganizationId ON OrgSeason(OrganizationId);

--============= 10-May-2018 ==============
CREATE INDEX idx_PlayerSeasonalEligibleTeam_PlayerId ON PlayerSeasonalEligibleTeam(PlayerId);
CREATE INDEX idx_PlayerSeasonalEligibleTeam_SeasonId ON PlayerSeasonalEligibleTeam(SeasonId);
CREATE INDEX idx_PlayerSeasonalEligibleTeam_EligibleSeasonTeamId ON PlayerSeasonalEligibleTeam(EligibleSeasonTeamId);


--================= 14-May-2018 ============

ALTER TABLE UserProfile ADD /* FOR PLAYER */ DefaultSportsId INT, /*FOR COACH */ DefaultOrganizationId INT
		, /*FOR CALENDAR VIEW */ DefaultCalendarView VARCHAR(40);
		
ALTER TABLE UserProfile ADD CONSTRAINT FK_UserProfile_DefaultSportsId FOREIGN KEY (DefaultSportsId)
	REFERENCES SportsType (SportsId);

ALTER TABLE UserProfile ADD CONSTRAINT FK_UserProfile_DefaultOrganizationId FOREIGN KEY (DefaultOrganizationId)
	REFERENCES OrganizationInfo(OrganizationId);
	
CREATE INDEX idx_UserProfile_DefaultSportsId ON UserProfile(DefaultSportsId);	
CREATE INDEX idx_UserProfile_DefaultOrganizationId ON UserProfile(DefaultOrganizationId);	

--================= 15-May-2018 ============
ALTER TABLE PlayerDailyActivityLog ADD PBActivityId INT, MeasuredValue1 NUMERIC(12,2), MeasuredValue2 NUMERIC(12,2), MeasuredValue3 NUMERIC(12,2);

ALTER TABLE PlayerDailyActivityLog ADD CONSTRAINT FK_PlayerDailyActivityLog_PBActivity FOREIGN KEY (PBActivityId)
    REFERENCES PBActivity (PBActivityId);

CREATE INDEX idx_PlayerDailyActivityLog_PBActivityId ON PlayerDailyActivityLog(PBActivityId);
CREATE INDEX idx_PlayerDailyActivityLog_OrgId ON PlayerDailyActivityLog(OrgId);
CREATE INDEX idx_PlayerDailyActivityLog_UserId ON PlayerDailyActivityLog(UserId);

--======= Above scripts are fired on LIVE ======= 16-May-2018 =========

