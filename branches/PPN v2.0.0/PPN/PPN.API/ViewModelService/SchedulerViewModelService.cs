using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Threading;
using System.Web;
using Elmah;
using Microsoft.AspNet.Identity;
using Newtonsoft.Json;
using PPN.API.Helper;
using PPN.API.Models.Kendoui;
using PPN.API.Providers;
using PPN.API.ViewModel;
using PPN.Entities.Models.Scheduler;
using PPN.Entities.StoredProcedures.Models.GameManagement;
using PPN.Entities.StoredProcedures.Models.Org;
using PPN.Entities.StoredProcedures.Models.Scheduler;
using PPN.Service.Notification;
using PPN.Service.Organization;
using PPN.Service.Scheduler;
using PPN.Service.User;

namespace PPN.API.ViewModelService
{
    public interface ISchedulerViewModelService
    {
        CommonResponseModel EventSignupUpdate(SignupInputModel request);
        CommonResponseModel MultipleEventSignupUpdate(MultipleSignupInputModel request);
        CommonResponseModel EventMetaUpdateCoach(EventSaveModel task, string recurringDatesXml = "");

        CommonResponseModel EventMetaUpdateMob(EventSaveModelMob task);

        CommonResponseModel EventMetaUpdatePlayer(EventSaveModel task, string recurringDatesXml = "");
        CommonResponseModel EventMetaValidation(EventSaveModel task, out string recurringDates, out DateTime? recurrenceEndDate);
        CommonResponseModel UnScheduleReservationFromEvent(Int64 eventId);
        CommonResponseModel GetEventRecurringDates(DateTime startDate, DateTime? endDate, string rule);
        CommonResponseModel GetOverallAverageEvalScore(int tryoutid);

        CommonResponseModel SendEventReminder(EventMetaReminderModel model, long eventMetaId, string sendTo);



    }
    public class SchedulerViewModelService : ISchedulerViewModelService
    {
        private readonly ITaskService _taskService;
        private readonly CustomUserManager _userManager;
        private readonly INotificationViewModelService _notificationViewModelService;
        private readonly IQueuedEmailViewModelService _queuedEmailViewModelService;
        private readonly IOrganizationInfoService _orgInfoService;
        private readonly IRecurrenceParseProvider _recurrenceParseProvider;
        private readonly IEventTypeService _eventTypeService;
        private readonly IEmailUnsubscribedService _emailUnsubscribedService;
        private readonly IOrgSeasonTeamService _orgSeasonTeamService;
        private readonly IUserInfoService _userInfoService;

        private readonly IEventMetaReminderViewModelService _eventMetaReminderViewModelService;

        public SchedulerViewModelService(ITaskService taskService, INotificationViewModelService notificationViewModelService, IQueuedEmailViewModelService queuedEmailViewModelService, IOrganizationInfoService organizationInfoService,
            IRecurrenceParseProvider recurrenceParseProvider, IEventTypeService eventTypeService, IEmailUnsubscribedService unsubscribedService, IOrgSeasonTeamService orgSeasonTeamService, IUserInfoService userInfoService, IEventMetaReminderViewModelService eventMetaReminderViewModelService)
        {
            _taskService = taskService;
            _userManager = Startup.UserManagerFactory();
            _notificationViewModelService = notificationViewModelService;
            _queuedEmailViewModelService = queuedEmailViewModelService;
            _orgInfoService = organizationInfoService;
            _recurrenceParseProvider = recurrenceParseProvider;
            _eventTypeService = eventTypeService;
            _emailUnsubscribedService = unsubscribedService;
            _orgSeasonTeamService = orgSeasonTeamService;
            _userInfoService = userInfoService;
            _eventMetaReminderViewModelService = eventMetaReminderViewModelService;
        }


