using System;
using System.Linq;
using System.Text;
using System.Threading;
using Microsoft.AspNet.Identity;
using PPN.API.Helper;
using PPN.Entities.Models.Notification;
using PPN.Entities.StoredProcedures.Models.Scheduler;
using PPN.Service;
using PPN.Service.Notification;
using Repository.Pattern.UnitOfWork;
using System.Collections.Generic;
using PPN.Entities.Models.User;
using PPN.Entities.Models.Scheduler;
using PPN.API.ViewModel;
using PPN.Entities.StoredProcedures.Models.Org;
using PPN.API.Models;
using PPN.Service.Scheduler;
using PPN.API.Providers;
using System.Web.Configuration;
using PPN.Entities.Models.Organization;
using PPN.Entities.StoredProcedures.Models.Reservation;
using PPN.Entities.StoredProcedures.Models;
using PPN.Service.Organization;
using PPN.Service.Parent;

namespace PPN.API.ViewModelService
{
    public interface IQueuedEmailViewModelService
    {
        string GetOrganizationAddressTemplate(int? orgId);
        string GetEventInfoTemplate(EventDetailModel eventInfo);
        void SendEmailForEventSignedUp(EventDetailModel eventInfo, string timeZoneForNotification, UserInfo userInfo = null);
        void SendEmailForEventSignedUp(List<EventDetailModelForTemplate> events, string seasonName);
        void SendEmailForEventChanged(EventDetailsViewModel task, UserInfo user, string orgName, IList<EventInviteesDetailModel> invitedPersons, List<TeamMemberModel> teamMembers, List<EventEmailInvitationModel> newEmailInvitees, string changedInformation, string eventPreviousTitle, string customMessage, string statusChangedNotificationText, bool onlyEventStatusChanged, string currentEventStatus, EventChangedProperties changedProperties);
        void SendEmailForEventStatusChanged(EventDetailsViewModel eventModel, UserInfo user, string orgName, List<EventInviteesDetailModel> invitedPersons, List<TeamMemberModel> teamMembers, List<EventEmailInvitationModel> newEmailInvitees, string eventStatusName, string customMessage);
        void SendEmailForEvaluationInvitees(EventDetailModel task, UserInfo user, IList<EventInviteesDetailModel> invitedPersons, List<TeamMemberModel> teamMembers, List<EventEmailInvitationModel> newEmailInvitees, string returnGuid, string customMessage);
        void SendEmailForTryoutContractChanged(TryoutPlayerDetailModel tryoutDetail, UserInfo user);
        void SendEmailForEventDeleted(EventDetailModel actualEvent, UserInfo user, string orgName, List<EventInviteesDetailModel> inviteesList, List<TeamMemberModel> teamMembers);
        void SendEmailForEventPaymentSuccess(EventDetailModel eventInfo, EventPaymentSuccessModel paymentResponseModel, UserInfo user);
        void SendEmailForEventPaymentSuccess(List<EventDetailModelForTemplate> events, EventPaymentSuccessModel paymentResponseModel, UserInfo user, string seasonName);
        void SendEmailForEventPaymentCashCheck(EventDetailModel eventInfo, UserInfo user);

        void NewOrganizationRegistration(int organizationId, UserInfo user);
        void SendEmailForReservationPayment(ReservationSuccessResponseModel reservationInfo, int organizationId, UserInfo user);
        void SendEmailForReservation(ReservationEmailResponseModel reservationInfo, string templateName, string templateBody);
        void SendEmailForOrgMembershipPayment(PaymentCommonEmailAndPushNotificationModel model);
        void SendEmailForOrgLicenseBillPayment(PaymentCommonEmailAndPushNotificationModel model);
        void SendEmailForOrgGroupJoinFromPublicUrl(OrgGroupEmailNotif_GetModel model, string templateName, string templateBody, string templateBodyAdmin);

    }

    public class QueuedEmailViewModelService : IQueuedEmailViewModelService
    {
        private readonly IEmailUnsubscribedService _emailUnsubscribedService;
        private readonly IMessageTemplateService _messageTemplateService;
        private readonly IAddressService _addressService;
        private readonly IQueuedEmailService _queuedEmailService;
        private readonly IUnitOfWorkAsync _unitOfWorkAsync;
        private readonly CustomUserManager _userManager;
        private readonly ITaskService _taskService;
        private readonly IGuardianViewModelService _guardianViewModelService;
        private readonly IRecurrenceParseProvider _recurrenceParseProvider;
        private readonly IOrgPublicService _orgPublicService;
        private readonly IParentServices _parentServices;

        public QueuedEmailViewModelService(IEmailUnsubscribedService emailUnsubscribedService, IMessageTemplateService messageTemplateService, IAddressService addressService,
            IQueuedEmailService queuedEmailService, IUnitOfWorkAsync unitOfWorkAsync, ITaskService taskService, IRecurrenceParseProvider recurrenceParseProvider,
            IParentServices parentServices, IGuardianViewModelService guardianViewModelService, IOrgPublicService orgPublicService)
        {
            _emailUnsubscribedService = emailUnsubscribedService;
            _messageTemplateService = messageTemplateService;
            _addressService = addressService;
            _queuedEmailService = queuedEmailService;
            _unitOfWorkAsync = unitOfWorkAsync;
            _userManager = Startup.UserManagerFactory();
            _taskService = taskService;
            _recurrenceParseProvider = recurrenceParseProvider;
            _guardianViewModelService = guardianViewModelService;
            _orgPublicService = orgPublicService;
            _parentServices = parentServices;
        }

        #region Common templates

        /// <summary>
        /// Reusable organization info template
        /// </summary>
        /// <param name="orgId"></param>
        /// <returns>string</returns>
        public string GetOrganizationAddressTemplate(int? orgId)
        {
            var sbMessage = new StringBuilder();
            var orgName = string.Empty;
            var orgAddress = string.Empty;
            var orgCity = string.Empty;
            var orgState = string.Empty;
            var zipCode = string.Empty;
            var orgPhone = string.Empty;
            var orgEmail = string.Empty;
            var orgLogo = string.Empty;
            var orgAddressTemplate = _messageTemplateService.GetMessageTemplateByName("OrgAddressTemplate", orgId ?? 0);
            if (orgAddressTemplate == null)
            {
                return "";
            }
            sbMessage.Append(orgAddressTemplate.Body);
            if (orgId != null)
            {

                // var orginfo=_organizationService.get

                var orgAddressInfo = _addressService.Query(x => x.OrganizationId == orgId && x.DeletedDate == null).Include(x => x.StateProvince).Include(x => x.OrganizationInfo).Select().FirstOrDefault();

                if (orgAddressInfo != null)
                {
                    orgName = orgAddressInfo.OrganizationInfo.OrganizationName;
                    orgAddress = orgAddressInfo.Address1;
                    orgCity = orgAddressInfo.City;
                    if (orgAddressInfo.StateProvince != null)
                        orgState = orgAddressInfo.StateProvince.StateName;
                    zipCode = orgAddressInfo.ZipCode;
                    orgPhone = orgAddressInfo.PhoneNumber;
                    orgEmail = orgAddressInfo.Email;
                    orgLogo = orgAddressInfo.OrganizationInfo.ProfilePhoto;
                    if (!string.IsNullOrEmpty(orgLogo))
                    {
                        orgLogo = UtilityHelpers.GetAppSettings("ApiURL") + orgLogo;
                    }
                    sbMessage.Replace("%ORGNAME%", orgName);
                    sbMessage.Replace("%ORGADDRESS%", orgAddress);
                    sbMessage.Replace("%ORGCITY%", string.IsNullOrEmpty(orgCity) ? string.Empty : orgCity);
                    sbMessage.Replace("%ORGSTATE%", string.IsNullOrEmpty(orgState) ? string.Empty : ", " + orgState);
                    sbMessage.Replace("%ORGZIPCODE%", string.IsNullOrEmpty(orgState) ? string.Empty : zipCode);
                    sbMessage.Replace("%ORGPHONENUMBER%", string.IsNullOrEmpty(orgPhone) ? string.Empty : orgPhone);
                    sbMessage.Replace("%ORGEMAIL%", string.IsNullOrEmpty(orgEmail) ? string.Empty : orgEmail);
                    if (string.IsNullOrEmpty(orgLogo))
                    {
                        sbMessage.Replace("%ORGLOGOSRC%", "");
                    }
                    else
                    {
                        var temp = "<img alt='logo' src='" + orgLogo + "' style='height:60px; margin-top:0px; width:60px' />";
                        sbMessage.Replace("%ORGLOGOSRC%", temp);
                    }
                }
                else
                {
                    var data = _orgPublicService.GetOrgPublicInfo(null, orgId, null, CommonHelper.GetApiRootUrl());
                    if (data != null)
                    {
                        sbMessage.Replace("%ORGNAME%", data.OrganizationName);
                        sbMessage.Replace("%ORGADDRESS%", data.StreetAdderss);
                        sbMessage.Replace("%ORGCITY%", string.IsNullOrEmpty(data.City) ? string.Empty : data.City);
                        sbMessage.Replace("%ORGSTATE%", string.IsNullOrEmpty(data.StateName) ? string.Empty : ", " + data.StateName);
                        sbMessage.Replace("%ORGZIPCODE%", string.IsNullOrEmpty(data.Zip) ? string.Empty : data.Zip);
                        sbMessage.Replace("%ORGPHONENUMBER%", string.IsNullOrEmpty(data.PhoneNumber) ? string.Empty : data.PhoneNumber);
                        sbMessage.Replace("%ORGEMAIL%", string.IsNullOrEmpty(data.EmailAddress) ? string.Empty : data.EmailAddress);
                        //  sbMessage.Replace("%ORGLOGOSRC%", string.IsNullOrEmpty(data.ProfilePhoto) ? string.Empty : data.ProfilePhoto);
                        if (string.IsNullOrEmpty(data.ProfilePhoto))
                        {
                            sbMessage.Replace("%ORGLOGOSRC%", "");
                        }
                        else
                        {
                            var temp = "<img alt='logo' src='" + data.ProfilePhoto + "' style='height:60px; margin-top:0px; width:60px' />";
                            sbMessage.Replace("%ORGLOGOSRC%", temp);
                        }

                    }
                }
                sbMessage.Replace("%WEBURL%", UtilityHelpers.GetAppSettings("WebURL"));
            }

            return sbMessage.ToString();
        }

