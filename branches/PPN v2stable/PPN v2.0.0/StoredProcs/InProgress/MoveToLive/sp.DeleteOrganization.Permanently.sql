

/*
Created by:      Manoj Kumar Shrestha
Created Date:    10-Jan-2016
Desc:           to delete data from organizationInfo
Test:
DECLARE @MsgType varchar(60), @MsgText varchar(100)
EXEC [dbo].[sp.DeleteOrganization.Permanently]
@OrganizationId = 60
,@MsgType = @MsgType OUTPUT
,@MsgText = @MsgText OUTPUT


*/

/*
Updated By:
Change Log Date: 
Desc: 

*/

ALTER PROCEDURE [dbo].[sp.DeleteOrganization.Permanently]
(
	@OrganizationId INT = NULL
	,@MsgType		VARCHAR(20) = NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	BEGIN TRANSACTION OrgDelete;
	
	BEGIN TRY
	
		DELETE FROM UserSignature WHERE OrganizationId = @OrganizationId;
		
		--=========
		UPDATE UserProfile 
			SET OrganizationId = NULL
		WHERE
			OrganizationId = @OrganizationId;
		
		--=========
		DELETE SPP FROM OrgSeasonTeamRosterPlayerPosition SPP
		INNER JOIN
			OrgPlayer OP 
			ON OP.PlayerId = SPP.PlayerId
		WHERE
			OP.OrganizationId = @OrganizationId;
		--=========
		DELETE FROM TournamentPlayerSettings WHERE OrganizationId = @OrganizationId;
		
		--=========
		DELETE FROM TournamentSettings WHERE OrganizationId = @OrganizationId;
		
		--=========
		DELETE USAB FROM UserSurveyAnsBodyparts USAB
		INNER JOIN
			UserSurveyAns USA
			ON USA.UserSurveyAnsId = USAB.UserSurveyAnsId
		INNER JOIN
			UserSurvey US
			ON US.UserSurveyId = USA.UserSurveyId
		INNER JOIN
			Survey S
			ON S.SurveyId = US.SurveyId
		WHERE S.OrganizationId = @OrganizationId;
		
		--=========
		DELETE USA FROM UserSurveyAns USA
		INNER JOIN
			UserSurvey US
			ON US.UserSurveyId = USA.UserSurveyId
		INNER JOIN
			Survey S
			ON S.SurveyId = US.SurveyId
		WHERE S.OrganizationId = @OrganizationId;
		
		--=========
		DELETE US FROM UserSurvey US
		INNER JOIN
			Survey S
			ON S.SurveyId = US.SurveyId
		WHERE S.OrganizationId = @OrganizationId;
		
		--=========
		DELETE Qp FROM QuestionOption Qp
		INNER JOIN
			SurveyQuestion SQ
			ON SQ.QuestionId = QP.QuestionId
		INNER JOIN
			Survey S
			ON S.SurveyId = SQ.SurveyId
		WHERE S.OrganizationId = @OrganizationId;
		
		--=========
		DELETE SQ FROM SurveyQuestion SQ
		INNER JOIN
			Survey S
			ON S.SurveyId = SQ.SurveyId
		WHERE S.OrganizationId = @OrganizationId;
		
		--=========
		DELETE TP FROM TryoutPosition TP
		INNER JOIN
			TryoutContract TC
			ON TC.TryoutContractId = TP.TryoutContractId
		INNER JOIN
			Tryouts T
			ON T.TryoutId = TC.TryoutId
		INNER JOIN
			EventMeta E
			ON E.EventMetaId = T.EventMetaId
		WHERE E.OwnerOrganizationId = @OrganizationId;
		
		--=========
		DELETE TC FROM TryoutContract TC
		INNER JOIN
			Tryouts T
			ON T.TryoutId = TC.TryoutId
		INNER JOIN
			EventMeta E
			ON E.EventMetaId = T.EventMetaId
		WHERE E.OwnerOrganizationId = @OrganizationId;
		
		--=========
		DELETE PAS FROM PlayerActivitySet PAS
		INNER JOIN
			Tryouts T
			ON T.TryoutId = PAS.TryoutId
		INNER JOIN
			EventMeta E
			ON E.EventMetaId = T.EventMetaId
		WHERE E.OwnerOrganizationId = @OrganizationId;
		
		--=========
		DELETE PAM FROM PlayerActivityMeasurement PAM 
		INNER JOIN
			Tryouts T
			ON T.TryoutId = PAM.TryoutId
		INNER JOIN
			EventMeta E
			ON E.EventMetaId = T.EventMetaId
		WHERE E.OwnerOrganizationId = @OrganizationId;
		
		--=========
		DELETE PAG FROM PlayerActivityGroupNote PAG 
		INNER JOIN
			Tryouts T
			ON T.TryoutId = PAG.TryoutId
		INNER JOIN
			EventMeta E
			ON E.EventMetaId = T.EventMetaId
		WHERE E.OwnerOrganizationId = @OrganizationId;
		
		--=========
		DELETE PAA FROM PlayerActivityAccuracy PAA 
		INNER JOIN
			Tryouts T
			ON T.TryoutId = PAA.TryoutId
		INNER JOIN
			EventMeta E
			ON E.EventMetaId = T.EventMetaId
		WHERE E.OwnerOrganizationId = @OrganizationId;
		
		--=========
		DELETE T FROM Tryouts T 
		INNER JOIN
			EventMeta E
			ON E.EventMetaId = T.EventMetaId
		WHERE E.OwnerOrganizationId = @OrganizationId;
		
		--=========
		DELETE SR FROM SurveyReminderLog SR 
		INNER JOIN
			EventMeta E
			ON E.EventMetaId = SR.EventMetaId
		WHERE E.OwnerOrganizationId = @OrganizationId;
		
		--=========
		DELETE IA FROM InviteesAttendance IA 
		INNER JOIN
			EventMeta E
			ON E.EventMetaId = IA.EventMetaId
		WHERE E.OwnerOrganizationId = @OrganizationId;
		
		--=========
		DELETE GST FROM gmSoccerPlayerStat GST 
		INNER JOIN
			EventMeta E
			ON E.EventMetaId = GST.GameRosterId
		WHERE E.OwnerOrganizationId = @OrganizationId;
		
		--=========
		DELETE PGS FROM gmPlayerGameStatComments PGS 
		INNER JOIN
			EventMeta E
			ON E.EventMetaId = PGS.GameRosterId
		WHERE E.OwnerOrganizationId = @OrganizationId;
		
		--=========
		DELETE GS FROM GMGameStat GS 
		INNER JOIN
			EventMeta E
			ON E.EventMetaId = GS.GameRosterId
		WHERE E.OwnerOrganizationId = @OrganizationId;
		
		--=========
		DELETE BPS FROM GMBaseballPlayerStat BPS 
		INNER JOIN
			EventMeta E
			ON E.EventMetaId = BPS.GameRosterId
		WHERE E.OwnerOrganizationId = @OrganizationId;
		
		--=========
		DELETE RPP FROM GameRosterplayerPosition RPP 
		INNER JOIN
			GameRosterplayer RP
			ON RP.GameRosterplayerId = RPP.GameRosterplayerId
		INNER JOIN
			EventMeta E
			ON E.EventMetaId = RP.GameRosterId
		WHERE E.OwnerOrganizationId = @OrganizationId;
		
		--=========
		DELETE GLC FROM GameLineUpCard GLC 
		INNER JOIN
			EventMeta E
			ON E.EventMetaId = GLC.GameRosterId
		WHERE E.OwnerOrganizationId = @OrganizationId;
		
		--=========
		DELETE GRP FROM GameRosterPlayer GRP 
		INNER JOIN
			EventMeta E
			ON E.EventMetaId = GRP.GameRosterId
		WHERE E.OwnerOrganizationId = @OrganizationId;
		
		--=========
		DELETE GRC FROM GameRosterCoach GRC 
		INNER JOIN
			EventMeta E
			ON E.EventMetaId = GRC.GameRosterId
		WHERE E.OwnerOrganizationId = @OrganizationId;
		
		--=========
		DELETE GRA FROM GameRosterApproval GRA 
		INNER JOIN
			EventMeta E
			ON E.EventMetaId = GRA.GameRosterId
		WHERE E.OwnerOrganizationId = @OrganizationId;
		
		--=========
		DELETE GR FROM GameRoster GR 
		INNER JOIN
			EventMeta E
			ON E.EventMetaId = GR.GameRosterId
		WHERE E.OwnerOrganizationId = @OrganizationId;
		
		--=========
		DELETE EU FROM EventUnSubscribe EU 
		INNER JOIN
			EventMeta E
			ON E.EventMetaId = EU.EventMetaId
		WHERE E.OwnerOrganizationId = @OrganizationId;
		
		--=========
		DELETE ET FROM EventTournament ET
		INNER JOIN
			EventMeta E
			ON E.EventMetaId = ET.EventMetaId
		WHERE E.OwnerOrganizationId = @OrganizationId; 
		
		--=========
		DELETE ES FROM EventSubscribe ES
		INNER JOIN
			EventMeta E
			ON E.EventMetaId = ES.EventMetaId
		WHERE E.OwnerOrganizationId = @OrganizationId;
		
		--=========
		/*DELETE ER FROM EventReminderLog ER 
		INNER JOIN
			EventMeta E
			ON E.EventMetaId = ER.EventMetaId
		WHERE E.OwnerOrganizationId = @OrganizationId;*/
		
		--=========
		DELETE EPD FROM EventPaymentDtl EPD
		INNER JOIN
			EventPayment EP
			ON EP.EventPaymentId = EPD.EventPaymentId
		INNER JOIN
			EventMeta E
			ON E.EventMetaId = EP.EventMetaId
		WHERE E.OwnerOrganizationId = @OrganizationId;
		
		--=========
		DELETE EPR FROM EventPaymentRefund EPR 
		INNER JOIN
			EventPayment EP
			ON EP.EventPaymentId = EPR.EventPaymentId
		INNER JOIN
			EventMeta E
			ON E.EventMetaId = EP.EventMetaId
		WHERE E.OwnerOrganizationId = @OrganizationId;
		
		--=========
		DELETE DH FROM DiscountHistory DH 
		INNER JOIN
			EventPayment EP
			ON EP.EventPaymentId = DH.EventPaymentId
		INNER JOIN
			EventMeta E
			ON E.EventMetaId = EP.EventMetaId
		WHERE E.OwnerOrganizationId = @OrganizationId;
		
		--=========
		DELETE EP FROM EventPayment EP
		INNER JOIN
			EventMeta E
			ON E.EventMetaId = EP.EventMetaId
		WHERE E.OwnerOrganizationId = @OrganizationId;
		
		--=========
		DELETE EN FROM EventNotes EN 
		INNER JOIN
			EventMeta E
			ON E.EventMetaId = EN.EventMetaId
		WHERE E.OwnerOrganizationId = @OrganizationId;
		
		--=========
		DELETE EL FROM EventMetaLocation EL
		INNER JOIN
			EventMeta E
			ON E.EventMetaId = EL.EventMetaId
		WHERE E.OwnerOrganizationId = @OrganizationId;
		
		--=========
		DELETE EH FROM EventMetaHistory EH 
		INNER JOIN
			EventMeta E
			ON E.EventMetaId = EH.EventMetaId
		WHERE E.OwnerOrganizationId = @OrganizationId;
		
		--=========
		DELETE IA FROM InviteesAttendance IA 
		INNER JOIN
			EventInvitees EI 
			ON EI.EventInviteesId = IA.EventInviteesId
		INNER JOIN
			EventMeta E
			ON E.EventMetaId = EI.EventMetaId
		WHERE E.OwnerOrganizationId = @OrganizationId;
		
		--=========
		DELETE EI FROM EventInvitees EI 
		INNER JOIN
			EventMeta E
			ON E.EventMetaId = EI.EventMetaId
		WHERE E.OwnerOrganizationId = @OrganizationId;
		
		--=========
		UPDATE
			EventMeta
		SET
			RecurrenceId = NULL
		WHERE OwnerOrganizationId = @OrganizationId;
		
		--=========
		DELETE ECA FROM EventCoachAttendance ECA 
		INNER JOIN
			EventCoach EC
			ON EC.EventCoachId = ECA.EventCoachId
		INNER JOIN
			EventMeta E
			ON E.EventMetaId = EC.EventMetaId
		WHERE E.OwnerOrganizationId = @OrganizationId;
		
		--=========
		DELETE EC FROM EventCoach EC 
		INNER JOIN
			EventMeta E
			ON E.EventMetaId = EC.EventMetaId
		WHERE E.OwnerOrganizationId = @OrganizationId;
		
		--=========
		DELETE DA FROM DiscountAppliedToEvents DA 
		INNER JOIN
			EventMeta E
			ON E.EventMetaId = DA.EventMetaId
		WHERE E.OwnerOrganizationId = @OrganizationId;
		
		--=========
		DELETE FROM EventMeta WHERE OwnerOrganizationId = @OrganizationId;
		
		--=========
		DELETE FROM Survey WHERE OrganizationId = @OrganizationId;
		
		--=========
		DELETE FROM RecruitingEmail WHERE OrganizationId = @OrganizationId;
		
		--=========
		DELETE FROM RecruitingCoach WHERE OrganizationId = @OrganizationId;
		
		--=========
		DELETE FROM QueuedEmail WHERE OrganizationId = @OrganizationId;
		
		--=========
		DELETE FROM PPNTranOrgCommission WHERE OrganizationId = @OrganizationId;
		
		--=========
		DELETE FROM OrgPaymentSettingByPPN WHERE OrganizationId = @OrganizationId;
		
		--=========
		
		
		--=========
		
		
		--=========
		
		
		--=========
		DELETE FROM TournamentPlayerSettings WHERE OrganizationId = @OrganizationId;
		
		--=========
		DELETE FROM TournamentSettings WHERE OrganizationId = @OrganizationId;
		
		--=========
		DELETE OS FROM OrgStatDetail OS 
		INNER JOIN
			OrgStatType OST
			ON OST.OrgStatTypeId = OS.OrgStatTypeId
		WHERE OST.OrganizationId = @OrganizationId;
		
		--=========
		DELETE FROM OrgStatType WHERE OrganizationId = @OrganizationId;
		
		--=========
		DELETE STC FROM SeasonTeamCoach STC 
		INNER JOIN
			OrgSeasonTeam ST
			ON ST.SeasonTeamId = STC.SeasonTeamId
		INNER JOIN
			OrgSeason O
			ON O.SeasonId = ST.SeasonId
		WHERE
			O.OrganizationId = @OrganizationId;		
		
		--=========
		DELETE SP FROM SeasonPosition SP 
		INNER JOIN
			OrgSeasonTeam ST
			ON ST.SeasonTeamId = SP.SeasonTeamId
		INNER JOIN
			OrgSeason O
			ON O.SeasonId = ST.SeasonId
		WHERE
			O.OrganizationId = @OrganizationId;
		
		--=========
		DELETE SH FROM SeasonHitter SH 
		INNER JOIN
			OrgSeasonTeam ST
			ON ST.SeasonTeamId = SH.SeasonTeamId
		INNER JOIN
			OrgSeason O
			ON O.SeasonId = ST.SeasonId
		WHERE
			O.OrganizationId = @OrganizationId;
		
		--=========
		DELETE PE FROM PlayerSeasonalEligibleTeam PE
		INNER JOIN
			OrgPlayer OP
			ON OP.PlayerId = PE.PlayerId
		WHERE OP.OrganizationId = @OrganizationId;
		
		--=========
		
		
		--=========
		DELETE OS FROM OrgSeasonTeamRoster OS 
		INNER JOIN
			OrgPlayer OP
			ON OP.PlayerId = OS.PlayerId
		WHERE OP.OrganizationId = @OrganizationId;
		
		--=========
		DELETE FROM OrgInvitation WHERE OrganizationId = @OrganizationId;
		
		--=========
		DELETE LC FROM LineUpCard LC 
		INNER JOIN
			OrgPlayer OP
			ON OP.PlayerId = LC.PlayerId
		WHERE OP.OrganizationId = @OrganizationId;
		
		--=========
		DELETE GS FROM GMGameStat GS 
		INNER JOIN
			OrgSeasonTeam ST
			ON ST.SeasonTeamId = GS.SeasonTeamId
		INNER JOIN
			OrgSeason O
			ON O.SeasonId = ST.SeasonId
		WHERE
			O.OrganizationId = @OrganizationId;
		
		--=========
		DELETE FROM EventTicker WHERE OrganizationId = @OrganizationId;
		
		--=========
		DELETE FROM OrgBioSettings WHERE OrganizationId = @OrganizationId;
		
		--=========
		DELETE CP FROM CoachForPlayCategory CP 
		INNER JOIN
			OrganizationCoach OC
			ON OC.CoachId = CP.CoachId
		WHERE
			OC.OrganizationId = @OrganizationId
			
		--=========
		DELETE FROM OrgSeasonTeam WHERE OrganizationId = @OrganizationId;
		
		--=========
		DELETE FROM PlayingCategory WHERE OrganizationId = @OrganizationId;
		
		--=========
		DELETE FROM PlayerLicenseForOrg WHERE OrganizationId = @OrganizationId;
		
		--=========
		
		--=========
		DELETE TS FROM PBTemplateSports TS 
		INNER JOIN
			PBTemplate PT
			ON PT.PBTemplateId = TS.PBTemplateId
		WHERE PT.OrganizationId = @OrganizationId;
		
		--=========
		DELETE TA FROM PBTemplateAgeGroup TA 
		INNER JOIN
			PBTemplate PT
			ON PT.PBTemplateId = TA.PBTemplateId
		WHERE PT.OrganizationId = @OrganizationId;
		
		--=========
		DELETE TAG FROM PBTemplateActivityGroup TAG 
		INNER JOIN
			PBTemplate PT
			ON PT.PBTemplateId = TAG.PBTemplateId
		WHERE PT.OrganizationId = @OrganizationId;
		
		--=========
		DELETE FROM PBTemplate WHERE OrganizationId = @OrganizationId;
		
		--=========
		UPDATE PBActivity SET OrganizationId = NULL
		WHERE OrganizationId = @OrganizationId;
		
		--=========
		DELETE FROM OrgUserStatus WHERE OrganizationId = @OrganizationId;
		
		--=========
		DELETE OD FROM OrgStatDetail OD 
		INNER JOIN
			OrgStatType OS
			ON OS.OrgStatTypeId = OD.OrgStatTypeId
		WHERE OS.OrganizationId = @OrganizationId;
		
		--=========
		DELETE FROM OrgStatType WHERE OrganizationId = @OrganizationId;
		
		--=========
		DELETE FROM OrgSponsor WHERE OrganizationId = @OrganizationId;
		
		--=========
		DELETE S 
		FROM
			SeasonPlayer  S
		INNER JOIN
			OrgSeason OS
			ON OS.SeasonId = S.SeasonId
		WHERE OS.OrganizationId = @OrganizationId;
		
		--=========
		DELETE FROM OrgSeason WHERE OrganizationId = @OrganizationId;
		
		
		
		--=========
		DELETE FROM OrgPlayerTrackerViewSettings WHERE OrganizationId = @OrganizationId;
		
		--=========
		DELETE FROM OrgPlayerPosition WHERE OrganizationId = @OrganizationId;
		
		--=========
		DELETE FROM OrgPlayerHitter WHERE OrganizationId = @OrganizationId;
		
		--=========
		DELETE FROM OrgPlayerEligibilitySettings WHERE OrganizationId = @OrganizationId;
		
		--=========
		DELETE FROM OrgPlayerDoc WHERE OrganizationId = @OrganizationId;
		
		--=========
		DELETE PCD FROM OrgPlayerContractDoc PCD 
		INNER JOIN
			OrgPlayerContractStatus PCS
			ON PCS.OrgPlayerContractStatusId = PCD.OrgPlayerContractStatusId
		WHERE PCS.OrganizationId = @OrganizationId;
		
		--=========
		DELETE FROM OrgPlayerContractStatus WHERE OrganizationId = @OrganizationId;
		
		--=========
		DELETE SPS FROM GMSoccerPlayerStat SPS 
		INNER JOIN
			OrgPlayer OP
			ON OP.PlayerId = SPS.PlayerId
		WHERE OP.OrganizationId = @OrganizationId;
		
		--=========
		DELETE PGS FROM GMPlayerGameStatComments PGS 
		INNER JOIN
			OrgPlayer OP
			ON OP.PlayerId = PGS.PlayerId
		WHERE OP.OrganizationId = @OrganizationId;
		
		--=========
		DELETE FROM OrgPlayer WHERE OrganizationId = @OrganizationId;
		
		--=========
		DELETE FROM OrgPaymentSetting WHERE OrganizationId = @OrganizationId;
		
		--=========
		DELETE FROM OrgPayment WHERE OrganizationId = @OrganizationId;
		
		--=========
		DELETE FROM OrgNotificationSettings WHERE OrganizationId = @OrganizationId;
		
		--=========
		DELETE FROM OrgManagementSettings WHERE OrganizationId = @OrganizationId;
		
		--=========
		DELETE OMP FROM OrgLicenseMonthlyperiod OMP 
		INNER JOIN
			OrgLicense OL
			ON OL.OrgLicenseId = OMP.OrgLicenseId
		WHERE OL.OrganizationId = @OrganizationId;
		
		--=========
		DELETE  OPD FROM OrgLicensePaymentDtl OPD
		INNER JOIN 
			OrgLicensePayment OP ON OP.OrgLicensePaymentId = OPD.OrgLicensePaymentId
		WHERE OP.OrganizationId = @OrganizationId;
		
		
		--=========
		DELETE   FROM OrgMembershipFeeCategory WHERE OrganizationId = @OrganizationId;
		--=========
		DELETE   FROM OrgLicensePayment WHERE OrganizationId = @OrganizationId;
		
		--=========
		DELETE   FROM BankAccount WHERE OrganizationId = @OrganizationId;
		
		--=========
		DELETE  OBD FROM OrgLicense O
		INNER JOIN 
			OrgLicenseBill OB ON O.OrgLicenseId = OB.OrgLicenseId
		INNER JOIN 
			OrgLicenseBillDtl OBD ON OB.OrgLicenseBillId = OBD.OrgLicenseBillId  
		WHERE O.OrganizationId = @OrganizationId;
		
		--=========
		DELETE  OP FROM OrgLicense O
		INNER JOIN OrgLicensePackage OP ON O.OrgLicenseId = OP.OrgLicenseId	WHERE O.OrganizationId = @OrganizationId;
		
		--=========
		DELETE  OB FROM OrgLicense O
		INNER JOIN OrgLicenseBill OB ON O.OrgLicenseId = OB.OrgLicenseId	WHERE O.OrganizationId = @OrganizationId;
		
		--=========
		DELETE FROM OrgLicense WHERE OrganizationId = @OrganizationId;
		
		--=========
		DELETE FROM OrgLibrary WHERE OrganizationId = @OrganizationId;
		
		--=========
		DELETE FROM OrgInvitation WHERE OrganizationId = @OrganizationId;
		
		--=========
		DELETE OGM FROM OrgGroupMember OGM 
		INNER JOIN
			OrgGroup OG 
			ON OG.OrgGroupId = OGM.OrgGroupId
		WHERE OG.OrganizationId = @OrganizationId;
		
		--=========
		DELETE FROM OrgGroup WHERE OrganizationId = @OrganizationId;
		
		--=========
		DELETE FROM OrgGameRosterApproval WHERE OrganizationId = @OrganizationId;
		
		--=========
		DELETE FROM OrgEmailAccount WHERE OrganizationId = @OrganizationId;
		
		--=========
		DELETE PCS FROM OrgPlayerContractStatus PCS 
		INNER JOIN
			OrgContractType CT
			ON CT.ContractTypeId = PCS.OrgContractTypeId
		WHERE CT.OrgId = @OrganizationId;
		
		--=========
		DELETE FROM OrgContractType WHERE OrgId = @OrganizationId;
		
		--=========
		DELETE FROM OrgBioSettings WHERE OrganizationId = @OrganizationId;
		
		--=========
		DELETE MD FROM OrganizationManagementDetail MD
		INNER JOIN
			OrganizationManagement OM
			ON OM.ManagementId = MD.ManagementId
		WHERE OM.OrganizationId = @OrganizationId;
		
		--=========
		UPDATE 
			OM
		SET  
			OM.ReportToId = NULL
		FROM OrganizationManagement OM
		INNER JOIN
			OrganizationManagement OM1
			ON OM1.ManagementId = OM.ReportToId
		WHERE OM1.OrganizationId = @OrganizationId;
		
		--=========
		DELETE FROM OrganizationManagement WHERE OrganizationId = @OrganizationId;
		
		--=========
		UPDATE
			OI
		SET
			OI.ParentId = NULL
		FROM OrganizationInfo OI 
		INNER JOIN
			OrganizationInfo OI1
			ON OI1.OrganizationId = OI.ParentId
		WHERE OI1.OrganizationId = @OrganizationId;
		
		--=========
		DELETE CT FROM OrgCoachTitle CT 
		INNER JOIN
			OrganizationCoach OC
			ON OC.CoachId = CT.CoachId
		WHERE OC.OrganizationId = @OrganizationId;
		
		--=========
		DELETE CS FROM CoachWiseSpeciality CS
		INNER JOIN
			OrganizationCoach OC
			ON OC.CoachId = CS.CoachId
		WHERE OC.OrganizationId = @OrganizationId;
		
		--=========
		DELETE CN FROM CoachNotes CN 
		INNER JOIN
			OrganizationCoach OC
			ON OC.CoachId = CN.CoachId
		WHERE OC.OrganizationId = @OrganizationId;
		
		--=========
		DELETE CN FROM CoachForPlayCategory  CN
		INNER JOIN
			OrganizationCoach OC
			ON OC.CoachId = CN.CoachId
		WHERE OC.OrganizationId = @OrganizationId;
		
		--=========
		DELETE FROM OrganizationCoach WHERE OrganizationId = @OrganizationId;
		
		--=========
		DELETE FROM OrganizationApp WHERE OrganizationId = @OrganizationId;
		
		--=========
		DELETE EL FROM EventMetaLocation EL
		INNER JOIN
			Location L
			ON L.LocationId = EL.Locationid
		WHERE L.OrganizationId = @OrganizationId;
		
		--=========
		DELETE FROM Location WHERE OrganizationId = @OrganizationId;
		
		--=========
		DELETE FROM kpm WHERE OwnerOrganizationId = @OrganizationId;
		
		--=========
		DELETE FROM EventTicker WHERE OrganizationId = @OrganizationId;
		
		--=========
		DELETE FROM EventEmailInvitation WHERE OrganizationId = @OrganizationId;
		
		--=========
		DELETE EC FROM EvaluationScoreColor EC
		INNER JOIN
			EvaluationScoreSettings ES
			ON ES.EvaluationScoreSettingsId = EC.EvaluationScoreSettingsId
		WHERE ES.OrganizationId = @OrganizationId;
		
		--=========
		DELETE FROM EvaluationScoreSettings WHERE OrganizationId = @OrganizationId;
		
		--=========
		DELETE FROM DocSharedWith WHERE OrganizationId = @OrganizationId;
		
		--=========
		DELETE DH FROM DiscountHistory DH
		INNER JOIN
			DISCOUNT D
			ON D.DiscountId = DH.DiscountId
		WHERE D.OrganizationId = @OrganizationId;
		
		--=========
		DELETE DA  FROM DiscountAppliedToEvents DA 
		INNER JOIN
			DISCOUNT D
			ON D.DiscountId = DA.DiscountId
		WHERE D.OrganizationId = @OrganizationId;
		
		--=========
		DELETE FROM Discount WHERE OrganizationId = @OrganizationId;
		
		--=========
		DELETE AP FROM AdvancePayment AP
		INNER JOIN
			BillPayment BP
			ON BP.BillPaymentId = AP.BillPaymentId
		WHERE BP.OrganizationId = @OrganizationId;
		
		--=========
		DELETE FROM BillPayment WHERE OrganizationId = @OrganizationId;
		
		--=========
		DELETE FROM [address] WHERE OrganizationId = @OrganizationId;
		
		--=========
		DELETE FROM OrganizationInfo WHERE OrganizationId = @OrganizationId;
	END TRY
	BEGIN CATCH
		ROLLBACK TRANSACTION OrgDelete;
		RETURN;
	END CATCH
	
	COMMIT TRANSACTION OrgDelete;
	

END;