        public CommonResponseModel EventSignupUpdate(SignupInputModel request)
        {
            var result = new CommonResponseModel();
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name ?? string.Empty);
            var signupUser = user;
            if (request.UserId > 0 && request.UserId != user.UserId)
            {
                signupUser = _userInfoService.GetById(request.UserId);
            }
            string msgType = "", msgText = "";
            try
            {
                var inputModel = new EventSignUpInputModel
                {
                    EventMetaId = request.EventMetaId,
                    RequestingUserId = user.UserId,
                    UserId = request.UserId > 0 ? request.UserId : user.UserId
                };
                if (request.UserId > 0)
                    inputModel.UserId = request.UserId;
                inputModel.AcceptType = request.AcceptType;

                _taskService.EventSignupUpdate(ref inputModel);
                if (inputModel.MsgType == "OK" || inputModel.MsgType == "")
                {
                    var userId = user.UserId;
                    if (request.UserId > 0)
                    {
                        userId = request.UserId;
                    }
                    var eventInfo = _taskService.GetEventDetailById(request.EventMetaId, userId, 0, "", false, null, user.UserId);

                    // if (request.AcceptType == "S" || (eventInfo.IsSignUpRequired && string.IsNullOrEmpty(request.AcceptType)))
                    if (request.AcceptType == "S" || (eventInfo.IsSignUpRequired))
                    {
                        // Send notification to event owner that player/coach has signed up.
                        _notificationViewModelService.SendEventSignupNotif(eventInfo, signupUser, eventInfo.TimeZoneDisplayName);
                        // Email Notification
                        _queuedEmailViewModelService.SendEmailForEventSignedUp(eventInfo, eventInfo.TimeZoneDisplayName, signupUser);
                    }
                    else if (request.AcceptType == "A" || (!eventInfo.IsSignUpRequired && string.IsNullOrEmpty(request.AcceptType)))
                    {
                        _notificationViewModelService.SendEventAttendingNotif(eventInfo, signupUser, eventInfo.TimeZoneDisplayName, true);
                    }

                    result.IsError = false;
                    result.Message = new List<KeyValue> { new KeyValue { Key = "", Value = inputModel.MsgText } };
                    return result;
                }
                result.IsError = true;
                result.Message = new List<KeyValue> { new KeyValue { Key = "", Value = inputModel.MsgText } };
                return result;
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(request)));
                result.IsError = true;
                result.Message = new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() } };
                return result;
            }
        }

        public CommonResponseModel MultipleEventSignupUpdate(MultipleSignupInputModel request)
        {
            var result = new CommonResponseModel();
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            string msgType = "", msgText = "";
            try
            {

                if (request.UserId > 0)
                {
                    request.RequestingUserId = user.UserId;
                }
                else
                {
                    request.UserId = user.UserId;
                    request.RequestingUserId = user.UserId;
                }
                _taskService.MultipleEventSignupUpdate(request, ref msgType, ref msgText);
                if (msgType == "OK" || msgType == "")
                {
                    var userId = user.UserId;

                    if (request.UserId > 0)
                    {
                        userId = request.UserId;
                        user = _userInfoService.GetUserById(request.UserId);
                    }
                    var eventInfo = _taskService.GetEventDetailById(request.EventMetaIds[0], userId, 0, "", false);

                    var multipleEvents = _taskService.GetMultipleEventDetail(request.EventMetaIds, userId, UtilityHelpers.GetAppSettings("ApiURL"));

                    if (request.AcceptType == "S")
                    {
                        // Send notification to event owner that player/coach has signed up.
                        _notificationViewModelService.SendEventSignupNotif(eventInfo, user, eventInfo.TimeZoneDisplayName);
                        // Email Notification
                        _queuedEmailViewModelService.SendEmailForEventSignedUp(multipleEvents, eventInfo.SeasonName);
                    }
                    else if (request.AcceptType == "A")
                    {
                        _notificationViewModelService.SendEventAttendingNotif(eventInfo, user, eventInfo.TimeZoneDisplayName, true);
                    }

                    result.IsError = false;
                    result.Message = new List<KeyValue> { new KeyValue { Key = "", Value = msgText } };
                    return result;
                }
                result.IsError = true;
                result.Message = new List<KeyValue> { new KeyValue { Key = "", Value = msgText } };
                return result;
            }
            catch (Exception ex)
            {

                ErrorSignal.FromCurrentContext().Raise(ex);
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(request)));
                result.IsError = true;
                result.Message = new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() } };
                return result;
            }
        }

        public CommonResponseModel EventMetaUpdateCoach(EventSaveModel task, string recurringDatesXml = "")
        {
            var actionType = "";
            string msgType = "", msgText = "", returnPrimaryId = "", returnGuid = "";
            if (!task.IsTeamEvent)
            {
                task.SeasonTeamId = null;
            }
            #region Dragged
            if (task.IsDragged)
            {
                if (task.EventMetaId != 0)
                {
                    if (!string.IsNullOrEmpty(task.RecurrenceRule))
                    {
                        var response = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Recurring event cannot be rescheduled by dragging. Please open Event detail to reschedule" } }, IsError = true };
                        return response;
                    }
                    RescheduleEvent(task, ref msgType, ref msgText);
                    if (msgType == "OK")
                    {

                        return new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = @msgText } }, IsError = false };
                    }
                    return new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = @msgText } }, IsError = true };
                }
                return new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Event not found" } }, IsError = true };
            }

            #endregion
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            task.OwnerOrganizationId = task.OwnerOrganizationId == 0 ? null : task.OwnerOrganizationId;
            var isEventCompleted = false;
            var isStatusChanged = false;
            var isEventDateChanged = false;
            var isEventTimeChanged = false;
            var isEventLocationChanged = false;
            var isEventTitleChanged = false;
            var eventPreviousTitle = "";
            var previousInvitees = new List<EventInviteesDetailModel>();
            var currentEventStatus = new EventStatus();
            int? previousProgramTemplateId = null;
            var previousEmailInvitees = new List<EventEmailInvitationModel>();
            var emailInvitationGetInput = new EventEmailInvitationGetInput
            {
                InviteeStatus = "P",
                EventMetaId = task.EventMetaId,
                ShowAll = true
            };
            try
            {
                if (task.EventMetaId == 0)
                {
                    actionType = "ADD";
                }
                else if (task.EventMetaId > 0)
                {
                    actionType = "UPDATE";
                    currentEventStatus = _taskService.GetEventStatuses().FirstOrDefault(x => x.EventStatusId == task.EventStatusId);
                    if (currentEventStatus != null && currentEventStatus.EventStatusName.ToLower() == "completed")
                    {
                        isEventCompleted = true;
                    }
                    // If event is completed do not process for any notification.
                    if (!isEventCompleted)
                    {
                        var actualEvent = _taskService.GetEventDetailById(task.EventMetaId, user.UserId, 0, task.EventTimeZone, false);
                        if (actualEvent != null)
                        {
                            eventPreviousTitle = actualEvent.EventTitle;
                            previousProgramTemplateId = actualEvent.ProgramTemplateId;
                            if (actualEvent.EventStatusId != task.EventStatusId)
                                isStatusChanged = true;
                            if (actualEvent.StartDate.ToString("MM-dd-yyyy") != task.StartDate.Value.ToString("MM-dd-yyyy") || actualEvent.EndDate.ToString("MM-dd-yyyy") != task.EndDate.Value.ToString("MM-dd-yyyy"))
                                isEventDateChanged = true;
                            if (actualEvent.StartDate.ToShortTimeString() != task.StartDate.Value.ToShortTimeString() || actualEvent.EndDate.ToShortTimeString() != task.EndDate.Value.ToShortTimeString())
                                isEventTimeChanged = true;
                            if (actualEvent.LocationId != task.LocationId && task.LocationId != null && task.LocationId != 0)
                                isEventLocationChanged = true;
                            if (actualEvent.EventTitle != task.EventTitle)
                                isEventTitleChanged = true;

                            if (!string.IsNullOrEmpty(actualEvent.RecurrenceRule) || !string.IsNullOrEmpty(task.RecurrenceRule))
                            {

                                if (actualEvent.RecurrenceRule != task.RecurrenceRule)
                                {
                                    var actualRecurrenceTime = string.Empty;
                                    DateTime? actualRecurrenceLastDate = null;
                                    var newRecurrenceTime = string.Empty;
                                    DateTime? newRecurrenceLastDate = null;
                                    if (!string.IsNullOrEmpty(actualEvent.RecurrenceRule))
                                    {
                                        actualRecurrenceTime = _recurrenceParseProvider.GetOccurrenceSummery(actualEvent.StartDate, actualEvent.EndDate, actualEvent.RecurrenceRule);
                                        actualRecurrenceLastDate = _recurrenceParseProvider.GetEndDateOfLastOccurrence(actualEvent.StartDate, actualEvent.EndDate, actualEvent.RecurrenceRule);
                                    }
                                    if (!string.IsNullOrEmpty(task.RecurrenceRule))
                                    {
                                        newRecurrenceTime = _recurrenceParseProvider.GetOccurrenceSummery(task.StartDate.Value, task.EndDate.Value, task.RecurrenceRule);
                                        newRecurrenceLastDate = _recurrenceParseProvider.GetEndDateOfLastOccurrence(task.StartDate.Value, task.EndDate.Value, task.RecurrenceRule);
                                    }


                                    if (actualRecurrenceLastDate != null && (actualRecurrenceTime != newRecurrenceTime || actualRecurrenceLastDate.Value.ToShortTimeString() != newRecurrenceLastDate.Value.ToShortTimeString()))
                                    {
                                        isEventTimeChanged = true;
                                    }

                                    if (actualRecurrenceLastDate != null && (actualRecurrenceLastDate.Value.ToShortDateString() != newRecurrenceLastDate.Value.ToShortDateString()))
                                    {
                                        isEventDateChanged = true;
                                    }
                                }
                            }
                        }
                        previousInvitees = _taskService.GetEventInviteesDetails(Convert.ToInt64(task.EventMetaId), user.UserId).ToList();

                        //Send notification at the time of event created
                        //if (task.IsTeamEvent)
                        //{
                        //    var eventTypeName = _eventTypeService.GetEventTypeLookupNameFromEventTypeId(task.EventTypeId);
                        //    if (eventTypeName == "game" || eventTypeName == "tournament")
                        //    {
                        //        previousInvitees = previousInvitees.Where(x => x.IsTeam == false).ToList();
                        //    }
                        //}
                        previousEmailInvitees = _taskService.GetEventEmailInvitationWithNoEventUnsubscribed(emailInvitationGetInput).ToList();
                    }
                    //If event programTemplateId is changed, then delete previous ProgramTemplates' measurement
                    if (previousProgramTemplateId != null && previousProgramTemplateId != task.ProgramTemplateId)
                    {
                        string msgType1 = string.Empty, msgText1 = string.Empty;
                        _taskService.DeleteEventProgramActivityMeasurement(task.EventMetaId, user.UserId, ref msgType1, ref msgText1);
                    }
                }
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(task)));
                if (!string.IsNullOrEmpty(recurringDatesXml))
                {
                    ErrorSignal.FromCurrentContext().Raise(new Exception(recurringDatesXml));
                }
                return new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() } }, IsError = true };
            }

            try
            {
                #region model value assign new

                var model = new EventSaveInputModel
                {
                    ActionType = actionType,
                    EventMetaId = task.EventMetaId,
                    OwnerOrganizationId = task.OwnerOrganizationId,
                    RequestingUserId = user.UserId,
                    EventTypeId = task.EventTypeId,
                    EventTitle = task.EventTitle,
                    StartDate = task.StartDate,
                    EndDate = task.EndDate,
                    ProductShortName = task.ProductShortName,
                    ProductShortDescription = task.ProductShortDescription,
                    OfferedSeasonTeamId = task.OfferedSeasonTeamId,
                    OfferedSeasonId = task.OfferedSeasonId,
                    EventTimeZone = task.EventTimeZone,
                    AllDayFlag = task.AllDayFlag,
                    DisableCashCheck = task.DisableCashCheck,
                    RecurrenceRule = task.RecurrenceRule,
                    RecurrenceID = task.RecurrenceID,
                    RecurrenceException = task.RecurrenceException,
                    Description = task.Description,
                    Remarks = task.Remarks,
                    UserTimeZone = task.UserTimezone,
                    DiscountIds = string.Join(",", task.DiscountIds),
                    LocationId = task.LocationId
                };
                //if LocationId is present save in EventMetaLocation 
                if (task.LocationId == 0)
                {
                    model.Location = task.Location;
                }


                model.EventDocument = task.EventDocument;
                model.EventDocumentName = task.EventDocumentName;
                model.EventDocumentRemove = task.EventDocumentRemove ?? false;
                model.IsTeamEvent = task.IsTeamEvent;
                model.EventStatusId = task.EventStatusId;
                model.CheckAttendance = task.CheckAttendance;
                model.IsPublicEvent = task.IsPublicEvent;
                model.IsSignUpRequired = task.IsSignUpRequired;
                model.SignUpDueDate = task.SignUpDueDate;
                model.IsPublished = task.IsPublished;
                model.PublishedDate = DateTime.UtcNow;

                model.FeeAmount = task.FeeAmount;
                model.SingleFeeForGroupEvent = task.SingleFeeForGroupEvent;
                model.IsPrivate = task.IsPrivate;
                model.ImportanceLevel = task.ImportanceLevel;
                model.MaxMemberAllowed = task.MaxMemberAllowed;
                model.ReminderFlag = task.ReminderFlag;
                model.ReminderTime = task.ReminderTime;
                model.IsOrganizationEvent = task.IsOrganizationEvent;
                model.WaitingListAllowed = task.WaitingListAllowed;
                model.VisibilityFlag = task.VisibilityFlag;
                model.InviteeXML = task.AttendeesXml;
                model.EventCoachesXML = task.EventCoachesXml;
                model.SeasonTeamId = task.SeasonTeamId;
                model.IsTeamEvent = task.IsTeamEvent;
                model.Opponent = task.Opponent;
                model.OpponentTeamId = task.OpponentTeamId;
                model.EmailInviteesXML = task.EmailInviteesXml;
                model.ProgramTypeCode = task.ProgramTypeCode;
                model.AgeGroupId = task.AgeGroupId == 0 ? null : task.AgeGroupId;
                model.ProgramTemplateId = task.ProgramTemplateId == 0 ? null : task.ProgramTemplateId;
                model.Remarks = task.Remarks;
                model.EventDates = recurringDatesXml;
                model.IsCopyEvent = task.IsCopyEvent;
                model.UnSubscribeFlag = false;
                model.SeasonId = task.SeasonId;
                model.SurveyId = task.SurveyId ?? 0;
                model.HasSurvey = task.HasSurvey ?? false;
                model.TournamentUrl = task.TournamentUrl;
                model.ReturnPrimaryID = string.Empty;
                model.ReturnGUID = string.Empty;
                model.IsExceptionUpdateOnly = task.IsExceptionUpdateOnly;
                model.TransactionFeesByInvitee = task.TransactionFeesByInvitee;
                model.CreditCardFeesByInvitee = task.CreditCardFeesByInvitee;
                model.EventImageRemove = task.EventImageRemove ?? false;
                model.PlayerCanExecute = task.PlayerCanExecute ?? false;
                model.AddNewInviteesInAllIndividualEvents = task.AddNewInviteesInAllIndividualEvents ?? false;
                model.UpdateSeriesIndividual = task.UpdateSeriesIndividual ?? false;
                model.ReservationId = task.ReservationId;
                model.RecurrenceEndDate = task.RecurrenceEndDate;
                model.UserId = user.UserId;
                model.ParentEventId = task.ParentEventId;
               // model.CoachPaysForEvent = task.CoachPaysForEvent;

                #endregion

                #region eventimage

                var eventImageHasValue = !string.IsNullOrEmpty(task.EventImage);
                // Case: Remove event image
                if (model.ActionType != "ADD" && (eventImageHasValue || task.EventImageRemove == true))
                {
                    var eventInfo = _taskService.GetEventDetailById(task.EventMetaId, user.UserId, 0, task.UserTimezone, false);
                    var eventImageOldPath = HttpContext.Current.Server.MapPath("~") + eventInfo.EventImage;
                    if (File.Exists(eventImageOldPath))
                    {
                        File.Delete(eventImageOldPath);
                    }
                }
                // Case: ADD/UPDATE event image
                if (eventImageHasValue)
                {
                    var fileName = Guid.NewGuid() + ".jpg";
                    var eventImageFile = UtilityHelpers.ConvertToImage(task.EventImage);
                    var phyImageLocation = HttpContext.Current.Server.MapPath("~") + "//Organization//" + model.OwnerOrganizationId + "//EventImage";
                    if (!Directory.Exists(phyImageLocation))
                    {
                        Directory.CreateDirectory(phyImageLocation);
                    }
                    eventImageFile.Save(phyImageLocation + "//" + fileName);
                    model.EventImage = "/Organization/" + model.OwnerOrganizationId + "/EventImage/" + fileName;
                }
                #endregion

                #region CloneEventCase
                if (task.CloneEventId > 0)
                {
                    try
                    {
                        var baseEvent = _taskService.GetEventDetailById(Convert.ToInt64(task.CloneEventId), user.UserId, 0, "", false);
                        if (string.IsNullOrEmpty(model.EventImage) && !model.EventImageRemove && baseEvent != null && !string.IsNullOrEmpty(baseEvent.EventImage))
                        {
                            var baseEventImageUrl = UtilityHelpers.RemoveRootUrl(baseEvent.EventImage);
                            var fileInfo = new FileInfo(HttpContext.Current.Server.MapPath(baseEventImageUrl));
                            if (fileInfo != null)
                            {
                                var newfilename = Guid.NewGuid() + fileInfo.Extension;
                                fileInfo.CopyTo(fileInfo.DirectoryName + "/" + newfilename);
                                model.EventImage = "/Organization/" + model.OwnerOrganizationId + "/EventImage/" + newfilename;
                            }
                        }

                        if (string.IsNullOrEmpty(model.EventDocument) && !model.EventDocumentRemove && baseEvent != null && !string.IsNullOrEmpty(baseEvent.EventDocument))
                        {
                            var baseEventDocument = UtilityHelpers.RemoveRootUrl(baseEvent.EventDocument);
                            var fileInfo = new FileInfo(HttpContext.Current.Server.MapPath(baseEventDocument));
                            if (fileInfo != null)
                            {
                                var newfilename = Guid.NewGuid() + fileInfo.Extension;
                                fileInfo.CopyTo(fileInfo.DirectoryName + "/" + newfilename);
                                model.EventDocument = "/EventDocuments/" + newfilename;
                            }
                        }
                    }
                    catch (Exception ex)
                    {
                        ErrorSignal.FromCurrentContext().Raise(ex);
                    }
                }
                #endregion

                _taskService.SaveProgramEvent(model, ref msgType, ref msgText, ref returnPrimaryId, ref returnGuid);
                if (!string.IsNullOrEmpty(returnPrimaryId))
                {
                    Int64 id = 0;
                    Int64.TryParse(returnPrimaryId, out id);
                    task.EventMetaId = id;
                    emailInvitationGetInput.EventMetaId = id;
                }
                if (msgType == "OK")
                {
                    if (task.SendNotify && isEventCompleted != true)
                    {
                        var eventInfoSaved = _taskService.GetEventDetailById(task.EventMetaId, user.UserId, 0, "", false);
                        // Send notification only if sendNotify is true and event is not completed
                        var orgName = string.Empty;
                        if (task.OwnerOrganizationId != null)
                            orgName = _orgInfoService.GetById(task.OwnerOrganizationId).OrganizationName;
                        var inviteesList = _taskService.GetEventInviteesDetails(Convert.ToInt64(returnPrimaryId), user.UserId).ToList();

                        //handled by sp.EventInviteesList.Get
                        //if (task.IsTeamEvent)
                        //{
                        //    var eventTypeName = _eventTypeService.GetEventTypeLookupNameFromE+ventTypeId(task.EventTypeId);
                        //    if (eventTypeName == "game" || eventTypeName == "tournament")
                        //    {
                        //        inviteesList = inviteesList.Where(x => x.IsTeam == false).ToList();
                        //        if (actionType == "UPDATE")
                        //        {
                        //            var inviteesListGameRoster = _taskService.GetEventInviteesDetails_GameRoster(Convert.ToInt64(returnPrimaryId), user.UserId).ToList();
                        //            previousInvitees.AddRange(inviteesListGameRoster);
                        //            inviteesList.AddRange(inviteesListGameRoster);
                        //        }
                        //    }
                        //}
                        var previousInviteesId = previousInvitees.Select(x => x.UserId).ToList();
                        var newInvitees = inviteesList.Where(x => !previousInviteesId.Contains(x.UserId)).ToList();
                        var teamMembers = new List<TeamMemberModel>();
                        var newTeamMembers = new List<TeamMemberModel>();
                        var eventModel = new EventDetailsViewModel
                        {
                            EventMetaId = Convert.ToInt64(returnPrimaryId),
                            AllDayFlag = task.AllDayFlag,
                            DisableCashCheck = task.DisableCashCheck,
                            EventTitle = task.EventTitle,
                            Description = task.Description,
                            StartDateUtc = eventInfoSaved.StartDateUTC,
                            EndDateUtc = eventInfoSaved.EndDateUTC,
                            EndDate = Convert.ToDateTime(task.EndDate),
                            EventStatusId = task.EventStatusId,
                            EventTypeId = task.EventTypeId ?? 0,
                            IsTeamEvent = task.IsTeamEvent,
                            Location = eventInfoSaved.Location,
                            OwnerOrganizationId = task.OwnerOrganizationId,
                            Remarks = task.Remarks,
                            StartDate = Convert.ToDateTime(task.StartDate),
                            EventTimeZone = task.EventTimeZone,
                            SeasonName = eventInfoSaved.SeasonName,
                            RecurrenceRule = task.RecurrenceRule
                        };
                        if (newInvitees.Count > 0)
                        {
                            var eventTypeName = _eventTypeService.GetEventTypeLookupNameFromEventTypeId(task.EventTypeId);
                            if (eventTypeName == "game" || eventTypeName == "tournament")
                            {
                                var gameRosterUsers = inviteesList.Where(x => x.IsTeam == true).Select(x => new GameRosterPlayerUserId
                                {
                                    FullName = x.FirstName + " " + x.LastName,
                                    UserId = x.UserId,
                                    Email = x.UserEmail
                                }).ToList();
                                _notificationViewModelService.SendPlayerWhenGameRosterApprovedNotif(gameRosterUsers, user, eventInfoSaved, string.Empty, eventInfoSaved.SeasonTeamName);
                                inviteesList = inviteesList.Where(x => x.IsTeam == false).ToList();
                                newInvitees = newInvitees.Where(x => x.IsTeam == false).ToList();
                            }

                            // send notification of event invitation for added new invitees
                            _notificationViewModelService.SendEventCreateNotification(eventModel, user, orgName, newInvitees, newTeamMembers, task.CustomNotificationMessage);
                            _notificationViewModelService.SendAssignedCoachNotification(eventModel, user, orgName, newInvitees);
                        }
                        var assignedCoachesIds = inviteesList.Where(x => x.AssignedCoach).Select(x => x.UserId).ToList();
                        var removedEventCoaches = previousInvitees.Where(x => !assignedCoachesIds.Contains(x.UserId) && x.AssignedCoach).ToList();
                        _notificationViewModelService.SendRemovedCoachNotification(eventModel, user, orgName, removedEventCoaches);

                        var unsubscribedUsers = _emailUnsubscribedService.GetEmailUnsubscribedUsers(eventModel.OwnerOrganizationId);
                        var previousInviteesListForEmail = previousInvitees.Where(x => !unsubscribedUsers.Contains(x.UserId)).ToList();

                        var teamMembersForEmail = teamMembers.Where(x => !unsubscribedUsers.Contains(x.UserId)).ToList();
                        var newTeamMembersForEmail = newTeamMembers.Where(x => !unsubscribedUsers.Contains(x.UserId)).ToList();
                        var newInviteesForEmail = newInvitees.Where(x => !unsubscribedUsers.Contains(x.UserId)).ToList();
                        var changedInformation = string.Empty;

                        var emailInvitees = _taskService.GetEventEmailInvitationWithNoEventUnsubscribed(emailInvitationGetInput).ToList();
                        var newEmailInvitees = emailInvitees.Where(x => !previousEmailInvitees.Select(y => y.InviteeEmail).Contains(x.InviteeEmail)).ToList();

                        _queuedEmailViewModelService.SendEmailForEvaluationInvitees(eventInfoSaved, user, newInviteesForEmail, newTeamMembersForEmail, newEmailInvitees, returnGuid, task.CustomNotificationMessage);

                        var eventStatusNotificationText = string.Empty;
                        if (isStatusChanged) // If EventStatus changed, send notification to all event attendees that event status has been changed. Code= CAL0002
                        {
                            eventStatusNotificationText = "Event \"" + eventModel.EventTitle + "\" has been " + currentEventStatus.EventStatusName + ".";
                        }
                        var eventChangeTracker = new EventChangedProperties
                        {
                            DateChanged = isEventDateChanged,
                            TimeChanged = isEventTimeChanged,
                            LocationChanged = isEventLocationChanged,
                            TitleChanged = isEventTitleChanged
                        };

                        // If Event Start, End date, Location, EventTitle changed, send internal and mail notification to all previous event attendees that event has been changed. Code= CAL0010
                        if (!eventChangeTracker.NoChange || isStatusChanged)
                        {
                            var onlyStatusChanged = false;
                            if (eventChangeTracker.NoChange)
                            {
                                //  onlyStatusChanged = true;
                                var eventStatusName = _notificationViewModelService.SendEventStatusChangedNotification(eventModel, user, orgName, inviteesList, teamMembers, task.CustomNotificationMessage);
                                _queuedEmailViewModelService.SendEmailForEventStatusChanged(eventModel, user, orgName, previousInviteesListForEmail, teamMembersForEmail, emailInvitees, eventStatusName, task.CustomNotificationMessage);
                            }
                            else
                            {
                                changedInformation += isEventTitleChanged ? ", title" : string.Empty;
                                changedInformation += isEventDateChanged ? ", date" : string.Empty;
                                changedInformation += isEventTimeChanged ? ", time" : string.Empty;
                                changedInformation += isEventLocationChanged ? ", location" : string.Empty;
                                changedInformation = changedInformation.Substring(2, changedInformation.Length - 2);
                                changedInformation = UtilityHelpers.ReplaceLastOccurrence(changedInformation, ",", " and");

                                _notificationViewModelService.SendEventChangedNotification(eventModel, user, orgName, previousInvitees, teamMembers, changedInformation, eventPreviousTitle, task.CustomNotificationMessage, eventStatusNotificationText, onlyStatusChanged, eventChangeTracker);
                                _queuedEmailViewModelService.SendEmailForEventChanged(eventModel, user, orgName, previousInviteesListForEmail, teamMembersForEmail, emailInvitees, changedInformation, eventPreviousTitle, task.CustomNotificationMessage, eventStatusNotificationText, onlyStatusChanged, currentEventStatus.EventStatusName, eventChangeTracker);
                            }
                        }
                    }
                    return new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = msgText } }, IsError = false };
                }
                return new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = msgText } }, IsError = true };
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(task)));
                return new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() } }, IsError = true };
            }
        }


        public CommonResponseModel EventMetaUpdateMob(EventSaveModelMob task)
        {
            string msgType = "", msgText = "", returnPrimaryId = "", returnGuid = "";
            if (task.LocationId <= 0)
                task.LocationId = null;

            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var isEventCompleted = false;
            var isStatusChanged = false;
            var isEventDateChanged = false;
            var isEventTimeChanged = false;
            var isEventLocationChanged = false;
            var isEventTitleChanged = false;
            var eventPreviousTitle = "";
            var previousInvitees = new List<EventInviteesDetailModel>();
            var currentEventStatus = new EventStatus();
            var emailInvitationGetInput = new EventEmailInvitationGetInput
            {
                InviteeStatus = "P",
                EventMetaId = task.EventMetaId,
                ShowAll = true
            };
            var actualEvent = _taskService.GetEventDetailById(task.EventMetaId, user.UserId, 0, task.EventTimeZone, false);
            try
            {

                if (task.EventMetaId > 0)
                {
                    currentEventStatus = _taskService.GetEventStatuses().FirstOrDefault(x => x.EventStatusId == actualEvent.EventStatusId);
                    if (currentEventStatus != null && currentEventStatus.EventStatusName.ToLower() == "completed")
                    {
                        isEventCompleted = true;
                    }
                    // If event is completed do not process for any notification.
                    if (!isEventCompleted)
                    {
                        //var actualEvent = _taskService.GetEventDetailById(task.EventMetaId, user.UserId, 0, task.EventTimeZone, false);
                        if (actualEvent != null)
                        {
                            eventPreviousTitle = actualEvent.EventTitle;
                            //if (actualEvent.EventStatusId != task.EventStatusId)
                            //    isStatusChanged = true;
                            if (actualEvent.StartDate.ToString("MM-dd-yyyy") != task.StartDate.Value.ToString("MM-dd-yyyy") || actualEvent.EndDate.ToString("MM-dd-yyyy") != task.EndDate.Value.ToString("MM-dd-yyyy"))
                                isEventDateChanged = true;
                            if (actualEvent.StartDate.ToShortTimeString() != task.StartDate.Value.ToShortTimeString() || actualEvent.EndDate.ToShortTimeString() != task.EndDate.Value.ToShortTimeString())
                                isEventTimeChanged = true;
                            if (actualEvent.LocationId != task.LocationId && task.LocationId != null && task.LocationId != 0)
                                isEventLocationChanged = true;
                            if (actualEvent.EventTitle != task.EventTitle)
                                isEventTitleChanged = true;

                        }
                        previousInvitees = _taskService.GetEventInviteesDetails(Convert.ToInt64(task.EventMetaId), user.UserId).ToList();
                        _taskService.GetEventEmailInvitationWithNoEventUnsubscribed(emailInvitationGetInput).ToList();
                    }

                }
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(task)));
                return new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() } }, IsError = true };
            }

            try
            {
                #region model value assign new
                var model = new EventSaveInputModelMob
                {
                    // ActionType = actionType,
                    EventMetaId = task.EventMetaId,
                    RequestingUserId = user.UserId,
                    EventTitle = task.EventTitle,
                    StartDate = task.StartDate,
                    EndDate = task.EndDate,
                    EventStatusId = task.EventStatusId ?? 0,
                    LocationId = task.LocationId,
                    EventTimeZone = task.EventTimeZone ?? actualEvent.EventTimeZone,
                    UpdateSeriesIndividual = task.UpdateSeriesIndividual ?? false,
                    IsPublicEvent = task.IsPublicEvent ?? actualEvent.IsPublicEvent,
                    CheckAttendance = task.CheckAttendance ?? actualEvent.CheckAttendance
                };
                model.ReturnPrimaryID = string.Empty;
                model.ReturnGUID = string.Empty;
                // model.UserId = user.UserId;
                #endregion
                _taskService.SaveProgramEventMob(model, ref msgType, ref msgText, ref returnPrimaryId, ref returnGuid);
                if (!string.IsNullOrEmpty(returnPrimaryId))
                {
                    Int64 id = 0;
                    Int64.TryParse(returnPrimaryId, out id);
                    task.EventMetaId = id;
                    emailInvitationGetInput.EventMetaId = id;
                }
                if (msgType == "OK")
                {
                    if (task.SendNotify && isEventCompleted != true)
                    {
                        var eventInfoSaved = _taskService.GetEventDetailById(task.EventMetaId, user.UserId, 0, "", false);
                        // Send notification only if sendNotify is true and event is not completed
                        var orgName = string.Empty;
                        if (actualEvent.OwnerOrganizationId != null)
                            orgName = _orgInfoService.GetById(actualEvent.OwnerOrganizationId).OrganizationName;
                        var inviteesList = _taskService.GetEventInviteesDetails(Convert.ToInt64(returnPrimaryId), user.UserId).ToList();
                        var teamMembers = new List<TeamMemberModel>();
                        var eventTypeId = (actualEvent.EventTypeId > 0) ? actualEvent.EventTypeId : 0;
                        var eventModel = new EventDetailsViewModel
                        {
                            EventMetaId = Convert.ToInt64(returnPrimaryId),
                            AllDayFlag = actualEvent.AllDayFlag,
                            EventTitle = task.EventTitle,
                            Description = actualEvent.Description,
                            StartDateUtc = eventInfoSaved.StartDateUTC,
                            EndDateUtc = eventInfoSaved.EndDateUTC,
                            EndDate = Convert.ToDateTime(task.EndDate),
                            EventStatusId = task.EventStatusId,
                            EventTypeId = eventTypeId,
                            IsTeamEvent = actualEvent.IsTeamEvent,
                            Location = eventInfoSaved.Location,
                            OwnerOrganizationId = actualEvent.OwnerOrganizationId,
                            Remarks = actualEvent.Remarks,
                            StartDate = Convert.ToDateTime(task.StartDate),
                            EventTimeZone = actualEvent.EventTimeZone,
                            SeasonName = eventInfoSaved.SeasonName,
                            RecurrenceRule = actualEvent.RecurrenceRule
                        };

                        var unsubscribedUsers = _emailUnsubscribedService.GetEmailUnsubscribedUsers(eventModel.OwnerOrganizationId);
                        var previousInviteesListForEmail = previousInvitees.Where(x => !unsubscribedUsers.Contains(x.UserId)).ToList();

                        var teamMembersForEmail = teamMembers.Where(x => !unsubscribedUsers.Contains(x.UserId)).ToList();
                        var changedInformation = string.Empty;

                        var emailInvitees = _taskService.GetEventEmailInvitationWithNoEventUnsubscribed(emailInvitationGetInput).ToList();
                        var eventStatusNotificationText = string.Empty;
                        if (isStatusChanged) // If EventStatus changed, send notification to all event attendees that event status has been changed. Code= CAL0002
                        {
                            eventStatusNotificationText = "Event \"" + eventModel.EventTitle + "\" has been " + currentEventStatus.EventStatusName + ".";
                        }
                        var eventChangeTracker = new EventChangedProperties
                        {
                            DateChanged = isEventDateChanged,
                            TimeChanged = isEventTimeChanged,
                            LocationChanged = isEventLocationChanged,
                            TitleChanged = isEventTitleChanged
                        };

                        // If Event Start, End date, Location, EventTitle changed, send internal and mail notification to all previous event attendees that event has been changed. Code= CAL0010
                        if (!eventChangeTracker.NoChange || isStatusChanged)
                        {
                            var onlyStatusChanged = false;
                            if (eventChangeTracker.NoChange)
                            {
                                //  onlyStatusChanged = true;
                                var eventStatusName = _notificationViewModelService.SendEventStatusChangedNotification(eventModel, user, orgName, inviteesList, teamMembers, task.CustomNotificationMessage);
                                _queuedEmailViewModelService.SendEmailForEventStatusChanged(eventModel, user, orgName, previousInviteesListForEmail, teamMembersForEmail, emailInvitees, eventStatusName, task.CustomNotificationMessage);
                            }
                            else
                            {
                                changedInformation += isEventTitleChanged ? ", title" : string.Empty;
                                changedInformation += isEventDateChanged ? ", date" : string.Empty;
                                changedInformation += isEventTimeChanged ? ", time" : string.Empty;
                                changedInformation += isEventLocationChanged ? ", location" : string.Empty;
                                changedInformation = changedInformation.Substring(2, changedInformation.Length - 2);
                                changedInformation = UtilityHelpers.ReplaceLastOccurrence(changedInformation, ",", " and");

                                _notificationViewModelService.SendEventChangedNotification(eventModel, user, orgName, previousInvitees, teamMembers, changedInformation, eventPreviousTitle, task.CustomNotificationMessage, eventStatusNotificationText, onlyStatusChanged, eventChangeTracker);
                                _queuedEmailViewModelService.SendEmailForEventChanged(eventModel, user, orgName, previousInviteesListForEmail, teamMembersForEmail, emailInvitees, changedInformation, eventPreviousTitle, task.CustomNotificationMessage, eventStatusNotificationText, onlyStatusChanged, currentEventStatus.EventStatusName, eventChangeTracker);
                            }
                        }
                    }
                    return new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = msgText } }, IsError = false };
                }
                return new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = msgText } }, IsError = true };
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(task)));
                return new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() } }, IsError = true };
            }
        }

        public CommonResponseModel EventMetaUpdatePlayer(EventSaveModel task, string recurringDatesXml = "")
        {
            #region Validation
            if (task.IsOrganizationEvent)
            {
                return new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "EndDate", Value = "You do not have sufficient privilege to create organization event." } }, IsError = true };
            }
            if (task.IsTryOut)
            {
                return new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "EndDate", Value = "You do not have sufficient privilege to create tryout event." } }, IsError = true };
            }
            if (task.IsTeamEvent)
            {
                return new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = "You do not have sufficient privilege to create team event." } }, IsError = true };
            }

            #endregion
            var actionType = "";
            string msgType = "", msgText = "", returnPrimaryId = "", returnGUID = "";
            #region Dragged
            if (task.IsDragged)
            {
                if (task.EventMetaId != 0)
                {
                    if (!string.IsNullOrEmpty(task.RecurrenceRule))
                    {
                        var response = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Recurring event cannot be rescheduled by dragging. Please open Event detail to reschedule" } }, IsError = true };
                        return response;
                    }
                    RescheduleEvent(task, ref msgType, ref msgText);
                    if (msgType == "OK")
                    {

                        return new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = @msgText } }, IsError = false };
                    }
                    return new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = @msgText } }, IsError = true };
                }
                return new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Event not found" } }, IsError = true };
            }
            #endregion

            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var userId = user.UserId;

            if (task.UserId.HasValue && task.UserId > 0)
            {
                userId = task.UserId ?? 0;
            }
            if (task.EventMetaId == 0)
            {
                actionType = "ADD";
            }
            else if (task.EventMetaId > 0)
            {
                actionType = "UPDATE";
            }

            try
            {
                #region model value assign new
                var model = new EventSaveInputModel
                {
                    ActionType = actionType,
                    EventMetaId = task.EventMetaId,
                    OwnerOrganizationId = null,
                    RequestingUserId = user.UserId,
                    EventTypeId = task.EventTypeId,
                    EventTitle = task.EventTitle,
                    StartDate = task.StartDate,
                    EndDate = task.EndDate,
                    OfferedSeasonTeamId = null,
                    OfferedSeasonId = null,
                    EventTimeZone = task.EventTimeZone,
                    AllDayFlag = task.AllDayFlag,
                    RecurrenceRule = task.RecurrenceRule,
                    RecurrenceID = task.RecurrenceID,
                    RecurrenceException = task.RecurrenceException,
                    Description = task.Description,
                    Remarks = task.Remarks,
                    UserTimeZone = task.UserTimezone,
                    LocationId = null,
                    Location = task.Location,
                    IsTeamEvent = null,
                    EventStatusId = task.EventStatusId,
                    CheckAttendance = task.CheckAttendance,
                    IsPublicEvent = task.IsPublicEvent,
                    IsSignUpRequired = task.IsSignUpRequired,
                    SignUpDueDate = task.SignUpDueDate,
                    IsPublished = task.IsPublished,
                    PublishedDate = DateTime.UtcNow,
                    FeeAmount = task.FeeAmount,
                    IsPrivate = task.IsPrivate,
                    ImportanceLevel = task.ImportanceLevel,
                    MaxMemberAllowed = null,
                    ReminderFlag = task.ReminderFlag,
                    ReminderTime = task.ReminderTime,
                    IsOrganizationEvent = null,
                    WaitingListAllowed = null,
                    VisibilityFlag = task.VisibilityFlag,
                    InviteeXML = task.AttendeesXml,
                    EventCoachesXML = task.EventCoachesXml,
                    SeasonTeamId = null,
                    Opponent = task.Opponent,
                    EmailInviteesXML = task.EmailInviteesXml,
                    ProgramTypeCode = task.ProgramTypeCode,
                    AgeGroupId = task.AgeGroupId == 0 ? null : task.AgeGroupId,
                    ProgramTemplateId = task.ProgramTemplateId == 0 ? null : task.ProgramTemplateId,
                    UserId = userId
                };
                //   model.IsActive = true;
                model.Remarks = task.Remarks;
                model.EventDates = recurringDatesXml;
                model.IsCopyEvent = task.IsCopyEvent;
                model.UnSubscribeFlag = false;
                model.SeasonId = null;
                model.SurveyId = 0;
                model.HasSurvey = false;
                model.TournamentUrl = null;
                model.ReturnPrimaryID = string.Empty;
                model.ReturnGUID = string.Empty;
                model.IsExceptionUpdateOnly = task.IsExceptionUpdateOnly;
                model.RecurrenceEndDate = task.RecurrenceEndDate;
                #endregion

                //try
                //{
                //    ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(model)));
                //}
                //catch (Exception e)
                //{
                //}

                _taskService.SaveProgramEvent(model, ref msgType, ref msgText, ref returnPrimaryId, ref returnGUID);
                if (msgType == "OK")
                {
                    return new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = msgText } }, IsError = false };
                }
                return new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = msgText } }, IsError = true };

            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                task.EventImage = "";
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(task)));
                return new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() } }, IsError = true };

            }
        }

        private void RescheduleEvent(EventSaveModel task, ref string msgType, ref string msgText)
        {
            var isEventDateChanged = false;
            var isEventTimeChanged = false;
            var isEventLocationChanged = false;
            var isEventTitleChanged = false;
            var eventPreviousTitle = "";
            var previousInvitees = new List<EventInviteesDetailModel>();
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var actualEvent = _taskService.GetEventDetailById(task.EventMetaId, user.UserId, 0, task.EventTimeZone, false);
            if (actualEvent != null)
            {
                if (actualEvent.StartDate.ToShortDateString() != task.StartDate.Value.ToShortDateString() || actualEvent.EndDate.ToShortDateString() != task.EndDate.Value.ToShortDateString())
                    isEventDateChanged = true;
                if (actualEvent.StartDate.ToShortTimeString() != task.StartDate.Value.ToShortTimeString() || actualEvent.EndDate.ToShortTimeString() != task.EndDate.Value.ToShortTimeString())
                    isEventTimeChanged = true;
            }
            //assign to model
            var eventRescheduledModel = new EventRescheduledModel
            {
                EventMetaId = task.EventMetaId,
                StartDate = task.StartDate,
                EndDate = task.EndDate,
                EventTimeZone = task.EventTimeZone
            };
            //update event
            _taskService.RescheduleEvent(eventRescheduledModel, user.UserId, ref msgType, ref msgText);
            if (msgType == "OK")
            {
                var changedInformation = string.Empty;
                if (task.SendNotify)
                {
                    // If Event Start, End date, Location, EventTitle changed, send internal and mail notification to all event attendees that event has been changed. Code= CAL0010
                    if (isEventDateChanged || isEventLocationChanged || isEventTitleChanged || isEventTimeChanged)
                    {
                        changedInformation += isEventTitleChanged ? ", title" : string.Empty;
                        changedInformation += isEventDateChanged ? ", date" : string.Empty;
                        changedInformation += isEventTimeChanged ? ", time" : string.Empty;
                        changedInformation += isEventLocationChanged ? ", location" : string.Empty;
                        changedInformation = changedInformation.Substring(2, changedInformation.Length - 2);
                        changedInformation = UtilityHelpers.ReplaceLastOccurrence(changedInformation, ",", " and");

                        var inviteesList = _taskService.GetEventInviteesDetails(task.EventMetaId, user.UserId).ToList();
                        var previousInviteesId = previousInvitees.Select(x => x.UserId).ToList();
                        var newInvitees = inviteesList.Where(x => !previousInviteesId.Contains(x.UserId)).ToList();
                        var teamMembers = new List<TeamMemberModel>();

                        if (actualEvent.IsTeamEvent)
                        {
                            teamMembers = _orgSeasonTeamService.GetTeamMember(actualEvent.SeasonTeamId ?? 0, user.UserId).ToList();
                        }
                        var eventModel = new EventDetailsViewModel
                        {
                            EventMetaId = task.EventMetaId,
                            EventTitle = actualEvent.EventTitle,
                            Description = actualEvent.Description,
                            StartDate = Convert.ToDateTime(task.StartDate),
                            EndDate = Convert.ToDateTime(task.EndDate),
                            EventStatusId = actualEvent.EventStatusId,
                            EventTypeId = actualEvent.EventTypeId,
                            IsTeamEvent = actualEvent.IsTeamEvent,
                            Location = actualEvent.Location,
                            OwnerOrganizationId = actualEvent.OwnerOrganizationId,
                            Remarks = task.Remarks
                        };
                        var orgName = string.Empty;
                        if (task.OwnerOrganizationId != null)
                        {
                            orgName = _orgInfoService.GetById(task.OwnerOrganizationId).OrganizationName;
                        }
                        var changedProperties = new EventChangedProperties
                        {
                            DateChanged = isEventDateChanged,
                            TimeChanged = isEventTimeChanged,
                            LocationChanged = isEventLocationChanged,
                            TitleChanged = isEventTitleChanged
                        };
                        _notificationViewModelService.SendEventChangedNotification(eventModel, user, orgName, inviteesList, teamMembers, changedInformation, eventPreviousTitle, task.CustomNotificationMessage, string.Empty, false, changedProperties);
                        var unsubscribedUsers = _emailUnsubscribedService.GetEmailUnsubscribedUsers(eventModel.OwnerOrganizationId);

                        var teamMembersForEmail = teamMembers.Where(x => !unsubscribedUsers.Contains(x.UserId)).ToList();
                        var newInviteesForEmail = newInvitees.Where(x => !unsubscribedUsers.Contains(x.UserId)).ToList();
                        var emailInvitationGetInput = new EventEmailInvitationGetInput
                        {
                            InviteeStatus = "P",
                            EventMetaId = task.EventMetaId,
                            ShowAll = true
                        };
                        var emailInvitees = _taskService.GetEventEmailInvitationWithNoEventUnsubscribed(emailInvitationGetInput).ToList();
                        _queuedEmailViewModelService.SendEmailForEventChanged(eventModel, user, orgName, newInviteesForEmail, teamMembersForEmail, emailInvitees, changedInformation, eventPreviousTitle, task.CustomNotificationMessage, "", false, "", changedProperties);
                    }
                }
            }
        }
        public CommonResponseModel EventMetaValidation(EventSaveModel task, out string recurringDates, out DateTime? recurrenceEndDate)
        {
            // DateTime? recurrenceEndDate;
            recurringDates = string.Empty;
            recurrenceEndDate = null;
            if (task == null)
                return new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Empty Model" } }, IsError = true };

            var errorMessage = new List<KeyValue>();

            if (task.OwnerOrganizationId > 0 && task.SeasonId <= 0)
                errorMessage.Add(new KeyValue { Value = "Season is not present." });

            if (string.IsNullOrEmpty(task.EventTitle))
                errorMessage.Add(new KeyValue { Key = "EventTitle", Value = "Please Enter Title." });
            if (task.IsTryOut)
            {
                if (string.IsNullOrEmpty(task.ProgramTypeCode))
                    errorMessage.Add(new KeyValue { Key = "ProgramTypeCode", Value = "Please Select Program Type." });
            }

            if (task.HasSurvey == true && task.SurveyId <= 0)
                errorMessage.Add(new KeyValue { Key = "SurveyId", Value = "Please Select Survey." });

            #region Date Validation
            var taskEndDateTime = Convert.ToDateTime(task.EndDate);
            var taskStartDateTime = Convert.ToDateTime(task.StartDate);
            if (task.AllDayFlag)
            {
                if (taskEndDateTime < taskStartDateTime)
                    errorMessage.Add(new KeyValue { Key = "EndDate", Value = "End date must be greater than or equal to Start Date" });
            }
            else
            {
                if (taskEndDateTime != Convert.ToDateTime("1/1/0001 12:00:00 AM") && taskStartDateTime != Convert.ToDateTime("1/1/0001 12:00:00 AM"))
                {
                    if (taskEndDateTime <= taskStartDateTime)
                        errorMessage.Add(new KeyValue { Key = "EndDate", Value = "End date must be greater than Start Date" });
                }
            }
            if (task.IsTeamEvent && (task.SeasonTeamId == null || task.SeasonTeamId == 0))
                errorMessage.Add(new KeyValue { Key = "", Value = "Please select a team for the team event" });

            if (errorMessage.Any())
                return new CommonResponseModel { Message = errorMessage, IsError = true };

            if (!string.IsNullOrEmpty(task.RecurrenceRule))
            {
                var lastOccurenceDate = _recurrenceParseProvider.GetEndDateOfLastOccurrence(task.StartDate.Value, task.EndDate.Value, task.RecurrenceRule);
                if (lastOccurenceDate == null)
                {
                    return new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = "The event series is not valid. Please enter greater End on date in Repeat section." } }, IsError = true };
                }
                recurrenceEndDate = lastOccurenceDate;
            }
            #endregion

            if (!string.IsNullOrEmpty(task.RecurrenceRule))
            {
                var startdate = Convert.ToDateTime(task.StartDate);
                var enddate = Convert.ToDateTime(task.EndDate);

                if (startdate.ToShortDateString() != enddate.ToShortDateString())
                {
                    return new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Event Start Date and End Date must be same for repeat events " } }, IsError = true };
                }
                //Event Start Date and End Date must be same for repeat events
            }
            var recurringDatesXml = string.Empty;
            //Recurrence parser
            if (!string.IsNullOrEmpty(task.RecurrenceRule) && task.IsCopyEvent)
            {
                if (task.RecurrenceRule.IndexOf("UNTIL", StringComparison.Ordinal) > -1 || task.RecurrenceRule.IndexOf("COUNT", StringComparison.Ordinal) > -1)
                {
                    var dtStart = Convert.ToDateTime(task.StartDate);
                    var dtEnd = Convert.ToDateTime(task.EndDate);
                    var rrule = string.Format("DTSTART:{0:yyyyMMddTHHmmssZ}\r\nDTEND:{1:yyyyMMddTHHmmssZ}\r\nRRULE:{2}", dtStart, dtEnd, task.RecurrenceRule);
                    List<RecurringEventDates> recDates = null;
                    try
                    {
                        var b = RecurrenceRule.TryParseWithEventDates(rrule, out recDates);
                    }
                    catch (Exception exception)
                    {
                        return new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Invalid recurrence rule" } }, IsError = true };
                    }
                    var recurringEventDates = recDates;

                    if (recurringEventDates != null && recurringEventDates.Any())
                    {
                        recurringDatesXml = UtilityHelpers.Serialize(recurringEventDates);
                        // recurrin
                    }

                    else
                        return new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Invalid end-on date for recurring events. Please check Event start date and end-on date." } }, IsError = true };

                }
                else
                    return new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = "End On Date or End After Occurence(s) value is not selected." } }, IsError = true };

            }
            recurringDates = recurringDatesXml;
            return new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } }, IsError = false };

        }

        public CommonResponseModel UnScheduleReservationFromEvent(Int64 eventId)
        {
            var result = new CommonResponseModel();
            var _user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            string msgType = string.Empty, msgText = string.Empty;
            _taskService.UnScheduleReservationFromEvent(eventId, _user.UserId, ref msgType, ref msgText);

            if (msgType != "OK")
            {
                result.IsError = true;
            }
            result.Message.Add(new KeyValue() { Key = "", Value = msgText });
            return result;
        }


        public CommonResponseModel GetEventRecurringDates(DateTime startDate, DateTime? endDate, string rule)
        {
            CommonResponseModel responseModel = new CommonResponseModel();
            List<RecurringEventDates> recDates = null;

            //DateTime? recurrenceEndDate;
            //if (!string.IsNullOrEmpty(rule))
            //{
            //    var lastOccurenceDate = _recurrenceParseProvider.GetEndDateOfLastOccurrence(startDate, endDate.Value, rule);
            //    if (lastOccurenceDate == null)
            //    {
            //        responseModel.IsError = true;
            //        responseModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "The event series is not valid. Please enter greater End on date in Repeat section." } };
            //        return responseModel;
            //    }
            //    recurrenceEndDate = lastOccurenceDate;
            //}

            if (string.IsNullOrEmpty(rule))
            {
                responseModel.IsError = true;
                responseModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Recurrence rule is invalid." } };
                return responseModel;
            }
            else
            {
                if (startDate.ToShortDateString() != endDate?.ToShortDateString())
                {
                    responseModel.IsError = true;
                    responseModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Event Start Date and End Date must be same for repeat events." } };
                    return responseModel;
                }

                if (rule.IndexOf("UNTIL", StringComparison.Ordinal) > -1 || rule.IndexOf("COUNT", StringComparison.Ordinal) > -1)
                {
                    var rrule = string.Format("DTSTART:{0:yyyyMMddTHHmmssZ}\r\nDTEND:{1:yyyyMMddTHHmmssZ}\r\nRRULE:{2}", startDate, endDate, rule);
                    try
                    {
                        var b = RecurrenceRule.TryParseWithEventDates(rrule, out recDates);
                    }
                    catch (Exception ex)
                    {
                        responseModel.IsError = true;
                        responseModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Invalid recurrence rule." } };
                        return responseModel;
                    }
                }
                else
                {
                    responseModel.IsError = true;
                    responseModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Recurrence required end on date or end after occurrence(s)." } };
                    return responseModel;
                }

                responseModel.IsError = false;
                responseModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } };
                responseModel.Data = recDates;
                return responseModel;
            }
        }

        public CommonResponseModel SendEventReminder(EventMetaReminderModel model, long eventMetaId, string sendTo)
        {
            var responseModel = new CommonResponseModel();
            try
            {
                //signup player/coach only.
                if (sendTo == "S" && model.IsTeamEvent != true)
                {
                    var eventReminderUserIds = _eventMetaReminderViewModelService.GetEventInviteesForEventReminderNotification(model);
                    if (eventReminderUserIds != null && eventReminderUserIds.Any())
                    {
                        var coachIds = eventReminderUserIds.Where(x => x.UserType == "CO").Where(x => x.BlockPushNotification != true).Select(x => x.UserId).ToList();
                        var playerIds = eventReminderUserIds.Where(x => x.UserType == "PL").Where(x => x.BlockPushNotification != true).Select(x => x.UserId).ToList();
                        if (coachIds.Any())
                            _notificationViewModelService.SendEventReminderNotification(model, coachIds, "CO");
                        _notificationViewModelService.SendEventReminderNotification(model, playerIds);
                    }
                }
                else if (sendTo == "A" || (sendTo == "S" && model.IsTeamEvent == true))
                {
                    var inviteesList = _taskService.GetEventInviteesDetails(eventMetaId, CommonHelper.ReqUserId()).ToList();
                    if (inviteesList != null && inviteesList.Any())
                    {
                        var coachIds = inviteesList.Where(x => x.InviteeType == "C").Select(x => x.UserId).ToList();
                        coachIds.Add(CommonHelper.ReqUserId());
                        var playerIds = inviteesList.Where(x => x.InviteeType == "P").Select(x => x.UserId).ToList();

                        if (coachIds.Any())
                            _notificationViewModelService.SendEventReminderNotification(model, coachIds, "CO");
                        _notificationViewModelService.SendEventReminderNotification(model, playerIds);
                    }
                }
            }
            catch (Exception ex)
            {
                responseModel.IsError = true;
                responseModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = ex.Message } };
                return responseModel;
            }
            return responseModel;
        }

        public CommonResponseModel GetOverallAverageEvalScore(int tryoutid)
        {
            var result = new CommonResponseModel();
            var userId = CommonHelper.ReqUserId();
            string OverallAverageEvalScore = string.Empty;
            string msgType = string.Empty, msgText = string.Empty;
            _taskService.GetOverallAverageEvalScore(tryoutid, userId, ref OverallAverageEvalScore, ref msgType, ref msgText);

            if (msgType != "OK")
            {
                result.IsError = true;
            }
            result.Data = OverallAverageEvalScore;
            result.Message.Add(new KeyValue() { Key = msgType, Value = msgText });
            return result;
        }

    }
}