        /// <summary>
        /// Re-usable event template (WIP)
        /// </summary>
        /// <param name="eventInfo"></param>
        /// <returns>string</returns>
        public string GetEventInfoTemplate(EventDetailModel eventInfo)
        {
            var eventInfoTemplate = _messageTemplateService.GetMessageTemplateByName("EventInfoTemplate", eventInfo.OwnerOrganizationId ?? 0);
            var sbMessage = new StringBuilder();

            if (eventInfoTemplate != null)
            {
                sbMessage.Append(eventInfoTemplate.Body);
                sbMessage.Replace("%EVENTNAME%", eventInfo.EventTitle);
                sbMessage.Replace("%EVENTSTARTDATE%", Convert.ToDateTime(eventInfo.StartDateWithTimeZone).ToString("ddd, MMM dd, yyyy"));
                sbMessage.Replace("%EVENTSTARTTIME%", Convert.ToDateTime(eventInfo.StartDateWithTimeZone).ToString("hh:mm tt") + " (" + eventInfo.TimeZoneDisplayName + ")");
                sbMessage.Replace("%EVENTLOCATION%", string.IsNullOrEmpty(eventInfo.Location) ? string.Empty : eventInfo.Location);
                sbMessage.Replace("%ORGSEASON%", string.IsNullOrEmpty(eventInfo.SeasonName) ? string.Empty : eventInfo.SeasonName);
            }

            return sbMessage.ToString();
        }

        #endregion

        #region Email Notification

        public void SendEmailForEventSignedUp(EventDetailModel eventInfo, string timeZoneForNotification, UserInfo userInfo = null)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            if (userInfo != null && userInfo.UserId > 0)
            {
                user = userInfo;
            }

