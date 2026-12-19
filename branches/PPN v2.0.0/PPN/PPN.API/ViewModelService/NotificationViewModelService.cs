using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Text.RegularExpressions;
using System.Web.Configuration;
using Newtonsoft.Json.Linq;
using PPN.API.Helper;
using PPN.API.Models;
using Elmah;
using PPN.API.ViewModel;
using PPN.Entities.Models.Scheduler;
using PPN.Entities.Models.User;
using PPN.Entities.StoredProcedures.Models;
using PPN.Entities.StoredProcedures.Models.GameManagement;
using PPN.Entities.StoredProcedures.Models.License;
using PPN.Entities.StoredProcedures.Models.Org;
using PPN.Entities.StoredProcedures.Models.Reservation;
using PPN.Entities.StoredProcedures.Models.Scheduler;
using PPN.Entities.StoredProcedures.Models.Survey;
using PPN.Service.Notification;
using PPN.Service.Organization;
using PPN.Service.Scheduler;

namespace PPN.API.ViewModelService
{
    /// <summary>
    /// 
    /// </summary>
    public interface INotificationViewModelService
    {
        void SendEventCreateNotification(EventDetailsViewModel task, UserInfo user, string orgName, List<EventInviteesDetailModel> invitedPersons, List<TeamMemberModel> teamMembers, string customMessage);
        void SendAssignedCoachNotification(EventDetailsViewModel task, UserInfo user, string orgName, IList<EventInviteesDetailModel> invitedPersons);
        void SendRemovedCoachNotification(EventDetailsViewModel task, UserInfo user, string orgName, IList<EventInviteesDetailModel> removedCoaches);
        string SendEventStatusChangedNotification(EventDetailsViewModel task, UserInfo user, string orgName, List<EventInviteesDetailModel> invitedPersons, List<TeamMemberModel> teamMembers, string customMessage);
        void SendEventChangedNotification(EventDetailsViewModel task, UserInfo user, string orgName, IList<EventInviteesDetailModel> invitedPersons, List<TeamMemberModel> teamMembers, string changedInformation, string eventPreviousTitle, string customMessage, string statusChangedNotificationText, bool onlyEventStatusChanged, EventChangedProperties changedProperties);
        void SendTryoutContractChangedNotif(TryoutPlayerDetailModel tryoutDetail, UserInfo user);
        void SendEventDeletedNotification(string eventTitle, UserInfo user, IList<EventInviteesDetailModel> inviteesList, List<TeamMemberModel> teamMembers);
        void SendEventSignupNotif(EventDetailModel eventInfo, UserInfo user, string timeZoneForNotification);
        void SendInEventWaitingListNotif(EventDetailModel eventInfo, UserInfo user, string timeZoneForNotification);
        void SendEventAttendingNotif(EventDetailModel eventInfo, UserInfo user, string timeZoneForNotification, bool? isAttending);
        void SendSignUpCancelledNotif(EventDetailModel eventInfo, UserInfo user, string timeZoneForNotification);
        void SendProgramCompletedNotif(TryoutPlayerNotificationModel eventInfo, UserInfo user);
        void SendSubmitTeamRosterForApprovalNotif(SeasonTeamInfo seasonTeamInfo, UserInfo user);
        void SendSubmitGameRosterForApprovalNotif(EventDetailModel eventInfo, UserInfo user);
        void SendTeamRosterApprovalUpdateNotif(SeasonTeamInfo seasonTeamInfo, UserInfo user, string rosterStatus, string notes);
        void SendCoachSpecialityChangedNotif(int coachId, UserInfo user, string coachFullName);
        List<IdEmailArrayModel> SendCoachAssignedNotif(AssignedTeamCoachGeneralInfo seasonCoachInfo, UserInfo user, int coachId);
        List<IdEmailArrayModel> SendCoachDeletedNotif(AssignedTeamCoachGeneralInfo seasonCoachInfo, UserInfo user);
        List<IdEmailArrayModel> SendCoachAssignedWhenTeamApprovedNotif(List<SeasonTeamCoach> seasonCoaches, UserInfo user, string orgName);
        List<IdEmailArrayModel> SendPlayerAssignedWhenTeamApprovedNotif(List<TeamMemberModel> seasonPlayers, UserInfo user, string orgName, string seasonTeamName, string playingCategory);
        List<IdEmailArrayModel> SendCoachAssignedWhenGameRosterApprovedNotif(List<GameRosterCoach> rosterCoaches, UserInfo user, EventDetailModel eventInfo, string orgName);
        List<IdEmailArrayModel> SendPlayerWhenGameRosterApprovedNotif(List<GameRosterPlayerUserId> rosterPlayers, UserInfo user, EventDetailModel eventInfo, string orgName, string seasonTeamName);
        void SendSponsorAddedNotif(string sponsorName, UserInfo user, int orgId);
        void SendSponsorDeletedNotif(OrgSponsorEntModel sponsor, UserInfo user);
        void SendOrgCoachAddedNotif(OrgUserModel coach);
        void SendUserDocAddedNotif(string docTypeName, UserInfo user, int orgId);
        void SendUserAvailabilityChangedForEventNotif(UserAvailabilityModel userAvailability, UserInfo user, DateTime curDate, DateTime endDate);
        void SendUserAvailabilityChangedNotifToTeamCoach(UserAvailabilityModel userAvailability, UserInfo user, DateTime curDate, DateTime endDate);
        void UserAvailabilityNotifToTeamAndAdminCoach(UserAvailabilityAvailableModel userAvailability, UserInfo user, DateTime curDate);
        void SendSeasonTeamDeletedNotif(SeasonTeamInfo seasonTeam, int seasonTeamId, UserInfo user);
        void SendEventReminderNotification(EventMetaReminderModel task, List<int> eventReminderIds, string userType = "");
        void SendSurveyIncompleteReminderNotification(SurveyReminderEventsModel task, List<int> surveyUsers);
        void SendSurveyInjuryNotification(SurveyAdminNotificationModel surveyDetail, List<OrgAdminUserId> orgAdminUserIds);
        void SendPlayerTerminatedNotification(OrgPlayerStatusUpdateViewModel orgPlayerStatusUpdateViewModel, List<int> orgAdminUserIds);
        void SendNewPlayerSignedUpNotification(List<int> orgAdminUserIds, string playerName, string organizationName);
        void SendDocSharedNotification(List<int> orgAdminUserIds, string organizationName, string docTypeName, string userFullName, int userId);
        void SendReservationNotification(ReservationNotificationResponseModel notification);
        void SendReservationChangeNotification(ReservationNotificationResponseModel notification);
        void SendReservationPaidNotification(ReservationNotificationResponseModel notification);
        void SendReservationConfirmationNotification(ReservationNotificationResponseModel notification);
        void SendReservationAutoPayNotification(ReservationNotificationResponseModel notification);
        void SendReservationCancelNotification(ReservationNotificationResponseModel notification);
        void SendReservationRequestNotification(ReservationNotificationResponseModel notification);
        void SendReservationApproveRejectNotification(ReservationNotificationResponseModel notification, string action);

        void OrgLicenseBillPaymentSuccessNotification(PaymentCommonEmailAndPushNotificationModel model);

        void OrgLicenseRenewBillReadyNotification(PaymentCommonEmailAndPushNotificationModel model);
        void SendInvalidCardOrCardTypeNotification(PaymentLog model, List<OrgAdminUserId> admins, int userId);
        void SendPlayerLicensePaymentNotification(PlayerLicenseEmailResponse emailResponse);

        void SendOrgGroupJoinNotificationToOrgAdmins(OrgGroupEmailNotif_GetModel model);
        void SendSeasionExpirationReminderNotification(OrgSeasonExpireReminderModel task, List<int> orgAdminsReminderIds, string userType = "");
    }
    public class NotificationViewModelService : INotificationViewModelService
    {
        private readonly INotificationViewService _notificationViewService;
        private readonly INotificationTemplateService _notificationTemplateService;
        private readonly ITaskService _taskService;
        private readonly IPushNotificationSender _pushNotificationSender;
        private readonly IOrgPlayerService _orgPlayerService;
        /// <summary>
        /// 
        /// </summary>
        /// <param name="notificationTemplateService"></param>
        /// <param name="notificationViewService"></param>
        /// <param name="taskService"></param>
        /// <param name="pushNotificationSender"></param>
        public NotificationViewModelService(INotificationTemplateService notificationTemplateService, INotificationViewService notificationViewService,
                ITaskService taskService, IPushNotificationSender pushNotificationSender)
        {
            _notificationTemplateService = notificationTemplateService;
            _notificationViewService = notificationViewService;
            _taskService = taskService;
            //_userProfileService = userProfileService;
            _pushNotificationSender = pushNotificationSender;
            //_userManager = Startup.UserManagerFactory();
        }

