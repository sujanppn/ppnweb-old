using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using CodeFirstStoredProcs;
using PPN.Entities;
using PPN.Entities.Models.Scheduler;
using PPN.Entities.StoredProcedures.Models;
using PPN.Entities.StoredProcedures.Models.Discount;
using PPN.Entities.StoredProcedures.Models.Lookup;
using PPN.Entities.StoredProcedures.Models.Scheduler;
using PPN.Entities.StoredProcedures.Notification;
namespace PPN.Service.Scheduler
{
    public interface ITaskService
    {
        List<SeasonTeamCoachNotification> GetPlayerSeasonTeamCoaches(int playerUserId, int? sportsId);
        List<PlayerTeamAndAdminCoachNotification> GetPlayerTeamCoachAndAdmins(int playerUserId, int? sportsId = null, bool showAdminCoaches = true);
        List<UnAvailableNotifEntModel> GetCoachesForUnavailableEvent(int userId, DateTime unavailableFrom, DateTime unavailableTo);
        TeamAndPlayerPaginationModel GetTeamAndPlayerPagination(TeamAndPlayerPaginationInputModel model);
        IList<CoachModel> GetCoach(int id = 0, int seasonId = 0);
        void SaveProgramEvent(EventSaveInputModel model, ref string msgType, ref string msgText, ref string returnPrimaryId, ref string returnGuid);

        void SaveProgramEventMob(EventSaveInputModelMob model, ref string msgType, ref string msgText, ref string returnPrimaryId, ref string returnGuid);


        void RescheduleEvent(EventRescheduledModel model, int requestingUserId, ref string msgType, ref string msgText);
        IEnumerable<EventEmailInvitationModel> GetEventEmailInvitationWithNoEventUnsubscribed(EventEmailInvitationGetInput model);
        IEnumerable<EventInviteesDetailModel> GetEventInviteesDetails(Int64 eventMetaId, int userId);
        IEnumerable<EventInviteesDetailModel> GetEventInviteesDetails_GameRoster(Int64 eventMetaId, int userId);
        EventAttendanceGetModel GetEventInviteesForAttendance(int eventMetaId, int requestingUserId, bool includeAllInvitees, string rootUrl = "");
        EventAttendanceGetModelNew GetEventInviteesForAttendanceNew(int eventMetaId, int requestingUserId, bool includeAllInvitees, string rootUrl = "", string acceptType = "");
        void SaveEventAttendance(int eventMetaId, int requestingUserId, string attendeesXml, ref string msgType, ref string msgText);
        void SubscribeEvent(int requestingUserId, string unSubscribeIds, ref string msgType, ref string msgText);
        EventDetailOutputModel GetEventDetail(ref EventDetailGetModel model);
        EventDetailModel GetEventDetailById(Int64 eventMetaId, int userId, int ownerOrganizationId, string timeZoneIdentifier, bool overrideByEventTimeZone, string eventGuid = null, int? requestingUserId =null);
        List<EventDetailModelForTemplate> GetMultipleEventDetail(Int64[] eventMetaIds, int userId, string rootUrl = "");
        //void SaveSignupFlag(SignupRequest model, ref string msgType, ref string msgText);
        // void EventSignUpUpdate(ref EventSignUpInputModel model);

        void EventSignupUpdate(ref EventSignUpInputModel model);
        void MultipleEventSignupUpdate(MultipleSignupInputModel model, ref string msgType, ref string msgText);
        void EventUnsign(SignupCancelRequest model, ref bool isSignUpCase, ref string msgType, ref string msgText);
        void EventUnsign(MultipleSignupCancelRequest model, ref bool isSignUpCase, ref string msgType, ref string msgText);
        IList<EventStatus> GetEventStatuses();
        IList<EventListGetModel> GetEventTitleList(string txtSearchVal, int userId, string eventTypeName, int organizationId, string userTimeZone, int seasonId, string programTypeName = "");
        //sEventNoteList
        IList<NotesModel> GetEventNoteList(int eventMeataId, int userId, string userTimeZone);
        //sEvent UnsubScribe
        IList<EventUnSubscribeModel> GetUnSubscribeList(int userId, string userTimeZone);
        //void SaveEventNote(NotesModel model, ref string msgType, ref string msgText);
        IList<EventListGetModel> GetUserSignedUpEvents(UserSignedUpEventsParam model);
        void GetParticularEventAttendees(dynamic model, ref string lookupJson, string lookupFor = "ALL", string userTimeZone = "");
        void WhoShouldBeAllowedSignup(ref int result, dynamic model);
        void SaveAttendanceList(dynamic model, ref string msgType, ref string msgText);
        void SaveCoachAttendanceList(CoachAttendanceSaveModel model, int requestingUserId, ref string msgType, ref string msgText);
        //void IsWithoutSignupAttending(ref bool result, dynamic model);

        IList<EventListGetModel> GetEventList(EventListFilterParametersModel model);
        IList<EventCountListGetModel> GetEventCountsList(EventListCountsFilterParametersModel model);

        IList<EventListGetModel> GetEventProgramListExceptTryout(EventProgramFilterParametersModel model);
        List<ProgramTypeModel> GetProgramTypeLookUp(int requestingUserId);
        List<ProgramTemplateModel> GetProgramTemplateLookUp(ProgramTemplateGetInput model);
        object GetTryoutPlayer(TryoutPlayerModelGetInput model);
        TryoutPlayerDetailModel GetTryoutPlayerDetail(int tryoutId, int requestingUserId, string rootUrl);
        TryoutProfessionalInfo GetTryoutProfessionalInfo(int tryoutId, int requestingUserId, string rootUrl);
        void TryoutPlayerUpdate(ref TryoutPlayerModelUpdate model);
        void UpdateTryoutInvitation(ref TryoutInvitationUpdateModel tryoutInvitation);
        void PlayerActivityMeasurementUpdate(int requestingUserId, int tryoutId, string activityMeasurementXml, string activityNote, ref string msgType, ref string msgText);
        PlayerLatestEvaluationModel GetPlayerLatestEvaluation(int requestingUserId, int userId, bool isOffered, string timeZone);
        //IList<PlayerLatestEvaluationModel> GetPlayerEvaluationList(int requestUserId, int userId, bool isOffered, string timeZone);
        PlayerLatestEvaluationModel_Pagination GetPlayerEvaluationList(ref PlayerEval_SpInput spInput);
        List<MySelectModel> GetContractStatus(string usedFor);
        string GetPlayerEvaluationJson(int tryoutId, int activityGroupId, int requestingUserId, string rootUrl = "");
        List<PlayerEvaluationDetailModel> GetPlayerEvaluationDetail(int tryoutId, int requestingUserId, int activityGroupId = 0);
        void GetPlayerEvaluationByActivityIdJson(ref PlayerEvaluationByActivityIdInputModel model);
        //GetPlayerLatestEvaluation
        void PublicEventEmailInvitationJoin(string userEmail, string eventGuid, int? eventId);
        void GetPublicEventId(string userEmail, out Int64 id);
        bool CheckIfProgramTemplateExists(int eventMetaId, int requestingUserId);
        void TryoutPlayerDelete(int requestingUserId, int tryoutId, ref string msgType, ref string msgText);
        TryoutPlayerNotificationModel GetTryoutPlayerDataForNotification(int tryoutId, int requestingUserId);
        int? GetTryoutId(int eventMetaId, int userId, int requestingUserId);
        DateTime? SetPlayerActivityMeasurementComplete(int requestingUserId, int tryoutId, bool isComplete, ref string msgType, ref string msgText, int? userId = 0);
        List<int> GetPlayerActivityGroups(int tryoutId, int requestingUserId);
        void PlayerActivityMeasurementDelete(int requestingUserId, int tryoutId, int pbTemplateActivityId, int activitySetId, ref string msgType, ref string msgText);
        void PlayerActivityMeasurementDeleteUseSetFalse(int requestingUserId, int tryoutId, int pbTemplateActivityId, ref string msgType, ref string msgText);
        void SetPlayerProgramSkip(int requestingUserId, int tryoutId, bool skip, ref string msgType, ref string msgText);
        void SetPlayerActivitySkip(int requestingUserId, int tryoutId, int pbTemplateActivityId, string actionType, ref string msgType, ref string msgText, int? userId = 0);
        void PlayerActivitySetAsComplete(int requestingUserId, int tryoutId, int pbTemplateActivityId, bool isComplete, ref string msgType, ref string msgText, int? userId = 0);
        void PlayerActivityGroupSetAsComplete(int requestingUserId, int tryoutId, int activityGroupId, bool isComplete, ref string msgType, ref string msgText, int? userId = 0);