            var isUnsubscribed = _emailUnsubscribedService.CheckIfEmailIsUnsubscribed(user.UserEmail, eventInfo.OwnerOrganizationId);
            if (!isUnsubscribed)
            {
                // Push to Queued Email if email template is found
                var eventSignUpResponseTemplate = _messageTemplateService.GetMessageTemplateByName("EventSignupResponse", eventInfo.OwnerOrganizationId ?? 0);
                if (eventSignUpResponseTemplate != null)
                {
                    var emailAccount = eventSignUpResponseTemplate.EmailAccount;
                    if (emailAccount != null)
                    {
                        var currentUserFullName = user.FirstName + " " + user.LastName;
                        // replace placeholders in email template
                        var emailSubject = eventSignUpResponseTemplate.Subject;
                        emailSubject = emailSubject.Replace("%FULLNAME%", currentUserFullName);
                        emailSubject = emailSubject.Replace("%EVENTNAME%", eventInfo.EventTitle);
                        //var data = _taskService.GetEventInviteesDetails(Convert.ToInt32(returnPrimaryId),user.UserId);
                        var sbMessage = new StringBuilder();
                        sbMessage.Append(eventSignUpResponseTemplate.Body);
                        sbMessage.Replace("%EVENTNAME%", eventInfo.EventTitle);
                        //sbMessage.Replace("%EVENTENDDATETIME%", Convert.ToDateTime(eventInfo.EndDateWithTimeZone).ToString("M/d/yyyy h:mm tt") + " (" + timeZoneForNotification + ")");
                        sbMessage.Replace("%EVENTSTARTDATE%", Convert.ToDateTime(eventInfo.StartDateWithTimeZone).ToString("ddd MMM dd, yyyy"));


                        sbMessage.Replace("%EVENTSTARTTIME%", Convert.ToDateTime(eventInfo.StartDateWithTimeZone).ToString("h:mm tt") + " (" + timeZoneForNotification + ")");
                        sbMessage.Replace("%EVENTLOCATION%", string.IsNullOrEmpty(eventInfo.Location) ? string.Empty : eventInfo.Location);
                        sbMessage.Replace("%ORGSEASON%", string.IsNullOrEmpty(eventInfo.SeasonName) ? string.Empty : eventInfo.SeasonName);

                        sbMessage.Replace("%FULLNAME%", currentUserFullName);
                        sbMessage.Replace("%WEBURL%", UtilityHelpers.GetAppSettings("WebURL"));

                        var orgAddress = this.GetOrganizationAddressTemplate(eventInfo.OwnerOrganizationId);
                        sbMessage.Replace("%ORGADDRESSTEMPLATE%", orgAddress);

                        var orgName = eventInfo.OwnerOrganizationName;
                        emailSubject = emailSubject.Replace("%ORGNAME%", orgName);

                        var cc = string.Empty;
                        var userGuardiansOfInvitees = _parentServices.GetNotificationReceivingGuardiansUsingUserId(user.UserId);
                        if (userGuardiansOfInvitees.Any() && userGuardiansOfInvitees.Any(x => x.UserId == user.UserId))
                        {
                            cc = string.Join(";", userGuardiansOfInvitees.Where(x => x.UserId == user.UserId).Select(x => x.Email).ToArray());
                        }

                        // Push to Queued Email
                        var queuedEmail = new QueuedEmail
                        {
                            To = user.UserEmail,
                            Subject = emailSubject,
                            Priority = 20,
                            SentTries = 0,
                            CreatedOnUtc = DateTime.UtcNow
                        };

                        if (!string.IsNullOrEmpty(cc))
                            queuedEmail.CC = cc;

                        queuedEmail.SentTries = 0;
                        queuedEmail.ToName = currentUserFullName;
                        queuedEmail.FromName = string.IsNullOrEmpty(orgName) ? emailAccount.DisplayName : orgName;
                        queuedEmail.From = emailAccount.Email;
                        queuedEmail.EmailAccountId = emailAccount.Id;
                        queuedEmail.Body = sbMessage.ToString();
                        _queuedEmailService.InsertQueuedEmail(queuedEmail, user.UserId);
                        _unitOfWorkAsync.SaveChanges();
                    }
                }
            }
        }
        public void SendEmailForEventSignedUp(List<EventDetailModelForTemplate> events, string seasonName)
        {
            var eventInfo = events[0];
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

            var isUnsubscribed = _emailUnsubscribedService.CheckIfEmailIsUnsubscribed(user.UserEmail, eventInfo.OwnerOrganizationId);
            if (!isUnsubscribed)
            {
                // Push to Queued Email if email template is found
                var eventSignUpResponseTemplate = _messageTemplateService.GetMessageTemplateByName("MultipleEventSignupResponse", eventInfo.OwnerOrganizationId ?? 0);
                if (eventSignUpResponseTemplate != null)
                {
                    var emailAccount = eventSignUpResponseTemplate.EmailAccount;
                    if (emailAccount != null)
                    {
                        var currentUserFullName = user.FirstName + " " + user.LastName;
                        // replace placeholders in email template
                        var emailSubject = eventSignUpResponseTemplate.Subject;
                        emailSubject = emailSubject.Replace("%FULLNAME%", currentUserFullName);
                        emailSubject = emailSubject.Replace("%EVENTNAME%", eventInfo.EventTitle);

                        var sbMessage = new StringBuilder();
                        sbMessage.Append(eventSignUpResponseTemplate.Body);

                        var eventHtml = string.Empty;

                        eventHtml += "<table cellpadding='10' cellspacing='0'>" +
                                     "<thead><tr>" +
                                    "<td>Event</td><td>Date</td><td>Location</td><td>Season</td>" +
                                    "</tr></thead>" +
                                    "<tbody>";
                        foreach (var evt in events)
                        {
                            eventHtml += "<tr>";
                            eventHtml += "<td>" + evt.EventTitle + "</td>";
                            eventHtml += "<td>" + Convert.ToDateTime(evt.StartDateWithTimeZone).ToString("M/d/yyyy h:mm tt") + " (" + evt.TimeZoneDisplayName + ")" + "</td>";
                            eventHtml += "<td>" + (string.IsNullOrEmpty(evt.Location) ? string.Empty : "at " + evt.Location) + "</td>";
                            eventHtml += "<td>" + (string.IsNullOrEmpty(seasonName) ? string.Empty : seasonName) + "</td>";
                            eventHtml += "</tr>";
                        }
                        eventHtml += "</tbody>" +
                                     "</table>";
                        sbMessage.Replace("%MULTIPLEEVENTS%", eventHtml);

                        sbMessage.Replace("%FULLNAME%", currentUserFullName);
                        sbMessage.Replace("%WEBURL%", UtilityHelpers.GetAppSettings("WebURL"));

                        var orgAddress = this.GetOrganizationAddressTemplate(eventInfo.OwnerOrganizationId);
                        sbMessage.Replace("%ORGADDRESSTEMPLATE%", orgAddress);

                        var orgName = eventInfo.OwnerOrganizationName;
                        emailSubject = emailSubject.Replace("%ORGNAME%", orgName);
                        // Push to Queued Email
                        var queuedEmail = new QueuedEmail
                        {
                            To = user.UserEmail,
                            Subject = emailSubject,
                            Priority = 20,
                            SentTries = 0,
                            CreatedOnUtc = DateTime.UtcNow
                        };
                        queuedEmail.SentTries = 0;
                        queuedEmail.ToName = currentUserFullName;
                        queuedEmail.FromName = string.IsNullOrEmpty(orgName) ? emailAccount.DisplayName : orgName;
                        queuedEmail.From = emailAccount.Email;
                        queuedEmail.EmailAccountId = emailAccount.Id;
                        queuedEmail.Body = sbMessage.ToString();
                        _queuedEmailService.InsertQueuedEmail(queuedEmail, user.UserId);
                        _unitOfWorkAsync.SaveChanges();
                    }
                }
            }
        }
        public void SendEmailForEventChanged(EventDetailsViewModel task, UserInfo user, string orgName, IList<EventInviteesDetailModel> invitedPersons, List<TeamMemberModel> teamMembers, List<EventEmailInvitationModel> newEmailInvitees, string changedInformation, string eventPreviousTitle, string customMessage, string statusChangedNotificationText, bool onlyEventStatusChanged, string currentEventStatus, EventChangedProperties changedProperties)
        {
            // Start: Event mail notification when event title, datetime, location is changed
            var eventChangedNotifyMail = _messageTemplateService.GetMessageTemplateByName("EventChangedNotifyMail", task.OwnerOrganizationId ?? 0);
            if (eventChangedNotifyMail != null)
            {
                var emailAccount = eventChangedNotifyMail.EmailAccount;
                if (emailAccount != null)
                {
                    //this part is for the recurring event
                    var datetimeArray = _taskService.GetEventDateTimeText(task);
                    var recurrenceTime = string.Empty;
                    DateTime? recurrenceLastDate = null;
                    var tempTime = string.Empty;
                    if (!string.IsNullOrEmpty(task.RecurrenceRule))
                    {
                        recurrenceTime = _recurrenceParseProvider.GetOccurrenceSummery(task.StartDate, task.EndDate, task.RecurrenceRule);
                        recurrenceLastDate = _recurrenceParseProvider.GetEndDateOfLastOccurrence(task.StartDate, task.EndDate, task.RecurrenceRule);

                        if (recurrenceTime.Contains("_"))
                        {
                            string[] words = recurrenceTime.Split('_');
                            tempTime = words[0] + " " + datetimeArray[1] + ", " + words[1];
                        }
                        else
                        {
                            tempTime = recurrenceTime + " " + datetimeArray[1];

                        }
                    }

                    var eventStatusChangedSubject = string.Empty;
                    if (!string.IsNullOrEmpty(statusChangedNotificationText))
                    {
                        eventStatusChangedSubject = task.EventTitle + " " + currentEventStatus + ".";
                    }

                    var emailSubject = eventChangedNotifyMail.Subject;
                    emailSubject = emailSubject.Replace("%EVENTNAME%", task.EventTitle);
                    emailSubject = emailSubject.Replace("%INFORMATION%", changedInformation);
                    emailSubject = eventStatusChangedSubject + emailSubject;
                    //var data = _taskService.GetEventInviteesDetails(Convert.ToInt32(returnPrimaryId),user.UserId);
                    var sbMainBody = new StringBuilder();
                    if (onlyEventStatusChanged)
                    {
                        sbMainBody.Append(statusChangedNotificationText);
                        emailSubject = eventStatusChangedSubject;
                    }
                    else
                    {
                        var eventLocation = _taskService.GetEventLocation(task.EventMetaId);
                        if (string.IsNullOrEmpty(eventLocation))
                            eventLocation = "N/A";
                        sbMainBody.Append(eventChangedNotifyMail.Body);
                        sbMainBody.Replace("%EVENTSTATUSCHANGEDNOTE%", statusChangedNotificationText);
                        sbMainBody.Replace("%EVENTPREVIOUSNAME%", eventPreviousTitle);
                        sbMainBody.Replace("%INFORMATION%", changedInformation);
                        sbMainBody.Replace("%EVENTNAME%", changedProperties.TitleChanged ? "<strong>Changed:</strong> " + task.EventTitle : task.EventTitle);
                        sbMainBody.Replace("%COACHNAME%", user.FirstName + " " + user.LastName);
                        //sbMainBody.Replace("%FROMDATE%", task.StartDate.ToString("MM-dd-yyyy h:mm tt"));
                        //sbMainBody.Replace("%TODATE%", task.EndDate.ToString("MM-dd-yyyy h:mm tt"));
                        sbMainBody.Replace("%EVENTLOCATION%", changedProperties.LocationChanged ? "<strong>Changed:</strong> " + eventLocation : eventLocation);
                        sbMainBody.Replace("%WEBURL%", UtilityHelpers.GetAppSettings("WebURL"));
                        if (string.IsNullOrEmpty(task.RecurrenceRule))
                        {
                            sbMainBody.Replace("%EVENTDATE%", changedProperties.DateChanged ? "<strong>Changed:</strong> " + datetimeArray[0] : datetimeArray[0]);
                            sbMainBody.Replace("%EVENTTIME%", changedProperties.TimeChanged ? "<strong>Changed:</strong> " + datetimeArray[1] : datetimeArray[1]);
                        }
                        else
                        {
                            sbMainBody.Replace("%EVENTDATE%", changedProperties.DateChanged ? "<strong>Changed:</strong> " + datetimeArray[0] + " - " + recurrenceLastDate.Value.ToString("MM-dd-yyyy") : datetimeArray[0] + " - " + recurrenceLastDate.Value.ToString("MM-dd-yyyy"));
                            sbMainBody.Replace("%EVENTTIME%", changedProperties.TimeChanged ? "<strong>Changed:</strong> " + tempTime : tempTime);
                        }

                    }
                    sbMainBody.Replace("%EVENTDESCRIPTION%", string.IsNullOrEmpty(task.Description) ? "N/A" : task.Description);
                    sbMainBody.Replace("%CUSTOMMESSAGE%", string.IsNullOrEmpty(customMessage) ? "N/A" : customMessage);

                    var userGuardiansOfInvitees = _guardianViewModelService.GetNotifiableGuardians(invitedPersons.Select(x => x.UserId).ToList());
                    foreach (var item in invitedPersons)
                    {
                        var toEmail = item.UserEmail;
                        var cc = string.Empty;
                        if (userGuardiansOfInvitees.Any() && userGuardiansOfInvitees.Any(x => x.UserId == item.UserId))
                        {
                            cc = string.Join(";", userGuardiansOfInvitees.Where(x => x.UserId == item.UserId).Select(x => x.Email).ToArray());
                        }
                        var queuedEmail = new QueuedEmail
                        {
                            To = toEmail,
                            CC = cc,
                            Subject = emailSubject,
                            Priority = 20,
                            SentTries = 0,
                            CreatedOnUtc = DateTime.UtcNow
                        };
                        queuedEmail.SentTries = 0;
                        queuedEmail.ToName = item.FirstName + " " + item.LastName;
                        queuedEmail.FromName = string.IsNullOrEmpty(orgName) ? emailAccount.DisplayName : orgName;
                        queuedEmail.From = emailAccount.Email;
                        queuedEmail.EmailAccountId = emailAccount.Id;
                        queuedEmail.Body = sbMainBody.ToString();
                        _queuedEmailService.InsertQueuedEmail(queuedEmail, task.OwnerUserID, task.OwnerOrganizationId);
                    }

                    // var userGuardiansOfTeamMembers = _guardianViewModelService.GetNotifiableGuardians(teamMembers.Select(x => x.UserId).ToList());
                    foreach (var member in teamMembers)
                    {
                        var toEmail = member.UserEmail;
                        var cc = string.Empty;
                        if (userGuardiansOfInvitees.Any() &&
                            userGuardiansOfInvitees.Any(x => x.UserId == member.UserId))
                        {
                            cc = string.Join(";", userGuardiansOfInvitees.Where(x => x.UserId == member.UserId).Select(x => x.Email).ToArray());
                        }
                        var queuedEmail = new QueuedEmail
                        {
                            To = toEmail,
                            CC = cc,
                            Subject = emailSubject,
                            Priority = 20,
                            SentTries = 0,
                            CreatedOnUtc = DateTime.UtcNow
                        };
                        queuedEmail.SentTries = 0;
                        queuedEmail.ToName = member.FirstName + " " + member.LastName;
                        queuedEmail.FromName = string.IsNullOrEmpty(orgName) ? emailAccount.DisplayName : orgName;
                        queuedEmail.From = emailAccount.Email;
                        queuedEmail.EmailAccountId = emailAccount.Id;
                        queuedEmail.Body = sbMainBody.ToString();
                        _queuedEmailService.InsertQueuedEmail(queuedEmail, task.OwnerUserID, task.OwnerOrganizationId);
                    }

                    foreach (var item in newEmailInvitees)
                    {
                        var queuedEmail = new QueuedEmail
                        {
                            To = item.InviteeEmail,
                            Subject = emailSubject,
                            Priority = 20,
                            SentTries = 0,
                            CreatedOnUtc = DateTime.UtcNow
                        };
                        queuedEmail.SentTries = 0;
                        queuedEmail.ToName = item.InviteeEmail;
                        queuedEmail.FromName = string.IsNullOrEmpty(orgName) ? emailAccount.DisplayName : orgName;
                        queuedEmail.From = emailAccount.Email;
                        queuedEmail.EmailAccountId = emailAccount.Id;
                        queuedEmail.Body = sbMainBody.ToString();

                        _queuedEmailService.InsertQueuedEmail(queuedEmail, task.OwnerUserID, task.OwnerOrganizationId);
                    }
                }
            }// End: Event mail notification when event title, datetime, location is changed
            _unitOfWorkAsync.SaveChanges();
        }
        public void SendEmailForEventStatusChanged(EventDetailsViewModel eventModel, UserInfo user, string orgName, List<EventInviteesDetailModel> invitedPersons, List<TeamMemberModel> teamMembers, List<EventEmailInvitationModel> newEmailInvitees, string eventStatusName, string customMessage)
        {
            // Start: Event mail notification when event status is changed
            var eventChangedNotifyMail = _messageTemplateService.GetMessageTemplateByName("EventStatusChangedNotifyMail", eventModel.OwnerOrganizationId ?? 0);
            if (eventChangedNotifyMail != null)
            {
                var emailAccount = eventChangedNotifyMail.EmailAccount;
                if (emailAccount != null)
                {

                    var emailSubject = eventChangedNotifyMail.Subject;
                    emailSubject = emailSubject.Replace("%EVENTNAME%", eventModel.EventTitle);
                    emailSubject = emailSubject.Replace("%EVENTSTATUS%", eventStatusName);

                    var sbMainBody = new StringBuilder();
                    sbMainBody.Append(eventChangedNotifyMail.Body);
                    sbMainBody.Replace("%EVENTNAME%", eventModel.EventTitle);
                    sbMainBody.Replace("%EVENTSTATUS%", eventStatusName);
                    //sbMainBody.Replace("%ORGNAME%", orgName);

                    var orgAddress = this.GetOrganizationAddressTemplate(eventModel.OwnerOrganizationId);
                    sbMainBody.Replace("%ORGADDRESSTEMPLATE%", orgAddress);

                    sbMainBody.Replace("%WEBURL%", UtilityHelpers.GetAppSettings("WebURL"));
                    sbMainBody.Replace("%CUSTOMMESSAGE%", customMessage);

                    var userGuardiansOfInvitees = _guardianViewModelService.GetNotifiableGuardians(invitedPersons.Select(x => x.UserId).ToList());
                    foreach (var item in invitedPersons)
                    {
                        var toEmail = item.UserEmail;
                        var cc = string.Empty;
                        if (userGuardiansOfInvitees.Any() &&
                            userGuardiansOfInvitees.Any(x => x.UserId == item.UserId))
                        {
                            cc = string.Join(";", userGuardiansOfInvitees.Where(x => x.UserId == item.UserId).Select(x => x.Email).ToArray());
                        }

                        var queuedEmail = new QueuedEmail
                        {
                            To = toEmail,
                            CC = cc,
                            Subject = emailSubject,
                            Priority = 20,
                            SentTries = 0,
                            CreatedOnUtc = DateTime.UtcNow
                        };
                        queuedEmail.SentTries = 0;
                        queuedEmail.ToName = item.FirstName + " " + item.LastName;
                        queuedEmail.FromName = string.IsNullOrEmpty(orgName) ? emailAccount.DisplayName : orgName;
                        queuedEmail.From = emailAccount.Email;
                        queuedEmail.EmailAccountId = emailAccount.Id;
                        queuedEmail.Body = sbMainBody.ToString();
                        _queuedEmailService.InsertQueuedEmail(queuedEmail, eventModel.OwnerUserID, eventModel.OwnerOrganizationId);
                    }

                    var userGuardiansOfTeamMembers = _guardianViewModelService.GetNotifiableGuardians(teamMembers.Select(x => x.UserId).ToList());
                    foreach (var member in teamMembers)
                    {
                        var toEmail = member.UserEmail;
                        var cc = string.Empty;
                        if (userGuardiansOfInvitees.Any() &&
                            userGuardiansOfInvitees.Any(x => x.UserId == member.UserId))
                        {
                            cc = string.Join(";", userGuardiansOfInvitees.Where(x => x.UserId == member.UserId).Select(x => x.Email).ToArray());
                        }
                        var queuedEmail = new QueuedEmail
                        {
                            To = toEmail,
                            CC = cc,
                            Subject = emailSubject,
                            Priority = 20,
                            SentTries = 0,
                            CreatedOnUtc = DateTime.UtcNow
                        };
                        queuedEmail.SentTries = 0;
                        queuedEmail.ToName = member.FirstName + " " + member.LastName;
                        queuedEmail.FromName = string.IsNullOrEmpty(orgName) ? emailAccount.DisplayName : orgName;
                        queuedEmail.From = emailAccount.Email;
                        queuedEmail.EmailAccountId = emailAccount.Id;
                        queuedEmail.Body = sbMainBody.ToString();
                        _queuedEmailService.InsertQueuedEmail(queuedEmail, eventModel.OwnerUserID, eventModel.OwnerOrganizationId);
                    }

                    foreach (var item in newEmailInvitees)
                    {
                        var queuedEmail = new QueuedEmail
                        {
                            To = item.InviteeEmail,
                            Subject = emailSubject,
                            Priority = 20,
                            SentTries = 0,
                            CreatedOnUtc = DateTime.UtcNow
                        };
                        queuedEmail.SentTries = 0;
                        queuedEmail.ToName = item.InviteeEmail;
                        queuedEmail.FromName = string.IsNullOrEmpty(orgName) ? emailAccount.DisplayName : orgName;
                        queuedEmail.From = emailAccount.Email;
                        queuedEmail.EmailAccountId = emailAccount.Id;
                        queuedEmail.Body = sbMainBody.ToString();

                        _queuedEmailService.InsertQueuedEmail(queuedEmail, eventModel.OwnerUserID, eventModel.OwnerOrganizationId);
                    }
                }
            }// End: Event mail notification when event title, datetime, location is changed
            _unitOfWorkAsync.SaveChanges();
        }