        #region EventAndCommon
        public void SendEventCreateNotification(EventDetailsViewModel task, UserInfo user, string orgName, List<EventInviteesDetailModel> invitedPersons, List<TeamMemberModel> teamMembers, string customMessage)
        {
            try
            {
                if (invitedPersons.Count > 0 || teamMembers.Count > 0)
                {
                    // Invite notification to invited players and coaches.
                    var playerEventnotification = _notificationTemplateService.GetNotificationTemplateByCode("CAL0001");//Invited to Event
                    var joinEventUrl = WebConfigurationManager.AppSettings["WebURL"] + WebConfigurationManager.AppSettings["JoinEventNotificationURL"];
                    joinEventUrl = joinEventUrl.Replace("%EVENTMETAID%", task.EventMetaId.ToString());

                    var currentUserFullName = user.FirstName + " " + user.LastName;
                    if (playerEventnotification != null)
                    {
                        if (invitedPersons.Count > 0 || teamMembers.Count > 0)
                        {
                            var eventLocation = _taskService.GetEventLocation(task.EventMetaId);
                            if (string.IsNullOrEmpty(eventLocation))
                                eventLocation = "N/A";
                            var eventDate = _taskService.GetEventDateText(task);

                            var sbMain = new StringBuilder();
                            sbMain.Append(playerEventnotification.Text);
                            sbMain.Replace("%EVENTNAME%", task.EventTitle);
                            sbMain.Replace("%EVENTDATE%", eventDate);
                            sbMain.Replace("%EVENTLOCATION%", eventLocation);
                            sbMain.Replace("%FULLNAME%", currentUserFullName); // not used currently
                            sbMain.Replace("%ORGNAME%", orgName); // not used currently
                            sbMain.Replace("%%", "");
                            sbMain.Replace("%EventUrl%", joinEventUrl);
                            if (!string.IsNullOrEmpty(customMessage))
                            {
                                sbMain.Append("<p> Note: " + customMessage + "</p>");
                            }

                            var shortmessage = Regex.Replace(sbMain.ToString(), @"<(.|\n)*?>", string.Empty);
                            if (shortmessage.Length > 100)
                            {
                                if (shortmessage.IndexOf('.') > 0)
                                {
                                    shortmessage = shortmessage.Substring(0, shortmessage.IndexOf('.'));
                                }
                                else
                                {
                                    shortmessage = shortmessage.Substring(0, 99) + "...";
                                }
                            }

                            shortmessage = shortmessage.Replace("  Click here to join event", string.Empty);
                            var sbMainMobile = new StringBuilder();
                            sbMainMobile.Append(playerEventnotification.TextMobile);
                            sbMainMobile.Replace("%EVENTNAME%", task.EventTitle);
                            sbMainMobile.Replace("%EVENTDATE%", eventDate);
                            sbMainMobile.Replace("%EVENTLOCATION%", eventLocation);
                            sbMainMobile.Replace("%FULLNAME%", currentUserFullName); // not used currently
                            sbMainMobile.Replace("%ORGNAME%", orgName); // not used currently
                            sbMainMobile.Replace("%%", "");

                            if (!string.IsNullOrEmpty(customMessage))
                            {
                                sbMainMobile.Append("Note: " + customMessage);
                            }

                            var receiverPlayers = invitedPersons.Where(x => x.UserId != user.UserId && x.InviteeType.ToLower() != "c").Select(x => x.UserId).ToList();
                            var teamMemberIds = teamMembers.Where(x => x.UserId != user.UserId).Select(x => x.UserId).ToList();
                            receiverPlayers.AddRange(teamMemberIds);
                            receiverPlayers = receiverPlayers.Distinct().ToList();
                            var receiverCoaches = invitedPersons.Where(x => x.InviteeType.ToLower() == "c" && x.AssignedCoach == false).Select(x => x.UserId).ToList();

                            _notificationViewService.PushNotification(user.UserId, null, receiverPlayers.ToArray(), playerEventnotification.Title, shortmessage, sbMain.ToString().Replace("%MEMBERTYPE%", "user-p"), DateTime.UtcNow, "C", "P", "", sbMainMobile.ToString(), "Scheduler", task.EventMetaId.ToString());

                            _notificationViewService.PushNotification(user.UserId, null, receiverCoaches.ToArray(), playerEventnotification.Title, shortmessage, sbMain.ToString().Replace("%MEMBERTYPE%", "admin-c"), DateTime.UtcNow, "C", "P", "", sbMainMobile.ToString(), "Scheduler", task.EventMetaId.ToString());

                            var customData = new JObject(){
                                                                    {"Module", "Scheduler"},
                                                                    {"Action", "EventDetail"},
                                                                    {"EventMetaId",task.EventMetaId.ToString()},
                                                                    {"StartDate",task.StartDateUtc},
                                                                    {"EndDate",task.EndDateUtc}

                            };
                            _pushNotificationSender.SendNotificationToDevice(receiverPlayers.ToArray(), shortmessage, customData);
                            _pushNotificationSender.SendNotificationToDevice(receiverCoaches.ToArray(), shortmessage, customData);
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                // ErrorSignal.FromCurrentContext().Raise(new Exception("Error in CAL0001"));
                // ErrorSignal.FromCurrentContext().Raise(ex);
            }
        }
        public void SendAssignedCoachNotification(EventDetailsViewModel task, UserInfo user, string orgName, IList<EventInviteesDetailModel> invitedPersons)
        {
            try
            {
                var assignedCoaches = invitedPersons.Where(x => x.AssignedCoach).ToList();
                if (assignedCoaches.Any())
                {
                    var assignedCoachNotification = _notificationTemplateService.GetNotificationTemplateByCode("CAL0013");

                    if (assignedCoachNotification != null)
                    {

                        var eventDate = _taskService.GetEventDateText(task);

                        var sbMain = new StringBuilder();
                        sbMain.Append(assignedCoachNotification.Text);
                        // sbMain.Replace("%EVENTNAME%", task.EventTitle +","+orgName);
                        // sbMain.Replace("%TODATE%", task.EndDate.ToString("MM-dd-yyyy"));
                        //sbMain.Replace("%FROMDATE%", task.StartDate.ToString("MM-dd-yyyy"));
                        sbMain.Replace("%%", "");

                        // sbMain.Append(playerEventnotification.Text);
                        sbMain.Replace("%EVENTNAME%", task.EventTitle);
                        sbMain.Replace("%EVENTDATE%", eventDate);
                        sbMain.Replace("%EVENTLOCATION%", task.Location);
                        // sbMain.Replace("%FULLNAME%", currentUserFullName); // not used currently
                        sbMain.Replace("%ORGNAME%", orgName); // not used currently
                        sbMain.Replace("%SeasonName%", task.SeasonName);
                        sbMain.Replace("%%", "");
                        // sbMain.Replace("%EventUrl%", joinEventUrl);


                        _notificationViewService.PushNotification(user.UserId, null, receivers: assignedCoaches.Select(x => x.UserId).ToArray(), messageCategory: assignedCoachNotification.Title, shortMessage: sbMain.ToString(), messageDetail: sbMain.ToString(), emailOn: DateTime.UtcNow, msgFromType: "C", msgToType: "C", url: "", module: "Scheduler", action: task.EventMetaId.ToString());

                        var customData = new JObject(){
                                                                    {"Module", "Scheduler"},
                                                                    {"Action", "EventDetail"},
                                                                    {"EventMetaId",task.EventMetaId.ToString()}
                            };
                        //To-do need to review  05-09-2016
                        try
                        {
                            var shortmessage = Regex.Replace(sbMain.ToString(), @"<(.|\n)*?>", string.Empty);
                            if (shortmessage.Length > 100)
                            {
                                if (shortmessage.IndexOf('.') > 0)
                                {
                                    shortmessage = shortmessage.Substring(0, shortmessage.IndexOf('.'));
                                }
                                else
                                {
                                    shortmessage = shortmessage.Substring(0, 99) + "...";
                                }
                            }
                            _pushNotificationSender.SendNotificationToDevice(assignedCoaches.Select(x => x.UserId).ToArray(), shortmessage, customData);
                        }
                        catch (Exception)
                        {


                        }

                    }
                }
            }
            catch (Exception ex)
            {

            }
        }

        public void SendRemovedCoachNotification(EventDetailsViewModel task, UserInfo user, string orgName, IList<EventInviteesDetailModel> removedCoaches)
        {
            try
            {
                //removedCoaches = removedCoaches.Where(x => x.UserId != user.UserId).ToList();
                if (removedCoaches.Count > 0)
                {
                    // Notification to Assigned coaches that have been removed in the event.
                    var removedCoachNotification = _notificationTemplateService.GetNotificationTemplateByCode("CAL0014");
                    if (removedCoachNotification != null)
                    {
                        var sbMain = new StringBuilder();
                        sbMain.Append(removedCoachNotification.Text);
                        sbMain.Replace("%EVENTNAME%", task.EventTitle + "," + orgName);
                        sbMain.Replace("%TODATE%", task.EndDate.ToString("MM-dd-yyyy"));
                        sbMain.Replace("%FROMDATE%", task.StartDate.ToString("MM-dd-yyyy"));
                        sbMain.Replace("%%", "");
                        _notificationViewService.PushNotification(user.UserId, null, removedCoaches.Select(x => x.UserId).ToArray(), removedCoachNotification.Title, sbMain.ToString(), sbMain.ToString(), DateTime.UtcNow, "C", "C", "", module: "Scheduler", action: task.EventMetaId.ToString());
                    }
                }
            }
            catch (Exception ex)
            {

            }
        }

        public string SendEventStatusChangedNotification(EventDetailsViewModel task, UserInfo user, string orgName, List<EventInviteesDetailModel> invitedPersons, List<TeamMemberModel> teamMembers, string customMessage)
        {
            try
            {
                const string templateCode = "CAL0002";
                var playerEventnotification = _notificationTemplateService.GetNotificationTemplateByCode(templateCode);
                if (playerEventnotification != null)
                {
                    var changedStatusText = _taskService.GetEventStatuses().Where(x => x.EventStatusId == task.EventStatusId).Select(x => x.EventStatusName).FirstOrDefault();
                    var sbMain = new StringBuilder();
                    sbMain.Append(playerEventnotification.Text);
                    sbMain.Replace("%EVENTNAME%", ": '"+ task.EventTitle + "' of organization - '" + orgName +"'");
                    sbMain.Replace("%EVENTSTATUS%", changedStatusText);

                    var shortMessage = sbMain.ToString(0, sbMain.ToString().IndexOf('.'));
                    var msgForMobile = sbMain.ToString() + customMessage;
                    sbMain.Append("<p> Note: " + customMessage + "</p>");
                    var receivers = invitedPersons.Select(x => x.UserId).ToList();
                    var teamMemberIds = teamMembers.Select(x => x.UserId).ToList();
                    receivers.Add(user.UserId);
                    receivers.AddRange(teamMemberIds);
                    receivers = receivers.Distinct().ToList();
                    _notificationViewService.PushNotification(user.UserId, null, receivers.ToArray(), playerEventnotification.Title, shortMessage, sbMain.ToString(), DateTime.UtcNow, "C", "P", "", module: "Scheduler", action: task.EventMetaId.ToString(), messageDetailMobile: msgForMobile);
                    var customData = new JObject(){
                                                                    {"Module", "Scheduler"},
                                                                    {"Action", "EventDetail"},
                                                                    {"EventMetaId",task.EventMetaId.ToString()}
                    };
                    _pushNotificationSender.SendNotificationToDevice(receivers.ToArray(), shortMessage, customData);
                    return changedStatusText;
                }
                return string.Empty;
            }
            catch (Exception ex)
            {
                return string.Empty;
            }

        }

        public void SendEventChangedNotification(EventDetailsViewModel task, UserInfo user, string orgName, IList<EventInviteesDetailModel> invitedPersons, List<TeamMemberModel> teamMembers, string changedInformation, string eventPreviousTitle, string customMessage, string statusChangedNotificationText, bool onlyEventStatusChanged, EventChangedProperties changedProperties)
        {
            try
            {
                const string templateCode = "CAL0010";
                var playerEventnotification = _notificationTemplateService.GetNotificationTemplateByCode(templateCode);
                if (playerEventnotification != null)
                {
                    var sbMain = new StringBuilder();
                    var sbMainMobile = new StringBuilder();
                    if (onlyEventStatusChanged)
                    {
                        sbMain.Append(statusChangedNotificationText);
                    }
                    else
                    {
                        var eventLocation = _taskService.GetEventLocation(task.EventMetaId);
                        if (string.IsNullOrEmpty(eventLocation))
                            eventLocation = "N/A";
                        var eventDate = _taskService.GetEventDateText(task);

                        sbMain.Append(playerEventnotification.Text);
                        sbMain.Replace("%EVENTSTATUSCHANGEDNOTE%", statusChangedNotificationText);
                        sbMain.Replace("%EVENTPREVIOUSNAME%", eventPreviousTitle);
                        sbMain.Replace("%INFORMATION%", changedInformation);
                        sbMain.Replace("%EVENTNAME%", changedProperties.TitleChanged ? "<strong>Changed:</strong> " + task.EventTitle : task.EventTitle);
                        sbMain.Replace("%COACHNAME%", user.FirstName + " " + user.LastName);
                        sbMain.Replace("%EVENTLOCATION%", (changedProperties.LocationChanged && eventLocation != "N/A") ? "<strong>Changed:</strong> " + eventLocation : eventLocation);
                        sbMain.Replace("%EVENTDATE%", changedProperties.DateChanged || changedProperties.TimeChanged ? "<strong>Changed:</strong> " + eventDate : eventDate);

                        sbMainMobile.Append(playerEventnotification.TextMobile);
                        sbMainMobile.Replace("%EVENTSTATUSCHANGEDNOTE%", statusChangedNotificationText);
                        sbMainMobile.Replace("%EVENTPREVIOUSNAME%", eventPreviousTitle);
                        sbMainMobile.Replace("%INFORMATION%", changedInformation);
                        sbMainMobile.Replace("%EVENTNAME%", changedProperties.TitleChanged ? "Changed: " + task.EventTitle : task.EventTitle);
                        sbMainMobile.Replace("%COACHNAME%", user.FirstName + " " + user.LastName);
                        sbMainMobile.Replace("%EVENTLOCATION%", changedProperties.LocationChanged ? "Changed: " + eventLocation : eventLocation);
                        sbMainMobile.Replace("%EVENTDATE%", changedProperties.DateChanged || changedProperties.TimeChanged ? "Changed: " + eventDate : eventDate);
                    }

                    if (!string.IsNullOrEmpty(customMessage))
                    {
                        sbMain.Append("Note: " + customMessage);
                    }
                    var receivers = invitedPersons.Select(x => x.UserId).ToList();
                    var teamMemberIds = teamMembers.Select(x => x.UserId).ToList();
                    receivers.AddRange(teamMemberIds);
                    receivers = receivers.Distinct().ToList();
                    var shortMessageLength = sbMain.ToString().IndexOf('.');
                    if (shortMessageLength < 1)
                    {
                        shortMessageLength = 50;
                    }
                    var shortMessage = sbMain.ToString().Substring(0, shortMessageLength);
                    _notificationViewService.PushNotification(user.UserId, null, receivers.ToArray(), playerEventnotification.Title, shortMessage, sbMain.ToString(), DateTime.UtcNow, "C", "P", "", messageDetailMobile: sbMainMobile.ToString(), module: "Scheduler", action: task.EventMetaId.ToString());

                    var customData = new JObject(){
                                                                    {"Module", "Scheduler"},
                                                                    {"Action", "EventDetail"},
                                                                    {"EventMetaId",task.EventMetaId.ToString()},
                                                                    {"StartDate",task.StartDateUtc},
                                                                    {"EndDate",task.EndDateUtc}
                    };
                    _pushNotificationSender.SendNotificationToDevice(receivers.ToArray(), shortMessage, customData);
                }
            }
            catch (Exception ex)
            {

            }
        }

        public void SendTryoutContractChangedNotif(TryoutPlayerDetailModel tryoutDetail, UserInfo user)
        {
            try
            {
                var tryoutContractChangedNotification = _notificationTemplateService.GetNotificationTemplateByCode("CAL0015");
                if (tryoutContractChangedNotification != null)
                {
                    var sbMain = new StringBuilder();
                    sbMain.Append(tryoutContractChangedNotification.Text);
                    sbMain.Replace("%CONTRACTSTATUS%", string.IsNullOrEmpty(tryoutDetail.ContractStatusName) ? "None" : tryoutDetail.ContractStatusName);
                    sbMain.Replace("%EVENTNAME%", tryoutDetail.EventTitle);
                    sbMain.Replace("%%", "");

                    var receivers = new int[] { tryoutDetail.UserId };
                    _notificationViewService.PushNotification(user.UserId, null, receivers, tryoutContractChangedNotification.Title, sbMain.ToString().Substring(0, sbMain.ToString().IndexOf('.')), sbMain.ToString(), DateTime.UtcNow, "C", "P", "");
                }
            }
            catch (Exception ex)
            {
                //ErrorSignal.FromCurrentContext().Raise(new Exception("Error in CAL0015"));
                //ErrorSignal.FromCurrentContext().Raise(ex);
            }
        }

        public void SendEventDeletedNotification(string eventTitle, UserInfo user, IList<EventInviteesDetailModel> inviteesList, List<TeamMemberModel> teamMembers)
        {
            try
            {
                const string templateCode = "CAL0011";
                var playerEventnotification = _notificationTemplateService.GetNotificationTemplateByCode(templateCode);
                if (playerEventnotification != null)
                {
                    var sbMain = new StringBuilder();
                    sbMain.Append(playerEventnotification.Text);
                    sbMain.Replace("%EVENTNAME%", eventTitle);

                    var receivers = inviteesList.Select(x => x.UserId).ToList();
                    var teamMemberList = teamMembers.Select(x => x.UserId).ToList();
                    receivers.AddRange(teamMemberList);
                    receivers = receivers.Distinct().ToList();
                    _notificationViewService.PushNotification(user.UserId, null, receivers.ToArray(), playerEventnotification.Title, sbMain.ToString(), sbMain.ToString(), DateTime.UtcNow, "C", "P", "");
                }
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(new Exception("Error in CAL0011"));
                ErrorSignal.FromCurrentContext().Raise(ex);
            }
        }

        public void SendEventSignupNotif(EventDetailModel eventInfo, UserInfo user, string timeZoneForNotification)
        {
            try
            {
                const string code = "CAL0005";
                var notifytemplate = _notificationTemplateService.GetNotificationTemplateByCode(code);

                if (notifytemplate != null)
                {
                    var currentUserFullName = user.FirstName + " " + user.LastName;
                    //var input = new EventCoachGetListInputModel
                    //{
                    //    EventMetaId = eventInfo.EventMetaId,
                    //    IncludeGameCoach = true,
                    //    IncludeTeamCoach = true
                    //};
                    //    var eventcoachlist = _taskService.GetEventCoachList(input);
                    //var actualReceivers = eventcoachlist.Select(x => x.UserId).ToArray();
                    //var actualReceivers = eventcoachlist.Select(x => x.UserId).ToArray();
                    var input = new EventCoachGetListByNotificationCodeInputModel
                    {
                        EventMetaId = eventInfo.EventMetaId,
                        IncludeGameCoach = true,
                        IncludeTeamCoach = true,
                        NotificationCode = "CAL0005"
                    };
                    var eventcoachlist = _taskService.GetEventCoachListtByNotificationCode(input);
                    var actualReceivers = eventcoachlist.Where(x => x.BlockPushNotification != true).Select(x => x.UserId).ToArray();

                    var sbMain = new StringBuilder();
                    sbMain.Append(notifytemplate.Text);
                    sbMain.Replace("%USERNAME%", currentUserFullName);
                    sbMain.Replace("%EVENTNAME%", eventInfo.EventTitle);
                    sbMain.Replace("%FROMDATE%", eventInfo.StartDateWithTimeZone.ToString("MM-dd-yyyy h:mm tt") + " (" + timeZoneForNotification + ")");
                    sbMain.Replace("%EVENTLOCATION%", string.IsNullOrEmpty(eventInfo.Location) ? string.Empty : "at " + eventInfo.Location);
                    _notificationViewService.PushNotification(user.UserId, null, actualReceivers, notifytemplate.Title, sbMain.ToString(), sbMain.ToString(), DateTime.UtcNow, "P", "C", "", module: "Scheduler", action: eventInfo.EventMetaId.ToString());
                    //For Coach push Notification 
                    {
                        var customData = new JObject(){
                                                                    {"Module", "Attendance"},
                                                                    {"Action", "ViewAttendees"},
                                                                     {"EventTitle", eventInfo.EventTitle},
                                                                    {"EventMetaId",eventInfo.EventMetaId.ToString()}
                            };

                        _pushNotificationSender.SendNotificationToDevice(actualReceivers, sbMain.ToString(), customData);
                    }
                    // Self notification
                    if (!string.IsNullOrEmpty(notifytemplate.SelfText))
                    {
                        actualReceivers = new int[] { user.UserId };
                        sbMain = new StringBuilder();
                        sbMain.Append(notifytemplate.SelfText);
                        sbMain.Replace("%EVENTNAME%", eventInfo.EventTitle);
                        sbMain.Replace("%FROMDATE%", eventInfo.StartDateWithTimeZone.ToString("MM-dd-yyyy h:mm tt") + " (" + timeZoneForNotification + ")");
                        sbMain.Replace("%EVENTLOCATION%", string.IsNullOrEmpty(eventInfo.Location) ? string.Empty : "at " + eventInfo.Location);
                        _notificationViewService.PushNotification(eventInfo.OwnerOrganizationId ?? 0, null, actualReceivers, notifytemplate.Title, sbMain.ToString(), sbMain.ToString(), DateTime.UtcNow, "O", "P", "", module: "Scheduler", action: eventInfo.EventMetaId.ToString());


                        //For Coach push Notification 
                        {

                            var customData = new JObject()
                            {
                                {"Module", "Scheduler"},
                                {"Action", "EventDetail"},
                                {"EventMetaId", eventInfo.EventMetaId.ToString()}
                            };
                            _pushNotificationSender.SendNotificationToDevice(actualReceivers, sbMain.ToString(), customData);

                        }
                    }
                }
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(new Exception("Error in CAL0005"));
                ErrorSignal.FromCurrentContext().Raise(ex);

            }
        }

        public void SendInEventWaitingListNotif(EventDetailModel eventInfo, UserInfo user, string timeZoneForNotification)
        {
            try
            {
                const string code = "CAL0006";
                var notifytemplate = _notificationTemplateService.GetNotificationTemplateByCode(code);

                if (notifytemplate != null)
                {
                    var actualReceivers = new int[] { eventInfo.OwnerUserID };

                    var sbMain = new StringBuilder();
                    sbMain.Append(notifytemplate.Text);
                    sbMain.Replace("%USERNAME%", user.FirstName + " " + user.LastName);
                    sbMain.Replace("%EVENTNAME%", eventInfo.EventTitle);
                    sbMain.Replace("%FROMDATE%", eventInfo.StartDateWithTimeZone.ToString("MM-dd-yyyy h:mm tt") + " (" + timeZoneForNotification + ")");
                    _notificationViewService.PushNotification(user.UserId, null, actualReceivers, notifytemplate.Title, sbMain.ToString(), sbMain.ToString(), DateTime.UtcNow, "P", "C", "");

                    // Self notification
                    if (!string.IsNullOrEmpty(notifytemplate.SelfText))
                    {
                        actualReceivers = new int[] { user.UserId };
                        sbMain = new StringBuilder();
                        sbMain.Append(notifytemplate.SelfText);
                        sbMain.Replace("%EVENTNAME%", eventInfo.EventTitle);
                        sbMain.Replace("%FROMDATE%", eventInfo.StartDateWithTimeZone.ToString("MM-dd-yyyy h:mm tt") + " (" + timeZoneForNotification + ")");
                        _notificationViewService.PushNotification(eventInfo.OwnerOrganizationId ?? 0, null, actualReceivers, notifytemplate.Title, sbMain.ToString(), sbMain.ToString(), DateTime.UtcNow, "O", "P", "");
                    }
                }
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(new Exception("Error in CAL0006"));
                ErrorSignal.FromCurrentContext().Raise(ex);
            }
        }

        public void SendEventAttendingNotif(EventDetailModel eventInfo, UserInfo user, string timeZoneForNotification, bool? isAttending)
        {
            try
            {
                var code = string.Empty;

                if (isAttending != null && isAttending == true)
                {
                    // send notification that user is attending the event
                    code = "MSG0001";
                }
                else
                {
                    // send notification that user is not attending the event
                    code = "MSG0002";
                }
                var notifytemplate = _notificationTemplateService.GetNotificationTemplateByCode(code);

                if (notifytemplate != null)
                {
                    var actualReceivers = new int[] { eventInfo.OwnerUserID };

                    var sbMain = new StringBuilder();
                    sbMain.Append(notifytemplate.Text);
                    sbMain.Replace("%INVITEENAME%", user.FirstName + " " + user.LastName);
                    sbMain.Replace("%EVENTNAME%", eventInfo.EventTitle);
                    _notificationViewService.PushNotification(user.UserId, null, actualReceivers, notifytemplate.Title, sbMain.ToString(), sbMain.ToString(), DateTime.UtcNow, "P", "C", "");
                }
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(new Exception("Error in MSG0001/MSG0002"));
                ErrorSignal.FromCurrentContext().Raise(ex);
            }
        }

        public void SendSignUpCancelledNotif(EventDetailModel eventInfo, UserInfo user, string timeZoneForNotification)
        {
            try
            {
                const string code = "CAL0016";
                var notifytemplate = _notificationTemplateService.GetNotificationTemplateByCode(code);
                if (notifytemplate != null)
                {
                    var actualReceivers = new int[] { eventInfo.OwnerUserID };

                    var sbMain = new StringBuilder();
                    sbMain.Append(notifytemplate.Text);
                    sbMain.Replace("%USERNAME%", user.FirstName + " " + user.LastName);
                    sbMain.Replace("%EVENTNAME%", eventInfo.EventTitle);
                    sbMain.Replace("%FROMDATE%", eventInfo.StartDateWithTimeZone.ToString("MM-dd-yyyy h:mm tt") + " (" + eventInfo.TimeZoneDisplayName + ")");
                    sbMain.Replace("%EVENTLOCATION%", string.IsNullOrEmpty(eventInfo.Location) ? string.Empty : "at " + eventInfo.Location);
                    _notificationViewService.PushNotification(user.UserId, null, actualReceivers, notifytemplate.Title, sbMain.ToString(), sbMain.ToString(), DateTime.UtcNow, "P", "C", "");
                    //For Coach push Notification 
                    {
                        var customData = new JObject(){
                                                                    {"Module", "Scheduler"},
                                                                    {"Action", "CancelSignup"},
                                                                    {"EventMetaId",eventInfo.EventMetaId.ToString()}
                            };

                        _pushNotificationSender.SendNotificationToDevice(actualReceivers, sbMain.ToString(), customData);
                    }
                    // Self notification
                    if (!string.IsNullOrEmpty(notifytemplate.SelfText))
                    {
                        actualReceivers = new int[] { user.UserId };
                        sbMain = new StringBuilder();
                        sbMain.Append(notifytemplate.SelfText);
                        sbMain.Replace("%EVENTNAME%", eventInfo.EventTitle);
                        sbMain.Replace("%FROMDATE%", eventInfo.StartDateWithTimeZone.ToString("MM-dd-yyyy h:mm tt") + " (" + eventInfo.TimeZoneDisplayName + ")");
                        sbMain.Replace("%EVENTLOCATION%", string.IsNullOrEmpty(eventInfo.Location) ? string.Empty : "at " + eventInfo.Location);
                        _notificationViewService.PushNotification(eventInfo.OwnerOrganizationId ?? 0, null, actualReceivers, notifytemplate.Title, sbMain.ToString(), sbMain.ToString(), DateTime.UtcNow, "O", "P", "");

                        {
                            var customData = new JObject(){
                                                                    {"Module", "Scheduler"},
                                                                    {"Action", "EventSignupCancel"},
                                                                    {"EventMetaId",eventInfo.EventMetaId.ToString()}
                            };

                            _pushNotificationSender.SendNotificationToDevice(actualReceivers, sbMain.ToString(), customData);
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(new Exception("Error in CAL0016"));
                ErrorSignal.FromCurrentContext().Raise(ex);
            }
        }

        public void SendProgramCompletedNotif(TryoutPlayerNotificationModel eventInfo, UserInfo user)
        {
            try
            {
                if (eventInfo.EventOwnerId != user.UserId)
                {
                    const string code = "CAL0017";
                    var notifytemplate = _notificationTemplateService.GetNotificationTemplateByCode(code);
                    if (notifytemplate != null)
                    {
                        //var input = new EventCoachGetListInputModel
                        //{
                        //    EventMetaId = eventInfo.EventMetaId,
                        //    IncludeGameCoach = false,
                        //    IncludeTeamCoach = true
                        //};
                        //var eventcoachlist = _taskService.GetEventCoachList(input);
                        //var actualReceivers = eventcoachlist.Select(x => x.UserId).ToArray();
                        var input = new EventCoachGetListByNotificationCodeInputModel
                        {
                            EventMetaId = eventInfo.EventMetaId,
                            IncludeGameCoach = true,
                            IncludeTeamCoach = true,
                            NotificationCode = "CAL0017"
                        };
                        var eventcoachlist = _taskService.GetEventCoachListtByNotificationCode(input);
                        var actualReceivers = eventcoachlist.Where(x => x.BlockPushNotification != true).Select(x => x.UserId).ToArray();

                        var sbMain = new StringBuilder();
                        sbMain.Append(notifytemplate.Text);
                        sbMain.Replace("%USERNAME%", user.FirstName + " " + user.LastName);
                        sbMain.Replace("%EVENTNAME%", eventInfo.EventTitle);
                        _notificationViewService.PushNotification(user.UserId, null, actualReceivers, notifytemplate.Title, sbMain.ToString(), sbMain.ToString(), DateTime.UtcNow, "P", "C", "");
                        var customData = new JObject() {
                                                                        {"Module", "ProgramBuilder"},
                                                                        {"Action", "ProgramExecute"},
                                                                        {"EventMetaId", eventInfo.EventMetaId.ToString()},
                                                                        {"TryoutId", eventInfo.TryOutId.ToString()}
                        };
                        _pushNotificationSender.SendNotificationToDevice(actualReceivers, sbMain.ToString(), customData);
                    }
                }
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(new Exception("Error in CAL0017"));
                ErrorSignal.FromCurrentContext().Raise(ex);
            }
        }
        #endregion
        #region Organization

        public void SendSubmitTeamRosterForApprovalNotif(SeasonTeamInfo seasonTeamInfo, UserInfo user)
        {
            const string code = "RST0010";
            try
            {
                if (seasonTeamInfo != null)
                {
                    var notifytemplate = _notificationTemplateService.GetNotificationTemplateByCode(code);
                    if (notifytemplate != null)
                    {
                        //var actualReceivers = _notificationTemplateService.GetNoticeReceivers(seasonTeamInfo.OrganizationId, user.UserId, notifytemplate.Recipients);
                        var actualReceivers = _notificationTemplateService.GetNoticeReceiversV2(seasonTeamInfo.OrganizationId, user.UserId, notifytemplate.Recipients);


                        var sbMain = new StringBuilder();
                        sbMain.Append(notifytemplate.Text);
                        sbMain.Replace("%TEAMNAME%", seasonTeamInfo.SeasonTeamName);
                        _notificationViewService.PushNotification(user.UserId, null, actualReceivers.ToArray(), notifytemplate.Title, sbMain.ToString(), sbMain.ToString(), DateTime.UtcNow, "C", "C", "");
                    }
                }
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(new Exception("Error in " + code));
                ErrorSignal.FromCurrentContext().Raise(ex);
            }
        }

        public void SendSubmitGameRosterForApprovalNotif(EventDetailModel eventInfo, UserInfo user)
        {
            const string code = "RST0015";
            try
            {
                if (eventInfo != null)
                {
                    var notifytemplate = _notificationTemplateService.GetNotificationTemplateByCode(code);
                    if (notifytemplate != null)
                    {
                        //var actualReceivers = _notificationTemplateService.GetNoticeReceivers(eventInfo.OwnerOrganizationId ?? 0, user.UserId, notifytemplate.Recipients);
                        var actualReceivers = _notificationTemplateService.GetNoticeReceiversV2(eventInfo.OwnerOrganizationId ?? 0, user.UserId, notifytemplate.Recipients);
                        var sbMain = new StringBuilder();
                        sbMain.Append(notifytemplate.Text);
                        sbMain.Replace("%EVENTNAME%", eventInfo.EventTitle);
                        sbMain.Replace("%USERNAME%", user.FirstName + " " + user.LastName);
                        _notificationViewService.PushNotification(user.UserId, null, actualReceivers.ToArray(), notifytemplate.Title, sbMain.ToString(), sbMain.ToString(), DateTime.UtcNow, "C", "C", "");
                    }
                }
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(new Exception("Error in " + code));
                ErrorSignal.FromCurrentContext().Raise(ex);
            }
        }

        public void SendTeamRosterApprovalUpdateNotif(SeasonTeamInfo seasonTeamInfo, UserInfo user, string rosterStatus, string notes)
        {
            try
            {
                if (seasonTeamInfo != null)
                {
                    var code = rosterStatus == "A" ? "RST0011" : "RST0012";
                    var notifytemplate = _notificationTemplateService.GetNotificationTemplateByCode(code);
                    if (notifytemplate != null)
                    {
                        //var actualReceivers = _notificationTemplateService.GetNoticeReceivers(seasonTeamInfo.OrganizationId, user.UserId, notifytemplate.Recipients);
                        var actualReceivers = _notificationTemplateService.GetNoticeReceiversV2(seasonTeamInfo.OrganizationId, user.UserId, notifytemplate.Recipients);
                        // Add the person to receive notification who has submitted the season team roster for approval.
                        if (!actualReceivers.Contains(seasonTeamInfo.UpdatedBy))
                        {
                            actualReceivers.Add(seasonTeamInfo.UpdatedBy);
                        }
                        var sbMain = new StringBuilder();
                        sbMain.Append(notifytemplate.Text);
                        sbMain.Replace("%TEAMNAME%", seasonTeamInfo.SeasonTeamName);
                        sbMain.Replace("%APPROVER%", user.FirstName + " " + user.LastName);
                        var detailMsg = sbMain.ToString(); ;
                        if (!string.IsNullOrEmpty(notes))
                        {
                            detailMsg += " with note: " + notes;
                        }
                        _notificationViewService.PushNotification(user.UserId, null, actualReceivers.ToArray(), notifytemplate.Title, sbMain.ToString(), detailMsg, DateTime.UtcNow, "C", "C", "");
                    }
                }
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(new Exception("Error in RST0011/RST0012"));
                ErrorSignal.FromCurrentContext().Raise(ex);
            }
        }

        public void SendCoachSpecialityChangedNotif(int coachId, UserInfo user, string coachFullName)
        {
            try
            {
                const string code = "ORG0003";
                var notifytemplate = _notificationTemplateService.GetNotificationTemplateByCode(code);
                if (notifytemplate != null)
                {
                    //var actualReceivers = _notificationTemplateService.GetNoticeReceiversByCoachId(coachId, user.UserId, notifytemplate.Recipients);
                    var actualReceivers = _notificationTemplateService.GetNoticeReceiversByCoachIdV2(coachId, user.UserId, notifytemplate.Recipients);
                    var sbMain = new StringBuilder();
                    sbMain.Append(notifytemplate.Text);
                    sbMain.Replace("%COACHNAME%", coachFullName);
                    _notificationViewService.PushNotification(user.UserId, null, actualReceivers.Select(x => x.Id).Where(x => x != user.UserId).ToArray(), notifytemplate.Title, sbMain.ToString(), sbMain.ToString(), DateTime.UtcNow, "C", "C", "");
                }
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(new Exception("Error in ORG0003"));
                ErrorSignal.FromCurrentContext().Raise(ex);
            }
        }

        public List<IdEmailArrayModel> SendCoachAssignedNotif(AssignedTeamCoachGeneralInfo seasonCoachInfo, UserInfo user, int coachId)
        {
            try
            {
                const string code = "ORG0004";
                var notifytemplate = _notificationTemplateService.GetNotificationTemplateByCode(code);
                if (notifytemplate != null)
                {
                    //var actualReceivers = _notificationTemplateService.GetNoticeReceiversByCoachId(coachId, user.UserId, notifytemplate.Recipients);
                    var actualReceivers = _notificationTemplateService.GetNoticeReceiversByCoachIdV2(coachId, user.UserId, notifytemplate.Recipients);
                    var sbMain = new StringBuilder();
                    sbMain.Append(notifytemplate.Text);
                    sbMain.Replace("%COACHNAME%", seasonCoachInfo.FullName);
                    sbMain.Replace("%TEAMNAME%", seasonCoachInfo.SeasonTeamName);
                    sbMain.Replace("%TEAMSKILLLEVEL%", "( " + seasonCoachInfo.PlayingCategoryName + " )");
                    _notificationViewService.PushNotification(user.UserId, null, actualReceivers.Select(x => x.Id).Where(x => x != user.UserId).ToArray(), notifytemplate.Title, sbMain.ToString(), sbMain.ToString(), DateTime.UtcNow, "C", "C", "");
                    return actualReceivers;
                }
                return new List<IdEmailArrayModel>();
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(new Exception("Error in ORG0004"));
                ErrorSignal.FromCurrentContext().Raise(ex);
                return new List<IdEmailArrayModel>();
            }
        }

        public List<IdEmailArrayModel> SendCoachAssignedWhenTeamApprovedNotif(List<SeasonTeamCoach> seasonCoaches, UserInfo user, string orgName)
        {
            const string code = "ORG0009";
            try
            {
                if (seasonCoaches.Count > 0)
                {
                    var notifytemplate = _notificationTemplateService.GetNotificationTemplateByCode(code);
                    var seasonCoach = seasonCoaches.FirstOrDefault();
                    if (notifytemplate != null)
                    {
                        var actualReceivers = seasonCoaches.Select(x => new IdEmailArrayModel() { Id = x.UserId, Email = x.Email }).ToList();

                        var sbMain = new StringBuilder();
                        sbMain.Append(notifytemplate.Text);
                        sbMain.Replace("%TEAMNAME%", seasonCoach.SeasonTeamName);
                        sbMain.Replace("%TEAMSKILLLEVEL%", "( " + seasonCoach.PlayingCategoryName + " )");
                        sbMain.Replace("%ORGNAME%", orgName);
                        _notificationViewService.PushNotification(user.UserId, null, actualReceivers.Where(x => x.Id != user.UserId).Select(x => x.Id).ToArray(), notifytemplate.Title, sbMain.ToString(), sbMain.ToString(), DateTime.UtcNow, "C", "C", "");
                        return actualReceivers;
                    }
                }

                return new List<IdEmailArrayModel>();
            }
            catch (Exception ex)
            {
                //ErrorSignal.FromCurrentContext().Raise(new Exception("Error in " + code));
                //ErrorSignal.FromCurrentContext().Raise(ex);
                return new List<IdEmailArrayModel>();
            }
        }

        public List<IdEmailArrayModel> SendPlayerAssignedWhenTeamApprovedNotif(List<TeamMemberModel> seasonPlayers, UserInfo user, string orgName, string seasonTeamName, string playingCategory)
        {
            const string code = "ORG0010";
            try
            {
                if (seasonPlayers.Count > 0)
                {
                    var notifytemplate = _notificationTemplateService.GetNotificationTemplateByCode(code);
                    if (notifytemplate != null)
                    {
                        var actualReceivers = seasonPlayers.Select(x => new IdEmailArrayModel() { Id = x.UserId, Email = x.UserEmail }).ToList();
                        var sbMain = new StringBuilder();
                        sbMain.Append(notifytemplate.Text);
                        sbMain.Replace("%TEAMNAME%", seasonTeamName);
                        sbMain.Replace("%TEAMSKILLLEVEL%", "( " + playingCategory + " )");
                        sbMain.Replace("%ORGNAME%", orgName);
                        _notificationViewService.PushNotification(user.UserId, null, actualReceivers.Where(x => x.Id != user.UserId).Select(x => x.Id).ToArray(), notifytemplate.Title, sbMain.ToString(), sbMain.ToString(), DateTime.UtcNow, "C", "C", "");
                        return actualReceivers;
                    }
                }

                return new List<IdEmailArrayModel>();
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(new Exception("Error in " + code));
                ErrorSignal.FromCurrentContext().Raise(ex);
                return new List<IdEmailArrayModel>();
            }
        }

        public List<IdEmailArrayModel> SendCoachAssignedWhenGameRosterApprovedNotif(List<GameRosterCoach> rosterCoaches, UserInfo user, EventDetailModel eventInfo, string orgName)
        {
            const string code = "RST0014";
            try
            {
                if (rosterCoaches.Count > 0)
                {
                    var notifytemplate = _notificationTemplateService.GetNotificationTemplateByCode(code);
                    if (notifytemplate != null)
                    {
                        var actualReceivers = rosterCoaches.Select(x => new IdEmailArrayModel() { Id = x.UserId, Email = x.Email }).ToList();
                        var sbMain = new StringBuilder();
                        sbMain.Append(notifytemplate.Text);
                        sbMain.Replace("%EVENTNAME%", eventInfo.EventTitle);
                        sbMain.Replace("%TODATE%", eventInfo.EndDate.ToString("MM-dd-yyyy h:mm tt"));
                        sbMain.Replace("%FROMDATE%", eventInfo.StartDate.ToString("MM-dd-yyyy h:mm tt"));
                        sbMain.Replace("%ORGNAME%", orgName);
                        _notificationViewService.PushNotification(user.UserId, null, actualReceivers.Select(x => x.Id).Where(x => x != user.UserId).ToArray(), notifytemplate.Title, sbMain.ToString(), sbMain.ToString(), DateTime.UtcNow, "C", "C", "");
                        return actualReceivers;
                    }
                }

                return new List<IdEmailArrayModel>();
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(new Exception("Error in " + code));
                ErrorSignal.FromCurrentContext().Raise(ex);
                return new List<IdEmailArrayModel>();
            }
        }

        public List<IdEmailArrayModel> SendPlayerWhenGameRosterApprovedNotif(List<GameRosterPlayerUserId> rosterPlayers, UserInfo user, EventDetailModel eventInfo, string orgName, string seasonTeamName)
        {
            const string code = "RST0013";
            try
            {

                var notifytemplate = _notificationTemplateService.GetNotificationTemplateByCode(code);
                if (notifytemplate != null)
                {
                    var actualReceivers = rosterPlayers.Select(x => new IdEmailArrayModel() { Id = x.UserId, Email = x.Email }).ToList();
                    var eventDate = _taskService.GetEventDateText(new EventDetailsViewModel
                    {
                        StartDate = eventInfo.StartDateWithTimeZone,
                        EndDate = eventInfo.EndDateWithTimeZone,
                        AllDayFlag = eventInfo.AllDayFlag,
                        EventTimeZone = eventInfo.EventTimeZone
                    });

                    var sbMain = new StringBuilder();
                    sbMain.Append(notifytemplate.Text);
                    sbMain.Replace("%EVENTNAME%", eventInfo.EventTitle);
                    //sbMain.Replace("%TODATE%", eventInfo.EndDate.ToString("MM-dd-yyyy h:mm tt"));
                    sbMain.Replace("%FROMDATE%", eventDate);
                    sbMain.Replace("%ORGNAME%", orgName);
                    sbMain.Replace("%TEAMNAME%", seasonTeamName);
                    sbMain.Replace("%CREATEDBY%", eventInfo.CreatedBy);

                    var userIdArray = actualReceivers.Select(x => x.Id).Where(x => x != user.UserId).ToArray();
                    _notificationViewService.PushNotification(user.UserId, null, userIdArray, notifytemplate.Title, sbMain.ToString(), sbMain.ToString(), DateTime.UtcNow, "C", "C", "","","Scheduler", eventInfo.EventMetaId.ToString());

                    var customData = new JObject()
                    {
                        //{"Module", "GameRoster"},
                        //{"Action", eventInfo.EventMetaId }
                          {"Module", "Scheduler"},
                          {"Action", "EventDetail"},
                          { "EventMetaId",eventInfo.EventMetaId.ToString()}

                    };
                    _pushNotificationSender.SendNotificationToDevice(userIdArray, sbMain.ToString(), customData);

                    return actualReceivers;
                }
                return new List<IdEmailArrayModel>();
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(new Exception("Error in " + code));
                ErrorSignal.FromCurrentContext().Raise(ex);
                return new List<IdEmailArrayModel>();
            }
        }

        public List<IdEmailArrayModel> SendCoachDeletedNotif(AssignedTeamCoachGeneralInfo seasonCoachInfo, UserInfo user)
        {
            const string code = "ORG0008";
            try
            {
                var notifytemplate = _notificationTemplateService.GetNotificationTemplateByCode(code);
                if (notifytemplate != null)
                {
                    //var actualReceivers = _notificationTemplateService.GetNoticeReceiversByCoachId(seasonCoachInfo.CoachId, user.UserId, notifytemplate.Recipients);
                    var actualReceivers = _notificationTemplateService.GetNoticeReceiversByCoachIdV2(seasonCoachInfo.CoachId, user.UserId, notifytemplate.Recipients);

                    var sbMain = new StringBuilder();
                    sbMain.Append(notifytemplate.Text);
                    sbMain.Replace("%COACHNAME%", seasonCoachInfo.FullName);
                    sbMain.Replace("%TEAMNAME%", seasonCoachInfo.SeasonTeamName);
                    sbMain.Replace("%TEAMSKILLLEVEL%", "( " + seasonCoachInfo.PlayingCategoryName + " )");
                    _notificationViewService.PushNotification(user.UserId, null, actualReceivers.Select(x => x.Id).Where(x => x != user.UserId).ToArray(), notifytemplate.Title, sbMain.ToString(), sbMain.ToString(), DateTime.UtcNow, "C", "C", "");
                    return actualReceivers;
                }
                return new List<IdEmailArrayModel>();
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(new Exception("Error in " + code));
                ErrorSignal.FromCurrentContext().Raise(ex);
                return new List<IdEmailArrayModel>();
            }
        }

        public void SendSponsorAddedNotif(string sponsorName, UserInfo user, int orgId)
        {
            const string code = "ORG0006";
            try
            {
                var notifytemplate = _notificationTemplateService.GetNotificationTemplateByCode(code);
                if (notifytemplate != null)
                {
                    //var actualReceivers = _notificationTemplateService.GetNoticeReceivers(orgId, user.UserId, notifytemplate.Recipients);
                    var actualReceivers = _notificationTemplateService.GetNoticeReceiversV2(orgId, user.UserId, notifytemplate.Recipients);
                    var sbMain = new StringBuilder();
                    sbMain.Append(notifytemplate.Text);
                    sbMain.Replace("%USERNAME%", sponsorName);
                    _notificationViewService.PushNotification(orgId, null, actualReceivers.ToArray(), notifytemplate.Title, sbMain.ToString(), sbMain.ToString(), DateTime.UtcNow, "C", "T", "");
                }
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(new Exception("Error in " + code));
                ErrorSignal.FromCurrentContext().Raise(ex);
            }
        }

        public void SendSponsorDeletedNotif(OrgSponsorEntModel sponsor, UserInfo user)
        {
            const string code = "ORG0007";
            try
            {
                var notifytemplate = _notificationTemplateService.GetNotificationTemplateByCode(code);
                if (notifytemplate != null)
                {
                    //var actualReceivers = _notificationTemplateService.GetNoticeReceivers(sponsor.OrganizationId, user.UserId, notifytemplate.Recipients);
                    var actualReceivers = _notificationTemplateService.GetNoticeReceiversV2(sponsor.OrganizationId, user.UserId, notifytemplate.Recipients);
                    var sbMain = new StringBuilder();
                    sbMain.Append(notifytemplate.Text);
                    sbMain.Replace("%USERNAME%", sponsor.SponsorName);
                    _notificationViewService.PushNotification(sponsor.OrganizationId, null, actualReceivers.ToArray(), notifytemplate.Title, sbMain.ToString(), sbMain.ToString(), DateTime.UtcNow, "C", "T", "");
                }
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(new Exception("Error in " + code));
                ErrorSignal.FromCurrentContext().Raise(ex);
            }
        }

        public void SendOrgCoachAddedNotif(OrgUserModel coach)
        {
            const string code = "ORG0001";
            try
            {
                var notifytemplate = _notificationTemplateService.GetNotificationTemplateByCode(code);
                if (notifytemplate != null)
                {
                    //var actualReceivers = _notificationTemplateService.GetNoticeReceivers(coach.OrganizationId, coach.UserId, notifytemplate.Recipients);
                    var actualReceivers = _notificationTemplateService.GetNoticeReceiversV2(coach.OrganizationId, coach.UserId, notifytemplate.Recipients);
                    var sbMain = new StringBuilder();
                    sbMain.Append(notifytemplate.Text);
                    sbMain.Replace("%COACHNAME%", coach.FullName);
                    _notificationViewService.PushNotification(coach.OrganizationId, null, actualReceivers.Where(x => x != coach.UserId).ToArray(), notifytemplate.Title, sbMain.ToString(), sbMain.ToString(), DateTime.UtcNow, "C", "C", "");
                }
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(new Exception("Error in " + code));
                ErrorSignal.FromCurrentContext().Raise(ex);
            }
        }

        public void SendSeasonTeamDeletedNotif(SeasonTeamInfo seasonTeam, int seasonTeamId, UserInfo user)
        {
            const string code = "RST0001";
            try
            {
                var notifytemplate = _notificationTemplateService.GetNotificationTemplateByCode(code);
                if (notifytemplate != null)
                {
                    //var actualReceivers = _notificationTemplateService.GetNoticeReceiversBySeasonTeamId(seasonTeamId, user.UserId, notifytemplate.Recipients);
                    var actualReceivers = _notificationTemplateService.GetNoticeReceiversBySeasonTeamIdV2(seasonTeamId, user.UserId, notifytemplate.Recipients);
                    var sbMain = new StringBuilder();
                    sbMain.Append(notifytemplate.Text);
                    sbMain.Replace("%TEAMNAME%", seasonTeam.SeasonTeamName);
                    sbMain.Replace("%COACHNAME%", user.FirstName + " " + user.LastName);
                    _notificationViewService.PushNotification(user.UserId, null, actualReceivers.Where(x => x != user.UserId).ToArray(), notifytemplate.Title, sbMain.ToString(), sbMain.ToString(), DateTime.UtcNow, "C", "C", "");
                }
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(new Exception("Error in " + code));
                ErrorSignal.FromCurrentContext().Raise(ex);
            }
        }

        #endregion
        #region Profile
        public void SendUserDocAddedNotif(string docTypeName, UserInfo user, int orgId)
        {
            const string code = "UP0003";
            try
            {
                var notifytemplate = _notificationTemplateService.GetNotificationTemplateByCode(code);
                if (notifytemplate != null)
                {
                    //var actualReceivers = _notificationTemplateService.GetNoticeReceivers(orgId, user.UserId, notifytemplate.Recipients);
                    var actualReceivers = _notificationTemplateService.GetNoticeReceiversV2(orgId, user.UserId, notifytemplate.Recipients);
                    if (actualReceivers.Count > 0)
                    {
                        var sbMain = new StringBuilder();
                        sbMain.Append(notifytemplate.Text);
                        sbMain.Replace("%USERNAME%", user.FirstName + " " + user.LastName);
                        sbMain.Replace("%DOCUMENTTYPE%", docTypeName);
                        _notificationViewService.PushNotification(orgId, null, actualReceivers.ToArray(), notifytemplate.Title, sbMain.ToString(), sbMain.ToString(), DateTime.UtcNow, "P", "C", "");
                    }
                }
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(new Exception("Error in " + code));
                ErrorSignal.FromCurrentContext().Raise(ex);
            }
        }

        public void SendUserAvailabilityChangedForEventNotif(UserAvailabilityModel userAvailability, UserInfo user, DateTime curDate, DateTime endDate)
        {
            const string code = "UP0006";
            try
            {
                var template = _notificationTemplateService.GetNotificationTemplateByCode(code);
                var coachesToNotify = _taskService.GetCoachesForUnavailableEvent(user.UserId, userAvailability.StartDate ?? curDate, endDate);
                var distinctEventIds = coachesToNotify.Select(x => x.EventMetaId).Distinct();
                foreach (var eventId in distinctEventIds)
                {
                    var thisEvent = coachesToNotify.FirstOrDefault(x => x.EventMetaId == eventId);
                    var reasonText = userAvailability.Note;
                    var events = coachesToNotify.Where(x => x.EventMetaId == eventId);
                    var receivers = events.Select(x => x.UserId).ToArray();
                    string shortMsg = template.Title;
                    string detailMsg = template.Text.Replace("%USERNAME%", user.FirstName + " " + user.LastName);
                    detailMsg = detailMsg.Replace("%EVENTTITLE%", thisEvent != null ? thisEvent.EventTitle : string.Empty);
                    detailMsg = detailMsg.Replace("%REASONTEXT%", reasonText);
                    detailMsg = detailMsg.Replace("%FROMDATE%", (userAvailability.StartDate ?? curDate).ToString("MM/dd/yyyy"));
                    detailMsg = detailMsg.Replace("%TODATE%", endDate.ToString("MM/dd/yyyy"));

                    _notificationViewService.PushNotification(user.UserId, null, receivers, template.Title, shortMsg, detailMsg, null, null, null, string.Empty);

                    var customData = new JObject()
                    {
                        {"Module", "UserProfile"},
                        {"Action", ""}
                    };
                    _pushNotificationSender.SendNotificationToDevice(receivers.ToArray(), shortMsg, customData);
                }
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(new Exception("Error in " + code));
                ErrorSignal.FromCurrentContext().Raise(ex);
            }
        }

        public void SendUserAvailabilityChangedNotifToTeamCoach(UserAvailabilityModel userAvailability, UserInfo user, DateTime curDate, DateTime endDate)
        {
            const string code = "UP0009";
            try
            {
                var template = _notificationTemplateService.GetNotificationTemplateByCode(code);
                //var coachesToNotify = _taskService.GetPlayerSeasonTeamCoaches(user.UserId, userAvailability.SportsId);
                var coachesToNotify = _taskService.GetPlayerTeamCoachAndAdmins(user.UserId, userAvailability.SportsId, true);
                var receivers = coachesToNotify.Select(x => x.UserId).ToArray();
                var shortMsg = user.FirstName + " " + user.LastName + "'s " + template.Title;
                var detailMsg = template.Text.Replace("%USERNAME%", user.FirstName + " " + user.LastName);
                detailMsg = detailMsg.Replace("%FROMDATE%", (userAvailability.StartDate ?? curDate).ToString("MM/dd/yyyy"));
                detailMsg = detailMsg.Replace("%TODATE%", endDate.ToString("MM/dd/yyyy"));
                _notificationViewService.PushNotification(user.UserId, null, receivers, template.Title, shortMsg, detailMsg, null, null, null, string.Empty);

                var customData = new JObject()
                    {
                        {"Module", "UserProfile"},
                        {"Action", ""}
                    };
                _pushNotificationSender.SendNotificationToDevice(receivers.ToArray(), shortMsg, customData);
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(new Exception("Error in " + code));
                ErrorSignal.FromCurrentContext().Raise(ex);
            }
        }

        //New
        public void UserAvailabilityNotifToTeamAndAdminCoach(UserAvailabilityAvailableModel model, UserInfo user, DateTime curDate)
        {
            const string code = "UP0012";
            try
            {
                var template = _notificationTemplateService.GetNotificationTemplateByCode(code);

                var coachesToNotify = _taskService.GetPlayerTeamCoachAndAdmins(user.UserId, model.SportsId, true);
                var receivers = coachesToNotify.Select(x => x.UserId).ToArray();
                var shortMsg = user.FirstName + " " + user.LastName + " is available";
                var detailMsg = template.Text.Replace("%FULLNAME%", user.FirstName + " " + user.LastName);
                detailMsg = detailMsg.Replace("%AVAILABLEDATE%", (model.AvailableDate ?? curDate).ToString("MM/dd/yyyy"));
                _notificationViewService.PushNotification(user.UserId, null, receivers, template.Title, shortMsg, detailMsg, null, null, null, string.Empty);

                var customData = new JObject()
                    {
                        {"Module", "UserProfile"},
                        {"Action", ""}
                    };
                _pushNotificationSender.SendNotificationToDevice(receivers.ToArray(), shortMsg, customData);
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(new Exception("Error in " + code));
                ErrorSignal.FromCurrentContext().Raise(ex);
            }
        }

        #endregion
        #region EventReminder_Survery_Terminated_Singp_DocShared
        public void SendEventReminderNotification(EventMetaReminderModel task, List<int> eventReminderIds, string userType = "")
        {
            const string code = "CAL0018";
            try
            {
                // notification to event attendees.
                var eventReminderNotification = _notificationTemplateService.GetNotificationTemplateByCode(code);//EventReminderNotification
                if (eventReminderNotification != null)
                {
                    var sbMain = new StringBuilder();
                    sbMain.Append(eventReminderNotification.Text);
                    sbMain.Replace("%EVENTNAME%", task.EventTitle);
                    // sbMain.Replace("%STARTDATE%", task.StartDate.ToString("MM-dd-yyyy h:mm tt"));

                    sbMain.Replace("%REMINDERTIME%", task.StartDateWithTimeZone);
                    //if (userType == "CO")
                    //    sbMain.Append(CommonHelper.GetResourceValue("EventReminderCoachNoteInjury"));
                    var shortMessage = sbMain.ToString();
                    var sbMainMobile = new StringBuilder();
                    sbMainMobile.Append(eventReminderNotification.Text);
                    sbMainMobile.Replace("%EVENTNAME%", task.EventTitle);
                    // sbMainMobile.Replace("%STARTDATE%", task.StartDate.ToString("MM-dd-yyyy h:mm tt"));
                    sbMainMobile.Replace("%REMINDERTIME%", task.StartDateWithTimeZone);
                    //if (userType == "CO")
                    //    sbMainMobile.Append(CommonHelper.GetResourceValue("EventReminderCoachNoteInjury"));
                    _notificationViewService.PushNotification(task.OwnerOrganizationId, null, eventReminderIds.ToArray(), eventReminderNotification.Title, shortMessage, sbMain.ToString(), DateTime.UtcNow, "C", "C", "", messageDetailMobile: sbMainMobile.ToString());
                    var customData = new JObject(){
                        {"Module", "Scheduler"},
                        {"Action", "EventDetail"},
                        {"EventMetaId",task.EventMetaId.ToString()}
                    };
                    _pushNotificationSender.SendNotificationToDevice(eventReminderIds.ToArray(), shortMessage, customData);
                }
            }
            catch (Exception ex)
            {
                LogWriter.WriteLogToFile("EnableEventReminderJobLog.txt", " Error:" + ex.Message + ex.StackTrace);
                //ErrorSignal.FromCurrentContext().Raise(new Exception("Error in " + code));
                //ErrorSignal.FromCurrentContext().Raise(ex);
            }
        }
        //Season expire reminder------

        public void SendSeasionExpirationReminderNotification(OrgSeasonExpireReminderModel task, List<int> orgAdminsReminderIds, string userType = "")
        {
            const string code = "SEASON01";
            try
            {

                var seasionExpirationReminderNotification = _notificationTemplateService.GetNotificationTemplateByCode(code);//EventReminderNotification
                if (seasionExpirationReminderNotification != null)
                {
                    var sbMain = new StringBuilder();
                    sbMain.Append(seasionExpirationReminderNotification.Text);
                    sbMain.Replace("%SEASONNAME%", task.SeasonName);
                    sbMain.Replace("%ORGNAME%", task.OrganizationName);
                    sbMain.Replace("%EXPDATE%", task.SeasonEndDate.ToString("MM-dd-yyyy h:mm tt"));

                    // if (userType == "CO")
                    // sbMain.Append(CommonHelper.GetResourceValue("EventReminderCoachNoteInjury"));

                    var shortMessage = sbMain.ToString();
                    var sbMainMobile = new StringBuilder();
                    sbMainMobile.Append(seasionExpirationReminderNotification.Text);
                    sbMainMobile.Replace("%SEASONNAME%", task.SeasonName);
                    sbMainMobile.Replace("%ORGNAME%", task.OrganizationName);
                    sbMainMobile.Replace("%EXPDATE%", task.SeasonEndDate.ToString("MM-dd-yyyy h:mm tt"));

                    _notificationViewService.PushNotification(task.OrganizationId, null, orgAdminsReminderIds.ToArray(), seasionExpirationReminderNotification.Title, shortMessage, sbMain.ToString(), DateTime.UtcNow, "C", "C", "", messageDetailMobile: sbMainMobile.ToString());
                    var customData = new JObject(){
                        {"Module", "Season"},
                        {"Action", "SeasonDetails"},
                        {"SeasonId",task.SeasonId.ToString()}
                    };
                    _pushNotificationSender.SendNotificationToDevice(orgAdminsReminderIds.ToArray(), shortMessage, customData);

                }
            }
            catch (Exception ex)
            {
                LogWriter.WriteLogToFile("EnableSeasonExpirationReminderJobLog.txt", " Error:" + ex.Message + ex.StackTrace);
                //ErrorSignal.FromCurrentContext().Raise(new Exception("Error in " + code));
                //ErrorSignal.FromCurrentContext().Raise(ex);
            }
        }
        //-------------------



        public void SendSurveyIncompleteReminderNotification(SurveyReminderEventsModel task, List<int> surveyUsers)
        {
            const string code = "SUR0001";
            try
            {
                // Reminder notification to invited players that have not completed survey.
                var surveyReminderNotification = _notificationTemplateService.GetNotificationTemplateByCode(code);// Survey Reminder notification
                //Update on 4/18/2017 By Sunil 
                if (surveyReminderNotification != null)
                {
                    var sbMain = new StringBuilder();
                    sbMain.Append(surveyReminderNotification.Text);
                    sbMain.Replace("%EVENTNAME%", task.EventTitle);
                    sbMain.Replace("%ENDDATE%", task.EventDate);
                    // sbMain.Replace("%ENDDATE%", task.SurveyEndDate.ToString("MM-dd-yyyy h:mm tt")); // not used currently
                    var shortMessage = sbMain.ToString();
                    const string module = "Scheduler";
                    string action = task.EventMetaId.ToString();
                    _notificationViewService.PushNotification(0, null, surveyUsers.ToArray(), surveyReminderNotification.Title, sbMain.ToString(), sbMain.ToString(), DateTime.UtcNow, "C", "C", "", module: module, action: action);
                    var customData = new JObject()
                    {
                        {"Module", "Scheduler"},
                        {"Action", "EventDetail"},
                        {"EventMetaId", task.EventMetaId.ToString()},
                        {"StartDate", task.StartDateUtc},
                         {"EndDate", task.EndDateUtc}
                    };
                    _pushNotificationSender.SendNotificationToDevice(surveyUsers.ToArray(), shortMessage, customData);
                }
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(new Exception("Error in " + code));
                ErrorSignal.FromCurrentContext().Raise(ex);
            }
        }

        public void SendSurveyInjuryNotification(SurveyAdminNotificationModel surveyModel, List<OrgAdminUserId> orgAdminUserIds)
        {
            const string code = "SUR0002";
            try
            {
                // Notify org admins about player injury on submitting survey
                var notificationTemplate = _notificationTemplateService.GetNotificationTemplateByCode(code);

                if (notificationTemplate != null)
                {
                    var sbMain = new StringBuilder();
                    sbMain.Append(notificationTemplate.Text);
                    sbMain.Replace("%EVENTTITLE%", surveyModel.EventTitle);
                    //sbMain.Replace("%EVENTDATE%", surveyModel.EventDate.Value.ToString("MM-dd-yyyy hh:mm tt"));
                    sbMain.Replace("%USERFULLNAME%", surveyModel.UserFullName);
                    sbMain.Replace("%SURVEYDATE%", surveyModel.SurveyDate.Value.ToString("MM-dd-yyyy hh:mm tt"));
                    var shortMessage = sbMain.ToString();
                    string module = "UserSurvey";
                    var actionId = (surveyModel.UserSurveyId == null) ? "" : surveyModel.UserSurveyId.ToString();
                    var adminUserIdArray = orgAdminUserIds.Select(x => x.AdminUserId).ToArray();
                    _notificationViewService.PushNotification(0, null, adminUserIdArray, notificationTemplate.Title, sbMain.ToString(), sbMain.ToString(), DateTime.UtcNow, "C", "C", "", module: module, action: actionId);
                    var customData = new JObject()
                    {
                        {"Module", module},
                        {"Action", actionId }
                    };
                    _pushNotificationSender.SendNotificationToDevice(adminUserIdArray, shortMessage, customData);
                }
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(new Exception("Error in " + code));
                ErrorSignal.FromCurrentContext().Raise(ex);
            }
        }

        public void SendPlayerTerminatedNotification(OrgPlayerStatusUpdateViewModel model, List<int> orgAdminUserIds)
        {
            const string code = "UP0010";
            try
            {
                var playerTerminatedNotification = _notificationTemplateService.GetNotificationTemplateByCode(code);// Survey Reminder notification
                if (playerTerminatedNotification != null)
                {
                    //tto be worked on
                    var sbMain = new StringBuilder();
                    sbMain.Append(playerTerminatedNotification.Text);
                    sbMain.Replace("%USERNAME%", model.ByName);
                    sbMain.Replace("%PLAYERNAME%", model.PlayerName);
                    sbMain.Replace("%DATE%", DateTime.UtcNow.ToString("MM-dd-yyyy")); // not used currently
                    sbMain.Append(".");
                    var shortMessage = sbMain.ToString(0, sbMain.ToString().IndexOf('.'));
                    sbMain.Append("<p> Note: " + model.CustomNotificationMessage + "</p>");
                    string module = null, action = null;
                    _notificationViewService.PushNotification(model.ById ?? 0, null, orgAdminUserIds.ToArray(), playerTerminatedNotification.Title, shortMessage, sbMain.ToString(), DateTime.UtcNow, "C", "C", "", module: module, action: action);
                    var customData = new JObject(){
                        {"Module", module},
                        {"Action", action}

                    };
                    _pushNotificationSender.SendNotificationToDevice(orgAdminUserIds.ToArray(), shortMessage, customData);
                }
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(new Exception("Error in " + code));
                ErrorSignal.FromCurrentContext().Raise(ex);
            }
        }
        public void SendNewPlayerSignedUpNotification(List<int> orgAdminUserIds, string playerName, string organizationName)
        {
            const string code = "ORG0011";
            try
            {
                var newPlayerSignedUpNotification = _notificationTemplateService.GetNotificationTemplateByCode(code);// Survey Reminder notification
                if (newPlayerSignedUpNotification != null)
                {
                    //tto be worked on
                    var sbMain = new StringBuilder();
                    sbMain.Append(newPlayerSignedUpNotification.Text);
                    sbMain.Replace("%PLAYERNAME%", playerName);
                    sbMain.Replace("%ORGANIZATIONNAME%", organizationName);
                    //sbMain.Replace("%DATE%", DateTime.UtcNow.ToString("MM-dd-yyyy")); // not used currently
                    sbMain.Append(".");
                    string module = "", action = "";
                    _notificationViewService.PushNotification(0, null, orgAdminUserIds.ToArray(), newPlayerSignedUpNotification.Title, sbMain.ToString(), sbMain.ToString(), DateTime.UtcNow, "O", "C", "", module: module, action: action);
                    var customData = new JObject(){
                        {"Module", module},
                        {"Action", action}

                    };
                    _pushNotificationSender.SendNotificationToDevice(orgAdminUserIds.ToArray(), sbMain.ToString(), customData);
                }
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(new Exception("Error in " + code));
                ErrorSignal.FromCurrentContext().Raise(ex);
            }
        }

        public void SendDocSharedNotification(List<int> orgAdminUserIds, string organizationName, string docTypeName, string userFullName, int userId)
        {
            const string code = "UP0011";
            //  var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            // var playerName = user.FirstName + " " + user.LastName;
            try
            {
                var docSharedNotification = _notificationTemplateService.GetNotificationTemplateByCode(code);// Survey Reminder notification
                if (docSharedNotification != null)
                {
                    //tto be worked on
                    var sbMain = new StringBuilder();
                    sbMain.Append(docSharedNotification.Text);
                    sbMain.Replace("%PLAYERNAME%", userFullName);
                    sbMain.Replace("%DOCUMENTTYPE%", docTypeName);
                    sbMain.Replace("%ORGANIZATIONNAME%", organizationName);
                    //sbMain.Replace("%DATE%", DateTime.UtcNow.ToString("MM-dd-yyyy")); // not used currently
                    sbMain.Append(".");
                    string module = null, action = null;
                    _notificationViewService.PushNotification(userId, null, orgAdminUserIds.ToArray(), docSharedNotification.Title, sbMain.ToString(), sbMain.ToString(), DateTime.UtcNow, "P", "C", "", module: module, action: action);
                    var customData = new JObject(){
                        {"Module", module},
                        {"Action", action}

                    };
                    _pushNotificationSender.SendNotificationToDevice(orgAdminUserIds.ToArray(), sbMain.ToString(), customData);
                }
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(new Exception("Error in " + code));
                ErrorSignal.FromCurrentContext().Raise(ex);
            }
        }
        #endregion
        #region Reservation
        /// <summary>
        /// For Book now Pay Later Email and InApp Notification to both User and Admin
        /// Push notification to Admin Only.
        /// </summary>
        /// <param name="notification"></param>
        public void SendReservationNotification(ReservationNotificationResponseModel notification)
        {
            const string code = "RES0001";
            var reservationNotification = _notificationTemplateService.GetNotificationTemplateByCode(code);
            // Since a user may also be admin 
            // So remove the user for duplicate notifications
            // for the same user.

            // check if user is admin also.
            // if user is an admin then need to send push notification to device.
            var isUserAdmin = notification.NotificationUserDetailModel.AdminUserIds.Any(i => i.AdminUserId == notification.NotificationUserDetailModel.ReservedById);
            // remove user from admin list if user is an admin.
            notification.NotificationUserDetailModel.AdminUserIds.Remove(notification.NotificationUserDetailModel.AdminUserIds.FirstOrDefault(i => i.AdminUserId == notification.NotificationUserDetailModel.ReservedById));
            // convert list of admin user id to array.
            var adminUserIds = ConvertListToArray(notification.NotificationUserDetailModel.AdminUserIds);
            var customData = new JObject(){
                        {"Module", "Reservation"},
                        {"Action", string.Empty}
                    };
            if (reservationNotification != null)
            {
                var sbTitle = new StringBuilder();
                sbTitle.Append(reservationNotification.Title);

                string reservationDetail = GenerateHtmlString(notification.NotificationReservationDetailModel,
                        notification.NotificationPaymentDetailModel);

                if (adminUserIds.Count() > 0)
                {
                    var sbMain = new StringBuilder();
                    sbMain.Append(reservationNotification.Text);


                    sbMain.Replace("%USERNAME%", notification.NotificationUserDetailModel.ReservedByName);
                    sbMain.Replace("%RESERVATIONDETAIL%", reservationDetail);
                    _notificationViewService.PushNotification(notification.NotificationUserDetailModel.ReservedById, null, adminUserIds, sbTitle.ToString(), sbTitle.ToString(), sbMain.ToString(), null, "C", "C", null);

                    var sbMobileText = new StringBuilder();
                    sbMobileText.Append(reservationNotification.TextMobile);
                    sbMobileText.Replace("%USERNAME%", notification.NotificationUserDetailModel.ReservedByName);
                    sbMobileText.Replace("%TITLE%", notification.NotificationReservationDetailModel[0].Title);
                    _pushNotificationSender.SendNotificationToDevice(adminUserIds, RemoveTags(sbMobileText), customData);

                }

                if (!string.IsNullOrEmpty(reservationNotification.SelfText))
                {
                    var sbSelfText = new StringBuilder();
                    sbSelfText.Append(reservationNotification.SelfText);
                    sbSelfText.Replace("%RESERVATIONDETAIL%", reservationDetail);
                    _notificationViewService.PushNotification(notification.NotificationUserDetailModel.ReservedById, null, new int[] { notification.NotificationUserDetailModel.ReservedById }, sbTitle.ToString(), sbTitle.ToString(), sbSelfText.ToString(), DateTime.UtcNow, "O", "P", "");

                    if (isUserAdmin)
                    {
                        var sbMobileText = new StringBuilder();
                        sbMobileText.Append(reservationNotification.TextMobile);
                        sbMobileText.Replace("%USERNAME%", notification.NotificationUserDetailModel.ReservedByName);
                        sbMobileText.Replace("%TITLE%", notification.NotificationReservationDetailModel[0].Title);
                        _pushNotificationSender.SendNotificationToDevice(adminUserIds, RemoveTags(sbMobileText), customData);
                    }
                }
            }
        }
        /// <summary>
        /// In case of reservation Shift 
        /// User as well as Admins should be notified
        /// through Email, InApp and Push notification.
        /// </summary>
        /// <param name="notification"></param>
        public void SendReservationChangeNotification(ReservationNotificationResponseModel notification)
        {
            const string code = "RES0002";
            var customData = new JObject(){
                        {"Module", "Reservation"},
                        {"Action", string.Empty}

                    };
            var reservationNotification = _notificationTemplateService.GetNotificationTemplateByCode(code);
            //string title = string.Empty, date = string.Empty;
            // check if user is admin also.
            //var isUserAdmin = notification.NotificationUserDetailModel.AdminUserIds.Any(i => i.AdminUserId == notification.NotificationUserDetailModel.ReservedById);
            // remove user from admin list if user is an admin.
            notification.NotificationUserDetailModel.AdminUserIds.Remove(notification.NotificationUserDetailModel.AdminUserIds.FirstOrDefault(i => i.AdminUserId == notification.NotificationUserDetailModel.ReservedById));
            // convert list of admin user id to array.
            var adminUserIds = ConvertListToArray(notification.NotificationUserDetailModel.AdminUserIds);
            if (reservationNotification != null)
            {
                string reservationDetail = GenerateHtmlString(notification.NotificationReservationDetailModel, null);

                var sbTitle = new StringBuilder();
                sbTitle.Append(reservationNotification.Title);

                if (adminUserIds.Count() > 0)
                {
                    var sbMain = new StringBuilder();
                    sbMain.Append(reservationNotification.Text);
                    sbMain.Replace("%USERNAME%", notification.NotificationUserDetailModel.ReservedByName);
                    sbMain.Replace("%RESERVATIONDETAIL%", reservationDetail);
                    _notificationViewService.PushNotification(notification.NotificationUserDetailModel.ReservedById, null, adminUserIds, sbTitle.ToString(), sbTitle.ToString(), sbMain.ToString(), null, "C", "C", null);

                    var sbMobileText = new StringBuilder();
                    sbMobileText.Append(reservationNotification.TextMobile);
                    sbMain.Replace("%TITLE%", "\"" + notification.NotificationReservationDetailModel[0].Title + "\"");
                    _pushNotificationSender.SendNotificationToDevice(adminUserIds, RemoveTags(sbMobileText), customData);
                }

                if (!string.IsNullOrEmpty(reservationNotification.SelfText))
                {
                    var sbSelfText = new StringBuilder();
                    sbSelfText.Append(reservationNotification.SelfText);
                    sbSelfText.Replace("%RESERVATIONDETAIL%", reservationDetail);
                    _notificationViewService.PushNotification(notification.NotificationUserDetailModel.ReservedById, null, new int[] { notification.NotificationUserDetailModel.ReservedById }, sbTitle.ToString(), sbTitle.ToString(), sbSelfText.ToString(), DateTime.UtcNow, "O", "P", "");
                    _pushNotificationSender.SendNotificationToDevice(new int[] { notification.NotificationUserDetailModel.ReservedById }, RemoveTags(sbSelfText), customData);
                }
            }
        }
        public void SendReservationPaidNotification(ReservationNotificationResponseModel notification)
        {
            const string code = "RES0007";
            var customData = new JObject(){
                        {"Module", "Reservation"},
                        {"Action", string.Empty}

                    };
            var reservationNotification = _notificationTemplateService.GetNotificationTemplateByCode(code);
            // check if user is admin also.
            var isUserAdmin = notification.NotificationUserDetailModel.AdminUserIds.Any(i => i.AdminUserId == notification.NotificationUserDetailModel.ReservedById);
            // remove user from admin list if user is an admin.
            notification.NotificationUserDetailModel.AdminUserIds.Remove(notification.NotificationUserDetailModel.AdminUserIds.FirstOrDefault(i => i.AdminUserId == notification.NotificationUserDetailModel.ReservedById));
            // convert list of admin user id to array.
            var adminUserIds = ConvertListToArray(notification.NotificationUserDetailModel.AdminUserIds);
            if (reservationNotification != null)
            {
                string reservationDetail = GenerateHtmlString(notification.NotificationReservationDetailModel,
                        notification.NotificationPaymentDetailModel);

                if (adminUserIds.Count() > 0)
                {
                    var sbMain = new StringBuilder();
                    sbMain.Append(reservationNotification.Text);
                    sbMain.Replace("%USERNAME%", notification.NotificationUserDetailModel.ReservedByName);
                    sbMain.Replace("%RESERVATIONDETAIL%", reservationDetail);

                    _notificationViewService.PushNotification(notification.NotificationUserDetailModel.ReservedById, null, adminUserIds, reservationNotification.Title, reservationNotification.Title, sbMain.ToString(), DateTime.UtcNow, "C", "C", null);

                    var sbMobileText = new StringBuilder();
                    sbMobileText.Append(reservationNotification.TextMobile);
                    sbMobileText.Replace("%USERNAME%", notification.NotificationUserDetailModel.ReservedByName);
                    sbMobileText.Replace("%AMOUNT%", string.Format("${0:0.00}", notification.NotificationPaymentDetailModel.TotalAmount));
                    sbMobileText.Replace("%ACTIVITYAREA%", notification.NotificationReservationDetailModel[0].ActivityArea);
                    sbMobileText.Replace("%TITLE%", notification.NotificationReservationDetailModel[0].Title);
                    sbMobileText.Replace("%DATE%", string.Format("{0}-{1}", notification.NotificationReservationDetailModel[0].StartDate.ToString("MM-dd-yyyy hh:mm tt"), notification.NotificationReservationDetailModel[0].EndDate.ToString("hh:mm tt")));
                    _pushNotificationSender.SendNotificationToDevice(adminUserIds, RemoveTags(sbMobileText), customData);
                }
                if (!string.IsNullOrEmpty(reservationNotification.SelfText))
                {
                    var sbSelfText = new StringBuilder();
                    sbSelfText.Append(reservationNotification.SelfText);
                    sbSelfText.Replace("%RESERVATIONDETAIL%", reservationDetail);
                    _notificationViewService.PushNotification(notification.NotificationUserDetailModel.ReservedById, null, new int[] { notification.NotificationUserDetailModel.ReservedById }, reservationNotification.Title, reservationNotification.Title, sbSelfText.ToString(), DateTime.UtcNow, "O", "P", "");
                    if (isUserAdmin)
                    {
                        _pushNotificationSender.SendNotificationToDevice(new int[] { notification.NotificationUserDetailModel.ReservedById }, RemoveTags(sbSelfText), customData);
                    }
                }
            }
        }
        public void SendReservationConfirmationNotification(ReservationNotificationResponseModel notification)
        {
            const string code = "RES0003";
            var reservationNotification = _notificationTemplateService.GetNotificationTemplateByCode(code);
            if (reservationNotification != null)
            {
                var sbMain = new StringBuilder();
                sbMain.Append(reservationNotification.SelfText);

                string reservationDetail = GenerateHtmlString(notification.NotificationReservationDetailModel, notification.NotificationPaymentDetailModel);
                sbMain.Replace("%RESERVATIONDETAIL%", reservationDetail);

                _notificationViewService.PushNotification(notification.NotificationUserDetailModel.ReservedById, null, new int[] { notification.NotificationUserDetailModel.ReservedById }, reservationNotification.Title, reservationNotification.Title, sbMain.ToString(), null, "C", "C", null);
                var customData = new JObject(){
                        {"Module", "Reservation"},
                        {"Action", string.Empty}

                    };

                var sbMobileText = new StringBuilder();
                sbMobileText.Append(reservationNotification.TextMobile);
                sbMobileText.Replace("%TITLE%", notification.NotificationReservationDetailModel[0].Title);
                _pushNotificationSender.SendNotificationToDevice(new int[] { notification.NotificationUserDetailModel.ReservedById }, RemoveTags(sbMobileText), customData);
            }
        }
        private string GenerateHtmlString(List<NotificationReservationDetailModel> list, NotificationPaymentDetailModel payment)
        {
            StringBuilder htmlBuilder = new StringBuilder();
            foreach (var item in list)
            {
                htmlBuilder.Append("<br /><p>").Append("Activity Area: ").Append(item.ActivityArea).Append("</p>");
                htmlBuilder.Append("<p>").Append("Title: ").Append(item.Title).Append("</p>");
                htmlBuilder.Append("<p>").Append("Date: ").Append(item.StartDate.ToString("MM/dd/yyyy hh:mm tt")).Append("-").Append(item.EndDate.ToString("hh:mm tt")).Append(string.Format(" ({0})", item.Timezone)).Append("</p>");
                htmlBuilder.Append("<p>").Append("Location: ").Append(item.Location).Append("</p>");
            }

            if (payment != null)
            {
                htmlBuilder.Append("<br /><p>")
                    .Append(string.Format("Total Amount: ${0: 0.00}", payment.TotalAmount))
                    .Append("</p>");

                if (payment.DiscountAmount > 0)
                {
                    htmlBuilder.Append("<p>")
                        .Append(string.Format("Discount: ${0: 0.00}", payment.DiscountAmount))
                        .Append("</p>");
                }

                htmlBuilder.Append("<p>").Append("Payment Date: ").Append(payment.PaymentDate.ToString("MM/dd/yyyy")).Append("</p>");
            }
            return htmlBuilder.ToString();
        }
        public void SendReservationAutoPayNotification(ReservationNotificationResponseModel notification)
        {
            const string code = "RES0004";

            var customData = new JObject(){
                        {"Module", "Reservation"},
                        {"Action", string.Empty}
                    };
            var reservationNotification = _notificationTemplateService.GetNotificationTemplateByCode(code);
            // check if user is admin also.
            var isUserAdmin = notification.NotificationUserDetailModel.AdminUserIds.Any(i => i.AdminUserId == notification.NotificationUserDetailModel.ReservedById);
            // remove user from admin list if user is an admin.
            notification.NotificationUserDetailModel.AdminUserIds.Remove(notification.NotificationUserDetailModel.AdminUserIds.FirstOrDefault(i => i.AdminUserId == notification.NotificationUserDetailModel.ReservedById));
            // convert list of admin user id to array.
            var adminUserIds = ConvertListToArray(notification.NotificationUserDetailModel.AdminUserIds);
            if (reservationNotification != null)
            {
                string reservationDetail = GenerateHtmlString(notification.NotificationReservationDetailModel,
                        notification.NotificationPaymentDetailModel);

                if (adminUserIds.Count() > 0)
                {
                    var sbMain = new StringBuilder();
                    sbMain.Append(reservationNotification.Text);
                    sbMain.Replace("%USERNAME%", notification.NotificationUserDetailModel.ReservedByName);
                    sbMain.Replace("%AMOUNT%", string.Format("${0:0.00}", notification.NotificationPaymentDetailModel.TotalAmount));
                    sbMain.Replace("%RESERVATIONDETAIL%", reservationDetail);

                    _notificationViewService.PushNotification(notification.NotificationUserDetailModel.ReservedById, null, adminUserIds, reservationNotification.Title, reservationNotification.Title, sbMain.ToString(), DateTime.UtcNow, "C", "C", null);

                    var sbMobileText = new StringBuilder();
                    sbMobileText.Append(reservationNotification.TextMobile);
                    sbMobileText.Replace("%AMOUNT%", string.Format("${0:0.00}", notification.NotificationPaymentDetailModel.TotalAmount));
                    sbMobileText.Replace("%TITLE%", notification.NotificationReservationDetailModel[0].Title);
                    _pushNotificationSender.SendNotificationToDevice(adminUserIds, RemoveTags(sbMobileText), customData);
                }
                if (!string.IsNullOrEmpty(reservationNotification.SelfText))
                {
                    var sbSelfText = new StringBuilder();
                    sbSelfText.Append(reservationNotification.SelfText);
                    sbSelfText.Replace("%AMOUNT%", string.Format("${0:0.00}", notification.NotificationPaymentDetailModel.TotalAmount));
                    sbSelfText.Replace("%RESERVATIONDETAIL%", reservationDetail);
                    _notificationViewService.PushNotification(notification.NotificationUserDetailModel.ReservedById, null, new int[] { notification.NotificationUserDetailModel.ReservedById }, reservationNotification.Title, reservationNotification.Title, sbSelfText.ToString(), DateTime.UtcNow, "O", "P", "");
                    if (isUserAdmin)
                    {
                        _pushNotificationSender.SendNotificationToDevice(new int[] { notification.NotificationUserDetailModel.ReservedById }, RemoveTags(sbSelfText), customData);
                    }
                }
            }
        }
        public void SendInvalidCardOrCardTypeNotification(PaymentLog model, List<OrgAdminUserId> admins, int userId)
        {
            _notificationViewService.PushNotification(userId, null, ConvertListToArray(admins), "Payment process failed!!", "Payment process failed!!", model.Reason, null, "C", "C", null);
        }
        public void SendReservationRequestNotification(ReservationNotificationResponseModel notification)
        {
            const string code = "RES0005";
            var reservationNotification = _notificationTemplateService.GetNotificationTemplateByCode(code);
            var adminUserIds = ConvertListToArray(notification.NotificationUserDetailModel.AdminUserIds);
            if (reservationNotification != null)
            {
                string reservationDetail = GenerateHtmlString(notification.NotificationReservationDetailModel, null);

                var sbTitle = new StringBuilder();
                sbTitle.Append(reservationNotification.Title);

                var sbMain = new StringBuilder();
                sbMain.Append(reservationNotification.Text);
                sbMain.Replace("%RESERVATIONDETAIL%", reservationDetail);
                _notificationViewService.PushNotification(notification.NotificationUserDetailModel.ReservedById, null, adminUserIds, sbTitle.ToString(), sbTitle.ToString(), sbMain.ToString(), DateTime.UtcNow, "C", "C", null);

                var sbTextMobile = new StringBuilder();
                sbTextMobile.Append(reservationNotification.TextMobile);
                sbTextMobile.Replace("%TITLE%", notification.NotificationReservationDetailModel[0].Title);
                sbTextMobile.Replace("%DATE%", string.Format("{0} - {1} ({2})", notification.NotificationReservationDetailModel[0].StartDate.ToString("MM/dd/yyyy hh:mm tt"), notification.NotificationReservationDetailModel[0].EndDate.ToString("hh:mm tt"), notification.NotificationReservationDetailModel[0].Timezone));
                sbTextMobile.Replace("%STATIONNAME%", notification.NotificationReservationDetailModel[0].ActivityArea);

                var customData = new JObject(){
                        {"Module", "Reservation"},
                        {"Action", string.Empty}
                    };
                _pushNotificationSender.SendNotificationToDevice(adminUserIds, RemoveTags(sbTextMobile), customData);
            }
        }
        public void SendReservationApproveRejectNotification(ReservationNotificationResponseModel notification, string action)
        {
            const string code = "RES0006";
            var reservationNotification = _notificationTemplateService.GetNotificationTemplateByCode(code);
            if (reservationNotification != null)
            {
                string reservationDetail = GenerateHtmlString(notification.NotificationReservationDetailModel, null);

                var sbTitle = new StringBuilder();
                sbTitle.Append(reservationNotification.Title);
                sbTitle.Replace("%ACTION%", action);

                var sbMain = new StringBuilder();
                sbMain.Append(reservationNotification.Text);
                sbMain.Replace("%ACTION%", action);
                sbMain.Replace("%RESERVATIONDETAIL%", reservationDetail);
                _notificationViewService.PushNotification(notification.NotificationUserDetailModel.ReservedById, null, new[] { notification.NotificationUserDetailModel.ReservedById }, sbTitle.ToString(), sbTitle.ToString(), sbMain.ToString(), DateTime.UtcNow, "O", "P", "");


                var sbMobileText = new StringBuilder();
                sbMobileText.Append(reservationNotification.TextMobile);

                sbMobileText.Replace("%ACTION%", action);
                sbMobileText.Replace("%STATIONNAME%", notification.NotificationReservationDetailModel[0].ActivityArea);
                sbMobileText.Replace("%DATE%", string.Format("{0}-{1}", notification.NotificationReservationDetailModel[0].StartDate.ToString("MM-dd-yyyy hh:mm tt"), notification.NotificationReservationDetailModel[0].EndDate.ToString("hh:mm tt")));

                var customData = new JObject(){
                        {"Module", "Reservation"},
                        {"Action", string.Empty}
                    };
                _pushNotificationSender.SendNotificationToDevice(new int[] { notification.NotificationUserDetailModel.ReservedById }, RemoveTags(sbMobileText), customData);
            }
        }
        public void SendReservationCancelNotification(ReservationNotificationResponseModel notification)
        {
            const string code = "RES0008";

            var reservationNotification = _notificationTemplateService.GetNotificationTemplateByCode(code);
            notification.NotificationUserDetailModel.AdminUserIds.Remove(notification.NotificationUserDetailModel.AdminUserIds.FirstOrDefault(i => i.AdminUserId == notification.NotificationUserDetailModel.ReservedById));
            var adminUserIds = ConvertListToArray(notification.NotificationUserDetailModel.AdminUserIds);

            var customData = new JObject(){
                        {"Module", "Reservation"},
                        {"Action", string.Empty}

                    };

            if (reservationNotification != null)
            {
                var sbMobileText = new StringBuilder();
                sbMobileText.Append(reservationNotification.TextMobile);
                sbMobileText.Replace("%TITLE%", notification.NotificationReservationDetailModel[0].Title);

                var sbTitle = new StringBuilder();
                sbTitle.Append(reservationNotification.Title);

                string reservationDetail = GenerateHtmlString(notification.NotificationReservationDetailModel, null);

                if (adminUserIds.Count() > 0)
                {
                    var sbMain = new StringBuilder();
                    sbMain.Append(reservationNotification.Text);
                    sbMain.Replace("%USERNAME%", notification.NotificationUserDetailModel.ReservedByName);
                    sbMain.Replace("%RESERVATIONDETAIL%", reservationDetail);
                    _notificationViewService.PushNotification(notification.NotificationUserDetailModel.ReservedById, null, adminUserIds, sbTitle.ToString(), sbTitle.ToString(), sbMain.ToString(), null, "C", "C", null);
                    _pushNotificationSender.SendNotificationToDevice(adminUserIds, RemoveTags(sbMobileText), customData);
                }

                if (!string.IsNullOrEmpty(reservationNotification.SelfText))
                {
                    var sbSelfText = new StringBuilder();
                    sbSelfText.Append(reservationNotification.SelfText);
                    sbSelfText.Replace("%RESERVATIONDETAIL%", reservationDetail);
                    _notificationViewService.PushNotification(notification.NotificationUserDetailModel.ReservedById, null, new[] { notification.NotificationUserDetailModel.ReservedById }, sbTitle.ToString(), sbTitle.ToString(), sbSelfText.ToString(), DateTime.UtcNow, "O", "P", "");
                    _pushNotificationSender.SendNotificationToDevice(new[] { notification.NotificationUserDetailModel.ReservedById }, RemoveTags(sbMobileText), customData);
                }
            }
        }
        private int[] ConvertListToArray(List<OrgAdminUserId> list)
        {
            var adminUserIds = new int[list.Count];
            var i = 0;
            foreach (var item in list)
            {
                adminUserIds[i] = item.AdminUserId;
                i++;
            }
            return adminUserIds;
        }
        private string RemoveTags(StringBuilder sb)
        {
            return sb.Replace("<p>", "").Replace("</p>", "").Replace("<b>", "").Replace("</b>", "").Replace("<br>", "").Replace("<br/>", "").ToString();
        }
        #endregion Reservation
        #region Org Membership (Recurring Payments )
        //public void OrgMembershipAssignNotification(OrgMembershipAssignNotificationModel notification)
        //{
        //    const string code = "ORGMEM001";
        //    var reservationNotification = _notificationTemplateService.GetNotificationTemplateByCode(code);
        //    if (reservationNotification != null)
        //    {
        //        var sbTitle = new StringBuilder();
        //        sbTitle.Append(reservationNotification.Title);
        //        sbTitle.Replace("%OrgName%", notification.OrgName);
        //        sbTitle.Replace("%OrgMemberShipName%", notification.OrgMemberShipName);

        //        var sbMain = new StringBuilder();
        //        sbMain.Append(reservationNotification.Text);
        //        sbMain.Replace("%OrgName%", notification.OrgName);
        //        sbMain.Replace("%OrgMemberShipName%", notification.OrgMemberShipName);
        //        _notificationViewService.PushNotification(notification.UserId ?? 0, null, notification.Receivers.ToArray(), sbTitle.ToString(), sbTitle.ToString(), sbMain.ToString(), DateTime.UtcNow, "O", "P", "");
        //        //_notificationViewService.PushNotification(user.UserId, null, receivers.ToArray(), playerEventnotification.Title, shortMessage, sbMain.ToString(), DateTime.UtcNow, "C", "P", "", module: "Scheduler", action: task.EventMetaId.ToString(), messageDetailMobile: msgForMobile);
        //        var sbMobileText = new StringBuilder();
        //        sbMobileText.Append(reservationNotification.TextMobile);
        //        sbMobileText.Replace("%OrgName%", notification.OrgName);
        //        sbMobileText.Replace("%OrgMemberShipName%", notification.OrgMemberShipName);
        //        var customData = new JObject(){
        //                {"Module", "OrgMembership"},
        //                {"Action", string.Empty}
        //            };
        //        _pushNotificationSender.SendNotificationToDevice(notification.Receivers.ToArray(), sbMobileText.ToString(), customData);
        //    }
        //}
        //public void OrgMembershipPaymentSuccessNotification(PaymentCommonEmailAndPushNotificationModel model)
        //{
        //    if (model.AdminNotification == true && model.OrgId.HasValue)
        //    {
        //        model.Admin = _taskService.GetOrgAdmins(model.OrgId.Value);
        //    }
        //    const string code = "ORGMEM002";
        //    var customData = new JObject(){
        //                {"Module", "OrgMembership"},
        //                {"Action", string.Empty}
        //            };
        //    var mobileTemplate = _notificationTemplateService.GetNotificationTemplateByCode(code);

        //    var parms = ((IDictionary<string, object>)model.Parms);
        //    var orgMembershipName = CommonHelper.GetDictionaryValue(parms, "OrgMembershipName").ToString();
        //    var fullName = model.FullName; //CommonHelper.GetDictionaryValue(parms, "FullName").ToString();
        //    var date = model.PaidDate; //CommonHelper.GetDictionaryValue(parms, "Date").ToString();
        //    var amount = model.PaidAmount; //CommonHelper.GetDictionaryValue(parms, "AMOUNT");
        //    var useridArray = new int[] { model.UserId };

        //    if (mobileTemplate != null)
        //    {
        //        if (model.Admin.Any())
        //        {
        //            var sbMain = new StringBuilder();
        //            sbMain.Append(mobileTemplate.Text);
        //            sbMain.Replace("%USERNAME%", fullName);
        //            sbMain.Replace("%MEMBERSHIPNAME%", orgMembershipName);
        //            sbMain.Replace("%DATE%", date);
        //            sbMain.Replace("%AMOUNT%", string.Format("${0:0.00}", amount));
        //            _notificationViewService.PushNotification(model.UserId, null, model.Admin.Select(x => x.AdminUserId).ToArray(), mobileTemplate.Title, mobileTemplate.Title, sbMain.ToString(), DateTime.UtcNow, "C", "C", null);
        //            var sbMobileText = new StringBuilder();
        //            sbMobileText.Append(mobileTemplate.TextMobile);
        //            sbMobileText.Replace("%USERNAME%", fullName);
        //            sbMobileText.Replace("%AMOUNT%", string.Format("${0:0.00}", amount));
        //            sbMobileText.Replace("%MEMBERSHIPNAME%", orgMembershipName);
        //            sbMain.Replace("%DATE%", date);
        //            _pushNotificationSender.SendNotificationToDevice(model.Admin.Select(x => x.AdminUserId).ToArray(), RemoveTags(sbMain), customData);
        //        }
        //        if (!string.IsNullOrEmpty(mobileTemplate.SelfText) && model.UserId > 0)
        //        {
        //            var sbSelfText = new StringBuilder();
        //            sbSelfText.Append(mobileTemplate.SelfText);
        //            sbSelfText.Replace("%MEMBERSHIPNAME%", orgMembershipName);
        //            sbSelfText.Replace("%DATE%", date);
        //            sbSelfText.Replace("%AMOUNT%", string.Format("${0:0.00}", amount));
        //            _notificationViewService.PushNotification(model.UserId, null, new int[] { model.UserId }, mobileTemplate.Title, mobileTemplate.Title, sbSelfText.ToString(), DateTime.UtcNow, "O", "P", "");
        //            _pushNotificationSender.SendNotificationToDevice(useridArray, RemoveTags(sbSelfText), customData);
        //        }
        //    }

        //}
        //public void OrgMemberShipCancel(CommonEmailAndPushNotificationModel model)
        //{
        //    if (model.AdminNotification == true && model.OrgId.HasValue)
        //    {
        //        model.Admin = _taskService.GetOrgAdmins(model.OrgId.Value);
        //    }
        //    const string code = "ORGMEM003";
        //    var customData = new JObject(){
        //                {"Module", "OrgMembership"},
        //                {"Action", string.Empty}
        //            };
        //    var mobileTemplate = _notificationTemplateService.GetNotificationTemplateByCode(code);
        //    var parms = ((IDictionary<string, object>)model.Parms);
        //    var orgMembershipName = CommonHelper.GetDictionaryValue(parms, "OrgMembershipName").ToString();
        //    var fullName = CommonHelper.GetDictionaryValue(parms, "FullName").ToString();
        //    var date = CommonHelper.GetDictionaryValue(parms, "Date").ToString();
        //    var orgName = CommonHelper.GetDictionaryValue(parms, "OrgName").ToString();
        //    if (mobileTemplate != null)
        //    {
        //        if (model.Admin != null && model.Admin.Any())
        //        {
        //            var sbMain = new StringBuilder();
        //            sbMain.Append(mobileTemplate.Text);
        //            sbMain.Replace("%USERNAME%", fullName);
        //            sbMain.Replace("%MEMBERSHIPNAME%", orgMembershipName);
        //            sbMain.Replace("%DATE%", date);
        //            sbMain.Replace("%OrgName%", orgName);

        //            _notificationViewService.PushNotification(model.UserId ?? 0, null, model.Admin.Select(x => x.AdminUserId).ToArray(), mobileTemplate.Title, mobileTemplate.Title, sbMain.ToString(), DateTime.UtcNow, "C", "C", null);
        //            var sbMobileText = new StringBuilder();
        //            sbMobileText.Append(mobileTemplate.TextMobile);
        //            sbMobileText.Replace("%USERNAME%", fullName);
        //            sbMobileText.Replace("%MEMBERSHIPNAME%", orgMembershipName);
        //            sbMobileText.Replace("%DATE%", date);
        //            sbMobileText.Replace("%OrgName%", orgName);
        //            _pushNotificationSender.SendNotificationToDevice(model.Admin.Select(x => x.AdminUserId).ToArray(), RemoveTags(sbMain), customData);
        //        }
        //        if (!string.IsNullOrEmpty(mobileTemplate.SelfText) && model.Users != null && model.Users.Any())
        //        {
        //            var sbSelfText = new StringBuilder();
        //            sbSelfText.Append(mobileTemplate.SelfText);
        //            sbSelfText.Replace("%MEMBERSHIPNAME%", orgMembershipName);
        //            sbSelfText.Replace("%DATE%", date);
        //            sbSelfText.Replace("%OrgName%", orgName);
        //            _notificationViewService.PushNotification(model.UserId ?? 0, null, model.Users.Select(x => x.UserId).ToArray(), mobileTemplate.Title, mobileTemplate.Title, sbSelfText.ToString(), DateTime.UtcNow, "O", "P", "");
        //            _pushNotificationSender.SendNotificationToDevice(model.Users.Select(x => x.UserId).ToArray(), RemoveTags(sbSelfText), customData);
        //        }
        //    }

        //}

        public void OrgLicenseBillPaymentSuccessNotification(PaymentCommonEmailAndPushNotificationModel model)
        {
            if (model.AdminNotification == true && model.OrgId.HasValue)
            {
                model.Admin = _taskService.GetOrgAdmins(model.OrgId.Value);
            }
            const string code = "ORGLIC002";
            var customData = new JObject(){
                        {"Module", "OrgMembership"},
                        {"Action", string.Empty}
                    };
            var mobileTemplate = _notificationTemplateService.GetNotificationTemplateByCode(code);
            var parms = ((IDictionary<string, object>)model.Parms);
            // var paidAmount = CommonHelper.GetDictionaryValue(parms, "PAIDAMOUNT").ToString();
            var fullName = model.FullName; //CommonHelper.GetDictionaryValue(parms, "FullName").ToString();
            var date = model.PaidDate; //CommonHelper.GetDictionaryValue(parms, "Date").ToString();
            var amount = model.PaidAmount; //CommonHelper.GetDictionaryValue(parms, "AMOUNT");
            var useridArray = new int[] { model.UserId };

            if (mobileTemplate != null)
            {
                if (model.Admin.Any())
                {
                    var sbMain = new StringBuilder();
                    sbMain.Append(mobileTemplate.Text);
                    sbMain.Replace("%USERNAME%", fullName);
                    sbMain.Replace("%DATE%", date);
                    sbMain.Replace("%PAIDAMOUNT%", string.Format("$ {0: 0.00}", amount));
                    _notificationViewService.PushNotification(model.UserId, null, model.Admin.Select(x => x.AdminUserId).ToArray(), mobileTemplate.Title, mobileTemplate.Title, sbMain.ToString(), DateTime.UtcNow, "C", "C", null);
                    var sbMobileText = new StringBuilder();
                    sbMobileText.Append(mobileTemplate.TextMobile);
                    sbMobileText.Replace("%USERNAME%", fullName);
                    sbMobileText.Replace("%PAIDAMOUNT%", string.Format("$ {0: 0.00}", amount));
                    sbMain.Replace("%DATE%", date);
                    _pushNotificationSender.SendNotificationToDevice(model.Admin.Select(x => x.AdminUserId).ToArray(), RemoveTags(sbMain), customData);
                }
                if (!string.IsNullOrEmpty(mobileTemplate.SelfText) && model.UserId > 0)
                {
                    var sbSelfText = new StringBuilder();
                    sbSelfText.Append(mobileTemplate.SelfText);
                    sbSelfText.Replace("%DATE%", date);
                    sbSelfText.Replace("%PAIDAMOUNT%", string.Format("$ {0: 0.00}", amount));
                    _notificationViewService.PushNotification(model.UserId, null, new int[] { model.UserId }, mobileTemplate.Title, mobileTemplate.Title, sbSelfText.ToString(), DateTime.UtcNow, "O", "P", "");
                    _pushNotificationSender.SendNotificationToDevice(useridArray, RemoveTags(sbSelfText), customData);
                }
            }
        }


        #endregion
        public void OrgLicenseRenewBillReadyNotification(PaymentCommonEmailAndPushNotificationModel model)
        {
            if (model.AdminNotification == true && model.OrgId.HasValue)
            {
                model.Admin = _taskService.GetOrgAdmins(model.OrgId.Value);
            }
            const string code = "ORGLIC001";
            var customData = new JObject(){
                        {"Module", "OrgLicenseBILL"},
                        {"Action", string.Empty}
                    };
            var mobileTemplate = _notificationTemplateService.GetNotificationTemplateByCode(code);
            var parms = ((IDictionary<string, object>)model.Parms);
            // var paidAmount = CommonHelper.GetDictionaryValue(parms, "PAIDAMOUNT").ToString();
            var fullName = model.FullName; //CommonHelper.GetDictionaryValue(parms, "FullName").ToString();
            var date = model.PaidDate; //CommonHelper.GetDictionaryValue(parms, "Date").ToString();
            var amount = model.TotalAmount; //CommonHelper.GetDictionaryValue(parms, "AMOUNT");
            var useridArray = new int[] { model.UserId };

            if (mobileTemplate != null)
            {
                if (model.Admin.Any())
                {
                    var sbMain = new StringBuilder();
                    sbMain.Append(mobileTemplate.Text);
                    sbMain.Replace("%BILLAMOUNT%", string.Format("$ {0: 0.00}", amount));
                    _notificationViewService.PushNotification(model.UserId, null, model.Admin.Select(x => x.AdminUserId).ToArray(), mobileTemplate.Title, mobileTemplate.Title, sbMain.ToString(), DateTime.UtcNow, "C", "C", null);
                    var sbMobileText = new StringBuilder();
                    sbMobileText.Append(mobileTemplate.TextMobile);
                    sbMobileText.Replace("%BILLAMOUNT%", string.Format("$ {0: 0.00}", amount));
                    _pushNotificationSender.SendNotificationToDevice(model.Admin.Select(x => x.AdminUserId).ToArray(), RemoveTags(sbMain), customData);
                }
                if (!string.IsNullOrEmpty(mobileTemplate.SelfText) && model.UserId > 0)
                {
                    var sbSelfText = new StringBuilder();
                    sbSelfText.Append(mobileTemplate.SelfText);
                    sbSelfText.Replace("%BILLAMOUNT%", string.Format("$ {0: 0.00}", amount));
                    _notificationViewService.PushNotification(model.UserId, null, new int[] { model.UserId }, mobileTemplate.Title, mobileTemplate.Title, sbSelfText.ToString(), DateTime.UtcNow, "O", "P", "");
                    _pushNotificationSender.SendNotificationToDevice(useridArray, RemoveTags(sbSelfText), customData);
                }
            }
        }

        public void SendPlayerLicensePaymentNotification(PlayerLicenseEmailResponse model)
        {
            const string code = "PLLIC001";
            var customData = new JObject(){
                        {"Module", "Player-License"},
                        {"Action", string.Empty}
                    };
            var mobileTemplate = _notificationTemplateService.GetNotificationTemplateByCode(code);

            var useridArray = new int[] { model.UserId };

            if (mobileTemplate != null)
            {
                var sbMain = new StringBuilder();
                sbMain.Append(mobileTemplate.Text);
                sbMain.Replace("%AMOUNT%", string.Format("${0:0.00}", model.TotalAmount));
                _notificationViewService.PushNotification(model.UserId, null, useridArray, mobileTemplate.Title, mobileTemplate.Title, sbMain.ToString(), DateTime.UtcNow, "C", "C", null);
                var sbMobileText = new StringBuilder();
                sbMobileText.Append(mobileTemplate.TextMobile);
                sbMobileText.Replace("%AMOUNT%", string.Format("${0:0.00}", model.TotalAmount));
                _pushNotificationSender.SendNotificationToDevice(useridArray, RemoveTags(sbMain), customData);
            }
        }

        public void SendOrgGroupJoinNotificationToOrgAdmins(OrgGroupEmailNotif_GetModel model)
        {
            const string code = "GRP001";
            var notificationTemplate = _notificationTemplateService.GetNotificationTemplateByCode(code);
            var joinedUserFullName = model.OrgGroupMemberList[0].FullName;
            var joinedUserId = model.OrgGroupMemberList[0].UserId;
            var adminUserIds = model.OrgAdminList.Where(x => x.BlockPushNotification != true).Select(x => x.UserId).ToArray();

            var customData = new JObject() {
                        {"Module", "OrgGroup"},
                        {"Action", string.Empty}
                    };
            if (notificationTemplate != null)
            {
                var sbTitle = new StringBuilder();
                sbTitle.Append(notificationTemplate.Title);

                var sbMain = new StringBuilder();
                sbMain.Append(notificationTemplate.Text);

                sbMain.Replace("%FULLNAME%", joinedUserFullName);
                sbMain.Replace("%ORGNAME%", model.OrgGroupDetail.OrganizationName);
                sbMain.Replace("%GROUPNAME%", model.OrgGroupDetail.GroupName);

                _notificationViewService.PushNotification(joinedUserId, null, adminUserIds, sbTitle.ToString(), sbMain.ToString(), sbMain.ToString(), null, "P", "C", null);
                _pushNotificationSender.SendNotificationToDevice(adminUserIds, RemoveTags(sbMain), customData);

                if (!string.IsNullOrEmpty(notificationTemplate.SelfText))
                {
                    var sbSelfText = new StringBuilder();
                    sbSelfText.Append(notificationTemplate.SelfText);
                    sbSelfText.Replace("%ORGNAME%", model.OrgGroupDetail.OrganizationName);
                    sbSelfText.Replace("%GROUPNAME%", model.OrgGroupDetail.GroupName);
                    _notificationViewService.PushNotification(joinedUserId, null, new int[] { joinedUserId }, sbTitle.ToString(), sbSelfText.ToString(), sbSelfText.ToString(), DateTime.UtcNow, "O", "P", "");
                    _pushNotificationSender.SendNotificationToDevice(new int[] { joinedUserId }, RemoveTags(sbSelfText), customData);
                }
            }
        }
    }
}