        List<EventCoachAttendanceGetModel> GetEventCoachAttendances(int eventMetaId, int requestingUserId);
        //To get EventMetaId for Reminders
        List<EventMetaReminderModel> GetEventListForReminder();
        List<EventMetaReminderUserModel> GetEventMetaReminderUsers(long eventMetaId);
        void ReminderLogUpdate(long eventMetaId);
        string GetEventLocation(long eventMetaId);
        void DeleteEventProgramActivityMeasurement(long eventMetaId, int requestingUserId, ref string msgType, ref string msgText);
        string GetEventDateText(EventDetailsViewModel model);
        string GetEventDateTextByEventDetailModel(EventDetailModel model);
        string[] GetEventDateTimeText(EventDetailsViewModel model);
        string[] GetEventDateTimeTextByEventDetailModel(EventDetailModel model);
        EventGeneralSettingsModel GetEventSettings(int eventMetaId, int requestingUserId);
        EventDateTimeRangeModel GetEventDateTimeModel(EventDetailsViewModel model);
        EventFeeOutputModel GetEventFee(int userId, Int64 eventMetaId, string couponCode, ref string msgType, ref string msgText);
        EventFeeOutputModel GetMultipleEventFee(int userId, string eventMetaIds, string couponCode, ref string msgType, ref string msgText);
        List<OrgAdminUserId> GetOrgAdmins(int organizationId);
        List<EventCoachGetListModel> GetEventCoachList(EventCoachGetListInputModel input);

        List<NotificationCoachGetListModel> GetEventCoachListtByNotificationCode(EventCoachGetListByNotificationCodeInputModel input);

        void UnScheduleReservationFromEvent(Int64 value, int userId, ref string msgType, ref string msgText);
        void GetOverallAverageEvalScore(int tryoutid, int userId, ref string OverallAverageEvalScore, ref string msgType, ref string msgText);

        List<UserListModel> EventAttendeesGetUsers(Int64? eventMetaId, int? requestingUserId);

        List<OrgSeasonExpireReminderModel> GetOrgSeasonExpireListForReminder();
        void GetPaymentStatusOfEventByUserId(int userId, int eventMetaId, ref string PaymentStatusName);
        PlayersForEventPaginationModel PlayersForEventPagination(PlayersForEventGetInputModel model);
        PlayerLatestSurveyModel_Pagination GetPlayerSurveyList(ref PlayerSurvey_SpInput spInput);
    }

    public class TaskService : ITaskService
    {
        private readonly PPNContextSp _ppnStoredProcs;
        public TaskService()
        {
            _ppnStoredProcs = new PPNContextSp();
        }

        //Save Attendance
        private readonly StoredProc _saveAttendance = new StoredProc("[sp.EventAttendance]");
        //Returns id to check whether user is invited to event or not
        private readonly StoredProc _isInvitedCall = new StoredProc("[sp.IsInvited]");
        // Returns the Attending Flag
        // Get Coach list
        private readonly StoredProc _coachModel = new StoredProc("[sp.OrganizationCoach.Get]", typeof(CoachModel));
        // Get Event Status
        private readonly StoredProc _eventStatus = new StoredProc("[sp.EventStatus.Get]", typeof(EventStatus));
        // Get associated Invitees list
        // Get invitees associated to a particular event
        private readonly StoredProc _particularEventInvitees = new StoredProc("[sp.EventAttendees.GetJSON]");
        // Get invitees IDs for event notification

        private readonly StoredProc _getEventInviteesDetails = new StoredProc("[sp.EventInviteesList.Get]", typeof(EventInviteesDetailModel));
        private readonly StoredProc _getEventInviteesDetailsGameRoster = new StoredProc("[sp.EventInviteesListForGameRoster.Get]", typeof(EventInviteesDetailModel));

        //private readonly StoredProc _initEventsList = new StoredProc("[sp.EventMeta.Get_v3]", typeof(InitEventViewModel));
        private readonly StoredProc _eventDetailByIdSp = new StoredProc("[sp.EventMeta.GetDetail]", typeof(EventDetailModel));
        private readonly StoredProc _eventNoteList = new StoredProc("[sp.EventNotes.Get]", typeof(NotesModel));
        private readonly StoredProc _eventUnSubscribe = new StoredProc("[sp.EventUnSubscribe.Get]", typeof(EventUnSubscribeModel));

        //new 7/1/2015 
        // Get Program Template
        private readonly StoredProc<ProgramTemplateGetInput> _programTemplateGetInputGetSp = new StoredProc<ProgramTemplateGetInput>(typeof(ProgramTemplateModel)).HasName("[PB.ProgramTemplate.Get]");

        private readonly StoredProc<TryoutPlayerModelGetInput> _tryoutPlayerModelGetInputGetSp = new StoredProc<TryoutPlayerModelGetInput>(typeof(TryoutPlayerModel), typeof(Pagination)).HasName("[sp.TryoutPlayer.Get_V2]");

        private readonly StoredProc<TryoutPlayerModelUpdate> _tryoutPlayerModelUpdateSp = new StoredProc<TryoutPlayerModelUpdate>().HasName("[sp.TryoutPlayer.Update_V2]");

        private readonly StoredProc<TryoutInvitationUpdateModel> _updateTryoutInvitationSp = new StoredProc<TryoutInvitationUpdateModel>().HasName("[sp.TryoutPlayer.AcceptOrJoinTryout]");