        public void SendEmailForEvaluationInvitees(EventDetailModel task, UserInfo user, IList<EventInviteesDetailModel> invitedPersons, List<TeamMemberModel> teamMembers,
            List<EventEmailInvitationModel> newEmailInvitees, string returnGuid, string customMessage)
        {

            var orgName = task.OwnerOrganizationName;
            List<QueuedEmail> emails = new List<QueuedEmail>();
            var currentUserFullName = user.FirstName + " " + user.LastName;
            var neweventmessagetemplate = _messageTemplateService.GetMessageTemplateByName("EvaluationInviteesMail", task.OwnerOrganizationId ?? 0);
            if (neweventmessagetemplate != null)
            {
                var emailAccount = neweventmessagetemplate.EmailAccount;
                if (emailAccount != null)
                {
                    var emailSubject = neweventmessagetemplate.Subject;
                    emailSubject = emailSubject.Replace("%FULLNAME%", currentUserFullName);
                    emailSubject = emailSubject.Replace("%EVENTNAME%", task.EventTitle);
                    var datetimeArray = _taskService.GetEventDateTimeTextByEventDetailModel(task);
                    var recurrenceTime = string.Empty;
                    DateTime? recurrenceLastDate = null;


                    var tempTime = string.Empty;
                    if (!string.IsNullOrEmpty(task.RecurrenceRule))
                    {
                        recurrenceTime = _recurrenceParseProvider.GetOccurrenceSummery(task.StartDate, task.EndDate, task.RecurrenceRule);
                        recurrenceLastDate = _recurrenceParseProvider.GetEndDateOfLastOccurrence(task.StartDate, task.EndDate, task.RecurrenceRule);

                        if (recurrenceTime.Contains("_"))
                        {
                            string[] words = recurrenceTime.Split('_');
                            tempTime = words[0] + " " + datetimeArray[1] + ", " + words[1];
                        }
                        else
                        {
                            tempTime = recurrenceTime + " " + datetimeArray[1];

                        }
                    }
                    var eventLocation = _taskService.GetEventLocation(task.EventMetaId);
                    var sbMain = new StringBuilder();

                    sbMain.Append(neweventmessagetemplate.Body);
                    sbMain.Replace("%EVENTNAME%", task.EventTitle);
                    //sbMain.Replace("%EVENTENDDATETIME%", Convert.ToDateTime(task.EndDate).ToString("M/d/yyyy h:mm tt"));
                    //sbMain.Replace("%EVENTSTARTDATETIME%", Convert.ToDateTime(task.StartDate).ToString("M/d/yyyy h:mm tt"));
                    sbMain.Replace("%EVENTLOCATION%", string.IsNullOrEmpty(eventLocation) ? "N/A" : eventLocation);
                    sbMain.Replace("%ORGSEASON%", string.IsNullOrEmpty(task.SeasonName) ? "N/A" : task.SeasonName);

                    var orgAddress = this.GetOrganizationAddressTemplate(task.OwnerOrganizationId);
                    sbMain.Replace("%ORGADDRESSTEMPLATE%", orgAddress);

                    //sbMain.Replace("%FULLNAME%", "");
                    sbMain.Replace("%FROMNAME%", currentUserFullName);
                    sbMain.Replace("%EventGuid%", returnGuid);
                    sbMain.Replace("%EventId%", task.EventMetaId.ToString());
                    sbMain.Replace("%WEBURL%", UtilityHelpers.GetAppSettings("WebURL"));
                    sbMain.Replace("%EVENTDATE%", string.IsNullOrEmpty(task.RecurrenceRule) && recurrenceLastDate == null ? datetimeArray[0] : datetimeArray[0] + " - " + recurrenceLastDate.Value.ToString("ddd MMM dd, yyyy"));
                    sbMain.Replace("%EVENTTIME%", string.IsNullOrEmpty(task.RecurrenceRule) ? datetimeArray[1] : tempTime);
                    sbMain.Replace("%CUSTOMMESSAGE%", string.IsNullOrEmpty(customMessage) ? "N/A" : customMessage);
                    sbMain.Replace("%EVENTDESCRIPTION%", string.IsNullOrEmpty(task.Description) ? "N/A" : task.Description);

                    var sbMainSub = string.Empty;

                    var userGuardiansOfInvitees = _guardianViewModelService.GetNotifiableGuardians(invitedPersons.Select(x => x.UserId).ToList());
                    foreach (var item in invitedPersons)
                    {
                        var toEmail = item.UserEmail;
                        // toEmail += userGuardiansOfInvitees.Count > 0 ? "," + string.Join(",", userGuardiansOfInvitees.Where(x => x.UserId == item.UserId).Select(x => x.Email).ToArray()) : string.Empty;
                        var cc = string.Empty;
                        if (userGuardiansOfInvitees.Any() && userGuardiansOfInvitees.Any(x => x.UserId == item.UserId))
                        {
                            cc = string.Join(";", userGuardiansOfInvitees.Where(x => x.UserId == item.UserId).Select(x => x.Email).ToArray());
                        }
                        var queuedEmail = new QueuedEmail
                        {
                            To = toEmail,
                            CC = cc,
                            Subject = emailSubject,
                            Priority = 20,
                            SentTries = 0,
                            CreatedOnUtc = DateTime.UtcNow
                        };

                        sbMainSub = string.Copy(sbMain.ToString());
                        sbMainSub = sbMainSub.Replace("%ConfirmGuid%", "");
                        sbMainSub = sbMainSub.Replace("%FULLNAME%", item.FirstName + " " + item.LastName);

                        queuedEmail.SentTries = 0;
                        queuedEmail.ToName = item.FirstName + " " + item.LastName;
                        queuedEmail.FromName = string.IsNullOrEmpty(orgName) ? emailAccount.DisplayName : orgName;
                        queuedEmail.From = emailAccount.Email;
                        queuedEmail.EmailAccountId = emailAccount.Id;
                        queuedEmail.Body = sbMainSub;
                        queuedEmail.OrganizationId = task.OwnerOrganizationId;
                        if (task.OwnerUserID > 0)
                            queuedEmail.CreatedBy = task.OwnerUserID;
                        emails.Add(queuedEmail);
                        //_queuedEmailService.InsertQueuedEmail(queuedEmail);
                    }

                    var userGuardiansOfTeamMembers = _guardianViewModelService.GetNotifiableGuardians(teamMembers.Select(x => x.UserId).ToList());
                    foreach (var item in teamMembers)
                    {
                        var toEmail = string.Join(",", userGuardiansOfTeamMembers.Where(x => x.UserId == item.UserId).Select(x => x.Email).ToArray());
                        // toEmail = toEmail + "," + item.UserEmail;
                        var cc = string.Empty;
                        if (userGuardiansOfInvitees.Any() &&
                            userGuardiansOfInvitees.Any(x => x.UserId == item.UserId))
                        {
                            cc = string.Join(";", userGuardiansOfInvitees.Where(x => x.UserId == item.UserId).Select(x => x.Email).ToArray());
                        }
                        var queuedEmail = new QueuedEmail
                        {
                            To = toEmail,
                            Subject = emailSubject,
                            Priority = 20,
                            SentTries = 0,
                            CreatedOnUtc = DateTime.UtcNow
                        };

                        sbMainSub = string.Copy(sbMain.ToString());
                        sbMainSub = sbMainSub.Replace("%FULLNAME%", item.FirstName + " " + item.LastName);

                        queuedEmail.SentTries = 0;
                        queuedEmail.ToName = item.FirstName + " " + item.LastName;
                        queuedEmail.FromName = string.IsNullOrEmpty(orgName) ? emailAccount.DisplayName : orgName;
                        queuedEmail.From = emailAccount.Email;
                        queuedEmail.EmailAccountId = emailAccount.Id;
                        queuedEmail.Body = sbMainSub;

                        queuedEmail.OrganizationId = task.OwnerOrganizationId;
                        if (task.OwnerUserID > 0)
                            queuedEmail.CreatedBy = task.OwnerUserID;
                        emails.Add(queuedEmail);
                        //_queuedEmailService.InsertQueuedEmail(queuedEmail);
                    }

                    foreach (var item in newEmailInvitees)
                    {
                        //var sbMainInnerSub = sbMain.ToString();
                        //sbMainInnerSub = sbMainInnerSub.Replace("%ConfirmGuid%", item.EventEmailInvitationGuid.ToString());

                        sbMainSub = string.Copy(sbMain.ToString());
                        sbMainSub = sbMainSub.Replace("%ConfirmGuid%", item.EventEmailInvitationGuid.ToString());
                        sbMainSub = sbMainSub.Replace("%FULLNAME%", item.InviteeEmail);

                        var queuedEmail = new QueuedEmail
                        {
                            To = item.InviteeEmail,
                            Subject = emailSubject,
                            Priority = 20,
                            SentTries = 0,
                            CreatedOnUtc = DateTime.UtcNow
                        };
                        queuedEmail.SentTries = 0;
                        queuedEmail.ToName = item.InviteeEmail;
                        queuedEmail.FromName = string.IsNullOrEmpty(orgName) ? emailAccount.DisplayName : orgName;
                        queuedEmail.From = emailAccount.Email;
                        queuedEmail.EmailAccountId = emailAccount.Id;
                        queuedEmail.Body = sbMainSub;
                        queuedEmail.OrganizationId = task.OwnerOrganizationId;
                        if (task.OwnerUserID > 0)
                            queuedEmail.CreatedBy = task.OwnerUserID;
                        emails.Add(queuedEmail);
                    }
                    //int groupCount = 200;
                    //var parts = emails.GroupBy(i => i % groupCount);
                    //var part = items.Skip(10).Take(10); method(part);
                    //foreach (var p in parts) method(p);

                    const int groupCount = 300;
                    var loopCount = emails.Count() / groupCount + 1;
                    for (int i = 0; i < loopCount; i++)
                    {
                        _queuedEmailService.InsertQueuedEmailRange(emails.Skip(i * groupCount).Take(groupCount));
                    }
                }

                _unitOfWorkAsync.SaveChanges();
            }

        }
        public void SendEmailForTryoutContractChanged(TryoutPlayerDetailModel tryoutDetail, UserInfo user)
        {
            var isUnsubscribed = _emailUnsubscribedService.CheckIfEmailIsUnsubscribed(user.UserId, tryoutDetail.OrganizationId);
            if (!isUnsubscribed)
            {
                var tryoutStatusChangedNotifyMail = _messageTemplateService.GetMessageTemplateByName("TryoutStatusChangedNotifyMail", tryoutDetail.OrganizationId ?? 0);
                if (tryoutStatusChangedNotifyMail != null && tryoutDetail.HasAttended)
                {
                    var emailAccount = tryoutStatusChangedNotifyMail.EmailAccount;
                    if (emailAccount != null)
                    {
                        // Get tryout and organization data for mail notification
                        var tryoutData = _taskService.GetTryoutPlayerDataForNotification(tryoutDetail.TryOutId, user.UserId);
                        var emailSubject = tryoutStatusChangedNotifyMail.Subject;
                        emailSubject = emailSubject.Replace("%EVENTNAME%", tryoutData.EventTitle);

                        var sbMainBody = new StringBuilder();
                        sbMainBody.Append(tryoutStatusChangedNotifyMail.Body);
                        sbMainBody.Replace("%EVENTNAME%", tryoutData.EventTitle);
                        sbMainBody.Replace("%COACHNAME%", user.FirstName + " " + user.LastName);
                        sbMainBody.Replace("%ORGNAME%", tryoutData.OrganizationName);
                        sbMainBody.Replace("%FROMDATE%", tryoutData.StartDate.ToString("MM-dd-yyyy h:mm tt") + " (UTC)");
                        sbMainBody.Replace("%WEBURL%", UtilityHelpers.GetAppSettings("WebURL"));
                        var queuedEmail = new QueuedEmail
                        {
                            To = tryoutData.Email,
                            Subject = emailSubject,
                            Priority = 20,
                            SentTries = 0,
                            CreatedOnUtc = DateTime.UtcNow
                        };
                        queuedEmail.SentTries = 0;
                        queuedEmail.ToName = tryoutData.FullName;
                        queuedEmail.FromName = string.IsNullOrEmpty(tryoutData.OrganizationName) ? emailAccount.DisplayName : tryoutData.OrganizationName;
                        queuedEmail.From = emailAccount.Email;
                        queuedEmail.EmailAccountId = emailAccount.Id;
                        queuedEmail.Body = sbMainBody.ToString();

                        _queuedEmailService.InsertQueuedEmail(queuedEmail, user.UserId, tryoutDetail.OrganizationId);

                    }
                }// End: Event mail notification when tryout contract status is changed and HasAttended is true
                _unitOfWorkAsync.SaveChanges();
            }
        }
        public void SendEmailForEventDeleted(EventDetailModel actualEvent, UserInfo user, string orgName, List<EventInviteesDetailModel> inviteesList, List<TeamMemberModel> teamMembers)
        {
            var eventDeletedNotifyMail = _messageTemplateService.GetMessageTemplateByName("EventDeletedNotifyMail", actualEvent.OwnerOrganizationId ?? 0);
            if (eventDeletedNotifyMail != null)
            {
                var emailAccount = eventDeletedNotifyMail.EmailAccount;
                if (emailAccount != null)
                {
                    var emailSubject = eventDeletedNotifyMail.Subject;
                    emailSubject = emailSubject.Replace("%EVENTNAME%", actualEvent.EventTitle);
                    var sbMainBody = new StringBuilder();
                    sbMainBody.Append(eventDeletedNotifyMail.Body);
                    sbMainBody.Replace("%EVENTNAME%", actualEvent.EventTitle);
                    sbMainBody.Replace("%COACHNAME%", user.FirstName + " " + user.LastName);
                    sbMainBody.Replace("%WEBURL%", UtilityHelpers.GetAppSettings("WebURL"));

                    foreach (var invitee in inviteesList)
                    {
                        var queuedEmail = new QueuedEmail
                        {
                            To = invitee.UserEmail,
                            Subject = emailSubject,
                            Priority = 20,
                            SentTries = 0,
                            CreatedOnUtc = DateTime.UtcNow
                        };
                        queuedEmail.SentTries = 0;
                        queuedEmail.ToName = invitee.FirstName + " " + invitee.LastName;
                        queuedEmail.FromName = string.IsNullOrEmpty(orgName) ? emailAccount.DisplayName : orgName;
                        queuedEmail.From = emailAccount.Email;
                        queuedEmail.EmailAccountId = emailAccount.Id;
                        queuedEmail.Body = sbMainBody.ToString();
                        _queuedEmailService.InsertQueuedEmail(queuedEmail, actualEvent.OwnerUserID, actualEvent.OwnerOrganizationId);
                    }

                    foreach (var member in teamMembers)
                    {
                        var queuedEmail = new QueuedEmail
                        {
                            To = member.UserEmail,
                            Subject = emailSubject,
                            Priority = 20,
                            SentTries = 0,
                            CreatedOnUtc = DateTime.UtcNow
                        };
                        queuedEmail.SentTries = 0;
                        queuedEmail.ToName = member.FirstName + " " + member.LastName;
                        queuedEmail.FromName = string.IsNullOrEmpty(orgName) ? emailAccount.DisplayName : orgName;
                        queuedEmail.From = emailAccount.Email;
                        queuedEmail.EmailAccountId = emailAccount.Id;
                        queuedEmail.Body = sbMainBody.ToString();
                        _queuedEmailService.InsertQueuedEmail(queuedEmail, actualEvent.OwnerUserID, actualEvent.OwnerOrganizationId);
                    }
                }
            }// End: Event mail notification when event is deleted
            _unitOfWorkAsync.SaveChanges();
        }
        public void SendEmailForEventPaymentSuccess(EventDetailModel eventInfo, EventPaymentSuccessModel paymentResponseModel, UserInfo user)
        {
            var isUnsubscribed = _emailUnsubscribedService.CheckIfEmailIsUnsubscribed(user.UserEmail, eventInfo.OwnerOrganizationId);
            if (!isUnsubscribed)
            {
                // Push to Queued Email if email template is found
                var eventPaymentResponseTemplate = _messageTemplateService.GetMessageTemplateByName("EventPaymentResponse", eventInfo.OwnerOrganizationId ?? 0);
                if (eventPaymentResponseTemplate != null)
                {
                    var emailAccount = eventPaymentResponseTemplate.EmailAccount;
                    if (emailAccount != null)
                    {
                        var currentUserFullName = user.FirstName + " " + user.LastName;
                        // replace placeholders in email template
                        var emailSubject = eventPaymentResponseTemplate.Subject;
                        emailSubject = emailSubject.Replace("%FULLNAME%", currentUserFullName);
                        emailSubject = emailSubject.Replace("%EVENTNAME%", eventInfo.EventTitle);

                        var sbMessage = new StringBuilder();
                        sbMessage.Append(eventPaymentResponseTemplate.Body);
                        sbMessage.Replace("%EVENTNAME%", eventInfo.EventTitle);
                        sbMessage.Replace("%FULLNAME%", currentUserFullName);

                        sbMessage.Replace("%CARDTYPE%", paymentResponseModel.CardType);
                        sbMessage.Replace("%MASKEDCREDITCARDNUMBER%", paymentResponseModel.MaskedCreditCardNumber);

                        if (paymentResponseModel.CheckOutPriceWithoutDiscount > 0 && paymentResponseModel.DiscountAmount > 0)
                            sbMessage.Replace("%EVENTFEEBEFOREDISCOUNT%", "<p>Event Fee: <b>" + String.Format("${0:0.00}", paymentResponseModel.CheckOutPriceWithoutDiscount) + "</b></p>");
                        //sbMessage.Replace("%EVENTFEEBEFOREDISCOUNT%", "<p>Event Fee: <b>" + String.Format("${0:0.00}", paymentResponseModel.CheckOutPriceWithoutDiscount) + "</b></p>");
                        else
                            sbMessage.Replace("%EVENTFEEBEFOREDISCOUNT%", string.Empty);

                        if (paymentResponseModel.DiscountAmount > 0)
                            sbMessage.Replace("%DISCOUNTAMOUNT%", "<p>Discount Amount: <b>" + String.Format("${0:0.00}", paymentResponseModel.DiscountAmount) + "</b></p>");
                        else
                            sbMessage.Replace("%DISCOUNTAMOUNT%", string.Empty);

                        sbMessage.Replace("%PAIDAMOUNT%", paymentResponseModel.PaidAmount);
                        sbMessage.Replace("%PAIDDATE%", (paymentResponseModel.PaidDate == null) ? string.Empty : Convert.ToDateTime(paymentResponseModel.PaidDate).ToString("M/d/yyyy h:mm tt"));
                        sbMessage.Replace("%PAYMENTSTATUS%", paymentResponseModel.PaymentStatus);
                        sbMessage.Replace("%CONFIRMATIONNUMBER%", paymentResponseModel.ConfirmationNumber);

                        sbMessage.Replace("%EVENTTITLE%", eventInfo.EventTitle);
                        sbMessage.Replace("%EVENTDATE%", Convert.ToDateTime(eventInfo.StartDateWithTimeZone).ToString("ddd MMM dd, yyyy h:mm tt") + " (" + eventInfo.TimeZoneDisplayName + ")");
                        sbMessage.Replace("%EVENTLOCATION%", string.IsNullOrEmpty(eventInfo.Location) ? string.Empty : eventInfo.Location);
                        sbMessage.Replace("%ORGSEASON%", string.IsNullOrEmpty(eventInfo.SeasonName) ? string.Empty : eventInfo.SeasonName);

                        sbMessage.Replace("%WEBURL%", UtilityHelpers.GetAppSettings("WebURL"));

                        /*
                        var orgName = string.Empty;
                        var orgCity = string.Empty;
                        var orgState = string.Empty;

                        if (eventInfo.OwnerOrganizationId != null)
                        {
                            var orgAddressInfo = _addressService.Query(x => x.OrganizationId == eventInfo.OwnerOrganizationId && x.DeletedDate == null).Include(x => x.StateProvince).Include(x => x.OrganizationInfo).Select().FirstOrDefault();
                            orgName = orgAddressInfo.OrganizationInfo.OrganizationName;
                            orgCity = orgAddressInfo.City;
                            orgState = orgAddressInfo.StateProvince.StateName;
                        }
                        sbMessage.Replace("%ORGNAME%", orgName);
                        sbMessage.Replace("%ORGCITY%", string.IsNullOrEmpty(orgCity) ? string.Empty : ", " + orgCity);
                        sbMessage.Replace("%ORGSTATE%", string.IsNullOrEmpty(orgState) ? string.Empty : ", " + orgState);
                        */

                        var orgAddress = this.GetOrganizationAddressTemplate(eventInfo.OwnerOrganizationId);
                        sbMessage.Replace("%ORGADDRESSTEMPLATE%", orgAddress);

                        var orgName = eventInfo.OwnerOrganizationName;

                        // Push to Queued Email
                        var cc = string.Empty;
                        var userGuardiansOfInvitees = _parentServices.GetNotificationReceivingGuardiansUsingUserId(user.UserId);
                        if (userGuardiansOfInvitees.Any() && userGuardiansOfInvitees.Any(x => x.UserId == user.UserId))
                        {
                            cc = string.Join(";", userGuardiansOfInvitees.Where(x => x.UserId == user.UserId).Select(x => x.Email).ToArray());
                        }

                        var queuedEmail = new QueuedEmail
                        {
                            To = user.UserEmail,
                            Subject = emailSubject,
                            Priority = 20,
                            SentTries = 0,
                            CreatedOnUtc = DateTime.UtcNow
                        };
                        queuedEmail.SentTries = 0;
                        queuedEmail.ToName = currentUserFullName;
                        queuedEmail.FromName = string.IsNullOrEmpty(orgName) ? emailAccount.DisplayName : orgName;
                        queuedEmail.From = emailAccount.Email;
                        queuedEmail.EmailAccountId = emailAccount.Id;
                        queuedEmail.Body = sbMessage.ToString();
                        var bcc = WebConfigurationManager.AppSettings["PaymentEmailBCC"];
                        if (!String.IsNullOrEmpty(bcc))
                        {
                            queuedEmail.Bcc = bcc;
                        }

                        if (!String.IsNullOrEmpty(cc))
                        {
                            queuedEmail.CC = cc;
                        }

                        _queuedEmailService.InsertQueuedEmail(queuedEmail, user.UserId);

                        _unitOfWorkAsync.SaveChanges();
                    }
                }
            }
        }

        // in progress - not in use Jan 20, 2017
        public void SendEmailForEventPaymentSuccess(List<EventDetailModelForTemplate> events, EventPaymentSuccessModel paymentResponseModel, UserInfo user, string seasonName)
        {
            var eventInfo = events[0];
            var isUnsubscribed = _emailUnsubscribedService.CheckIfEmailIsUnsubscribed(user.UserEmail, eventInfo.OwnerOrganizationId);

            if (!isUnsubscribed)
            {
                // Push to Queued Email if email template is found
                var eventPaymentResponseTemplate = _messageTemplateService.GetMessageTemplateByName("MultipleEventPaymentResponse", eventInfo.OwnerOrganizationId ?? 0);
                if (eventPaymentResponseTemplate != null)
                {
                    var emailAccount = eventPaymentResponseTemplate.EmailAccount;
                    if (emailAccount != null)
                    {
                        var currentUserFullName = user.FirstName + " " + user.LastName;
                        // replace placeholders in email template
                        var emailSubject = eventPaymentResponseTemplate.Subject;
                        emailSubject = emailSubject.Replace("%FULLNAME%", currentUserFullName);
                        emailSubject = emailSubject.Replace("%EVENTNAME%", eventInfo.EventTitle);

                        var sbMessage = new StringBuilder();
                        sbMessage.Append(eventPaymentResponseTemplate.Body);
                        sbMessage.Replace("%FULLNAME%", currentUserFullName);
                        sbMessage.Replace("%CARDTYPE%", paymentResponseModel.CardType);
                        sbMessage.Replace("%MASKEDCREDITCARDNUMBER%", paymentResponseModel.MaskedCreditCardNumber);
                        if (paymentResponseModel.CheckOutPriceWithoutDiscount > 0 && paymentResponseModel.DiscountAmount > 0)
                            sbMessage.Replace("%EVENTFEEBEFOREDISCOUNT%", "<p>Event Fee: <b>" + String.Format("${0:0.00}", paymentResponseModel.CheckOutPriceWithoutDiscount) + "</b></p>");
                        else
                            sbMessage.Replace("%EVENTFEEBEFOREDISCOUNT%", string.Empty);

                        if (paymentResponseModel.DiscountAmount > 0)
                            sbMessage.Replace("%DISCOUNTAMOUNT%", "<p>Discount Amount: <b>" + String.Format("${0:0.00}", paymentResponseModel.DiscountAmount) + "</b></p>");
                        else
                            sbMessage.Replace("%DISCOUNTAMOUNT%", string.Empty);
                        sbMessage.Replace("%PAIDAMOUNT%", paymentResponseModel.PaidAmount);
                        sbMessage.Replace("%PAIDDATE%", (paymentResponseModel.PaidDate == null) ? string.Empty : Convert.ToDateTime(paymentResponseModel.PaidDate).ToString("M/d/yyyy h:mm tt"));
                        sbMessage.Replace("%PAYMENTSTATUS%", paymentResponseModel.PaymentStatus);
                        sbMessage.Replace("%CONFIRMATIONNUMBER%", paymentResponseModel.ConfirmationNumber);

                        var eventHtml = string.Empty;
                        foreach (var evt in events)
                        {
                            eventHtml += "<tr>";
                            eventHtml += "<td>" + evt.EventTitle + "</td>";
                            eventHtml += "<td>" + Convert.ToDateTime(evt.StartDateWithTimeZone).ToString("ddd MMM dd, yyyy h:mm tt") + " (" + evt.TimeZoneDisplayName + ")" + "</td>";
                            eventHtml += "<td>" + (string.IsNullOrEmpty(evt.Location) ? string.Empty : evt.Location) + "</td>";
                            eventHtml += "<td>" + (string.IsNullOrEmpty(seasonName) ? string.Empty : seasonName) + "</td>";
                            eventHtml += "</tr>";
                        }
                        sbMessage.Replace("%MULTIPLEEVENTS%", eventHtml);
                        sbMessage.Replace("%WEBURL%", UtilityHelpers.GetAppSettings("WebURL"));
                        var orgAddress = this.GetOrganizationAddressTemplate(eventInfo.OwnerOrganizationId);
                        sbMessage.Replace("%ORGADDRESSTEMPLATE%", orgAddress);
                        var orgName = eventInfo.OwnerOrganizationName;
                        // Push to Queued Email
                        var queuedEmail = new QueuedEmail
                        {
                            To = user.UserEmail,
                            Subject = emailSubject,
                            Priority = 20,
                            SentTries = 0,
                            CreatedOnUtc = DateTime.UtcNow
                        };
                        queuedEmail.SentTries = 0;
                        queuedEmail.ToName = currentUserFullName;
                        queuedEmail.FromName = string.IsNullOrEmpty(orgName) ? emailAccount.DisplayName : orgName;
                        queuedEmail.From = emailAccount.Email;
                        queuedEmail.EmailAccountId = emailAccount.Id;
                        queuedEmail.Body = sbMessage.ToString();
                        var bcc = WebConfigurationManager.AppSettings["PaymentEmailBCC"];
                        if (!String.IsNullOrEmpty(bcc))
                        {
                            queuedEmail.Bcc = bcc;
                        }
                        _queuedEmailService.InsertQueuedEmail(queuedEmail, user.UserId);

                        _unitOfWorkAsync.SaveChanges();
                    }
                }
            }

        }
        public void SendEmailForEventPaymentCashCheck(EventDetailModel eventInfo, UserInfo user)
        {
            if (eventInfo.FeeAmount > 0)
            {
                var isUnsubscribed = _emailUnsubscribedService.CheckIfEmailIsUnsubscribed(user.UserEmail, eventInfo.OwnerOrganizationId);
                if (!isUnsubscribed)
                {
                    // Push to Queued Email if email template is found
                    var eventPaymentResponseTemplate = _messageTemplateService.GetMessageTemplateByName("EventPaymentCashCheckResponse", eventInfo.OwnerOrganizationId ?? 0);
                    if (eventPaymentResponseTemplate != null)
                    {
                        var emailAccount = eventPaymentResponseTemplate.EmailAccount;
                        if (emailAccount != null)
                        {
                            var currentUserFullName = user.FirstName + " " + user.LastName;
                            // replace placeholders in email template
                            var emailSubject = eventPaymentResponseTemplate.Subject;
                            emailSubject = emailSubject.Replace("%FULLNAME%", currentUserFullName);
                            emailSubject = emailSubject.Replace("%EVENTNAME%", eventInfo.EventTitle);

                            var sbMessage = new StringBuilder();
                            sbMessage.Append(eventPaymentResponseTemplate.Body);
                            sbMessage.Replace("%EVENTNAME%", eventInfo.EventTitle);
                            sbMessage.Replace("%FULLNAME%", currentUserFullName);

                            sbMessage.Replace("%PAIDAMOUNT%", "$" + Decimal.Round((eventInfo.CheckOutPrice != null ? (Decimal)eventInfo.FeeAmount : 0), 2).ToString());

                            sbMessage.Replace("%EVENTTITLE%", eventInfo.EventTitle);
                            sbMessage.Replace("%EVENTDATE%", Convert.ToDateTime(eventInfo.StartDateWithTimeZone).ToString("ddd MMM dd, yyyy h:mm tt") + " (" + eventInfo.TimeZoneDisplayName + ")");
                            sbMessage.Replace("%EVENTLOCATION%", string.IsNullOrEmpty(eventInfo.Location) ? string.Empty : eventInfo.Location);
                            sbMessage.Replace("%ORGSEASON%", string.IsNullOrEmpty(eventInfo.SeasonName) ? string.Empty : eventInfo.SeasonName);

                            sbMessage.Replace("%WEBURL%", UtilityHelpers.GetAppSettings("WebURL"));

                            var orgAddress = this.GetOrganizationAddressTemplate(eventInfo.OwnerOrganizationId);
                            sbMessage.Replace("%ORGADDRESSTEMPLATE%", orgAddress);

                            var orgName = eventInfo.OwnerOrganizationName;

                            var cc = string.Empty;
                            var userGuardiansOfInvitees = _parentServices.GetNotificationReceivingGuardiansUsingUserId(user.UserId);
                            if (userGuardiansOfInvitees.Any() && userGuardiansOfInvitees.Any(x => x.UserId == user.UserId))
                            {
                                cc = string.Join(";", userGuardiansOfInvitees.Where(x => x.UserId == user.UserId).Select(x => x.Email).ToArray());
                            }

                            // Push to Queued Email
                            var queuedEmail = new QueuedEmail
                            {
                                To = user.UserEmail,
                                Subject = emailSubject,
                                Priority = 20,
                                SentTries = 0,
                                CreatedOnUtc = DateTime.UtcNow
                            };

                            if (!string.IsNullOrEmpty(cc))
                                queuedEmail.CC = cc;

                            queuedEmail.SentTries = 0;
                            queuedEmail.ToName = currentUserFullName;
                            queuedEmail.FromName = string.IsNullOrEmpty(orgName) ? emailAccount.DisplayName : orgName;
                            queuedEmail.From = emailAccount.Email;
                            queuedEmail.EmailAccountId = emailAccount.Id;
                            queuedEmail.Body = sbMessage.ToString();
                            var bcc = WebConfigurationManager.AppSettings["PaymentEmailBCC"];
                            if (!String.IsNullOrEmpty(bcc))
                            {
                                queuedEmail.Bcc = bcc;
                            }
                            _queuedEmailService.InsertQueuedEmail(queuedEmail, user.UserId);
                            _unitOfWorkAsync.SaveChanges();
                        }
                    }
                }
            }
        }