        public List<SeasonTeamCoachNotification> GetPlayerSeasonTeamCoaches(int playerUserId, int? sportsId)
        {
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@UserId", playerUserId);
            p[1] = new SqlParameter("@SportsId", sportsId);
            var sp = new StoredProc("[sp.MyTeamsCoaches.Get]", typeof(SeasonTeamCoachNotification));
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<SeasonTeamCoachNotification>();
        }
        public List<PlayerTeamAndAdminCoachNotification> GetPlayerTeamCoachAndAdmins(int playerUserId, int? sportsId = null, bool showAdminCoaches = true)
        {
            var p = new SqlParameter[3];
            p[0] = new SqlParameter("@UserId", playerUserId);
            p[1] = new SqlParameter("@SportsId", sportsId);
            p[2] = new SqlParameter("@ShowAdminCoaches", showAdminCoaches);
            var sp = new StoredProc("[sp.PlayerTeamAndAdminCoaches.GetForNotification]", typeof(PlayerTeamAndAdminCoachNotification));
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<PlayerTeamAndAdminCoachNotification>();
        }
        public List<UnAvailableNotifEntModel> GetCoachesForUnavailableEvent(int userId, DateTime unavailableFrom, DateTime unavailableTo)
        {
            var p = new SqlParameter[3];
            p[0] = new SqlParameter("@UserId", userId);
            p[1] = new SqlParameter("@UnAvailableFrom", unavailableFrom);
            p[2] = new SqlParameter("@UnAvailableTo", unavailableTo);

            var sp = new StoredProc("[sp.MyOrganizationCoachesForAbsentEvent.Get]", typeof(UnAvailableNotifEntModel));
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<UnAvailableNotifEntModel>();
        }
        public TeamAndPlayerPaginationModel GetTeamAndPlayerPagination(TeamAndPlayerPaginationInputModel model)
        {
            var sp = new StoredProc<TeamAndPlayerPaginationInputModel>(typeof(TeamAndPlayerModel), typeof(Pagination)).HasName("[sp.TeamAndPlayer.Get]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItem = null;
            if (paginationList.Count > 0) { paginationItem = paginationList[0]; }
            var result = new TeamAndPlayerPaginationModel { TeamAndPlayers = rl.ToList<TeamAndPlayerModel>(), Pagination = paginationItem };
            return result;
        }


        public PlayersForEventPaginationModel PlayersForEventPagination(PlayersForEventGetInputModel model)
        {
            var sp = new StoredProc<PlayersForEventGetInputModel>(typeof(PlayersForEventModel), typeof(Pagination)).HasName("[sp.PlayersForEvent.Get]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItem = null;
            if (paginationList.Count > 0) { paginationItem = paginationList[0]; }
            var result = new PlayersForEventPaginationModel { PlayersForEventLst = rl.ToList<PlayersForEventModel>(), Pagination = paginationItem };
            return result;
        }

        public IList<CoachModel> GetCoach(int id = 0, int seasonId = 0)
        {
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@OrganizationId", id);
            p[1] = new SqlParameter("@SeasonId", seasonId);
            var data = _ppnStoredProcs.ExecSp(_coachModel, p);
            return data.ToList<CoachModel>();
        }

        public IList<EventStatus> GetEventStatuses()
        {
            var data = _ppnStoredProcs.ExecSp(_eventStatus);
            return data.ToList<EventStatus>();
        }

        public EventAttendanceGetModel GetEventInviteesForAttendance(int eventMetaId, int requestingUserId, bool includeAllInvitees, string rootUrl = "")
        {
            var inviteesForAttendanceSp = new StoredProc("[sp.EventMeta.InviteesList]", typeof(EventAttendance));

            var p = new SqlParameter[5];
            p[0] = new SqlParameter("@eventMetaId", eventMetaId);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[2] = new SqlParameter("@IncludeAllInvitees", includeAllInvitees);

            p[3] = new SqlParameter("@RootURL", rootUrl);
            p[4] = new SqlParameter("@AllowEdit", SqlDbType.Bit) { Direction = ParameterDirection.Output };

            var data = _ppnStoredProcs.ExecSp(inviteesForAttendanceSp, p);
            var result = new EventAttendanceGetModel
            {
                AllowEdit = Boolean.Parse(p[4].Value.ToString()),
                EventAttendance = data.ToList<EventAttendance>()
            };

            return result;
        }

        public EventAttendanceGetModelNew GetEventInviteesForAttendanceNew(int eventMetaId, int requestingUserId, bool includeAllInvitees, string rootUrl = "", string acceptType = "")
        {
            var inviteesForAttendanceSp = new StoredProc("[sp.EventMeta.InviteesList_v2]", typeof(EventAttendanceNew));

            var p = new SqlParameter[6];
            p[0] = new SqlParameter("@eventMetaId", eventMetaId);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[2] = new SqlParameter("@IncludeAllInvitees", includeAllInvitees);
            p[3] = new SqlParameter("@AcceptType", acceptType);
            p[4] = new SqlParameter("@RootURL", rootUrl);
            p[5] = new SqlParameter("@AllowEdit", SqlDbType.Bit) { Direction = ParameterDirection.Output };

            var data = _ppnStoredProcs.ExecSp(inviteesForAttendanceSp, p);
            var result = new EventAttendanceGetModelNew
            {
                AllowEdit = Boolean.Parse(p[5].Value.ToString()),
                EventAttendance = data.ToList<EventAttendanceNew>()
            };

            return result;
        }
        public void SaveEventAttendance(int eventMetaId, int requestingUserId, string attendeesXml, ref string msgType, ref string msgText)
        {
            var saveAttendanceSp = new StoredProc("[sp.EventMeta.SaveAttendancelist]");

            var p = new SqlParameter[5];
            p[0] = new SqlParameter("@eventMetaId", eventMetaId);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[2] = new SqlParameter("@AttendeesXML", attendeesXml);
            p[3] = new SqlParameter("@MsgType", SqlDbType.VarChar, 20) { Direction = ParameterDirection.Output };
            p[4] = new SqlParameter("@MsgText", SqlDbType.VarChar, 500) { Direction = ParameterDirection.Output };

            _ppnStoredProcs.ExecSp(saveAttendanceSp, p);
            msgType = p[3].Value.ToString();
            msgText = p[4].Value.ToString();
        }

        public void SaveCoachAttendanceList(CoachAttendanceSaveModel model, int requestingUserId, ref string msgType, ref string msgText)
        {
            var saveCoachAttendanceSp = new StoredProc("[sp.EventCoachAttendance.Update]");

            var p = new SqlParameter[5];
            p[0] = new SqlParameter("@eventMetaId", model.EventMetaId);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[2] = new SqlParameter("@CoachIds", model.AttendanceList);
            p[3] = new SqlParameter("@MsgType", SqlDbType.VarChar, 20) { Direction = ParameterDirection.Output };
            p[4] = new SqlParameter("@MsgText", SqlDbType.VarChar, 500) { Direction = ParameterDirection.Output };

            _ppnStoredProcs.ExecSp(saveCoachAttendanceSp, p);
            msgType = p[3].Value.ToString();
            msgText = p[4].Value.ToString();
        }
        public void SubscribeEvent(int requestingUserId, string unSubscribeId, ref string msgType, ref string msgText)
        {
            var subScribeEvent = new StoredProc("[sp.EventUnSubscribe.Update]");

            var p = new SqlParameter[4];
            p[0] = new SqlParameter("@UserId", requestingUserId);
            p[1] = new SqlParameter("@EventUnSubscribeIds", unSubscribeId);
            p[2] = new SqlParameter("@MsgType", SqlDbType.VarChar, 20) { Direction = ParameterDirection.Output };
            p[3] = new SqlParameter("@MsgText", SqlDbType.VarChar, 500) { Direction = ParameterDirection.Output };
            _ppnStoredProcs.ExecSp(subScribeEvent, p);
            msgType = p[2].Value.ToString();
            msgText = p[3].Value.ToString();
        }

        public EventDetailOutputModel GetEventDetail(ref EventDetailGetModel model)
        {
            var sp = new StoredProc<EventDetailGetModel>(typeof(EventDetailOutputModel), typeof(EventListModel), typeof(InviteeModel), typeof(DiscountSelectModel)).HasName("[sp.EventMeta.GetDetail]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            var output = rl.ToList<EventDetailOutputModel>().FirstOrDefault();
            if (output != null)
            {
                output.EventList = rl.ToList<EventListModel>().ToList();
                output.Invitees = rl.ToList<InviteeModel>().ToList();
                output.DiscountList = rl.ToList<DiscountSelectModel>().ToList();
            }
            return output;


        }

        public EventDetailModel GetEventDetailById(Int64 eventMetaId, int userId, int ownerOrganizationId, string timeZoneIdentifier, bool overrideByEventTimeZone, string eventGuid = null,int? requestingUserId=null)
        {
            if (requestingUserId == 0)
            {
                requestingUserId = userId;
            }

            var p = new SqlParameter[7];
            p[0] = new SqlParameter("@EventMetaId", eventMetaId);
            p[1] = new SqlParameter("@UserID", userId);
            p[2] = new SqlParameter("@OwnerOrganizationId", ownerOrganizationId);
            p[3] = new SqlParameter("@TimeZoneIdentifier", timeZoneIdentifier);
            p[4] = new SqlParameter("@OverrideByEventTimeZone", overrideByEventTimeZone);
            p[5] = new SqlParameter("@EventGuid", eventGuid);
           p[6] = new SqlParameter("@RequestingUserId", requestingUserId);

            var data = _ppnStoredProcs.ExecSp(_eventDetailByIdSp, p);
            return data.ToList<EventDetailModel>().FirstOrDefault();
        }

        public List<EventDetailModelForTemplate> GetMultipleEventDetail(Int64[] eventMetaIds, int userId, string rootUrl = "")
        {
            var multipleEventDetailSp = new StoredProc("[sp.MultipleEventMeta.GetDetail]", typeof(EventDetailModelForTemplate));

            var p = new SqlParameter[3];
            p[0] = new SqlParameter("@EventMetaIds", string.Join(",", eventMetaIds));
            p[1] = new SqlParameter("@RequestingUserID", userId);
            p[2] = new SqlParameter("@RootURL", rootUrl);

            var data = _ppnStoredProcs.ExecSp(multipleEventDetailSp, p);
            return data.ToList<EventDetailModelForTemplate>();
        }

        public IEnumerable<EventEmailInvitationModel> GetEventEmailInvitationWithNoEventUnsubscribed(EventEmailInvitationGetInput model)
        {
            var sp = new StoredProc<EventEmailInvitationGetInput>(typeof(EventEmailInvitationModel)).HasName("[sp.EventEmailInvitation.Get]");
            var data = _ppnStoredProcs.ExecSp(sp, model);
            return data.ToList<EventEmailInvitationModel>();
        }

        public IEnumerable<EventInviteesDetailModel> GetEventInviteesDetails(Int64 eventMetaId, int userId)
        {
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@EventMetaId", eventMetaId);
            p[1] = new SqlParameter("@RequestingUserId", userId);

            //  _ppnStoredProcs = new PPNContextSp();
            var data = _ppnStoredProcs.ExecSp(_getEventInviteesDetails, 360, p);

            // _ppnStoredProcs.ExecSp(spEventUpdate, 360, model); // 240 = timeout

            return data.ToList<EventInviteesDetailModel>();

        }

        public IEnumerable<EventInviteesDetailModel> GetEventInviteesDetails_GameRoster(Int64 eventMetaId, int userId)
        {
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@EventMetaId", eventMetaId);
            p[1] = new SqlParameter("@RequestingUserId", userId);
            var data = _ppnStoredProcs.ExecSp(_getEventInviteesDetailsGameRoster, p);
            return data.ToList<EventInviteesDetailModel>();
        }

        public IList<EventListGetModel> GetUserSignedUpEvents(UserSignedUpEventsParam model)
        {
            var sp = new StoredProc<UserSignedUpEventsParam>(typeof(EventListGetModel)).HasName("[sp.UserSignedupEvents.get]");
            var data = _ppnStoredProcs.ExecSp(sp, model);
            return data.ToList<EventListGetModel>();
        }

        public IList<EventListGetModel> GetEventTitleList(string txtSearchVal, int userId, string eventTypeName, int organizationId, string userTimeZone, int seasonId, string programTypeName = "")
        {
            var p = new SqlParameter[7];
            p[0] = new SqlParameter("@UserId", userId);
            p[1] = new SqlParameter("@OwnerOrganizationId", organizationId);
            p[2] = new SqlParameter("@EventTitle", txtSearchVal);
            p[3] = new SqlParameter("@TimeZoneIdentifier", userTimeZone);
            p[4] = new SqlParameter("@EventTypeName", eventTypeName);
            p[5] = new SqlParameter("@ProgramTypeName", programTypeName);
            p[6] = new SqlParameter("@SeasonId", seasonId);

            var eventTitleList = new StoredProc("[sp.EventTitleList.Get]", typeof(EventListGetModel));
            var data = _ppnStoredProcs.ExecSp(eventTitleList, 240, p);
            return data.ToList<EventListGetModel>();
        }

        //sEvent Note
        public IList<NotesModel> GetEventNoteList(int eventMeataId, int userId, string userTimeZone)
        {
            var p = new SqlParameter[3];
            p[0] = new SqlParameter("@EventMetaId", eventMeataId);
            p[1] = new SqlParameter("@RequestingUserId", userId);
            p[2] = new SqlParameter("@TimeZoneIdentifier", userTimeZone);
            var data = _ppnStoredProcs.ExecSp(_eventNoteList, p);
            return data.ToList<NotesModel>();
        }

        //sEvent UnSubscribe List
        public IList<EventUnSubscribeModel> GetUnSubscribeList(int userId, string userTimeZone)
        {
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@UserId", userId);
            // p[1] = new SqlParameter("@TimeZoneIdentifier", UserTimeZone);
            var data = _ppnStoredProcs.ExecSp(_eventUnSubscribe, p);
            return data.ToList<EventUnSubscribeModel>();
        }


        public void EventSignupUpdate(ref EventSignUpInputModel model)
        {

            var sp = new StoredProc<EventSignUpInputModel>().HasName("[sp.EventSignUp.Update]");
            _ppnStoredProcs.ExecSp(sp, model);

        }

        public void MultipleEventSignupUpdate(MultipleSignupInputModel model, ref string msgType, ref string msgText)
        {
            var signupEventSp = new StoredProc("[sp.MultipleEventSignUp.Update]");
            if (msgType == null) throw new ArgumentNullException("msgType");
            if (msgText == null) throw new ArgumentNullException("msgText");
            var p = new SqlParameter[6];
            p[0] = new SqlParameter("@EventMetaIds", string.Join(",", model.EventMetaIds));
            p[1] = new SqlParameter("@UserId", model.UserId);
            p[2] = new SqlParameter("@AcceptType", model.AcceptType);
            p[3] = new SqlParameter("@MsgType", SqlDbType.VarChar, 10) { Direction = ParameterDirection.Output };
            p[4] = new SqlParameter("@MsgText", SqlDbType.VarChar, 200) { Direction = ParameterDirection.Output };
            p[5] = new SqlParameter("@RequestingUserId", model.RequestingUserId);
            _ppnStoredProcs.ExecSp(signupEventSp, 240, p);              // 240 = timeout
            msgType = p[3].Value.ToString();
            msgText = p[4].Value.ToString();
        }

        public void EventUnsign(SignupCancelRequest model, ref bool isSignUpCase, ref string msgType, ref string msgText)
        {
            if (msgType == null) throw new ArgumentNullException("msgType");
            if (msgText == null) throw new ArgumentNullException("msgText");
            var p = new SqlParameter[5];
            p[0] = new SqlParameter("@EventMetaId", model.EventMetaId);
            p[1] = new SqlParameter("@UserId", model.UserId);
            p[2] = new SqlParameter("@MsgType", SqlDbType.VarChar, 30) { Direction = ParameterDirection.Output };
            p[3] = new SqlParameter("@MsgText", SqlDbType.VarChar, 900) { Direction = ParameterDirection.Output };
            p[4] = new SqlParameter("@IsSignUpCase", SqlDbType.Bit) { Direction = ParameterDirection.Output };
            var sp = new StoredProc("[sp.EventUnsign.Update]");
            _ppnStoredProcs.ExecSp(sp, p);
            msgType = p[2].Value.ToString();
            msgText = p[3].Value.ToString();
            bool.TryParse(p[4].Value.ToString(), out isSignUpCase);
        }

        public void EventUnsign(MultipleSignupCancelRequest model, ref bool isSignUpCase, ref string msgType, ref string msgText)
        {
            if (msgType == null) throw new ArgumentNullException("msgType");
            if (msgText == null) throw new ArgumentNullException("msgText");
            var p = new SqlParameter[5];
            p[0] = new SqlParameter("@EventMetaIds", string.Join(",", model.EventMetaIds));
            p[1] = new SqlParameter("@UserId", model.UserId);
            p[2] = new SqlParameter("@MsgType", SqlDbType.VarChar, 30) { Direction = ParameterDirection.Output };
            p[3] = new SqlParameter("@MsgText", SqlDbType.VarChar, 900) { Direction = ParameterDirection.Output };
            p[4] = new SqlParameter("@IsSignUpCase", SqlDbType.Bit) { Direction = ParameterDirection.Output };
            var sp = new StoredProc("[sp.MultipleEventUnsign.Update]");
            _ppnStoredProcs.ExecSp(sp, p);
            msgType = p[2].Value.ToString();
            msgText = p[3].Value.ToString();
            bool.TryParse(p[4].Value.ToString(), out isSignUpCase);
        }

        public void SaveAttendanceList(dynamic model, ref string msgType, ref string msgText)
        {
            if (msgType == null) throw new ArgumentNullException("msgType");
            if (msgText == null) throw new ArgumentNullException("msgText");
            var p = new SqlParameter[5];
            p[0] = new SqlParameter("@EventMetaId", model.EventMetaId);
            p[1] = new SqlParameter("@RequestingUserId", model.UserId);
            p[2] = new SqlParameter("@UserId", model.AttendanceList);
            p[3] = new SqlParameter("@MsgType", SqlDbType.VarChar, 10) { Direction = ParameterDirection.Output };
            p[4] = new SqlParameter("@MsgText", SqlDbType.VarChar, 200) { Direction = ParameterDirection.Output };
            _ppnStoredProcs.ExecSp(_saveAttendance, p);
            msgType = p[3].Value.ToString();
            msgText = p[4].Value.ToString();
        }

        public void GetParticularEventAttendees(dynamic model, ref string lookupJson, string lookupFor = "ALL", string userTimeZone = "")
        {
            if (lookupJson == null) throw new ArgumentNullException("lookupJson");
            var p = new SqlParameter[5];
            p[0] = new SqlParameter("@EventMetaId", model.EventMetaId);
            p[1] = new SqlParameter("@RequestingUserId", model.UserId);
            p[2] = new SqlParameter("@LookupForCSV", lookupFor);
            p[3] = new SqlParameter("@LookupJSON", SqlDbType.VarChar, 80000000)
            {
                Direction = ParameterDirection.Output
            };
            p[4] = new SqlParameter("@TimeZoneIdentifier", userTimeZone);
            _ppnStoredProcs.ExecSp(_particularEventInvitees, p);
            lookupJson = p[3].Value.ToString();
        }

        public List<EventCoachAttendanceGetModel> GetEventCoachAttendances(int eventMetaId, int requestingUserId)
        {
            var spEventCoachesAttendance = new StoredProc("[sp.EventCoachAttendance.Get]", typeof(EventCoachAttendanceGetModel));
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@EventMetaId", eventMetaId);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            var data = _ppnStoredProcs.ExecSp(spEventCoachesAttendance, p);
            return data.ToList<EventCoachAttendanceGetModel>();
        }


        public void WhoShouldBeAllowedSignup(ref int result, dynamic model)
        {
            var p = new SqlParameter[3];
            p[0] = new SqlParameter("@EventMetaId", model.EventMetaId);
            p[1] = new SqlParameter("@UserId", model.UserId);
            p[2] = new SqlParameter("@InviteeId", SqlDbType.Int)
            {
                Direction = ParameterDirection.Output
            };
            _ppnStoredProcs.ExecSp(_isInvitedCall, p);
            result = p[2].Value.ToString() != "" ? Int32.Parse(p[2].Value.ToString()) : 0;
        }

        #region Program, Tryout and Evaluation
        public void SaveProgramEvent(EventSaveInputModel model, ref string msgType, ref string msgText, ref string returnPrimaryId,
            ref string returnGuid)
        {



            if (msgType == null) throw new ArgumentNullException("msgType");
            var spEventUpdate = new StoredProc<EventSaveInputModel>().HasName("[sp.RecurrenceEvent.Save]");
            _ppnStoredProcs.ExecSp(spEventUpdate, 360, model); // 240 = timeout
            msgType = model.MsgType;
            msgText = model.MsgText;
            if (model.ReturnGUID != null)
            {
                returnGuid = model.ReturnGUID;
            }
            if (model.ReturnPrimaryID != null)
            {
                returnPrimaryId = model.ReturnPrimaryID;
            }

        }

        public void SaveProgramEventMob(EventSaveInputModelMob model, ref string msgType, ref string msgText, ref string returnPrimaryId,
           ref string returnGuid)
        {

            if (msgType == null) throw new ArgumentNullException("msgType");
            var spEventUpdate = new StoredProc<EventSaveInputModelMob>().HasName("[sp.EventMeta.MobileUpdate]");
            _ppnStoredProcs.ExecSp(spEventUpdate, 360, model); // 240 = timeout
            msgType = model.MsgType;
            msgText = model.MsgText;
            if (model.ReturnGUID != null)
            {
                returnGuid = model.ReturnGUID;
            }
            if (model.ReturnPrimaryID != null)
            {
                returnPrimaryId = model.ReturnPrimaryID;
            }

        }

        public void RescheduleEvent(EventRescheduledModel model, int requestingUserId, ref string msgType, ref string msgText)
        {
            var p = new SqlParameter[7];
            p[0] = new SqlParameter("@EventMetaId", model.EventMetaId);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[2] = new SqlParameter("@StartDate", model.StartDate);
            p[3] = new SqlParameter("@EndDate", model.EndDate);
            p[4] = new SqlParameter("@EventTimeZone", model.EventTimeZone);
            p[5] = new SqlParameter("@MsgType", SqlDbType.VarChar, 10) { Direction = ParameterDirection.Output };
            p[6] = new SqlParameter("@MsgText", SqlDbType.VarChar, 100) { Direction = ParameterDirection.Output };
            var sp = new StoredProc("[sp.EventMeta.Reschedule]");
            _ppnStoredProcs.ExecSp(sp, p);
            msgType = p[5].Value.ToString();
            msgText = p[6].Value.ToString();
        }

        public IList<EventListGetModel> GetEventList(EventListFilterParametersModel model)
        {
            var spGetEventProgramList = new StoredProc<EventListFilterParametersModel>(typeof(EventListGetModel)).HasName("[sp.EventMeta.GetList]");
            var data = _ppnStoredProcs.ExecSp(spGetEventProgramList, 240, model); // 240 = timeout
            return data.ToList<EventListGetModel>();
        }

        public IList<EventCountListGetModel> GetEventCountsList(EventListCountsFilterParametersModel model)
        {
            var sp = new StoredProc<EventListCountsFilterParametersModel>(typeof(EventCountListGetModel)).HasName("[sp.EventMetaGetList.Cnt]");
            var data = _ppnStoredProcs.ExecSp(sp, 240, model);
            return data.ToList<EventCountListGetModel>();
        }



        public IList<EventListGetModel> GetEventProgramListExceptTryout(EventProgramFilterParametersModel model)
        {
            var spGetEventProgramList = new StoredProc<EventProgramFilterParametersModel>(typeof(EventListGetModel)).HasName("[sp.EventMeta.GetProgramListExceptTryout]");
            var data = _ppnStoredProcs.ExecSp(spGetEventProgramList, 240, model);
            return data.ToList<EventListGetModel>();
        }

        /// <summary>
        /// Get program type lookup based on Requesting UserId
        /// </summary>
        /// <returns></returns>
        public List<ProgramTypeModel> GetProgramTypeLookUp(int requestingUserId)
        {
            var getProgramTypeSp = new StoredProc("[sp.ProgramType.Get]", typeof(ProgramTypeModel));
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@RequestingUserId", requestingUserId);
            var data = _ppnStoredProcs.ExecSp(getProgramTypeSp, p);
            return data.ToList<ProgramTypeModel>();
        }

        public List<ProgramTemplateModel> GetProgramTemplateLookUp(ProgramTemplateGetInput model)
        {
            var rl = _ppnStoredProcs.ExecSp(_programTemplateGetInputGetSp, model);
            return rl.ToList<ProgramTemplateModel>();
        }

        public object GetTryoutPlayer(TryoutPlayerModelGetInput model)
        {
            var rl = _ppnStoredProcs.ExecSp(_tryoutPlayerModelGetInputGetSp, model);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItem = null;
            if (paginationList.Count > 0) { paginationItem = paginationList[0]; }
            var result = new { TryoutPlayers = rl.ToList<TryoutPlayerModel>(), Pagination = paginationItem };
            return result;
        }

        public TryoutPlayerDetailModel GetTryoutPlayerDetail(int tryoutId, int requestingUserId, string rootUrl)
        {
            var p = new SqlParameter[3];
            p[0] = new SqlParameter("@TryoutId", tryoutId);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[2] = new SqlParameter("@RootUrl", rootUrl);
            var sb = new StoredProc("[sp.TryoutPlayer.GetDetail]", typeof(TryoutPlayerDetailModel));
            var result = _ppnStoredProcs.ExecSp(sb, p);
            return result.ToList<TryoutPlayerDetailModel>().FirstOrDefault();
        }
        public TryoutProfessionalInfo GetTryoutProfessionalInfo(int tryoutId, int requestingUserId, string rootUrl)
        {
            var p = new SqlParameter[3];
            p[0] = new SqlParameter("@TryoutId", tryoutId);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[2] = new SqlParameter("@RootUrl", rootUrl);

            var sb = new StoredProc("[PB.TryoutPlayer.GetProfessionalDetail]", typeof(TryoutProfessionalInfo));
            var result = _ppnStoredProcs.ExecSp(sb, p);
            return result.ToList<TryoutProfessionalInfo>().FirstOrDefault();
        }
        public void TryoutPlayerUpdate(ref TryoutPlayerModelUpdate model)
        {
            _ppnStoredProcs.ExecSp(_tryoutPlayerModelUpdateSp, model);
        }
        public void UpdateTryoutInvitation(ref TryoutInvitationUpdateModel tryoutInvitation)
        {
            _ppnStoredProcs.ExecSp(_updateTryoutInvitationSp, tryoutInvitation);
        }
        public void PlayerActivityMeasurementUpdate(int requestingUserId, int tryoutId, string activityMeasurementXml,
            string activityNote, ref string msgType, ref string msgText)
        {
            if (msgType == null) throw new ArgumentNullException("msgType");
            var p = new SqlParameter[6];
            p[0] = new SqlParameter("@TryoutId", tryoutId);
            p[1] = new SqlParameter("@ActivityNote", activityNote);
            p[2] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[3] = new SqlParameter("@ActivityMeasurementXML", activityMeasurementXml);
            p[4] = new SqlParameter("@MsgType", SqlDbType.VarChar, 50)
            {
                Direction = ParameterDirection.Output
            };
            p[5] = new SqlParameter("@MsgText", SqlDbType.VarChar, 200)
            {
                Direction = ParameterDirection.Output
            };
            var sb = new StoredProc("[PB.PlayerActivityMeasurement.Update]");
            _ppnStoredProcs.ExecSp(sb, p);
            msgType = p[4].Value.ToString();
            msgText = p[5].Value.ToString();
        }

        public PlayerLatestEvaluationModel GetPlayerLatestEvaluation(int requestingUserId, int userId, bool isOffered, string timeZone)
        {
            var p = new SqlParameter[4];
            p[0] = new SqlParameter("@UserId", userId);
            p[1] = new SqlParameter("@IsOffered", 0);
            p[2] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[3] = new SqlParameter("@TimeZone", timeZone);
            var sb = new StoredProc("[PB.PlayerLatestEvaluation.Get]", typeof(PlayerLatestEvaluationModel));
            var result = _ppnStoredProcs.ExecSp(sb, p);
            return result.ToList<PlayerLatestEvaluationModel>().FirstOrDefault();
        }

        public PlayerLatestEvaluationModel_Pagination GetPlayerEvaluationList(ref PlayerEval_SpInput spInput)
        {
            var sp = new StoredProc<PlayerEval_SpInput>(typeof(PlayerLatestEvaluationModel), typeof(Pagination)).HasName("[PB.PlayerAllEvaluation.Get]");

            var rl = _ppnStoredProcs.ExecSp(sp, spInput);
            var result = new PlayerLatestEvaluationModel_Pagination
            {
                PlayerLatestEvaluationModel = rl.ToList<PlayerLatestEvaluationModel>(),
                pagination = rl.ToList<Pagination>().FirstOrDefault()
            };
            return result;
        }

        public PlayerLatestSurveyModel_Pagination GetPlayerSurveyList(ref PlayerSurvey_SpInput spInput)
        {
            var sp = new StoredProc<PlayerSurvey_SpInput>(typeof(PlayerSurveyEventList), typeof(Pagination)).HasName("[PB.PlayerAllSurvey.Get]");

            var rl = _ppnStoredProcs.ExecSp(sp, spInput);
            var result = new PlayerLatestSurveyModel_Pagination
            {
                PlayerLatestSurveyModel = rl.ToList<PlayerSurveyEventList>(),
                pagination = rl.ToList<Pagination>().FirstOrDefault()
            };
            return result;
        }

        public void GetPaymentStatusOfEventByUserId (int userId, int eventMetaId, ref string PaymentStatusName)
        {
            var p = new SqlParameter[3];
            p[0] = new SqlParameter("@UserId", userId);
            p[1] = new SqlParameter("@EventMetaId", eventMetaId);
            p[2] = new SqlParameter("@PaymentStatusName", SqlDbType.VarChar, 100) { Direction = ParameterDirection.Output };
            var sb = new StoredProc("[sp.GetPaymentStatusOfEventByUserId]");
            _ppnStoredProcs.ExecSp(sb, p);
            PaymentStatusName = p[2].Value.ToString();
        }


        public List<MySelectModel> GetContractStatus(string usedFor)
        {
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@UseFor", usedFor);
            var spLookup = new StoredProc("[sp.TryoutPlayer.GetContractStatusLookup]", typeof(MySelectModel));
            var result = _ppnStoredProcs.ExecSp(spLookup, p);
            return result.ToList<MySelectModel>();
        }

        public string GetPlayerEvaluationJson(int tryoutId, int activityGroupId, int requestingUserId, string rootUrl = "")
        {
            var p = new SqlParameter[5];
            p[0] = new SqlParameter("@TryoutId", tryoutId);
            p[1] = new SqlParameter("@ActivityGroupId", activityGroupId);
            p[2] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[3] = new SqlParameter("@EvaluationOutput", SqlDbType.VarChar, -1)
            {
                Direction = ParameterDirection.Output
            };
            p[4] = new SqlParameter("@RootUrl", rootUrl);

            var sb = new StoredProc("[PB.PlayerEvaluation.Get]");
            _ppnStoredProcs.ExecSp(sb, p);
            return p[3].Value.ToString();
        }

        public void GetPlayerEvaluationByActivityIdJson(ref PlayerEvaluationByActivityIdInputModel model)
        {
            var sp = new StoredProc<PlayerEvaluationByActivityIdInputModel>().HasName("[PB.PlayerEvaluationByActivityId.Get]");
            _ppnStoredProcs.ExecSp(sp, model);

        }

        public void PublicEventEmailInvitationJoin(string userEmail, string eventGuid, int? eventId)
        {
            var p = new SqlParameter[3];
            p[0] = new SqlParameter("@UserEmail", userEmail);
            p[1] = new SqlParameter("@EventGUID", eventGuid);
            p[2] = new SqlParameter("@EventId", eventId);
            var sb = new StoredProc("[sp.PublicEventEmailInvitation.Update]");
            _ppnStoredProcs.ExecSp(sb, p);
        }

        public void GetPublicEventId(string userEmail, out Int64 id)
        {
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@UserEmail", userEmail);
            p[1] = new SqlParameter("@EventId", SqlDbType.Int)
            {
                Direction = ParameterDirection.Output
            };
            var sb = new StoredProc("[sp.PublicLatestEventId.get]");
            _ppnStoredProcs.ExecSp(sb, p);
            id = Convert.ToInt64(p[1].Value);
        }

        public bool CheckIfProgramTemplateExists(int eventMetaId, int requestingUserId)
        {
            var p = new SqlParameter[3];
            p[0] = new SqlParameter("@EventMetaId", eventMetaId);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[2] = new SqlParameter("@HasTemplate", SqlDbType.Bit)
            {
                Direction = ParameterDirection.Output
            };
            var sb = new StoredProc("[sp.PlayerEvaluation.IfProgramTemplateExists]");
            _ppnStoredProcs.ExecSp(sb, p);
            return bool.Parse(p[2].Value.ToString());
        }

        public void TryoutPlayerDelete(int requestingUserId, int tryoutId, ref string msgType, ref string msgText)
        {
            if (msgType == null) throw new ArgumentNullException("msgType");
            var p = new SqlParameter[4];
            p[0] = new SqlParameter("@TryoutId", tryoutId);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[2] = new SqlParameter("@MsgType", SqlDbType.VarChar, 10) { Direction = ParameterDirection.Output };
            p[3] = new SqlParameter("@MsgText", SqlDbType.VarChar, 100) { Direction = ParameterDirection.Output };
            var sb = new StoredProc("[sp.TryoutPlayer.Delete]");
            _ppnStoredProcs.ExecSp(sb, p);
            msgType = p[2].Value.ToString();
            msgText = p[3].Value.ToString();
        }

        public List<PlayerEvaluationDetailModel> GetPlayerEvaluationDetail(int tryoutId, int requestingUserId,
            int activityGroupId = 0)
        {
            var p = new SqlParameter[3];
            p[0] = new SqlParameter("@TryoutId", tryoutId);
            p[1] = new SqlParameter("@ActivityGroupId", activityGroupId);
            p[2] = new SqlParameter("@RequestingUserId", requestingUserId);
            var spLookup = new StoredProc("[PB.PlayerEvaluation.GetDetail]", typeof(PlayerEvaluationDetailModel));
            var result = _ppnStoredProcs.ExecSp(spLookup, p);
            return result.ToList<PlayerEvaluationDetailModel>();
        }

        public TryoutPlayerNotificationModel GetTryoutPlayerDataForNotification(int tryoutId, int requestingUserId)
        {
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@TryoutId", tryoutId);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            var sb = new StoredProc("[sp.TryoutPlayer.GetDataForNotification]", typeof(TryoutPlayerNotificationModel));
            var result = _ppnStoredProcs.ExecSp(sb, p);
            return result.ToList<TryoutPlayerNotificationModel>().FirstOrDefault();
        }

        public int? GetTryoutId(int eventMetaId, int userId, int requestingUserId)
        {
            var p = new SqlParameter[4];
            p[0] = new SqlParameter("@EventMetaId", eventMetaId);
            p[1] = new SqlParameter("@UserId", userId);
            p[2] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[3] = new SqlParameter("@TryoutId", SqlDbType.Int) { Direction = ParameterDirection.Output };
            var sb = new StoredProc("[sp.EventMeta.GetTryoutId]");
            _ppnStoredProcs.ExecSp(sb, p);
            if (p[3].Value == null) return null;
            try
            {
                return int.Parse(p[3].Value.ToString());
            }
            catch (Exception ex)
            {
                return null;
            }

        }

        public DateTime? SetPlayerActivityMeasurementComplete(int requestingUserId, int tryoutId, bool isComplete, ref string msgType, ref string msgText, int? userId = 0)
        {
            if (msgType == null) throw new ArgumentNullException("msgType");
            var p = new SqlParameter[7];
            p[0] = new SqlParameter("@TryoutId", tryoutId);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[2] = new SqlParameter("@MsgType", SqlDbType.VarChar, 10) { Direction = ParameterDirection.Output };
            p[3] = new SqlParameter("@MsgText", SqlDbType.VarChar, 100) { Direction = ParameterDirection.Output };
            p[4] = new SqlParameter("@IsComplete", isComplete);
            p[5] = new SqlParameter("@CompletedDate", SqlDbType.DateTime) { Direction = ParameterDirection.Output };
            p[6] = new SqlParameter("@UserId", userId);

            var sb = new StoredProc("[PB.PlayerActivityMeasurement.SetComplete]");
            _ppnStoredProcs.ExecSp(sb, p);
            msgType = p[2].Value.ToString();
            msgText = p[3].Value.ToString();
            if (p[5].Value != null && p[5].Value.ToString() != "")
            {
                return DateTime.Parse(p[5].Value.ToString());
            }
            return null;
        }

        public List<int> GetPlayerActivityGroups(int tryoutId, int requestingUserId)
        {
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@TryoutId", tryoutId);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            var sb = new StoredProc("[PB.PlayerEvaluationActivityGroups.Get]", typeof(IdList));
            var result = _ppnStoredProcs.ExecSp(sb, p);
            var obj = result.ToList<IdList>();
            return obj.Select(x => x.Id).ToList();
        }

        public void PlayerActivityMeasurementDelete(int requestingUserId, int tryoutId, int pbTemplateActivityId, int activitySetId, ref string msgType, ref string msgText)
        {
            var p = new SqlParameter[6];
            p[0] = new SqlParameter("@TryoutId", tryoutId);
            p[1] = new SqlParameter("@PBTemplateActivityId", pbTemplateActivityId);
            p[2] = new SqlParameter("@PlayerActivitySetId", activitySetId);
            p[3] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[4] = new SqlParameter("@MsgType", SqlDbType.VarChar, 10) { Direction = ParameterDirection.Output };
            p[5] = new SqlParameter("@MsgText", SqlDbType.VarChar, 100) { Direction = ParameterDirection.Output };
            var sp = new StoredProc("[PE.ActivityMeasurementData.Delete]");
            _ppnStoredProcs.ExecSp(sp, p);
            msgType = p[4].Value.ToString();
            msgText = p[5].Value.ToString();
        }

        public void PlayerActivityMeasurementDeleteUseSetFalse(int requestingUserId, int tryoutId, int pbTemplateActivityId, ref string msgType, ref string msgText)
        {
            var p = new SqlParameter[5];
            p[0] = new SqlParameter("@TryoutId", tryoutId);
            p[1] = new SqlParameter("@ProgramTemplateActivityId", pbTemplateActivityId);
            p[2] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[3] = new SqlParameter("@MsgType", SqlDbType.VarChar, 10) { Direction = ParameterDirection.Output };
            p[4] = new SqlParameter("@MsgText", SqlDbType.VarChar, 100) { Direction = ParameterDirection.Output };
            var sp = new StoredProc("[PB.PlayerActivityMeasurement.Delete]");
            _ppnStoredProcs.ExecSp(sp, p);
            msgType = p[3].Value.ToString();
            msgText = p[4].Value.ToString();
        }

        public void SetPlayerProgramSkip(int requestingUserId, int tryoutId, bool skip, ref string msgType, ref string msgText)
        {
            if (msgType == null) throw new ArgumentNullException("msgType");
            var p = new SqlParameter[5];
            p[0] = new SqlParameter("@TryoutId", tryoutId);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[2] = new SqlParameter("@IsProgramSkipped", skip);
            p[3] = new SqlParameter("@MsgType", SqlDbType.VarChar, 10) { Direction = ParameterDirection.Output };
            p[4] = new SqlParameter("@MsgText", SqlDbType.VarChar, 100) { Direction = ParameterDirection.Output };
            var sb = new StoredProc("[PE.PlayerProgramExecute.SetSkip]");
            _ppnStoredProcs.ExecSp(sb, p);
            msgType = p[3].Value.ToString();
            msgText = p[4].Value.ToString();
        }

        public void SetPlayerActivitySkip(int requestingUserId, int tryoutId, int pbTemplateActivityId, string actionType, ref string msgType, ref string msgText, int? userId = 0)
        {
            if (msgType == null) throw new ArgumentNullException("msgType");
            var p = new SqlParameter[7];
            p[0] = new SqlParameter("@ActionType", actionType);
            p[1] = new SqlParameter("@TryoutId", tryoutId);
            p[2] = new SqlParameter("@PBTemplateActivityId", pbTemplateActivityId);
            p[3] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[4] = new SqlParameter("@MsgType", SqlDbType.VarChar, 10) { Direction = ParameterDirection.Output };
            p[5] = new SqlParameter("@MsgText", SqlDbType.VarChar, 100) { Direction = ParameterDirection.Output };
            p[6] = new SqlParameter("@UserId", userId);
            var sb = new StoredProc("[sp.PlayerActivity.Skip]");
            _ppnStoredProcs.ExecSp(sb, p);
            msgType = p[4].Value.ToString();
            msgText = p[5].Value.ToString();
        }

        public void PlayerActivitySetAsComplete(int requestingUserId, int tryoutId, int pbTemplateActivityId, bool isComplete, ref string msgType, ref string msgText, int? userId = 0)
        {
            if (msgType == null) throw new ArgumentNullException("msgType");
            var p = new SqlParameter[7];
            p[0] = new SqlParameter("@TryoutId", tryoutId);
            p[1] = new SqlParameter("@PBTemplateActivityId", pbTemplateActivityId);
            p[2] = new SqlParameter("@IsComplete", isComplete);
            p[3] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[4] = new SqlParameter("@MsgType", SqlDbType.VarChar, 10) { Direction = ParameterDirection.Output };
            p[5] = new SqlParameter("@MsgText", SqlDbType.VarChar, 100) { Direction = ParameterDirection.Output };
            p[6] = new SqlParameter("@UserId", userId);

            var sb = new StoredProc("[sp.PlayerActivity.Complete.Update]");
            _ppnStoredProcs.ExecSp(sb, p);
            msgType = p[4].Value.ToString();
            msgText = p[5].Value.ToString();
        }

        public void PlayerActivityGroupSetAsComplete(int requestingUserId, int tryoutId, int activityGroupId, bool isComplete, ref string msgType, ref string msgText, int? userId = 0)
        {
            if (msgType == null) throw new ArgumentNullException("msgType");
            var p = new SqlParameter[7];
            p[0] = new SqlParameter("@TryoutId", tryoutId);
            p[1] = new SqlParameter("@PBTemplateActivityGroupId", activityGroupId);
            p[2] = new SqlParameter("@IsComplete", isComplete);
            p[3] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[4] = new SqlParameter("@MsgType", SqlDbType.VarChar, 10) { Direction = ParameterDirection.Output };
            p[5] = new SqlParameter("@MsgText", SqlDbType.VarChar, 100) { Direction = ParameterDirection.Output };
            p[6] = new SqlParameter("@UserId", userId);

            var sb = new StoredProc("[sp.PbTemplateActivityGroup.Complete.Update]");
            _ppnStoredProcs.ExecSp(sb, p);
            msgType = p[4].Value.ToString();
            msgText = p[5].Value.ToString();
        }

        #endregion


        //Org Season Expire Case 
        public List<OrgSeasonExpireReminderModel> GetOrgSeasonExpireListForReminder()
        {
            var spGetEventMetaForReminder = new StoredProc("[sp.OrgSeason.GoingtoExpire]", typeof(OrgSeasonExpireReminderModel));
            var result = _ppnStoredProcs.ExecSp(spGetEventMetaForReminder);
            return result.ToList<OrgSeasonExpireReminderModel>();
            //return new List<OrgSeasonExpireReminderModel>();
        }


        //To get EventMetaId for Reminders
        public List<EventMetaReminderModel> GetEventListForReminder()
        {
            var spGetEventMetaForReminder = new StoredProc("[sp.EventMeta.GetListForReminder]", typeof(EventMetaReminderModel));
            var result = _ppnStoredProcs.ExecSp(spGetEventMetaForReminder);
            return result.ToList<EventMetaReminderModel>();
        }

        public List<EventMetaReminderUserModel> GetEventMetaReminderUsers(long eventMetaId)
        {
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@EventMetaId", eventMetaId);

            var sb = new StoredProc("[sp.EventReminder.UserList]", typeof(EventMetaReminderUserModel));
            var rl = _ppnStoredProcs.ExecSp(sb, p);
            return rl.ToList<EventMetaReminderUserModel>().ToList();
        }

        public void ReminderLogUpdate(long eventMetaId)
        {
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@EventMetaId", eventMetaId);
            var spEventReminderLogUpdate = new StoredProc("[sp.EventReminderLog.Update]");
            var result = _ppnStoredProcs.ExecSp(spEventReminderLogUpdate, p);
        }

        public string GetEventLocation(long eventMetaId)
        {
            var location = string.Empty;
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@EventMetaId", eventMetaId);
            p[1] = new SqlParameter("@Location", SqlDbType.VarChar, 500) { Direction = ParameterDirection.Output };
            var sp = new StoredProc("[sp.EventLocation.Get]");
            var result = _ppnStoredProcs.ExecSp(sp, p);
            return p[1].Value.ToString();
        }

        public void DeleteEventProgramActivityMeasurement(long eventMetaId, int requestingUserId, ref string msgType, ref string msgText)
        {
            if (msgType == null)
                // ReSharper disable once RedundantAssignment
                msgType = string.Empty;
            var p = new SqlParameter[4];
            p[0] = new SqlParameter("@EventMetaId", eventMetaId);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[2] = new SqlParameter("@MsgType", SqlDbType.VarChar, 10) { Direction = ParameterDirection.Output };
            p[3] = new SqlParameter("@MsgText", SqlDbType.VarChar, 100) { Direction = ParameterDirection.Output };
            var sp = new StoredProc("[sp.EventMetaActivityMeasurement.Delete]");
            _ppnStoredProcs.ExecSp(sp, p);
            msgType = p[2].Value.ToString();
            msgText = p[3].Value.ToString();
        }

        public string GetEventDateText(EventDetailsViewModel model)
        {
            var eventDateText = string.Empty;
            const string dateFormat = "MM-dd-yyyy";
            const string timeFormat = "h:mm tt";
            var timeZone = model.EventTimeZone;
            if (model.AllDayFlag)
            {
                if (model.StartDate.ToShortDateString() == model.EndDate.ToShortDateString())
                {
                    eventDateText = model.StartDate.ToString(dateFormat);
                }
                else
                {
                    eventDateText = model.StartDate.ToString(dateFormat) + " - " + model.EndDate.ToString(dateFormat);
                }
            }
            else if (model.StartDate.ToShortDateString() == model.EndDate.ToShortDateString())
            {
                eventDateText = eventDateText + model.StartDate.ToString(dateFormat);
                var eventTime = model.StartDate.ToString(timeFormat) + " - " + model.EndDate.ToString(timeFormat);
                eventDateText = eventDateText + " " + eventTime;
            }
            else
            {
                eventDateText = model.StartDate.ToString(dateFormat + "  " + timeFormat) + " - " + model.EndDate.ToString(dateFormat + "  " + timeFormat);
            }
            return eventDateText + " (" + timeZone + ")";
        }

        public string GetEventDateTextByEventDetailModel(EventDetailModel model)
        {
            var eventDateText = string.Empty;
            const string dateFormat = "MM-dd-yyyy";
            const string timeFormat = "h:mm tt";
            var timeZone = model.EventTimeZone;
            if (model.AllDayFlag)
            {
                if (model.StartDate.ToShortDateString() == model.EndDate.ToShortDateString())
                {
                    eventDateText = model.StartDate.ToString(dateFormat);
                }
                else
                {
                    eventDateText = model.StartDate.ToString(dateFormat) + " - " + model.EndDate.ToString(dateFormat);
                }
            }
            else if (model.StartDate.ToShortDateString() == model.EndDate.ToShortDateString())
            {
                eventDateText = eventDateText + model.StartDate.ToString(dateFormat);
                var eventTime = model.StartDate.ToString(timeFormat) + " - " + model.EndDate.ToString(timeFormat);
                eventDateText = eventDateText + " " + eventTime; //eventDateText + "  Time(s): " + eventTime;
            }
            else
            {
                eventDateText = model.StartDate.ToString(dateFormat + "  " + timeFormat) + " - " + model.EndDate.ToString(dateFormat + "  " + timeFormat);
            }

            return eventDateText + " (" + timeZone + ")";
        }

        public string[] GetEventDateTimeTextByEventDetailModel(EventDetailModel model)
        {
            var dateTimeArray = new string[2];
            var eventDateText = string.Empty;
            string eventTimeText;
            const string dateFormat = "MM-dd-yyyy";
            const string timeFormat = "h:mm tt";
            var timeZone = model.TimeZoneDisplayName;
            if (model.AllDayFlag)
            {
                if (model.StartDate.ToShortDateString() == model.EndDate.ToShortDateString())
                {
                    eventDateText = model.StartDate.ToString(dateFormat);
                    eventTimeText = "All Day" + " (" + timeZone + ")";
                }
                else
                {
                    eventDateText = model.StartDate.ToString(dateFormat) + " - " + model.EndDate.ToString(dateFormat);
                    eventTimeText = "All Day" + " (" + timeZone + ")";
                }
            }
            else if (model.StartDate.ToShortDateString() == model.EndDate.ToShortDateString())
            {
                eventDateText = eventDateText + model.StartDate.ToString(dateFormat);
                var eventTime = model.StartDate.ToString(timeFormat) + " - " + model.EndDate.ToString(timeFormat);
                eventTimeText = eventTime + " (" + timeZone + ")";
            }
            else
            {
                eventDateText = model.StartDate.ToString(dateFormat) + " - " + model.EndDate.ToString(dateFormat);
                eventTimeText = model.StartDate.ToString(timeFormat) + " - " + model.EndDate.ToString(timeFormat) + " (" + timeZone + ")"; ;
            }

            dateTimeArray[0] = eventDateText;
            dateTimeArray[1] = eventTimeText;
            return dateTimeArray;
        }

        //test raj for the email
        public string[] GetEventDateTimeText(EventDetailsViewModel model)
        {
            var dateTimeArray = new string[2];
            var eventDateText = string.Empty;
            string eventTimeText;
            const string dateFormat = "MM-dd-yyyy";
            const string timeFormat = "h:mm tt";
            var timeZone = model.EventTimeZone;
            if (model.AllDayFlag)
            {
                if (model.StartDate.ToShortDateString() == model.EndDate.ToShortDateString())
                {
                    eventDateText = model.StartDate.ToString(dateFormat);
                    eventTimeText = "All Day" + " (" + timeZone + ")";
                }
                else
                {
                    eventDateText = model.StartDate.ToString(dateFormat) + " - " + model.EndDate.ToString(dateFormat);
                    eventTimeText = "All Day" + " (" + timeZone + ")";
                }
            }
            else if (model.StartDate.ToShortDateString() == model.EndDate.ToShortDateString())
            {
                eventDateText = eventDateText + model.StartDate.ToString(dateFormat);
                var eventTime = model.StartDate.ToString(timeFormat) + " - " + model.EndDate.ToString(timeFormat);
                eventTimeText = eventTime + " (" + timeZone + ")";
            }
            else
            {
                eventDateText = model.StartDate.ToString(dateFormat) + " - " + model.EndDate.ToString(dateFormat);
                eventTimeText = model.StartDate.ToString(timeFormat) + " - " + model.EndDate.ToString(timeFormat) + " (" + timeZone + ")"; ;
            }
            dateTimeArray[0] = eventDateText;
            dateTimeArray[1] = eventTimeText;
            return dateTimeArray;
        }

        public EventGeneralSettingsModel GetEventSettings(int eventMetaId, int requestingUserId)
        {
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@EventMetaId", eventMetaId);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);

            var sb = new StoredProc("[sp.EventMeta.GeneralSettings]", typeof(EventGeneralSettingsModel));
            var rl = _ppnStoredProcs.ExecSp(sb, p);
            return rl.ToList<EventGeneralSettingsModel>().FirstOrDefault();
        }

        public EventDateTimeRangeModel GetEventDateTimeModel(EventDetailsViewModel model)
        {
            string eventDateText;
            var eventTimeText = string.Empty;
            const string dateFormat = "MM-dd-yyyy";
            const string timeFormat = "h:mm tt";
            var result = new EventDateTimeRangeModel();

            if (model.StartDate.ToShortDateString() != model.EndDate.ToShortDateString())
            {
                return null;
            }
            else if (model.AllDayFlag)
            {
                eventDateText = model.StartDate.ToString(dateFormat) + " - " + model.EndDate.ToString(dateFormat);
            }
            else
            {
                eventDateText = model.StartDate.ToString(dateFormat);
                eventTimeText = model.StartDate.ToString(timeFormat) + " - " + model.EndDate.ToString(timeFormat) + " (" + model.EventTimeZone + ")";
            }

            result.EventDateRange = eventDateText;
            result.EventTimeRange = eventTimeText;
            return result;
        }

        #region EventFee

        public EventFeeOutputModel GetEventFee(int userId, Int64 eventMetaId, string couponCode, ref string msgType, ref string msgText)
        {
            var eventFeeSp = new StoredProc("[sp.EventFeeForUser.Get]", typeof(EventFeeOutputModel));
            var p = new SqlParameter[5];
            p[0] = new SqlParameter("@EventMetaId", eventMetaId);
            p[1] = new SqlParameter("@UserID", userId);
            p[2] = new SqlParameter("@CouponCode", couponCode);
            p[3] = new SqlParameter("@MsgType", SqlDbType.VarChar, 20) { Direction = ParameterDirection.Output };
            p[4] = new SqlParameter("@MsgText", SqlDbType.VarChar, 100) { Direction = ParameterDirection.Output };
            var result = _ppnStoredProcs.ExecSp(eventFeeSp, p);
            msgType = p[3].Value.ToString();
            msgText = p[4].Value.ToString();
            return result.ToList<EventFeeOutputModel>().FirstOrDefault();
        }

        public EventFeeOutputModel GetMultipleEventFee(int userId, string eventMetaIds, string couponCode, ref string msgType, ref string msgText)
        {
            var eventFeeSp = new StoredProc("[sp.MultipleEventFeeForUser.Get]", typeof(EventFeeOutputModel));
            var p = new SqlParameter[5];
            p[0] = new SqlParameter("@EventMetaIds", eventMetaIds);
            p[1] = new SqlParameter("@UserID", userId);
            p[2] = new SqlParameter("@CouponCode", couponCode);
            p[3] = new SqlParameter("@MsgType", SqlDbType.VarChar, 20) { Direction = ParameterDirection.Output };
            p[4] = new SqlParameter("@MsgText", SqlDbType.VarChar, 100) { Direction = ParameterDirection.Output };
            var result = _ppnStoredProcs.ExecSp(eventFeeSp, p);
            msgType = p[3].Value.ToString();
            msgText = p[4].Value.ToString();
            return result.ToList<EventFeeOutputModel>().FirstOrDefault();
        }

        public List<OrgAdminUserId> GetOrgAdmins(int organizationId)
        {
            var sp = new StoredProc("[sp.GetOrgAdminUserIds]", typeof(OrgAdminUserId));
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@OrganizationId", organizationId);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            var data = rl.ToList<OrgAdminUserId>().ToList();
            return data;
        }

        public List<EventCoachGetListModel> GetEventCoachList(EventCoachGetListInputModel input)
        {
            var sp = new StoredProc<EventCoachGetListInputModel>(typeof(EventCoachGetListModel), typeof(Pagination)).HasName("[sp.EventCoach.GetList]");
            var rl = _ppnStoredProcs.ExecSp(sp, input);
            return rl.ToList<EventCoachGetListModel>();
        }

        public List<NotificationCoachGetListModel> GetEventCoachListtByNotificationCode(EventCoachGetListByNotificationCodeInputModel input)
        {
            var sp = new StoredProc<EventCoachGetListByNotificationCodeInputModel>(typeof(NotificationCoachGetListModel), typeof(Pagination)).HasName("[sp.EventCoach.GetListByNotificationCode]");
            var rl = _ppnStoredProcs.ExecSp(sp, input);
            return rl.ToList<NotificationCoachGetListModel>();
        }

        public void UnScheduleReservationFromEvent(Int64 eventMetaId, int userId, ref string msgType, ref string msgText)
        {
            var eventFeeSp = new StoredProc("[sp.UnScheduleReservationFromEvent]");
            var p = new SqlParameter[4];
            p[0] = new SqlParameter("@EventMetaId", eventMetaId);
            p[1] = new SqlParameter("@RequestingUserId", userId);
            p[2] = new SqlParameter("@MsgType", SqlDbType.VarChar, 20) { Direction = ParameterDirection.Output };
            p[3] = new SqlParameter("@MsgText", SqlDbType.VarChar, 100) { Direction = ParameterDirection.Output };
            _ppnStoredProcs.ExecSp(eventFeeSp, p);
            msgType = p[2].Value.ToString();
            msgText = p[3].Value.ToString();
        }

        #endregion
        
        public void GetOverallAverageEvalScore(int tryoutid, int userId, ref string OverallAverageEvalScore, ref string msgType, ref string msgText)
        {
            var eventFeeSp = new StoredProc("[sp.GetOverallAverageEvalScore]");
            var p = new SqlParameter[5];
            p[0] = new SqlParameter("@TryoutId", tryoutid);
            p[1] = new SqlParameter("@RequestingUserId", userId);
            p[2] = new SqlParameter("@MsgType", SqlDbType.VarChar, 20) { Direction = ParameterDirection.Output };
            p[3] = new SqlParameter("@MsgText", SqlDbType.VarChar, 100) { Direction = ParameterDirection.Output };
            p[4] = new SqlParameter("@OverallAverageEvalScore", SqlDbType.VarChar, 20) { Direction = ParameterDirection.Output };


            _ppnStoredProcs.ExecSp(eventFeeSp, p);
            msgType = p[2].Value.ToString();
            msgText = p[3].Value.ToString();
            OverallAverageEvalScore = p[4].Value.ToString();
        }


        public List<UserListModel> EventAttendeesGetUsers(Int64? eventMetaId, int? requestingUserId)
        {
            var evtAttendeesSp = new StoredProc("[sp.EventAttendees.GetUsers]", typeof(UserListModel));
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@EventMetaId", eventMetaId);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            var result = _ppnStoredProcs.ExecSp(evtAttendeesSp, p);

            return result.ToList<UserListModel>();
        }

    }
}