        #endregion

        public void NewOrganizationRegistration(int organizationId, UserInfo user)
        {
            // Push to Queued Email if email template is found
            var template = _messageTemplateService.GetMessageTemplateByName("OrganizationRegistration.Customer");
            if (template != null)
            {
                var emailAccount = template.EmailAccount;
                if (emailAccount != null)
                {
                    var currentUserFullName = user.FirstName + " " + user.LastName;
                    // replace placeholders in email template
                    var emailSubject = template.Subject;
                    emailSubject = emailSubject.Replace("%FULLNAME%", currentUserFullName);
                    var sbMessage = new StringBuilder();
                    sbMessage.Append(template.Body);

                    var data = _orgPublicService.GetOrgPublicInfo(null, organizationId, null, CommonHelper.GetApiRootUrl());
                    sbMessage.Replace("%FULLNAME%", currentUserFullName);
                    sbMessage.Replace("%EMAILADDRESS%", user.UserEmail);

                    sbMessage.Replace("%ORGNAME%", data.OrganizationName);
                    sbMessage.Replace("%ORGADDRESS%", data.StreetAdderss);
                    sbMessage.Replace("%ORGCITY%", string.IsNullOrEmpty(data.City) ? string.Empty : data.City);
                    sbMessage.Replace("%ORGSTATE%", string.IsNullOrEmpty(data.StateName) ? string.Empty : ", " + data.StateName);
                    sbMessage.Replace("%ORGZIPCODE%", string.IsNullOrEmpty(data.Zip) ? string.Empty : data.Zip);
                    sbMessage.Replace("%ORGPHONENUMBER%", string.IsNullOrEmpty(data.PhoneNumber) ? string.Empty : data.PhoneNumber);
                    sbMessage.Replace("%ORGEMAIL%", string.IsNullOrEmpty(data.EmailAddress) ? string.Empty : data.EmailAddress);


                    var orgAddress = this.GetOrganizationAddressTemplate(organizationId);
                    sbMessage.Replace("%ORGADDRESSTEMPLATE%", orgAddress);


                    // Push to Queued Email
                    var queuedEmail = new QueuedEmail
                    {
                        To = user.UserEmail,
                        Subject = emailSubject,
                        Priority = 20,
                        SentTries = 0,
                        CreatedOnUtc = DateTime.UtcNow
                    };
                    queuedEmail.SentTries = 0;
                    queuedEmail.ToName = currentUserFullName;
                    queuedEmail.FromName = emailAccount.DisplayName;
                    queuedEmail.From = emailAccount.Email;
                    queuedEmail.EmailAccountId = emailAccount.Id;
                    queuedEmail.Body = sbMessage.ToString();
                    var bcc = WebConfigurationManager.AppSettings["PaymentEmailBCC"];
                    if (!String.IsNullOrEmpty(bcc))
                    {
                        queuedEmail.Bcc = bcc;
                    }
                    _queuedEmailService.InsertQueuedEmail(queuedEmail, user.UserId);

                    _unitOfWorkAsync.SaveChanges();
                }
            }

        }

        public void SendEmailForReservationPayment(ReservationSuccessResponseModel reservationInfo, int organizationId, UserInfo user)
        {
            var template = _messageTemplateService.GetMessageTemplateByName("ReservationPaymentSuccess");
            if (template != null)
            {
                var emailAccount = template.EmailAccount;

                if (emailAccount != null)
                {
                    // replace placeholders in email template
                    var emailSubject = template.Subject;
                    //emailSubject = emailSubject.Replace("%STATIONNAME%", " for reservation");
                    var sbMessage = new StringBuilder();
                    sbMessage.Append(template.Body);
                    sbMessage.Replace("%FULLNAME%", string.Format("{0} {1}", user.FirstName, user.LastName));
                    sbMessage.Replace("%MASKEDCREDITCARDNUMBER%", reservationInfo.ReservationPaymentTotalResponse.MaskedCreditCardNumber);
                    sbMessage.Replace("%CARDTYPE%", reservationInfo.ReservationPaymentTotalResponse.CardType);
                    sbMessage.Replace("%PAIDAMOUNT%", string.Format("$ {0}", reservationInfo.ReservationPaymentTotalResponse.TotalAmount));
                    sbMessage.Replace("%PAIDDATE%", Convert.ToString(reservationInfo.ReservationPaymentTotalResponse.PaidDate));
                    sbMessage.Replace("%CONFIRMATIONNUMBER%", Convert.ToString(reservationInfo.ReservationPaymentTotalResponse.ConfirmationCode));
                    sbMessage.Replace("%TOTALAMOUNT%", string.Format("$ {0}", reservationInfo.ReservationPaymentTotalResponse.TotalAmount));
                    sbMessage.Replace("%TITLE%", reservationInfo.ReservationDetailResponse[0].Title);

                    string reservationHtml = string.Empty;
                    reservationHtml = @"<table>
                                            <thead>
		                                        <tr>
			                                        <th> Station </th>
                                                    <th> Title </th>
			                                        <th> Reservation DateTime (Timezone) </th>
		                                        </tr>
	                                        </thead>
                                            <tbody>";
                    foreach (var item in reservationInfo.ReservationDetailResponse)
                    {
                        reservationHtml += "<tr>";
                        reservationHtml += "<td>" + item.StationName + "</td>";
                        reservationHtml += "<td>" + item.Title + "</td>";
                        reservationHtml += "<td>" + string.Format("{0} - {1} ({2})", item.StartDate.ToString("MM/dd/yyyy hh:mm tt"), item.EndDate.ToString("hh:mm tt"), item.Timezone) + "</td>";
                        reservationHtml += "</tr>";
                    }
                    reservationHtml += "</tbody></table>";
                    sbMessage.Replace("%ReservationDetail%", reservationHtml);

                    var orgAddress = this.GetOrganizationAddressTemplate(organizationId);
                    sbMessage.Replace("%ORGADDRESSTEMPLATE%", orgAddress);

                    var pPnAddressTemplate = _messageTemplateService.GetMessageTemplateByName("PPNAddressTemplate");
                    if (pPnAddressTemplate != null)
                    {
                        sbMessage.Replace("%PPNAddressTemplate%", pPnAddressTemplate.Body);
                    }
                    // Push to Queued Email
                    var queuedEmail = new QueuedEmail
                    {
                        To = user.UserEmail,
                        Subject = emailSubject,
                        Priority = 20,
                        SentTries = 0,
                        CreatedOnUtc = DateTime.UtcNow
                    };
                    queuedEmail.SentTries = 0;
                    queuedEmail.ToName = string.Format("{0} {1}", user.FirstName, user.LastName);
                    queuedEmail.FromName = emailAccount.DisplayName;
                    queuedEmail.From = emailAccount.Email;
                    queuedEmail.EmailAccountId = emailAccount.Id;
                    queuedEmail.Body = sbMessage.ToString();
                    var bcc = WebConfigurationManager.AppSettings["PaymentEmailBCC"];
                    if (!String.IsNullOrEmpty(bcc))
                    {
                        queuedEmail.Bcc = bcc;
                    }
                    _queuedEmailService.InsertQueuedEmail(queuedEmail, user.UserId);

                    _unitOfWorkAsync.SaveChanges();
                }
            }
        }

        public void SendEmailForReservation(ReservationEmailResponseModel reservation, string templateName, string templateBody)
        {
            //var template = _messageTemplateService.GetMessageTemplateByName("ReservationPaymentSuccess");
            var template = _messageTemplateService.GetMessageTemplateByName(templateName);
            if (template != null)
            {
                var emailAccount = template.EmailAccount;

                if (emailAccount != null)
                {
                    var queuedEmail = new QueuedEmail
                    {
                        To = reservation.ReservationEmailModel.ReservedByEmail,
                        Subject = template.Subject,
                        Priority = 20,
                        SentTries = 0,
                        CreatedOnUtc = DateTime.UtcNow
                    };
                    queuedEmail.SentTries = 0;
                    queuedEmail.ToName = reservation.ReservationEmailModel.ReservedByName;
                    queuedEmail.FromName = emailAccount.DisplayName;
                    queuedEmail.From = emailAccount.Email;
                    queuedEmail.EmailAccountId = emailAccount.Id;
                    queuedEmail.Body = templateBody;
                    var bcc = WebConfigurationManager.AppSettings["PaymentEmailBCC"];
                    if (!String.IsNullOrEmpty(bcc))
                    {
                        queuedEmail.Bcc = bcc;
                    }

                    // Push to Queued Email
                    _queuedEmailService.InsertQueuedEmail(queuedEmail, reservation.ReservationEmailModel.ReservedById, reservation.ReservationEmailModel.OrganizationId);

                    _unitOfWorkAsync.SaveChanges();
                }
            }
        }

        public void SendEmailForOrgMembershipPayment(PaymentCommonEmailAndPushNotificationModel model)
        {
            //Email Notification 
            var template = _messageTemplateService.GetMessageTemplateByName("OrgMembershipPaymentSuccess");
            if (template != null)
            {
                var emailAccount = template.EmailAccount;
                if (emailAccount != null)
                {
                    var parms = ((IDictionary<string, object>)model.Parms);
                    var orgMembershipName = CommonHelper.GetDictionaryValue(parms, "OrgMembershipName").ToString();
                    // replace placeholders in email template
                    var emailSubject = template.Subject;
                    //emailSubject = emailSubject.Replace("%STATIONNAME%", " for reservation");
                    var sbMessage = new StringBuilder();
                    sbMessage.Append(template.Body);
                    sbMessage.Replace("%FULLNAME%", model.FullName);
                    sbMessage.Replace("%MASKEDCREDITCARDNUMBER%", model.MaskedCreditCardNumber);
                    sbMessage.Replace("%CARDTYPE%", model.CardType);
                    sbMessage.Replace("%PAIDAMOUNT%", string.Format("$ {0}", model.PaidAmount));
                    sbMessage.Replace("%PAIDDATE%", model.PaidDate.ToString());
                    sbMessage.Replace("%CONFIRMATIONNUMBER%", Convert.ToString(model.ConfirmationCode));
                    sbMessage.Replace("%TOTALAMOUNT%", string.Format("$ {0}", model.TotalAmount));
                    sbMessage.Replace("%TITLE%", model.Title);
                    sbMessage.Replace("%OrgMembershipDetail%", orgMembershipName);

                    var orgAddress = "";
                    if (model.OrgId != null && model.OrgId > 0)
                    {
                        orgAddress = this.GetOrganizationAddressTemplate(model.OrgId);
                    }
                    sbMessage.Replace("%ORGADDRESSTEMPLATE%", orgAddress);
                    var pPnAddressTemplate = _messageTemplateService.GetMessageTemplateByName("PPNAddressTemplate");
                    if (pPnAddressTemplate != null)
                    {
                        sbMessage.Replace("%PPNAddressTemplate%", pPnAddressTemplate.Body);
                    }
                    // Push to Queued Email
                    var queuedEmail = new QueuedEmail
                    {
                        To = model.Email,
                        Subject = emailSubject,
                        Priority = 20,
                        SentTries = 0,
                        CreatedOnUtc = DateTime.UtcNow
                    };
                    queuedEmail.SentTries = 0;
                    queuedEmail.ToName = string.Format("{0}", model.FullName);
                    queuedEmail.FromName = emailAccount.DisplayName;
                    queuedEmail.From = emailAccount.Email;
                    queuedEmail.EmailAccountId = emailAccount.Id;
                    queuedEmail.Body = sbMessage.ToString();
                    var bcc = WebConfigurationManager.AppSettings["PaymentEmailBCC"];
                    if (!String.IsNullOrEmpty(bcc))
                    {
                        queuedEmail.Bcc = bcc;
                    }
                    _queuedEmailService.InsertQueuedEmail(queuedEmail, model.UserId);

                    _unitOfWorkAsync.SaveChanges();
                }
            }
        }

        public void SendEmailForOrgLicenseBillPayment(PaymentCommonEmailAndPushNotificationModel model)
        {
            var template = _messageTemplateService.GetMessageTemplateByName("OrgLicensePaymentConfirmation");
            if (template != null)
            {
                var emailAccount = template.EmailAccount;
                if (emailAccount != null)
                {
                    var parms = ((IDictionary<string, object>)model.Parms);
                    // var orgMembershipName = CommonHelper.GetDictionaryValue(parms, "OrgMembershipName").ToString();
                    // replace placeholders in email template
                    var emailSubject = template.Subject;
                    //emailSubject = emailSubject.Replace("%STATIONNAME%", " for reservation");
                    var sbMessage = new StringBuilder();
                    sbMessage.Append(template.Body);
                    sbMessage.Replace("%FULLNAME%", model.FullName);
                    sbMessage.Replace("%MASKEDCREDITCARDNUMBER%", model.MaskedCreditCardNumber);
                    sbMessage.Replace("%CARDTYPE%", model.CardType);
                    sbMessage.Replace("%PAIDAMOUNT%", string.Format("$ {0}", model.PaidAmount));
                    sbMessage.Replace("%PAIDDATE%", model.PaidDate.ToString());
                    sbMessage.Replace("%CONFIRMATIONNUMBER%", Convert.ToString(model.ConfirmationCode));
                    sbMessage.Replace("%TOTALAMOUNT%", string.Format("$ {0}", model.TotalAmount));
                    sbMessage.Replace("%TITLE%", model.Title);


                    var orgAddress = "";
                    if (model.OrgId != null && model.OrgId > 0)
                    {
                        orgAddress = this.GetOrganizationAddressTemplate(model.OrgId);
                    }
                    sbMessage.Replace("%ORGADDRESSTEMPLATE%", orgAddress);
                    var pPnAddressTemplate = _messageTemplateService.GetMessageTemplateByName("PPNAddressTemplate");
                    if (pPnAddressTemplate != null)
                    {
                        sbMessage.Replace("%PPNAddressTemplate%", pPnAddressTemplate.Body);
                    }
                    // Push to Queued Email
                    var queuedEmail = new QueuedEmail
                    {
                        To = model.Email,
                        Subject = emailSubject,
                        Priority = 20,
                        SentTries = 0,
                        CreatedOnUtc = DateTime.UtcNow
                    };
                    queuedEmail.SentTries = 0;
                    queuedEmail.ToName = string.Format("{0}", model.FullName);
                    queuedEmail.FromName = emailAccount.DisplayName;
                    queuedEmail.From = emailAccount.Email;
                    queuedEmail.EmailAccountId = emailAccount.Id;
                    queuedEmail.Body = sbMessage.ToString();
                    var bcc = WebConfigurationManager.AppSettings["PaymentEmailBCC"];
                    if (!String.IsNullOrEmpty(bcc))
                    {
                        queuedEmail.Bcc = bcc;
                    }
                    _queuedEmailService.InsertQueuedEmail(queuedEmail, model.UserId);

                    _unitOfWorkAsync.SaveChanges();
                }
            }
        }

        public void SendEmailForOrgGroupJoinFromPublicUrl(OrgGroupEmailNotif_GetModel model, string templateName, string templateBody, string templateBodyAdmin)
        {
            var template = _messageTemplateService.GetMessageTemplateByName(templateName);
            if (template != null)
            {
                var emailAccount = template.EmailAccount;
                if (emailAccount != null)
                {
                    //self
                    var queuedEmail = new QueuedEmail
                    {
                        Subject = template.Subject,
                        To = model.OrgGroupMemberList[0].UserEmail,
                        ToName = model.OrgGroupMemberList[0].FullName,
                        Priority = 20,
                        SentTries = 0,
                        CreatedOnUtc = DateTime.UtcNow,
                        FromName = emailAccount.DisplayName,
                        From = emailAccount.Email,
                        EmailAccountId = emailAccount.Id,
                        Body = templateBody
                    };
                    // Push to Queued Email
                    _queuedEmailService.InsertQueuedEmail(queuedEmail, model.OrgGroupMemberList[0].UserId, model.OrgGroupDetail.OrganizationId);
                    _unitOfWorkAsync.SaveChanges();

                    //org admins
                    var queuedEmailAdmin = new QueuedEmail
                    {
                        Subject = template.Subject,
                        Priority = 20,
                        SentTries = 0,
                        CreatedOnUtc = DateTime.UtcNow,
                        FromName = emailAccount.DisplayName,
                        From = emailAccount.Email,
                        EmailAccountId = emailAccount.Id,
                        Body = templateBodyAdmin
                    };

                    var filteredAdminList = model.OrgAdminList.Where(x => x.BlockEmail != true).ToList();
                    for (int i = 0; i < filteredAdminList.Count; i++)
                    {
                        if (i == 0)
                        {
                            queuedEmailAdmin.To = filteredAdminList[0].UserEmail;
                            queuedEmailAdmin.ToName = filteredAdminList[0].FullName;
                        }
                        else
                        {
                            queuedEmailAdmin.CC += filteredAdminList[i].UserEmail + ";";
                        }
                    }

                    // Push to Queued Email
                    _queuedEmailService.InsertQueuedEmail(queuedEmailAdmin, model.OrgGroupMemberList[0].UserId, model.OrgGroupDetail.OrganizationId);
                    _unitOfWorkAsync.SaveChanges();
                }
            }
        }
    }
}