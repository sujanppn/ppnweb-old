using System;
using System.Collections.Generic;
using System.Dynamic;
using System.Linq;
using System.Net.Http;
using System.Threading;
using System.Threading.Tasks;
using System.Web.Http;
using System.Web.Http.ModelBinding;
using Elmah;
using Microsoft.AspNet.Identity;
using Newtonsoft.Json;
using PPN.API.Helper;
using PPN.API.Models;
using PPN.API.ViewModelService;
using PPN.Entities.Models.Scheduler;
using PPN.Entities.Models.User;
using PPN.Entities.StoredProcedures.Models.Scheduler;
using PPN.Service;
using PPN.Service.Notification;
using PPN.Service.Scheduler;
using PPN.Service.User;
using Repository.Pattern.UnitOfWork;
using System.Net;
using PPN.API.ViewModel;
using PPN.Entities.StoredProcedures.Models.Org;
using PPN.Service.Organization;
using PPN.API.Providers;
using System.Web;
using System.IO;
using PPN.Entities.StoredProcedures.Models;
using PPN.API.ViewModel.Coach;
using PPN.API.ViewModel.EventSchedule;
using PPN.Service.ProgramBuilder;
using WebApi.OutputCache.V2;
using PPN.Service.Payment;
using PPN.Entities.StoredProcedures.Models.Payment;

namespace PPN.API.Controllers
{
    /// <summary>
    /// 
    /// </summary>
    [RoutePrefix("api/Scheduler")]
    public class SchedulerController : BaseApiController
    {
        #region Private Fields
        private readonly IUnitOfWorkAsync _unitOfWorkAsync;
        private readonly IUserProfileService _userProfileService;
        private readonly ITaskService _taskService;
        private readonly IUserInfoService _userInfoService;
        private readonly IOrganizationInfoService _orgInfoService;
        private readonly IQueuedEmailService _queuedEmailService;
        private readonly IMessageTemplateService _messageTemplateService;
        private readonly CustomUserManager _userManager;
        private readonly IAddressService _addressService;
        private readonly INotificationViewModelService _notificationViewModelService;
        private readonly IEvaluationViewModelService _evaluationViewModelService;
        private readonly IEmailUnsubscribedService _emailUnsubscribedService;
        private readonly IEventTypeService _eventTypeService;
        private readonly IOrgSeasonTeamService _orgSeasonTeamService;
        private readonly IGuardianViewModelService _guardianViewModelService;
        private readonly IRecurrenceParseProvider _recurrenceParseProvider;
        private readonly IBillPaymentViewModelService _billPaymentViewModelService;
        private readonly IQueuedEmailViewModelService _queuedEmailViewModelService;
        private readonly ISchedulerViewModelService _schedulerViewModelService;
        public readonly ICoachViewModelService _coachViewModelService;
        private readonly IProgramBuilderService _programBuilderService;
        private readonly IEventMetaReminderViewModelService _eventMetaReminderViewModelService;
        private readonly IOrganizationService _organizationService;
        private readonly IBillPaymentService _billPaymentService;
        private UserInfo _user;


        #endregion

        #region Constructor


        public SchedulerController(IUnitOfWorkAsync unitOfWorkAsync, IUserProfileService userProfileService, ITaskService taskService, IUserInfoService userInfoService, IQueuedEmailService queuedEmailService,
            IOrganizationInfoService orgInfoService, IMessageTemplateService messageTemplateService, IAddressService addressService, INotificationViewModelService notificationViewModelService,
            IEvaluationViewModelService evaluationViewModelService, IEmailUnsubscribedService emailUnsubscribedService, IEventTypeService eventTypeService, IOrgSeasonTeamService orgSeasonTeamService,
            IGuardianViewModelService guardianViewModelService, IRecurrenceParseProvider recurrenceParseProvider, IBillPaymentViewModelService billPaymentViewModelService, IQueuedEmailViewModelService queuedEmailViewModelService,
            ISchedulerViewModelService schedulerViewModelService, IProgramBuilderService programBuilderService, IOrganizationService organizationService,
            ICoachViewModelService coachViewModelService, IEventMetaReminderViewModelService eventMetaReminderViewModelService, IBillPaymentService billPaymentService)
        {
            _unitOfWorkAsync = unitOfWorkAsync;
            _userProfileService = userProfileService;
            _taskService = taskService;
            _userInfoService = userInfoService;
            _orgInfoService = orgInfoService;
            _messageTemplateService = messageTemplateService;
            _userManager = Startup.UserManagerFactory();
            _billPaymentService = billPaymentService;
            _queuedEmailService = queuedEmailService;
            _addressService = addressService;
            _notificationViewModelService = notificationViewModelService;
            _evaluationViewModelService = evaluationViewModelService;
            _emailUnsubscribedService = emailUnsubscribedService;
            _eventTypeService = eventTypeService;
            _orgSeasonTeamService = orgSeasonTeamService;
            _guardianViewModelService = guardianViewModelService;
            _recurrenceParseProvider = recurrenceParseProvider;
            _billPaymentViewModelService = billPaymentViewModelService;
            _queuedEmailViewModelService = queuedEmailViewModelService;
            _schedulerViewModelService = schedulerViewModelService;
            _coachViewModelService = coachViewModelService;
            _programBuilderService = programBuilderService;
            _eventMetaReminderViewModelService = eventMetaReminderViewModelService;
            _organizationService = organizationService;
        }
        #endregion

        #region Lookup
        [HttpGet]
        [Authorize]
        [Route("GetProgramTypeLookUp")]
        public async Task<IHttpActionResult> GetProgramTypeLookUp()
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = _taskService.GetProgramTypeLookUp(user.UserId);
            return Ok(data);
        }

        /// <summary>
        /// PBTemplate Dropdown list.Implemented by PB.ProgramTemplate.Get
        /// Need to check. Will be replaced by ProgramBuilder/GetLookup later
        /// </summary>
        /// <param name="model">PBTemplateLookupParamModel</param>
        /// <returns>ProgramTemplateModel</returns>
        [HttpGet]
        [Authorize]
        [Route("ProgramTemplateLookUp")]
        public async Task<IHttpActionResult> ProgramTemplateLookUp([FromUri] PBTemplateLookupParamModel model)
        {
            try
            {
                var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                var input = new ProgramTemplateGetInput { OrganizationId = model.OrganizationId, RequestingUserId = user.UserId, AgeGroupId = model.AgeGroupId, ProgramTypeId = model.ProgramTypeId ?? 0 };
                input.ShowAll = 1;
                var data = _taskService.GetProgramTemplateLookUp(input);
                return Ok(data);
            }
            catch (Exception ex)
            {
                var modelStateDictionary = new ModelStateDictionary();
                modelStateDictionary.AddModelError("InnerException", CommonHelper.ExceptionMessage());
                ErrorSignal.FromCurrentContext().Raise(ex);
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(model)));
                return BadRequest(modelStateDictionary);
            }
        }

        #endregion

        #region GetEvents
        [HttpGet]
        [Authorize]
        [Route("GetEventList")]
        public List<EventListGetModel> GetEventList([FromUri] EventListParamModel param)
        {
            var model = new EventListFilterParametersModel();
            if (param == null)
            {
                return new List<EventListGetModel>();
            }
            DateTime? filteringStartDate = null;
            DateTime? filteringEndDate = null;
            if (!string.IsNullOrEmpty(param.FilterByStartDate) && !string.IsNullOrEmpty(param.FilterByEndDate))
            {
                try
                {
                    var splitStartDate = param.FilterByStartDate.Split(' ');
                    var splitEndDate = param.FilterByEndDate.Split(' ');
                    filteringStartDate = Convert.ToDateTime(splitStartDate[1] + " " + splitStartDate[2] + " " + splitStartDate[3]);
                    filteringEndDate = Convert.ToDateTime(splitEndDate[1] + " " + splitEndDate[2] + " " + splitEndDate[3]);
                    if (filteringStartDate == filteringEndDate)
                    {
                        filteringEndDate = ((DateTime)filteringStartDate).AddDays(1);
                    }
                }
                catch (Exception ex)
                {
                    filteringStartDate = Convert.ToDateTime(param.FilterByStartDate);
                    filteringEndDate = Convert.ToDateTime(param.FilterByEndDate);
                    if (filteringStartDate == filteringEndDate)
                    {
                        filteringEndDate = ((DateTime)filteringStartDate).AddDays(1);
                    }
                }
            }
            var userName = Thread.CurrentPrincipal.Identity.Name;
            var userId = _userInfoService.GetUserByName(userName).UserId;
            if (param.UserId.HasValue && param.UserId > 0)
            {
                // to-do parent child validation 
                model.UserId = Convert.ToInt32(param.UserId);
            }
            else
            {
                model.UserId = userId;
            }

            model.EventTypeId = param.FilterByEventType ?? 0;
            model.IsMyAgenda = param.IsMyAgenda ?? false;

            // From mobile app, RecurringToIndividual parameter is sent. So, we make IsMyAgenda as false when request is done from mobile app.
            // This is done because if it is true, for normal coaches, invited events doesn't appear in calendar.
            // This is a temporary fix only. For permanent fix, IsMyAgenda flag should be sent as false from mobile app.
            if (param.RecurringToIndividual == true)
                model.IsMyAgenda = false;

            model.EventStatusId = param.FilterByEventStatus;
            model.IsFeeRequired = param.FilterByPaidOrFree;
            model.IsSignUpRequired = param.FilterBySignUpRequired;
            model.IsPrivate = param.FilterByPersonalEvent;
            model.TimeZoneIdentifier = param.UserTimezone;
            model.SelectedTeam = param.SelectedTeam;
            model.SeasonTeamIds = param.SeasonTeamIds;
            model.OwnerOrganizationId = param.OrgId;
            model.StartDate = filteringStartDate;
            model.EndDate = filteringEndDate;
            model.SportsId = param.SportsId;
            model.ShowAll = true;
            if (param.SignedupEventOnly != null && param.SignedupEventOnly == true)
                model.SignedupEventOnly = param.SignedupEventOnly;
            model.SeasonIds = param.SeasonIds;
            model.EventTitle = (param.FilterByTitle ?? string.Empty).Trim();
            model.EventTypeName = (param.FilterByEventTypeName ?? string.Empty).Trim();
            model.IsEvaluation = param.FilterByEvaluation;
            model.ProgramType = param.ProgramType;
            // ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(model)));
            var tasks = _taskService.GetEventList(model);
            if (param.RecurringToIndividual)
            {
                var removeTasks = new List<EventListGetModel>();
                var addTasks = new List<EventListGetModel>();
                foreach (var item in tasks.Where(x => x.RecurrenceRule != null && x.RecurrenceRule.Length > 0))
                {
                    var tempItem = item;
                    removeTasks.Add(item);
                    tempItem.RecurrenceDates = new List<DateTime>();
                    var recurringRules =
                        _recurrenceParseProvider.GetOccurrenceDates(item.StartDate, item.EndDate, item.RecurrenceRule);
                    if (recurringRules.Any())
                    {
                        foreach (var date in recurringRules)
                        {
                            var dstring = date.StartDate.ToString("yyyyMMdd");
                            if (!item.RecurrenceException.Contains(dstring))
                            {
                                tempItem.RecurrenceDates.Add(date.StartDate);
                            }
                        }
                    }
                    addTasks.Add(tempItem);

                }
                foreach (var rt in removeTasks)
                {
                    tasks.Remove(rt);
                }
                var task2 = tasks.ToList();
                task2.AddRange(addTasks);
                return task2;


            }
            //if (param != null && param.RecurringToIndividual == true)
            //{

            //    var removeTasks = new List<EventListGetModel>();
            //    var addTasks = new List<EventListGetModel>();

            //    foreach (var item in tasks.Where(x => x.RecurrenceRule != null && x.RecurrenceRule.Length > 0))
            //    {
            //        var tempItem = item;
            //        removeTasks.Add(item);
            //        var recurringRules =
            //            _recurrenceParseProvider.GetOccurrenceDates(item.StartDate, item.EndDate, item.RecurrenceRule);
            //        if (recurringRules.Any())
            //        {
            //            var timeDifference = item.StartDateWithTimeZone.Subtract(item.StartDate);
            //            foreach (var date in recurringRules)
            //            {
            //                var dstring = date.StartDate.ToString("yyyyMMdd");
            //                if (!item.RecurrenceException.Contains(dstring))
            //                {
            //                    var subItem = tempItem;
            //                    subItem.RecurrenceRule = "";
            //                    subItem.StartDate =
            //                        _recurrenceParseProvider.MergeDateAndTime(date.StartDate, tempItem.StartDate);
            //                    subItem.EndDate =
            //                        _recurrenceParseProvider.MergeDateAndTime(date.EndDate, tempItem.EndDate);
            //                    subItem.StartDateWithTimeZone = _recurrenceParseProvider
            //                        .MergeDateAndTime(date.StartDate, tempItem.StartDate).Add(timeDifference);
            //                    subItem.EndDateWithTimeZone = _recurrenceParseProvider
            //                        .MergeDateAndTime(date.EndDate, tempItem.EndDate).Add(timeDifference);
            //                    addTasks.Add(subItem);
            //                }
            //            }
            //        }

            //    }
            //    foreach (var rt in removeTasks)
            //    {
            //        tasks.Remove(rt);
            //    }
            //    var task2 = tasks.ToList();
            //    task2.AddRange(addTasks);
            //    return task2;
            //}

            return tasks.ToList();
        }

        [HttpGet]
        [Authorize]
        [Route("GetEventCountList")]
        public IList<EventCountListGetModel> GetEventCountList([FromUri] EventListParamModel param)
        {

            var model = new EventListCountsFilterParametersModel();
            if (param == null)
            {
                return new List<EventCountListGetModel>();
            }
            DateTime? filteringStartDate = null;
            DateTime? filteringEndDate = null;

            if (!string.IsNullOrEmpty(param.FilterByStartDate) && !string.IsNullOrEmpty(param.FilterByEndDate))
            {
                try
                {
                    var splitStartDate = param.FilterByStartDate.Split(' ');
                    var splitEndDate = param.FilterByEndDate.Split(' ');
                    filteringStartDate = Convert.ToDateTime(splitStartDate[1] + " " + splitStartDate[2] + " " + splitStartDate[3]);
                    filteringEndDate = Convert.ToDateTime(splitEndDate[1] + " " + splitEndDate[2] + " " + splitEndDate[3]);
                    if (filteringStartDate == filteringEndDate)
                    {
                        filteringEndDate = ((DateTime)filteringStartDate).AddDays(1);
                    }
                }
                catch (Exception ex)
                {
                    filteringStartDate = Convert.ToDateTime(param.FilterByStartDate);
                    filteringEndDate = Convert.ToDateTime(param.FilterByEndDate);
                    if (filteringStartDate == filteringEndDate)
                    {
                        filteringEndDate = ((DateTime)filteringStartDate).AddDays(1);
                    }
                }

            }
            var userName = Thread.CurrentPrincipal.Identity.Name;
            var userId = _userInfoService.GetUserByName(userName).UserId;
            if (param.UserId.HasValue && param.UserId > 0)
            {
                // to-do parent child validation 
                model.UserId = Convert.ToInt32(param.UserId);
            }
            else
            {
                model.UserId = userId;
            }

            model.EventTypeId = param.FilterByEventType ?? 0;
            model.IsFeeRequired = param.FilterByPaidOrFree;
            model.IsSignUpRequired = param.FilterBySignUpRequired;
            model.TimeZoneIdentifier = param.UserTimezone;

            model.OwnerOrganizationId = param.OrgId;
            model.StartDate = filteringStartDate;
            model.EndDate = filteringEndDate;
            model.SportsId = param.SportsId;
            model.SeasonIds = param.SeasonIds;

            var tasks = _taskService.GetEventCountsList(model);
            return tasks;
        }

        private async Task<IHttpActionResult> GetEventDetail([FromUri] EventDetailParamModel model)
        {
            try
            {
                var rooturl = UtilityHelpers.GetAppSettings("ApiURL");
                var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name ?? string.Empty);
                var userId = (user == null) ? 0 : user.UserId;

                if (model.UserId.HasValue && model.UserId > 0)
                {
                    userId = Convert.ToInt32(model.UserId);
                }

                var inputdata = new EventDetailGetModel
                {
                    EventMetaId = model.EventMetaId,
                    TimeZoneIdentifier = model.UserTimezone,
                    UserID = userId,
                    OwnerOrganizationId = model.OwnerOrganizationId,
                    EventGuid = model.EventGuid,
                    OverrideByEventTimeZone = model.OverrideByEventTimeZone,
                    RootURL = rooturl
                };
                var data = _taskService.GetEventDetail(ref inputdata);
                if (inputdata.MsgType != "OK")
                {
                    ModelState.AddModelError("", inputdata.MsgText);
                    return BadRequest(ModelState);
                }
                if (data == null)
                {
                    ModelState.AddModelError("", "Invalid data or you do not have sufficient permission for this action.");
                    return BadRequest(ModelState);
                }
                if (!string.IsNullOrEmpty(data.EventDocument))
                {
                    try
                    {
                        var eventDocumentWithoutPath = data.EventDocument.Replace(rooturl, "");
                        data.MimeType = MimeMapping.GetMimeMapping(eventDocumentWithoutPath);
                    }
                    catch (Exception ex)
                    {
                        data.MimeType = "application/octet-stream";
                    }
                }
                if (!string.IsNullOrEmpty(data.EventCoachJson))
                {
                    data.EventCoachList = JsonConvert.DeserializeObject(data.EventCoachJson);
                    data.EventCoachJson = string.Empty;
                }
                data.Remarks = "";
                return Ok(data);

            }
            catch (Exception ex)
            {

                var modelStateDictionary = new ModelStateDictionary();
                modelStateDictionary.AddModelError("InnerException", CommonHelper.ExceptionMessage());
                ErrorSignal.FromCurrentContext().Raise(ex);
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(model)));
                return BadRequest(modelStateDictionary);
            }

        }
        /// <summary>
        /// Gets event detail according to requested timezone
        /// </summary>
        /// <param name="model">Event id and timezone params</param>
        /// <returns>Event detail model</returns>
        /// 

        [HttpGet]
        [Route("GetEventDetailById")]
        public async Task<IHttpActionResult> GetEventDetailById([FromUri] EventDetailParamModel model)
        {
            return await GetEventDetail(model);
        }

        [HttpGet]
        [Authorize]
        [Route("GetEventDetailByIdMobileView")]
        public async Task<IHttpActionResult> GetEventDetailByIdMobileView([FromUri] EventDetailParamModel model)
        {
            return await GetEventDetail(model);
        }

        [HttpGet]
        [Route("GetEventFee/{eventMetaId}")]
        public async Task<HttpResponseMessage> GetEventFee(Int64 eventMetaId, [FromUri]string couponCode, [FromUri]int UserId = 0)
        {
            try
            {
                if (string.IsNullOrEmpty(couponCode))
                {
                    couponCode = "";
                }
                var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name ?? string.Empty);
                var userId = user == null ? 0 : user.UserId;

                if (UserId > 0)
                {
                    userId = UserId;
                }

                string msgType = "";
                string msgText = "";

                var data = _taskService.GetEventFee(userId, eventMetaId, couponCode, ref msgType, ref msgText);
                if (msgType == "OK")
                {
                    var result = new GeneralResponseModel { Error = false, Message = msgText, Data = data };
                    return Request.CreateResponse(HttpStatusCode.OK, result);
                }

                var errorResult = new GeneralResponseModel
                {
                    Error = true,
                    Message = msgText
                };
                return Request.CreateResponse(HttpStatusCode.BadRequest, errorResult);

            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                var errorResult = new GeneralResponseModel
                {
                    Error = true,
                    Message = CommonHelper.ExceptionMessage()
                };
                return Request.CreateResponse(HttpStatusCode.BadRequest, errorResult);
            }
        }

        [HttpGet]
        [Route("GetMultipleEventFee")]
        public async Task<HttpResponseMessage> GetMultipleEventFee([FromUri]string eventMetaIds, [FromUri]string couponCode, [FromUri]int UserId = 0)
        {
            try
            {
                if (string.IsNullOrEmpty(couponCode))
                {
                    couponCode = "";
                }
                var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name ?? string.Empty);
                var userId = user == null ? 0 : user.UserId;

                if (UserId > 0)
                {
                    userId = UserId;
                }
                string msgType = "";
                string msgText = "";

                var data = _taskService.GetMultipleEventFee(userId, eventMetaIds, couponCode, ref msgType, ref msgText);
                if (msgType == "OK")
                {
                    var result = new GeneralResponseModel { Error = false, Message = msgText, Data = data };
                    return Request.CreateResponse(HttpStatusCode.OK, result);
                }

                var errorResult = new GeneralResponseModel
                {
                    Error = true,
                    Message = msgText
                };
                return Request.CreateResponse(HttpStatusCode.BadRequest, errorResult);

            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                var errorResult = new GeneralResponseModel
                {
                    Error = true,
                    Message = CommonHelper.ExceptionMessage()
                };
                return Request.CreateResponse(HttpStatusCode.BadRequest, errorResult);
            }
        }

        #endregion

        #region Event Attendance
        [HttpGet]
        [Authorize]
        [Route("GetEventAttendanceList/{eventMetaId}")]
        //uncomment while working on SP
        public async Task<IHttpActionResult> GetEventAttendanceList(int eventMetaId, bool includeAllInvitees = false)
        {
            _user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var invitees = _taskService.GetEventInviteesForAttendance(eventMetaId, _user.UserId, includeAllInvitees, UtilityHelpers.GetAppSettings("ApiURL"));
            return Ok(invitees);
        }

        [HttpGet]
        [Authorize]
        [Route("GetEventAttendanceListNew/{eventMetaId}/{includeAllInvitees}")]
        public async Task<IHttpActionResult> GetEventAttendanceListNew(int eventMetaId, bool includeAllInvitees = false, string acceptType = "")
        {
            _user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var invitees = _taskService.GetEventInviteesForAttendanceNew(eventMetaId, _user.UserId, includeAllInvitees, UtilityHelpers.GetAppSettings("ApiURL"), acceptType);
            return Ok(invitees);
        }

        [HttpPost]
        [Authorize(Roles = "Coach")]
        [Route("SaveEventAttendance")]
        public async Task<HttpResponseMessage> SaveEventAttendance(EventAttendanceSaveModel model)
        {
            var response = new CommonResponseModel() { IsError = false };
            if (!ModelState.IsValid)
            {
                response.IsError = true;
                response.Message = CommonHelper.GetModelStateError(ModelState);
                return Request.CreateResponse(HttpStatusCode.BadRequest, response);
            }
            try
            {
                var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                var attendanceXml = UtilityHelpers.Serialize<List<EventAttendance>>(model.EventAttendance);
                var msgType = string.Empty;
                var msgText = string.Empty;
                _taskService.SaveEventAttendance(model.EventMetaId, user.UserId, attendanceXml, ref msgType, ref msgText);
                response.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = msgText } };
                if (msgType == "OK")
                {
                    return Request.CreateResponse(HttpStatusCode.OK, response);
                }
                response.IsError = true;
                return Request.CreateResponse(HttpStatusCode.BadRequest, response);
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(model)));
                ModelState.AddModelError("", CommonHelper.ExceptionMessage());
                response.IsError = true;
                response.Message = CommonHelper.GetModelStateError(ModelState);
                return Request.CreateResponse(HttpStatusCode.BadRequest, response);
            }
        }
        #endregion

        #region Get TeamsAndPlayers

        /// <summary>
        /// Gets list of Player, Coach and Team for Event invitees ddl
        /// </summary>
        /// <param name="param">Filter params</param>
        /// <returns>Team and Player pagination model</returns>
        [HttpGet]
        [Authorize]
        [Route("GetTeamsAndPlayersV2")]
        public async Task<HttpResponseMessage> GetTeamsAndPlayersV2([FromUri] TeamsAndPlayersFilterParamModel param)
        {
            _user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var model = new TeamAndPlayerPaginationInputModel
            {
                AgeGroupIdArray = param.AgeGroupIdArray,
                BirthDateFrom = param.BirthDateFrom,
                BirthDateTo = param.BirthDateTo,
                GraduationYearArray = param.GraduationYearArray,
                IncludeAllOrgPlayers = !param.FromCurrentSeasonOnly,
                OrganizationId = param.OrganizationId ?? 0,
                PageNumber = param.Page ?? 1,
                PageSize = param.PageSize ?? 10,
                SearchText = param.SearchText,
                SeasonId = param.SeasonId ?? 0,
                ShowAll = false,
                Type = param.Type,
                UserId = user.UserId,
                MonthBefore = param.MonthBefore,
                TryoutNonMembers = param.TryoutNonMembers,
                Field = param.Field,
                Dir = param.Dir,
                PositionArray = param.PositionArray,
                RootURL = UtilityHelpers.GetAppSettings("ApiURL")
            };
            var data = _taskService.GetTeamAndPlayerPagination(model);
            var returnModel = new CommonResponseModel { IsError = false };
            returnModel.Data = data;
            return Request.CreateResponse(HttpStatusCode.OK, returnModel);
        }


        [HttpGet]
        [Authorize]
        [Route("PlayersForEventGet")]
        public async Task<HttpResponseMessage> PlayersForEventGet([FromUri] PlayersForEventGetModel param)
        {
            _user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var model = new PlayersForEventGetInputModel
            {
                OrganizationId = param.OrganizationId ?? 0,
                PageNumber = param.Page ?? 1,
                PageSize = param.PageSize ?? 10,
                ShowAll = false,
                Field = param.Field,
                Dir = param.Dir,
                RootURL = UtilityHelpers.GetAppSettings("ApiURL"),
                SearchText = param.SearchText,
                EventMetaId = param.EventMetaId
            };
            try
            {
                var data = _taskService.PlayersForEventPagination(model);
                var returnModel = new CommonResponseModel { IsError = false };
                returnModel.Data = data;
                return Request.CreateResponse(HttpStatusCode.OK, returnModel);
            }
            catch (Exception ex)
            {

                var result = new GeneralResponseModel
                {
                    Error = true,
                    Message = CommonHelper.ExceptionMessage()
                };
                ErrorSignal.FromCurrentContext().Raise(ex);
                return Request.CreateResponse(HttpStatusCode.BadRequest, result);
            }

        }

        #endregion

        #region Get Coaches
        [HttpGet]
        [Authorize]
        [Route("GetCoaches")]
        public async Task<HttpResponseMessage> GetCoaches(int orgId = 0, int seasonId = 0)
        {
            try
            {
                int id = 0;
                var userId = _userInfoService.GetUserByName(Thread.CurrentPrincipal.Identity.Name).UserId;
                if (orgId != 0)
                {
                    id = orgId;
                }
                else
                {
                    var input = new OrgInfoGetInput();
                    input.UserId = userId;
                    if (id > 0)
                        input.OrganizationId = id;
                    var orgInfo = _orgInfoService.GetOrgInfo(input).LastOrDefault();
                    if (orgInfo != null)
                    {
                        id = orgInfo.OrganizationId;
                    }
                }

                var data = _taskService.GetCoach(id: id, seasonId: seasonId);

                var resultModel = new CommonResponseModel();
                resultModel.Data = data;
                resultModel.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Success" } };
                return Request.CreateResponse(HttpStatusCode.OK, resultModel);
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                var errorModel = new CommonResponseModel();
                errorModel.IsError = true;
                errorModel.Message = new List<KeyValue> { new KeyValue() { Key = "InnerException", Value = CommonHelper.ExceptionMessage() } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, errorModel);
            }

        }
        #endregion

        #region Get Event Status
        [HttpGet]
        [Authorize]
        [Route("GetEventStatus")]
        public async Task<HttpResponseMessage> GetEventStatus()
        {
            try
            {
                var eventStatuses = _taskService.GetEventStatuses();

                var resultModel = new CommonResponseModel();
                resultModel.Data = eventStatuses;
                resultModel.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Success" } };
                return Request.CreateResponse(HttpStatusCode.OK, resultModel);
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                var errorModel = new CommonResponseModel();
                errorModel.IsError = true;
                errorModel.Message = new List<KeyValue> { new KeyValue() { Key = "InnerException", Value = CommonHelper.ExceptionMessage() } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, errorModel);
            }

        }
        #endregion

        #region Email Notification
        // Moved to _queuedEmailViewModelService
        #endregion

        #region EventSignup

        [HttpPost]
        [Authorize]
        [Route("EventSignupUpdate")]
        public async Task<HttpResponseMessage> EventSignupUpdate(SignupInputModel request)
        {
            if (ModelState.IsValid)
            {
                var result = _schedulerViewModelService.EventSignupUpdate(request);
                return Request.CreateResponse(result.IsError ? HttpStatusCode.BadRequest : HttpStatusCode.OK, result);
            }
            var errorMessages = CommonHelper.GetModelStateError(ModelState);
            var data = new CommonResponseModel { IsError = true, Message = errorMessages };
            return Request.CreateResponse(HttpStatusCode.BadRequest, data);
        }

        [HttpPost]
        [Authorize]
        [Route("MultipleEventSignupUpdate")]
        public async Task<HttpResponseMessage> MultipleEventSignupUpdate(MultipleSignupInputModel request)
        {
            if (ModelState.IsValid)
            {
                var result = _schedulerViewModelService.MultipleEventSignupUpdate(request);
                return Request.CreateResponse(result.IsError ? HttpStatusCode.BadRequest : HttpStatusCode.OK, result);
            }
            var errorMessages = CommonHelper.GetModelStateError(ModelState);
            var data = new CommonResponseModel { IsError = true, Message = errorMessages };
            return Request.CreateResponse(HttpStatusCode.BadRequest, data);
        }

        [Authorize]
        [Route("EventCancelSignup")]
        public async Task<HttpResponseMessage> EventCancelSignup(SignupCancelRequest request)
        {
            var user = _userInfoService.GetUserByName(Thread.CurrentPrincipal.Identity.Name);
            string msgType = "", msgText = "";
            var timeZoneForNotification = "";
            //To cancel user's signup by event owner
            var tempUserId = request.UserId;
            try
            {
                if (tempUserId == 0)
                {
                    request.UserId = user.UserId;
                }
                bool isSignUpCase = false;
                _taskService.EventUnsign(request, ref isSignUpCase, ref msgType, ref msgText);
                var result = new GeneralResponseModel();
                if (msgType == "OK")
                {
                    if (isSignUpCase)
                    {
                        // Send notification to event owner that player has cancelled sign up for the event
                        //var eventInfo = _taskService.GetEventListByFiltering(new TaskParam() { EventMetaId = request.EventMetaId, PageSize = 1, TimeZoneIdentifier = timeZoneForNotification }).FirstOrDefault();
                        if (tempUserId == 0)
                        {
                            var eventInfo = _taskService.GetEventDetailById(request.EventMetaId, request.UserId, 0, timeZoneForNotification, false);
                            _notificationViewModelService.SendSignUpCancelledNotif(eventInfo, user, timeZoneForNotification);
                        }
                    }
                    result.Error = false;
                    result.Message = msgText;
                    return Request.CreateResponse(HttpStatusCode.OK, result);
                }
                else
                {
                    result.Error = true;
                    result.Message = msgText;
                    ErrorSignal.FromCurrentContext().Raise(new Exception(msgText));
                    return Request.CreateResponse(HttpStatusCode.BadRequest, result);
                }
            }
            catch (Exception ex)
            {
                var result = new GeneralResponseModel
                {
                    Error = true,
                    Message = CommonHelper.ExceptionMessage()
                };
                ErrorSignal.FromCurrentContext().Raise(ex);
                return Request.CreateResponse(HttpStatusCode.BadRequest, result);
            }
        }

        [Authorize]
        [Route("MultipleEventCancelSignup")]
        public async Task<HttpResponseMessage> MultipleEventCancelSignup(MultipleSignupCancelRequest request)
        {
            var user = _userInfoService.GetUserByName(Thread.CurrentPrincipal.Identity.Name);
            string msgType = "", msgText = "";
            var timeZoneForNotification = "";
            //To cancel user's signup by event owner
            var tempUserId = request.UserId;
            try
            {
                if (tempUserId == 0)
                {
                    request.UserId = user.UserId;
                }

                bool isSignUpCase = false;
                _taskService.EventUnsign(request, ref isSignUpCase, ref msgType, ref msgText);
                var result = new GeneralResponseModel();
                if (msgType == "OK")
                {
                    if (isSignUpCase)
                    {
                        // Send notification to event owner that player has cancelled sign up for the event
                        //var eventInfo = _taskService.GetEventListByFiltering(new TaskParam() { EventMetaId = request.EventMetaId, PageSize = 1, TimeZoneIdentifier = timeZoneForNotification }).FirstOrDefault();
                        if (tempUserId == 0)
                        {
                            var eventInfo = _taskService.GetEventDetailById(request.EventMetaIds[0], request.UserId, 0, timeZoneForNotification, false);
                            _notificationViewModelService.SendSignUpCancelledNotif(eventInfo, user, timeZoneForNotification);
                        }
                    }
                    result.Error = false;
                    result.Message = msgText;
                    return Request.CreateResponse(HttpStatusCode.OK, result);
                }
                else
                {
                    result.Error = true;
                    result.Message = msgText;
                    ErrorSignal.FromCurrentContext().Raise(new Exception(msgText));
                    return Request.CreateResponse(HttpStatusCode.BadRequest, result);
                }
            }
            catch (Exception ex)
            {
                var result = new GeneralResponseModel
                {
                    Error = true,
                    Message = CommonHelper.ExceptionMessage()
                };
                ErrorSignal.FromCurrentContext().Raise(ex);
                return Request.CreateResponse(HttpStatusCode.BadRequest, result);
            }
        }

        [Route("EventPaymentUpdateCashChequeByCoach")]
        public async Task<HttpResponseMessage> EventPaymentUpdateCashChequeByCoach(EventPaymentCashChequeByCoachInputViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var response = _billPaymentViewModelService.EventPaymentUpdateCashChequeByCoach(model);
            return Request.CreateResponse(response.IsError == false ? HttpStatusCode.OK : HttpStatusCode.BadRequest, response);
        }


        [Route("MembershipPaymentUpdateCashChequeByCoach")]
        public async Task<HttpResponseMessage> MembershipPaymentUpdateCashChequeByCoach(MembershipPaymentCashChequeByCoachInputViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var response = _billPaymentViewModelService.MembershipPaymentUpdateCashChequeByCoach(model);
            return Request.CreateResponse(response.IsError == false ? HttpStatusCode.OK : HttpStatusCode.BadRequest, response);
        }

        [Route("EventPaymentRefund")]
        public async Task<HttpResponseMessage> EventPaymentRefund(EventPaymentRefundInputViewModel model)
        {

            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }


            var response = _billPaymentViewModelService.EventPaymentUpdateRefund(model);

            if (response.IsError == false)
            {
                //  response.Data = eventPaymentSuccessModel.ConfirmationNumber;
                return Request.CreateResponse(HttpStatusCode.OK, response);

            }

            return Request.CreateResponse(HttpStatusCode.BadRequest, response);
        }

        [Route("EventPaymentUpdate")]
        public async Task<HttpResponseMessage> EventPaymentUpdate(EventPaymentInputViewModel model)
        {
            if (model != null)
            {
                if (!CreditCardUtility.IsValidNumber(model.CreditCardNumber))
                    ModelState.AddModelError("CreditCardNumber", "Invalid Credit Card Number");
            }
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            //Default true for autosignup
            if (model.AutoSignUpForEvent == null)
            {
                model.AutoSignUpForEvent = true;
            }
            model.CardType = CreditCardUtility.GetCardTypeFromNumber(model.CreditCardNumber).ToString();
            EventPaymentSuccessModel eventPaymentSuccessModel;
            var response = _billPaymentViewModelService.EventPaymentUpdate(model, out eventPaymentSuccessModel);
            eventPaymentSuccessModel.CardType = model.CardType;
            if (response.IsError == false)
            {
                var user = _userInfoService.GetUserByName(Thread.CurrentPrincipal.Identity.Name);

                var playerUserId = user.UserId;

                if (model.UserId.HasValue && model.UserId > 0)
                {
                    playerUserId = Convert.ToInt32(model.UserId);
                }

                var eventdetail = _taskService.GetEventDetailById(model.EventMetaId, playerUserId, 0, "", true);
                // eventPaymentSuccessModel.StartDate = eventdetail.StartDate;
                eventPaymentSuccessModel.StartDateWithTimeZone = eventdetail.StartDateWithTimeZone;
                eventPaymentSuccessModel.EndDateWithTimeZone = eventdetail.EndDateWithTimeZone;
                eventPaymentSuccessModel.TimeZoneDisplayName = eventdetail.TimeZoneDisplayName;
                //CommonHelper.StandardDateWithTimeZone(eventdetail.StartDateWithTimeZone, eventdetail.TimeZoneDisplayName);
                eventPaymentSuccessModel.Location = eventdetail.Location;
                eventPaymentSuccessModel.EventTitle = eventdetail.EventTitle;
                if (!string.IsNullOrEmpty(eventdetail.OrganizationLogo))
                    eventPaymentSuccessModel.OrganizationLogo = eventdetail.OrganizationLogo;
                eventPaymentSuccessModel.CheckOutPriceWithoutDiscount = Convert.ToDecimal(eventdetail.CheckOutPriceWithoutDiscount);
                eventPaymentSuccessModel.DiscountAmount = Convert.ToDecimal(eventdetail.DiscountAmount ?? 0);

                //Email & Notification for payment success
                //var eventInfo = _taskService.GetEventDetailById(model.EventMetaId, user.UserId, 0, "", false);
                // Send notification to event owner that player/coach has signed up.
                //_notificationViewModelService.SendEventSignupNotif(eventInfo, user, eventInfo.TimeZoneDisplayName);
                // Email Notification

                if (model.UserId.HasValue && model.UserId > 0 && model.UserId != user.UserId)
                {
                    user = _userInfoService.GetById(model.UserId);
                }
                _queuedEmailViewModelService.SendEmailForEventPaymentSuccess(eventdetail, eventPaymentSuccessModel, user);
                if (eventdetail.AcceptType != "S" && model.AutoSignUpForEvent == true)
                {
                    var request = new SignupInputModel
                    {
                        EventMetaId = model.EventMetaId,
                        AcceptType = "S",
                        ConfirmationNumber = eventPaymentSuccessModel.ConfirmationNumber,
                        UserId = user.UserId
                    };
                    var signupresult = _schedulerViewModelService.EventSignupUpdate(request);
                    if (signupresult.IsError)
                        return Request.CreateResponse(HttpStatusCode.BadRequest, response);
                    response.Data = eventPaymentSuccessModel;
                    return Request.CreateResponse(HttpStatusCode.OK, response);
                }
                response.Data = eventPaymentSuccessModel;
                return Request.CreateResponse(HttpStatusCode.OK, response);
            }

            return Request.CreateResponse(HttpStatusCode.BadRequest, response);
        }

        [Route("MultipleEventPaymentUpdate")]
        public async Task<HttpResponseMessage> MultipleEventPaymentUpdate(MultipleEventPaymentInputViewModel model)
        {

            if (model != null)
            {
                if (!CreditCardUtility.IsValidNumber(model.CreditCardNumber))
                    ModelState.AddModelError("CreditCardNumber", "Invalid Credit Card Number");
            }
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            //Default true for autosignup
            if (model.AutoSignUpForEvent == null)
            {
                model.AutoSignUpForEvent = true;
            }
            model.CardType = CreditCardUtility.GetCardTypeFromNumber(model.CreditCardNumber).ToString();
            EventPaymentSuccessModel eventPaymentSuccessModel;

            var response = _billPaymentViewModelService.EventPaymentUpdate(model, out eventPaymentSuccessModel);
            eventPaymentSuccessModel.CardType = model.CardType;
            if (response.IsError == false)
            {
                var user = _userInfoService.GetUserByName(Thread.CurrentPrincipal.Identity.Name);

                if (model.UserId.HasValue && model.UserId > 0)
                {
                    user = _userInfoService.GetUserById(model.UserId ?? 0);
                }
                var eventdetail = _taskService.GetEventDetailById(model.EventMetaIds[0], user.UserId, 0, "", true);
                // eventPaymentSuccessModel.StartDate = eventdetail.StartDate;
                eventPaymentSuccessModel.StartDateWithTimeZone = eventdetail.StartDateWithTimeZone;
                eventPaymentSuccessModel.EndDateWithTimeZone = eventdetail.EndDateWithTimeZone;
                eventPaymentSuccessModel.TimeZoneDisplayName = eventdetail.TimeZoneDisplayName;
                //CommonHelper.StandardDateWithTimeZone(eventdetail.StartDateWithTimeZone, eventdetail.TimeZoneDisplayName);
                eventPaymentSuccessModel.Location = eventdetail.Location;
                eventPaymentSuccessModel.EventTitle = eventdetail.EventTitle;
                if (!string.IsNullOrEmpty(eventdetail.OrganizationLogo))
                    eventPaymentSuccessModel.OrganizationLogo = eventdetail.OrganizationLogo;
                eventPaymentSuccessModel.CheckOutPriceWithoutDiscount = Convert.ToDecimal(eventdetail.CheckOutPriceWithoutDiscount);
                eventPaymentSuccessModel.DiscountAmount = Convert.ToDecimal(eventdetail.DiscountAmount);

                var multipleEvents = _taskService.GetMultipleEventDetail(model.EventMetaIds, user.UserId, UtilityHelpers.GetAppSettings("ApiURL"));

                // Email Notification
                //_queuedEmailViewModelService.SendEmailForEventPaymentSuccess(eventdetail, eventPaymentSuccessModel, user);

                _queuedEmailViewModelService.SendEmailForEventPaymentSuccess(multipleEvents, eventPaymentSuccessModel, user, eventdetail.SeasonName);

                if (model.AutoSignUpForEvent == true)
                {
                    var request = new MultipleSignupInputModel
                    {
                        EventMetaIds = model.EventMetaIds,
                        AcceptType = "S",
                        UserId = user.UserId,
                    };
                    var signupresult = _schedulerViewModelService.MultipleEventSignupUpdate(request);
                    if (signupresult.IsError)
                        return Request.CreateResponse(HttpStatusCode.BadRequest, response);
                    response.Data = eventPaymentSuccessModel;
                    return Request.CreateResponse(HttpStatusCode.OK, response);
                }
                response.Data = eventPaymentSuccessModel;
                return Request.CreateResponse(HttpStatusCode.OK, response);
            }
            return Request.CreateResponse(HttpStatusCode.BadRequest, response);
        }

        [Route("EventPaymentUpdateCashCheque")]
        public async Task<HttpResponseMessage> EventPaymentCashChequeUpdate(EventPaymentCashChequeInputViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            //Default true for autosignup
            if (model.AutoSignUpForEvent == null)
            {
                model.AutoSignUpForEvent = true;
            }

            var response = _billPaymentViewModelService.EventPaymentUpdateCashCheque(model);
            if (response.IsError == false)
            {
                var user = _userInfoService.GetUserByName(Thread.CurrentPrincipal.Identity.Name);
                var userId = user.UserId;
                if (model.UserId.HasValue && model.UserId > 0)
                {
                    userId = model.UserId ?? 0;
                    user = _userInfoService.GetUserById(model.UserId ?? 0);
                }
                var eventdetail = _taskService.GetEventDetailById(model.EventMetaId, userId, 0, "", true);
                //Email & Notification for payment by cash/check
                _queuedEmailViewModelService.SendEmailForEventPaymentCashCheck(eventdetail, user);

                if (model.AutoSignUpForEvent == true && eventdetail.AcceptType != "S")
                {
                    var request = new SignupInputModel
                    {
                        EventMetaId = model.EventMetaId,
                        AcceptType = "S",
                        UserId = model.UserId ?? user.UserId
                    };
                    var signupresult = _schedulerViewModelService.EventSignupUpdate(request);
                    if (signupresult.IsError)
                        return Request.CreateResponse(HttpStatusCode.BadRequest, response);

                    return Request.CreateResponse(HttpStatusCode.OK, response);
                }

                return Request.CreateResponse(HttpStatusCode.OK, response);
            }

            return Request.CreateResponse(HttpStatusCode.BadRequest, response);
        }

        [Route("MultipleEventPaymentUpdateCashCheque")]
        public async Task<HttpResponseMessage> MultipleEventPaymentCashChequeUpdate(MultipleEventPaymentCashChequeInputViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            //Default true for autosignup
            if (model.AutoSignUpForEvent == null)
            {
                model.AutoSignUpForEvent = true;
            }

            var response = _billPaymentViewModelService.MultipleEventPaymentUpdateCashCheque(model);

            if (response.IsError == false)
            {
                var user = _userInfoService.GetUserByName(Thread.CurrentPrincipal.Identity.Name);

                if (model.UserId.HasValue && model.UserId > 0)
                {
                    user = _userInfoService.GetUserById(model.UserId ?? 0);
                }
                var eventdetail = _taskService.GetEventDetailById(model.EventMetaIds[0], user.UserId, 0, "", true, null, CommonHelper.ReqUserId());
                //Email & Notification for payment by cash/check
                _queuedEmailViewModelService.SendEmailForEventPaymentCashCheck(eventdetail, user);
                if (eventdetail.AcceptType != "S" && model.AutoSignUpForEvent == true)
                {
                    var request = new MultipleSignupInputModel
                    {
                        EventMetaIds = model.EventMetaIds,
                        AcceptType = "S",
                        UserId = user.UserId,
                    };
                    var signupresult = _schedulerViewModelService.MultipleEventSignupUpdate(request);
                    if (signupresult.IsError)
                        return Request.CreateResponse(HttpStatusCode.BadRequest, response);

                    return Request.CreateResponse(HttpStatusCode.OK, response);
                }

                return Request.CreateResponse(HttpStatusCode.OK, response);
            }

            return Request.CreateResponse(HttpStatusCode.BadRequest, response);
        }

        [HttpPost]
        [Authorize]
        [Route("EventCashPaymentCancel")]
        public async Task<HttpResponseMessage> EventCashPaymentCancel(EventCashPaymentCancelInputModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var user = _userInfoService.GetUserByName(Thread.CurrentPrincipal.Identity.Name);
            model.RequestingUserId = user.UserId;
            var response = _billPaymentViewModelService.EventCashPaymentCancel(model);

            if (response.IsError == false)
            {
                return Request.CreateResponse(HttpStatusCode.OK, response);
            }

            return Request.CreateResponse(HttpStatusCode.BadRequest, response);
        }



        [HttpPost]
        [Authorize]
        [Route("MembershipCashPaymentCancel")]
        public async Task<HttpResponseMessage> MembershipCashPaymentCancel(MembershipCashPaymentCancelInputModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var user = _userInfoService.GetUserByName(Thread.CurrentPrincipal.Identity.Name);
            model.RequestingUserId = user.UserId;
            var response = _billPaymentViewModelService.MembershipCashPaymentCancel(model);

            if (response.IsError == false)
            {
                return Request.CreateResponse(HttpStatusCode.OK, response);
            }
            return Request.CreateResponse(HttpStatusCode.BadRequest, response);
        }

        #endregion

        #region Get Attendees who have signed up
        [HttpGet]
        [Authorize]
        [Route("GetEventAttendingPeople")]
        public async Task<IHttpActionResult> GetEventAttendingPeople([FromUri]string eventMetaId, [FromUri]string userTimeZone)
        {
            var userName = Thread.CurrentPrincipal.Identity.Name;
            var userId = _userInfoService.GetUserByName(userName).UserId;
            var lookupJson = "";
            dynamic model = new ExpandoObject();
            model.UserId = userId;
            model.EventMetaId = Int32.Parse(eventMetaId);
            _taskService.GetParticularEventAttendees(model, lookupJson: ref lookupJson, lookupFor: "ALL", userTimeZone: userTimeZone);
            var jsonObj = JsonConvert.DeserializeObject(lookupJson);
            return Ok(jsonObj);
        }

        [HttpGet]
        [Authorize]
        [Route("GetEventCoachesAttendance/{eventMetaId}")]
        public async Task<HttpResponseMessage> GetEventCoachesAttendance(string eventMetaId)
        {
            int id = 0;
            var outputModel = new CommonResponseModel() { IsError = false };
            if (int.TryParse(eventMetaId, out id))
            {
                var userName = Thread.CurrentPrincipal.Identity.Name;
                var user = _userInfoService.GetUserByName(userName);
                var data = _taskService.GetEventCoachAttendances(id, user.UserId);

                outputModel.Data = data;
                return Request.CreateResponse(HttpStatusCode.OK, outputModel);
            }
            outputModel.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Invalid request." } };
            return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
        }
        #endregion

        #region IsInvited
        [HttpGet]
        [Authorize]
        [Route("IsInvited")]
        public async Task<IHttpActionResult> IsInvited(string eventMetaId)
        {
            var userName = Thread.CurrentPrincipal.Identity.Name;
            var userId = _userInfoService.GetUserByName(userName).UserId;
            int result = 0;
            dynamic model = new ExpandoObject();
            model.UserId = userId;
            model.EventMetaId = Int32.Parse(eventMetaId);
            _taskService.WhoShouldBeAllowedSignup(ref result, model);
            return Ok(result);
        }
        #endregion

        #region SaveAttendance
        [HttpPost]
        [Authorize]
        [Route("SaveAttendance")]
        public async Task<IHttpActionResult> SaveAttendance(SaveAttendanceModel request)
        {
            var userID = _userInfoService.GetUserByName(Thread.CurrentPrincipal.Identity.Name).UserId;
            string msgType = "", msgText = "";
            var attendanceList = string.Join(",", request.AttendanceList);
            try
            {
                dynamic model = new ExpandoObject();
                model.EventMetaId = request.EventMetaId;
                model.UserId = userID;
                model.AttendanceList = attendanceList;
                _taskService.SaveAttendanceList(model, ref msgType, ref msgText);
                if (msgType == "OK")
                {
                    return Ok();
                }
                var modelStateDictionary = new ModelStateDictionary();
                modelStateDictionary.AddModelError("InnerException", model.MsgText);
                ErrorSignal.FromCurrentContext().Raise(new Exception(model.MsgText));
                return BadRequest(modelStateDictionary);

            }
            catch (Exception ex)
            {
                var modelStateDictionary = new ModelStateDictionary();
                modelStateDictionary.AddModelError("InnerException", CommonHelper.ExceptionMessage());
                ErrorSignal.FromCurrentContext().Raise(ex);
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(request)));
                return BadRequest(modelStateDictionary);
            }
        }

        [HttpPost]
        [Authorize]
        [Route("SaveEventCoachAttendance")]
        public async Task<HttpResponseMessage> SaveEventCoachAttendance(SaveAttendanceModel model)
        {
            var response = new CommonResponseModel() { IsError = false };
            var user = _userInfoService.GetUserByName(Thread.CurrentPrincipal.Identity.Name);
            string msgType = "", msgText = "";
            try
            {
                if (model.AttendanceList == null)
                {
                    throw new Exception("Invalid Request");
                }
                var attendanceCoachIds = string.Join(",", model.AttendanceList);
                var updateModel = new CoachAttendanceSaveModel()
                {
                    EventMetaId = model.EventMetaId,
                    AttendanceList = attendanceCoachIds
                };

                _taskService.SaveCoachAttendanceList(updateModel, user.UserId, ref msgType, ref msgText);
                if (msgType == "OK")
                {
                    return Request.CreateResponse(HttpStatusCode.OK, response);
                }
                var modelStateDictionary = new ModelStateDictionary();
                modelStateDictionary.AddModelError("InnerException", msgText);
                ErrorSignal.FromCurrentContext().Raise(new Exception(msgText));
                var errorMessages = CommonHelper.GetModelStateError(modelStateDictionary);
                response.Message = errorMessages;
                return Request.CreateResponse(HttpStatusCode.BadRequest, response);

            }
            catch (Exception ex)
            {
                var modelStateDictionary = new ModelStateDictionary();
                modelStateDictionary.AddModelError("InnerException", CommonHelper.ExceptionMessage());
                ErrorSignal.FromCurrentContext().Raise(ex);
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(model)));
                var errorMessages = CommonHelper.GetModelStateError(modelStateDictionary);
                response.Message = errorMessages;
                return Request.CreateResponse(HttpStatusCode.BadRequest, response);
            }
        }
        #endregion

        #region SearchEventTitle
        [HttpGet]
        [Authorize]
        [Route("GetEventTitleList")]

        public async Task<HttpResponseMessage> GetEventTitleList([FromUri] string txtSearchName = "", [FromUri] string UserTimeZone = "0", [FromUri] int organizationId = 0, [FromUri] int seasonId = 0, [FromUri] string eventTypeName = "", [FromUri] string programTypeName = "", [FromUri]int? UserId = 0)
        {
            try
            {
                _user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
                var _userId = _user.UserId;
                if (UserId != null && UserId > 0)
                {
                    _userId = UserId ?? 0;
                }
                var data = _taskService.GetEventTitleList(txtSearchName, _userId, eventTypeName, organizationId, UserTimeZone, seasonId, programTypeName);
                var resultModel = new CommonResponseModel();
                resultModel.Data = data;
                resultModel.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Success" } };
                return Request.CreateResponse(HttpStatusCode.OK, resultModel);
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                var exceptionResult = new CommonResponseModel();
                exceptionResult.IsError = true;
                exceptionResult.Message = new List<KeyValue> { new KeyValue() { Key = "InnerException", Value = CommonHelper.ExceptionMessage() } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, exceptionResult);
            }

        }

        #endregion SearchEventTitle

        #region EventNotes
        [HttpGet]
        [Authorize]
        [Route("GetEventNoteList/{EventMetaId}/{UserTimeZone}")]
        public async Task<HttpResponseMessage> GetEventNoteList(int EventMetaId, string UserTimeZone)
        {
            try
            {
                _user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
                var data = _taskService.GetEventNoteList(EventMetaId, _user.UserId, UserTimeZone);

                var outputModel = new CommonResponseModel();
                outputModel.Data = data;
                outputModel.Message = new List<KeyValue>();
                return Request.CreateResponse(HttpStatusCode.OK, outputModel);
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                var exceptionResult = new CommonResponseModel();
                exceptionResult.IsError = true;
                exceptionResult.Message = new List<KeyValue> { new KeyValue() { Key = "InnerException", Value = CommonHelper.ExceptionMessage() } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, exceptionResult);
            }

        }

        #endregion sEventNotes

        #region UnSubscribe Events by sundar
        [HttpGet]
        [Authorize]
        [Route("GetUnSubscribeEventList/{UserTimeZone}")]
        public IList<EventUnSubscribeModel> GetUnSubscribeEventList(string UserTimeZone)
        {
            _user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = _taskService.GetUnSubscribeList(_user.UserId, UserTimeZone);
            return data;
        }

        [HttpPost]
        [Route("SubscribeEvent")]
        public async Task<IHttpActionResult> SubscribeEvent(EventUnSubscribeModel model)
        {
            if (!ModelState.IsValid)
            {
                return BadRequest(ModelState);
            }
            try
            {
                var addEventUnSubscribeIds = "";
                foreach (var item in model.EventUnSubscribeModelList)
                {
                    if (addEventUnSubscribeIds != "")
                    {
                        addEventUnSubscribeIds = addEventUnSubscribeIds + "," + item.EventUnSubscribeId;
                    }
                    else
                    {
                        addEventUnSubscribeIds = item.EventUnSubscribeId.ToString();
                    }
                }
                var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                // EventUnSubscribeIds
                var msgType = string.Empty;
                var msgText = string.Empty;
                _taskService.SubscribeEvent(user.UserId, addEventUnSubscribeIds, ref msgType, ref msgText);
                if (msgType == "OK")
                {
                    return Ok(msgText);
                }
                return BadRequest(msgText);
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(model)));
                ModelState.AddModelError("", CommonHelper.ExceptionMessage());
                return BadRequest(ModelState); ;
            }
        }

        #endregion UnSubscribe Events by sundar

        #region My Teams By -Sunil
        [HttpGet]
        [Route("GetMyTeams")]
        public async Task<IHttpActionResult> GetMyTeams()
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var organizationId = 0;
            var inputModel = new OrgInfoGetInput();
            inputModel.UserId = user.UserId;
            var orgId = _orgInfoService.GetOrgInfo(inputModel).LastOrDefault();
            organizationId = orgId == null ? organizationId : Int32.Parse(orgId.ToString());
            var data = _userProfileService.GetMyTeams(user.UserId, organizationId: organizationId, showAll: 1, rootUrl: UtilityHelpers.GetAppSettings("ApiURL"));
            return Ok(data);
        }
        #endregion

        /// <summary>
        /// Deprecated API. API previously used for event list for mobile end.
        /// May be used in old versions of Mobile app.
        /// </summary>
        /// <returns></returns>
        #region Events Mobile
        [HttpGet]
        [Authorize]
        [Route("GetEventsMobile")]
        //uncomment while working on SP
        public IList<EventViewModelMobile> GetEventsMobile()
        {
            var data = new EventViewModelMobile();
            data.EventTitle = "Please update your app";
            data.StartDate = DateTime.UtcNow.ToString();
            data.EndTime = DateTime.UtcNow.AddDays(7).ToString();
            var temp = new List<EventViewModelMobile>();
            temp.Add(data);
            return temp;

        }

        /// <summary>
        /// Deprecated API. API used for event list for mobile end.
        /// May be used in old versions of Mobile app.
        /// </summary>
        /// <returns></returns>
        [HttpGet]
        [Authorize]
        [Route("GetEventsListForDevice")]
        //uncomment while working on SP
        public IList<EventListModelForDevice> GetEventsListForDevice([FromUri] EventListForDeviceParamVM objParam)
        {
            var data = new EventListModelForDevice();
            data.EventTitle = "Please update your app";
            data.StartDate = DateTime.UtcNow.ToString();
            data.EndTime = DateTime.UtcNow.AddDays(7).ToString();
            var temp = new List<EventListModelForDevice>();
            temp.Add(data);
            return temp;
        }



        /// <summary>
        /// 
        /// </summary>
        /// <param name="model"></param>
        /// <returns></returns>
        [HttpGet]
        [Authorize(Roles = "Player")]
        [Route("GetUserAttendingEvents")]
        //uncomment while working on SP
        public IList<EventListGetModel> GetUserAttendingEvents([FromUri] UserSignedUpEventsParam model)
        {
            //Get user from username
            var user = _userInfoService.GetUserByName(Thread.CurrentPrincipal.Identity.Name);
            model.UserId = user.UserId;
            var events = _taskService.GetUserSignedUpEvents(model);
            return events;
        }

        #endregion

        #region Program, Tryouts and Evaluations
        public async Task<IHttpActionResult> SaveEventForPlayer(EventSaveModel task)
        {
            #region Validation
            if (task == null)
            {
                ModelState.AddModelError("", "Empty Model.");
                return BadRequest(ModelState);
            }
            if (!ModelState.IsValid)
                return BadRequest(ModelState);
            if (task.IsOrganizationEvent)
            {
                ModelState.AddModelError("", "You do not have sufficient privilege to create organization event.");
                return BadRequest(ModelState);
            }
            if (task.IsTryOut)
            {
                ModelState.AddModelError("", "You do not have sufficient privilege to create tryout event.");
                return BadRequest(ModelState);
            }
            var taskEndDateTime = Convert.ToDateTime(task.EndDate);
            var taskStartDateTime = Convert.ToDateTime(task.StartDate);
            if (task.AllDayFlag)
            {
                if (taskEndDateTime < taskStartDateTime)
                    ModelState.AddModelError("EndDate", "End date must be greater than or equal to Start Date.");
            }
            else
            {
                if (taskEndDateTime != Convert.ToDateTime("1/1/0001 12:00:00 AM") && taskStartDateTime != Convert.ToDateTime("1/1/0001 12:00:00 AM"))
                {
                    if (taskEndDateTime <= taskStartDateTime)
                    {
                        ModelState.AddModelError("EndDate", "End date must be greater than Start Date.");
                    }
                }

            }
            if (task.IsTeamEvent)
            {
                ModelState.AddModelError("", "You do not have sufficient privilege to create team event.");
                return BadRequest(ModelState);
            }

            #endregion

            var actionType = "";
            string msgType = "", msgText = "", returnPrimaryId = "", returnGUID = "";
            var recurringDatesXml = string.Empty;

            #region Recurrence parser
            //Recurrence parser
            if (!string.IsNullOrEmpty(task.RecurrenceRule) && task.IsCopyEvent)
            {

                if ((task.RecurrenceRule.IndexOf("DAILY") > -1 || task.RecurrenceRule.IndexOf("WEEKLY") > -1) && task.RecurrenceRule.IndexOf("UNTIL") > -1)
                {
                    var dtStart = Convert.ToDateTime(task.StartDate);
                    var dtEnd = Convert.ToDateTime(task.EndDate);
                    var recurringEventDates = SchedulerHelper.ParseRRule(task.RecurrenceRule, dtStart, dtEnd);
                    if (recurringEventDates.Count > 0)
                    {
                        recurringDatesXml = UtilityHelpers.Serialize<List<RecurringEventDates>>(recurringEventDates);
                    }
                    else
                    {
                        ModelState.AddModelError("", "Invalid end-on date for recurring events. Please check Event start date and end-on date.");
                        return BadRequest(ModelState);
                    }

                }
                else
                {
                    ModelState.AddModelError("", "Recurrence can exist for daily or weekly with End-on Date");
                    return BadRequest(ModelState);
                }

            }
            #endregion

            #region Dragged
            if (task.IsDragged)
            {
                if (task.EventMetaId != 0)
                {
                    if (!string.IsNullOrEmpty(task.RecurrenceRule))
                    {
                        ModelState.AddModelError("", "Recurring event cannot be rescheduled by dragging. Please open Event detail to reschedule.");
                        return BadRequest(ModelState);
                    }
                    this.RescheduleEvent(task, ref msgType, ref msgText);
                    if (msgType == "OK")
                    {
                        return Ok();
                    }
                    else
                    {
                        ModelState.AddModelError("", msgText);
                        return BadRequest(ModelState);
                    }
                }
                else
                {
                    ModelState.AddModelError("", "Event not found");
                    return BadRequest(ModelState);
                }

            }
            #endregion

            if (!ModelState.IsValid)
            {
                return BadRequest(ModelState);
            }

            var user = _userInfoService.GetUserByName(Thread.CurrentPrincipal.Identity.Name);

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
                    ProgramTemplateId = task.ProgramTemplateId == 0 ? null : task.ProgramTemplateId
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
                #endregion
                _taskService.SaveProgramEvent(model, ref msgType, ref msgText, ref returnPrimaryId, ref returnGUID);
                if (msgType == "OK")
                {
                    return Ok();
                }
                ModelState.AddModelError("InnerException", msgText);
                return BadRequest(ModelState);
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                task.EventImage = "";
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(task)));
                ModelState.AddModelError("Message", CommonHelper.ExceptionMessage());
                return BadRequest(ModelState);
            }
        }


        [HttpPost]
        [Route("SaveProgramEvent_V3")]
        [Authorize]
        public async Task<HttpResponseMessage> SaveProgramEvent_V3()
        {
            var task = new EventSaveModel();
            FileInfo uploadedFileInfo = null;
            var actualDocPath = string.Empty;
            try
            {
                var relativePath = "~/EventDocuments";
                var eventDocPath = HttpContext.Current.Server.MapPath(relativePath);
                var provider = GetMultipartProvider(eventDocPath);
                var multiPartResult = await Request.Content.ReadAsMultipartAsync(provider);
                if (multiPartResult.FileData.Any())
                {
                    var originalFileName = GetDeserializedFileName(multiPartResult.FileData.First());
                    var mimeType = UtilityHelpers.GetContentType(originalFileName);
                    var allowedExtensions = new string[] { ".jpeg", ".jpg", ".png", ".xls", ".xlsx", ".pdf", ".doc", ".docx", ".ppt", ".pptx" };
                    var extension = Path.GetExtension(originalFileName);
                    if (extension == null || !allowedExtensions.Contains(extension.ToLower()))
                    {
                        File.Delete(multiPartResult.FileData.First().LocalFileName);
                        ModelState.AddModelError("", "File type is not allowed.");
                        var response = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                        return Request.CreateResponse(HttpStatusCode.BadRequest, response);

                    }
                    uploadedFileInfo = new FileInfo(multiPartResult.FileData.First().LocalFileName);
                    if (uploadedFileInfo.Length > 6291456) // file size should not be greater than 6 MB
                    {
                        uploadedFileInfo.Delete();
                        ModelState.AddModelError("", "File size should not exceed 6 MB.");
                        var response = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                        return Request.CreateResponse(HttpStatusCode.BadRequest, response);
                    }
                    var serverFileName = Guid.NewGuid().ToString() + extension;
                    actualDocPath = relativePath + "/" + serverFileName;
                }

                task = (EventSaveModel)GetFormData<EventSaveModel>(multiPartResult);

                task.EventDocument = string.Empty;
                if (!string.IsNullOrEmpty(actualDocPath))
                    task.EventDocumentRemove = false;
                task.EventDocument = string.IsNullOrEmpty(actualDocPath) ? "" : actualDocPath.Replace("~", "");

            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                ModelState.AddModelError("InnerException", CommonHelper.ExceptionMessage());
                return Request.CreateResponse(HttpStatusCode.BadRequest, ModelState);
            }

            if (string.IsNullOrEmpty(task.EventTitle) || task.EventTitle.Trim() == "")
            {
                var model = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Please Enter Event Title." } }, IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, model);
            }
            if (!string.IsNullOrEmpty(task.TournamentUrl))
            {
                Uri uriResult;
                // var result= CommonHelper.ValidHttpURL(task.TournamentUrl, out uriResult);
                //var result = Uri.IsWellFormedUriString(task.TournamentUrl, UriKind.RelativeOrAbsolute);

                var result = CommonHelper.ValidateURL(task.TournamentUrl, @"^(http|http(s)?://)?([\w-]+\.)+[\w-]+[.com|.in|.org]+(\[\?%&=]*)?");
                if (!result)
                {
                    var model = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Please Enter Valid Tournament Url." } }, IsError = true };
                    return Request.CreateResponse(HttpStatusCode.BadRequest, model);
                }
            }

            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

            if (task.FeeAmount > 0 && task.OwnerOrganizationId > 0 && task.OwnerOrganizationId != null)
            {
                // if paid event, check if org has bank account or not -- if no bank account, then alert them to add bank account in org profile page
                int orgId = Convert.ToInt32(task.OwnerOrganizationId);
                var checkBankAccount = _organizationService.GetBankAccountList(orgId, CommonHelper.ReqUserId());
                if (!checkBankAccount.Any())
                {
                    var model = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Bank Account information of organization doesn't exist. Please go to organization page, add bank account and try setting up event again!." } }, IsError = true };
                    return Request.CreateResponse(HttpStatusCode.BadRequest, model);
                }


                // if paid event, check if org has credit card or not -- if no primary credit card, then alert them to add credit card in org profile page
                var cardData = new OrgCardNumber_GetInput { RequestingUserId = user.UserId, OrganizationId = orgId, ShowPrimaryOnly = true, IsSystemRequest = true };
                var orgCardOutput = _billPaymentService.GetOrgCardNumber(ref cardData);
                if (!orgCardOutput.Any())
                {
                    var model = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Credit Card information of organization doesn't exist. Please go to organization page, add credit card (Primary) and try setting up event again!." } }, IsError = true };
                    return Request.CreateResponse(HttpStatusCode.BadRequest, model);
                }
            }
            
            if (!string.IsNullOrEmpty(task.RecurrenceRule) && task.RecurrenceRule.Contains("undefinedInvalid"))
            {
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(task)));
                var model = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Invalid Recurrence End date/Rules." } }, IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, model);
            }

            var recurringDatesXml = string.Empty;
            DateTime? recurrenceEndDate;
            if (task.EventRecurrenceDates != null && task.EventRecurrenceDates.Any())
            {
                recurringDatesXml = task.EventRecurrenceDatesXml;
            }
            else
            {
                var isValidModel = _schedulerViewModelService.EventMetaValidation(task, out recurringDatesXml, out recurrenceEndDate);
                task.RecurrenceEndDate = recurrenceEndDate;
                if (!string.IsNullOrWhiteSpace(recurringDatesXml))
                {
                    // ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(recurringDatesXml)));
                }
                if (isValidModel.IsError == true)
                {
                    if (uploadedFileInfo != null)
                        uploadedFileInfo.Delete();
                    return Request.CreateResponse(HttpStatusCode.BadRequest, isValidModel);
                }
            }

            if (!Thread.CurrentPrincipal.IsInRole("Coach"))
            {
                if (uploadedFileInfo != null)
                {
                    uploadedFileInfo.Delete();
                }
                task.EventDocument = string.Empty;
                var dataPlayer = _schedulerViewModelService.EventMetaUpdatePlayer(task, recurringDatesXml);
                if (dataPlayer.IsError)
                {
                    return Request.CreateResponse(HttpStatusCode.BadRequest, dataPlayer);
                }
                return Request.CreateResponse(HttpStatusCode.OK, dataPlayer);
            }
            var data = _schedulerViewModelService.EventMetaUpdateCoach(task, recurringDatesXml);
            if (data.IsError)
            {
                if (uploadedFileInfo != null)
                    uploadedFileInfo.Delete();
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            if (uploadedFileInfo != null)
            {
                uploadedFileInfo.CopyTo(HttpContext.Current.Server.MapPath(actualDocPath), true);
                uploadedFileInfo.Delete();
            }
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }

        // [AllowAnonymous]
        [HttpPost]
        [Route("UpdateEvent_Mob")]
        [Authorize]
        public async Task<HttpResponseMessage> UpdateEvent_Mob(EventSaveModelMob task)
        {

            if (string.IsNullOrEmpty(task.EventTitle) || task.EventTitle.Trim() == "")
            {
                var model = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Please Enter Event Title." } }, IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, model);
            }

            if (task.StartDate > task.EndDate)
            {
                var model = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = "End date must be greater than Start Date" } }, IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, model);
            }

            var data = _schedulerViewModelService.EventMetaUpdateMob(task);
            if (data.IsError)
            {
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }

        /// <summary>
        /// Gets Events List of type-Program (Except Tryout)
        /// </summary>
        /// <param name="param">filter params</param>
        /// <returns>Event List Get Model</returns>
        [HttpGet]
        [Authorize]
        [Route("GetEventProgramList")]
        public IList<EventListGetModel> GetEventProgramList([FromUri] EventProgramParamModel param)
        {
            var model = new EventProgramFilterParametersModel();

            if (param == null)
            {
                return new List<EventListGetModel>();
            }

            DateTime? filteringStartDate = null;
            DateTime? filteringEndDate = null;

            if (!string.IsNullOrEmpty(param.FilterByStartDate) && !string.IsNullOrEmpty(param.FilterByEndDate))
            {
                try
                {
                    var splitStartDate = param.FilterByStartDate.Split(' ');
                    var splitEndDate = param.FilterByEndDate.Split(' ');
                    filteringStartDate = Convert.ToDateTime(splitStartDate[1] + " " + splitStartDate[2] + " " + splitStartDate[3]);
                    filteringEndDate = Convert.ToDateTime(splitEndDate[1] + " " + splitEndDate[2] + " " + splitEndDate[3]);
                    if (filteringStartDate == filteringEndDate)
                    {
                        filteringEndDate = ((DateTime)filteringStartDate).AddDays(1);
                    }
                }
                catch (Exception ex)
                {
                    filteringStartDate = Convert.ToDateTime(param.FilterByStartDate);
                    filteringEndDate = Convert.ToDateTime(param.FilterByEndDate);
                    if (filteringStartDate == filteringEndDate)
                    {
                        filteringEndDate = ((DateTime)filteringStartDate).AddDays(1);
                    }
                }
            }

            var userName = Thread.CurrentPrincipal.Identity.Name;
            var userId = _userInfoService.GetUserByName(userName).UserId;

            //Assign value in Object
            model.UserId = userId;
            model.IsMyAgenda = param.IsMyAgenda ?? false;
            model.EventStatusId = param.FilterByEventStatus;
            model.IsFeeRequired = param.FilterByPaidOrFree;
            model.IsSignUpRequired = param.FilterBySignUpRequired;
            model.IsPrivate = param.FilterByPersonalEvent;
            model.TimeZoneIdentifier = param.UserTimezone;
            model.SelectedTeam = param.SelectedTeam;
            model.OwnerOrganizationId = param.OrgId;
            model.StartDate = filteringStartDate;
            model.EndDate = filteringEndDate;
            model.SportsId = param.SportsId;
            model.ShowAll = true;
            model.SeasonIds = param.SeasonIds;
            model.IsEvaluation = param.FilterByEvaluation;
            model.ProgramType = param.ProgramType;

            var tasks = _taskService.GetEventProgramListExceptTryout(model);
            return tasks;
        }

        private void RescheduleEvent(EventSaveModel task, ref string msgType, ref string msgText)
        {
            var isEventDateChanged = false;
            var isEventTimeChanged = false;
            var isEventLocationChanged = false;
            var isEventTitleChanged = false;
            var eventPreviousTitle = "";
            var previousInvitees = new List<EventInviteesDetailModel>();
            var previousTeamMembers = new List<TeamMemberModel>();
            var user = _userInfoService.GetUserByName(Thread.CurrentPrincipal.Identity.Name);
            var actualEvent = _taskService.GetEventDetailById(task.EventMetaId, user.UserId, 0, task.EventTimeZone, false);
            if (actualEvent != null)
            {
                if (actualEvent.StartDate.ToShortDateString() != task.StartDate.Value.ToShortDateString() || actualEvent.EndDate.ToShortDateString() != task.EndDate.Value.ToShortDateString())
                    isEventDateChanged = true;
                if (actualEvent.StartDate.ToShortTimeString() != task.StartDate.Value.ToShortTimeString() || actualEvent.EndDate.ToShortTimeString() != task.EndDate.Value.ToShortTimeString())
                    isEventTimeChanged = true;
            }
            //assign to model
            var eventRescheduledModel = new EventRescheduledModel()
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
                        var newTeamMembers = new List<TeamMemberModel>();
                        if (actualEvent.IsTeamEvent)
                        {
                            teamMembers = _orgSeasonTeamService.GetTeamMember(actualEvent.SeasonTeamId ?? 0, user.UserId).ToList();
                            var previousTeamMembersId = previousTeamMembers.Select(x => x.UserId).ToList();
                            newTeamMembers = teamMembers.Where(x => !previousTeamMembersId.Contains(x.UserId)).ToList();
                        }

                        var eventModel = new EventDetailsViewModel()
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
                        var changedProperties = new EventChangedProperties()
                        {
                            DateChanged = isEventDateChanged,
                            TimeChanged = isEventTimeChanged,
                            LocationChanged = isEventLocationChanged,
                            TitleChanged = isEventTitleChanged
                        };

                        _notificationViewModelService.SendEventChangedNotification(eventModel, user, orgName, inviteesList, teamMembers, changedInformation, eventPreviousTitle, task.CustomNotificationMessage, string.Empty, false, changedProperties);

                        var unsubscribedUsers = _emailUnsubscribedService.GetEmailUnsubscribedUsers(eventModel.OwnerOrganizationId);

                        var teamMembersForEmail = teamMembers.Where(x => !unsubscribedUsers.Contains(x.UserId)).ToList();
                        //  var newTeamMembersForEmail = newTeamMembers.Where(x => !unsubscribedUsers.Contains(x.UserId)).ToList();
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

        [HttpGet]
        [Authorize]
        [Route("TryoutPlayerGet")]
        public async Task<HttpResponseMessage> TryoutPlayerGet([FromUri] TryoutPlayerListParamModel param)
        {
            var response = new CommonResponseModel();
            if (param == null)
            {
                response.IsError = true;
                response.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Invalid request." } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, response);
            }
            if (!ModelState.IsValid)
            {
                response.IsError = true;
                response.Message = CommonHelper.GetModelStateError(ModelState);
                return Request.CreateResponse(HttpStatusCode.BadRequest, response);
            }
            try
            {
                var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                var model = new TryoutPlayerModelGetInput
                {
                    RequestingUserId = user.UserId,
                    EventMetaId = param.EventMetaId ?? 0,
                    SportsId = param.SportsId ?? 0,
                    PositionIdList = param.PositionIdList,
                    SearchText = param.SearchText,
                    Field = param.Field,
                    Direction = param.Direction,
                    PageNumber = param.PageNumber ?? 1,
                    PageSize = param.PageSize ?? 20,
                    ShowAll = param.ShowAll ?? false,
                    RootUrl = UtilityHelpers.GetAppSettings("ApiURL"),
                    AllInvitees = param.AllInvitees ?? false,
                    TryoutAttendOnly = param.TryoutAttendOnly ?? false,
                    GraduationFrom = param.GraduationFrom ?? null,
                    GraduationTo = param.GraduationTo ?? null,
                    PlayerAgeFrom = param.PlayerAgeFrom ?? null,
                    PlayerAgeTo = param.PlayerAgeTo ?? null,
                };
                var data = _taskService.GetTryoutPlayer(model);
                if (data != null)
                {
                    response.IsError = false;
                    response.Message = new List<KeyValue>();
                    response.Data = data;
                    return Request.CreateResponse(HttpStatusCode.OK, response);
                }
                response.IsError = true;
                response.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Player not found." } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, response);
            }
            catch (Exception ex)
            {
                var errorResponse = new CommonResponseModel
                {
                    IsError = true,
                    Message = new List<KeyValue> { new KeyValue() { Key = "InnerException", Value = CommonHelper.ExceptionMessage() } }
                };
                ErrorSignal.FromCurrentContext().Raise(ex);
                return Request.CreateResponse(HttpStatusCode.BadRequest, errorResponse);
            }
        }

        [HttpGet]
        [Authorize]
        [Route("GetTryoutPlayerDetail/{id}")]
        public async Task<IHttpActionResult> GetTryoutPlayerDetail(int id)
        {
            try
            {
                var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                var data = _taskService.GetTryoutPlayerDetail(id, user.UserId, UtilityHelpers.GetAppSettings("ApiURL"));
                return Ok(data);
            }
            catch (Exception ex)
            {
                var modelStateDictionary = new ModelStateDictionary();
                modelStateDictionary.AddModelError("InnerException", CommonHelper.ExceptionMessage());
                ErrorSignal.FromCurrentContext().Raise(ex);
                return BadRequest(modelStateDictionary);
            }
        }

        [HttpPost]
        [Authorize]
        [Route("TryoutPlayerUpdate")]
        public async Task<IHttpActionResult> TryoutPlayerUpdate(TryoutPlayerModelUpdate model)
        {
            if (model == null || !ModelState.IsValid)
            {
                return BadRequest();
            }
            var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            model.RequestingUserId = user.UserId;
            var prevTryoutDetail = _taskService.GetTryoutPlayerDetail(model.TryoutId, user.UserId, UtilityHelpers.GetAppSettings("ApiURL"));
            _taskService.TryoutPlayerUpdate(ref model);
            if (model.MsgType == "OK")
            {
                var newTryoutDetail = _taskService.GetTryoutPlayerDetail(model.TryoutId, user.UserId, UtilityHelpers.GetAppSettings("ApiURL"));
                if (prevTryoutDetail != null && newTryoutDetail != null)
                {
                    if (prevTryoutDetail.ContractStatusId != newTryoutDetail.ContractStatusId)
                    {
                        // send contract changed notification to the tryout/user.
                        _notificationViewModelService.SendTryoutContractChangedNotif(newTryoutDetail, user);
                        // Start: Event mail notification when tryout contract status is changed and HasAttended is true
                        _queuedEmailViewModelService.SendEmailForTryoutContractChanged(newTryoutDetail, user);
                    }
                }
                return Ok();
            }
            ModelState.AddModelError("", model.MsgText);
            return BadRequest(ModelState);
        }

        [HttpGet]
        [Authorize]
        [Route("GetContractStatus/{type}")]
        public async Task<IHttpActionResult> GetContractStatus(string type)
        {
            return Ok(_taskService.GetContractStatus(type));
        }

        [HttpGet]
        [Authorize]
        [Route("CheckIfProgramTemplateExists/{eventMetaId}")]
        public async Task<IHttpActionResult> CheckIfProgramTemplateExists(int eventMetaId)
        {
            try
            {
                var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                var hasTemplate = _taskService.CheckIfProgramTemplateExists(eventMetaId, user.UserId);
                dynamic result = new ExpandoObject();
                result.HasTemplate = hasTemplate;
                return Ok(result);
            }
            catch (Exception ex)
            {
                var modelStateDictionary = new ModelStateDictionary();
                modelStateDictionary.AddModelError("InnerException", CommonHelper.ExceptionMessage());
                ErrorSignal.FromCurrentContext().Raise(ex);
                return BadRequest(modelStateDictionary);
            }
        }

        [HttpGet]
        [Authorize]
        [Route("CheckEventSettings/{eventMetaId}")]
        public async Task<HttpResponseMessage> CheckEventSettings(int eventMetaId)
        {
            var result = new CommonResponseModel();
            try
            {
                var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                var settings = _taskService.GetEventSettings(eventMetaId, user.UserId);
                if (settings != null)
                {
                    result.IsError = false;
                    result.Data = settings;
                    return Request.CreateResponse(HttpStatusCode.OK, result);
                }
                result.IsError = true;
                result.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Invalid request." } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, result);
            }
            catch (Exception ex)
            {
                result.IsError = true;
                result.Message = new List<KeyValue> { new KeyValue() { Key = "InnerException", Value = CommonHelper.ExceptionMessage() } };
                ErrorSignal.FromCurrentContext().Raise(ex);
                return Request.CreateResponse(HttpStatusCode.BadRequest, result);
            }
        }

        [HttpGet]
        [Authorize]
        [Route("GetTryoutProfessionalInfo/{id}/{programTemplateId}/{eventMetaId}")]
        public async Task<HttpResponseMessage> GetTryoutProfessionalInfo(int id, int programTemplateId = 0, int eventMetaId = 0)
        {
            try
            {
                var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                var result = new CommonResponseModel();
                bool readPermission = false, writePermission = false, deletePermission = false, isTemplateUsed = false;

                bool IsAdminOfEventOrg = false;
                if (eventMetaId > 0)
                {
                    _programBuilderService.CheckIsAdminOfEventOrg(user.UserId, eventMetaId, ref IsAdminOfEventOrg);
                }

                if (programTemplateId > 0)
                {
                    _programBuilderService.ProgramTemplateCheckPermission(programTemplateId, user.UserId, ref readPermission, ref writePermission, ref deletePermission, ref isTemplateUsed, user.UserId);

                }

                if (readPermission || IsAdminOfEventOrg)
                {
                    var data = _taskService.GetTryoutProfessionalInfo(id, user.UserId, UtilityHelpers.GetAppSettings("ApiURL"));

                    if (data != null)
                    {
                        result.IsError = false;
                        result.Message = new List<KeyValue>();
                        result.Data = data;
                        return Request.CreateResponse(HttpStatusCode.OK, result);
                    }
                }

                result.IsError = true;
                result.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Record doesn't exist or you do not have sufficient permission to view it." } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, result);
            }
            catch (Exception ex)
            {
                var modelStateDictionary = new ModelStateDictionary();
                modelStateDictionary.AddModelError("InnerException", CommonHelper.ExceptionMessage());
                ErrorSignal.FromCurrentContext().Raise(ex);
                var errorResult = new CommonResponseModel
                {
                    IsError = true,
                    Message = CommonHelper.GetModelStateError(modelStateDictionary)
                };
                return Request.CreateResponse(HttpStatusCode.BadRequest, errorResult);
            }
        }

        [HttpGet]
        [Authorize]
        [Route("GetPlayerExecuteInfo/{eventMetaId}/{userId}")]
        public async Task<HttpResponseMessage> GetPlayerExecuteInfo(int eventMetaId, int userId)
        {
            var response = new CommonResponseModel();
            try
            {
                var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                var id = _evaluationViewModelService.GetTryoutIdOfPlayer(eventMetaId, userId, user.UserId);
                if (id != null)
                {
                    response.IsError = false;
                    response.Message = new List<KeyValue>();
                    response.Data = _taskService.GetTryoutProfessionalInfo(id ?? 0, user.UserId, UtilityHelpers.GetAppSettings("ApiURL"));
                    return Request.CreateResponse(HttpStatusCode.OK, response);
                }
                response.IsError = true;
                response.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Player not found." } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, response);
            }
            catch (Exception ex)
            {
                response.IsError = true;
                response.Message = new List<KeyValue> { new KeyValue() { Key = "InnerException", Value = CommonHelper.ExceptionMessage() } };
                ErrorSignal.FromCurrentContext().Raise(ex);
                return Request.CreateResponse(HttpStatusCode.BadRequest, response);
            }
        }

        [HttpGet]
        [Authorize]
        [Route("GetPlayerExecuteInfoMV/{eventMetaId}/{userId?}")]
        public async Task<HttpResponseMessage> GetPlayerExecuteInfoMV(int eventMetaId, int userId = 0)
        {
            var response = new CommonResponseModel();
            try
            {
                var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                var playerUserId = userId > 0 ? userId : user.UserId;
                var id = _evaluationViewModelService.GetTryoutIdOfPlayer(eventMetaId, playerUserId, user.UserId);
                if (id != null)
                {

                    var geteventpaiddetails = _taskService.GetEventDetailById(eventMetaId, user.UserId, 0, "", true);
                    // dev eventmetaid=817487            kelly live eventmetaid=87148	   hamro LIVE eventmetaid = 90054
                    if (geteventpaiddetails != null && ( eventMetaId == 90054 || eventMetaId == 87148) && user.EditionCategoryId == 1 && geteventpaiddetails.PaymentStatusName != "Paid")
                    {
                        response.IsError = true;
                        response.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Event fee must be paid to view scores." } };
                        return Request.CreateResponse(HttpStatusCode.BadRequest, response);
                    }


                    response.IsError = false;
                    response.Message = new List<KeyValue>();
                    response.Data = _taskService.GetTryoutProfessionalInfo(id ?? 0, user.UserId, UtilityHelpers.GetAppSettings("ApiURL"));
                    return Request.CreateResponse(HttpStatusCode.OK, response);
                }
                response.IsError = true;
                response.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Player not found." } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, response);
            }
            catch (Exception ex)
            {
                response.IsError = true;
                response.Message = new List<KeyValue> { new KeyValue() { Key = "InnerException", Value = CommonHelper.ExceptionMessage() } };
                ErrorSignal.FromCurrentContext().Raise(ex);
                return Request.CreateResponse(HttpStatusCode.BadRequest, response);
            }
        }

        [HttpGet]
        [Authorize]
        [Route("GetPlayerEvaluationInfo/{tryoutId}/{activityGroupId}")]
        public async Task<HttpResponseMessage> GetPlayerEvaluationInfo(int tryoutId, int activityGroupId)
        {
            var result = new CommonResponseModel();
            try
            {
                var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                var evaluationResult = _taskService.GetPlayerEvaluationJson(tryoutId, activityGroupId, user.UserId, UtilityHelpers.GetAppSettings("ApiURL"));
                if (!string.IsNullOrEmpty(evaluationResult))
                {
                    var jsonObject = JsonConvert.DeserializeObject(evaluationResult);
                    result.IsError = false;
                    result.Data = jsonObject;
                    return Request.CreateResponse(HttpStatusCode.OK, result);
                }
                result.IsError = true;
                result.Message = new List<KeyValue> { new KeyValue { Value = "Input data is invalid or you don't have permission or Program Template is not linked to the event." } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, result);
            }
            catch (Exception ex)
            {
                var modelStateDictionary = new ModelStateDictionary();
                modelStateDictionary.AddModelError("InnerException", CommonHelper.ExceptionMessage());
                ErrorSignal.FromCurrentContext().Raise(ex);

                result.IsError = true;
                result.Message = new List<KeyValue> { new KeyValue { Value = "Input data is invalid or you don't have permission or Program Template is not linked to the event." } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, result);
            }
        }

        [HttpGet]
        [AllowAnonymous]
        [Route("GetPlayerEvaluationInfoByGuId/{userGuid}/{tryoutId}/{activityGroupId}")]
        public async Task<HttpResponseMessage> GetPlayerEvaluationInfoByGuId(Guid userGuid, int tryoutId, int activityGroupId)
        {
            var result = new GeneralResponseModel();
            try
            {
                var user = _userInfoService.Query(x => x.UserCode == userGuid).Select().FirstOrDefault();
                if (user == null)
                {
                    ModelState.AddModelError("", "Invalid  User Code");
                }


                var evaluationResult = _taskService.GetPlayerEvaluationJson(tryoutId, activityGroupId, user.UserId, UtilityHelpers.GetAppSettings("ApiURL"));
                if (!string.IsNullOrEmpty(evaluationResult))
                {
                    var jsonObject = JsonConvert.DeserializeObject(evaluationResult);
                    result.Error = false;
                    result.Message = "Data available";
                    result.Data = jsonObject;
                    return Request.CreateResponse(HttpStatusCode.OK, result);
                }
                result.Error = true;
                result.Message = "Input data is invalid or you don't have permission or Program Template is not linked to the event.";
                return Request.CreateResponse(HttpStatusCode.BadRequest, result);
            }
            catch (Exception ex)
            {
                var modelStateDictionary = new ModelStateDictionary();
                modelStateDictionary.AddModelError("InnerException", CommonHelper.ExceptionMessage());
                ErrorSignal.FromCurrentContext().Raise(ex);

                result.Error = true;
                result.Message = "Input data is invalid or you don't have permission or Program Template is not linked to the event.";
                return Request.CreateResponse(HttpStatusCode.BadRequest, result);
            }
        }

        [HttpGet]
        [Authorize]
        [Route("GetPlayerEvaluationResults/{tryoutId}")]
        public async Task<HttpResponseMessage> GetPlayerEvaluationResults(int tryoutId)
        {
            var result = new CommonResponseModel();
            try
            {
                var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                var evaluationResult = _evaluationViewModelService.GetPlayerEvaluationResults(tryoutId, user.UserId);
                if (evaluationResult.Count > 0)
                {
                    result.IsError = false;
                    result.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Data available" } };
                    result.Data = evaluationResult;
                    return Request.CreateResponse(HttpStatusCode.OK, result);
                }
                result.IsError = true;
                result.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Input data is invalid or you don't have permission or Program Template is not linked to the event." } };

                return Request.CreateResponse(HttpStatusCode.BadRequest, result);
            }
            catch (Exception ex)
            {
                var modelStateDictionary = new ModelStateDictionary();
                modelStateDictionary.AddModelError("InnerException", CommonHelper.ExceptionMessage());
                ErrorSignal.FromCurrentContext().Raise(ex);
                result.IsError = true;
                result.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Input data is invalid or you don't have permission or Program Template is not linked to the event." } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, result);
            }
        }

        [HttpGet]
        [Authorize]
        [Route("GetPlayerEvaluationResultsV2/{tryoutId}/{activityGroupId}")]
        public async Task<HttpResponseMessage> GetPlayerEvaluationResultsV2(int tryoutId, int activityGroupId = 0)
        {
            var result = new CommonResponseModel();
            try
            {
                var evaluationResult = _evaluationViewModelService.GetPlayerEvaluationDetail(tryoutId, activityGroupId);
                return Request.CreateResponse(HttpStatusCode.OK, evaluationResult);

            }
            catch (Exception ex)
            {
                var modelStateDictionary = new ModelStateDictionary();
                modelStateDictionary.AddModelError("InnerException", CommonHelper.ExceptionMessage());
                ErrorSignal.FromCurrentContext().Raise(ex);
                result.IsError = true;
                result.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Input data is invalid or you don't have permission or Program Template is not linked to the event." } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, result);
            }
        }
        [HttpPost]
        [Authorize]
        [Route("PlayerActivityMeasurementUpdate")]
        public async Task<HttpResponseMessage> PlayerActivityMeasurementUpdate(MeasurementActivityInputModel model)
        {
            if (model == null || !ModelState.IsValid)
            {
                var errorresult = new CommonResponseModel
                {
                    IsError = true,
                    Message = CommonHelper.GetModelStateError(ModelState)
                };
                return Request.CreateResponse(HttpStatusCode.BadRequest, errorresult);
            }
            var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            string msgType = "", msgText = "";
            try
            {
                _taskService.PlayerActivityMeasurementUpdate(user.UserId, model.TryoutId, model.ActivityMeasurementXml, model.ActivityNote, ref msgType, ref msgText);
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(model)));

            }


            var result = new CommonResponseModel();
            if (msgType == "OK")
            {
                result.IsError = false;
                result.Message = new List<KeyValue>();
                return Request.CreateResponse(HttpStatusCode.OK, result);
            }
            if (msgText == null)
                CommonHelper.ExceptionMessage();
            result.IsError = true;
            result.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = msgText } };
            return Request.CreateResponse(HttpStatusCode.BadRequest, result);
        }

        [HttpGet]
        [Authorize]
        [Route("GetPlayerLatestEvaluation")]
        public async Task<IHttpActionResult> GetPlayerLatestEvaluation([FromUri] string UserTimezone)
        {
            var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            var data = _taskService.GetPlayerLatestEvaluation(user.UserId, user.UserId, true, UserTimezone);
            var result = new GeneralResponseModel();
            if (data == null)
            {
                result.Error = true;
                result.Message = "No data";
            }
            else
            {
                result.Error = false;
                result.Message = "Data available";
            }
            result.Data = data;
            return Ok(result);
        }

        [HttpGet]
        [Authorize]
        [Route("GetPlayerEvaluationList")]
       // [CacheOutput(ClientTimeSpan = 90)] -- Commented because Coach can frequently search events evaluations on player public profile with Search feature
        public async Task<HttpResponseMessage> GetPlayerEvaluationList([FromUri] PlayerEvaluationListParamModel model)
        {
            if (!ModelState.IsValid)
            {
                var errorResult = new CommonResponseModel
                {
                    IsError = true,
                    Message = CommonHelper.GetModelStateError(ModelState)
                };
                //var errorResult = new GeneralResponseModel()
                //{
                //    Error = true,
                //    Message = "Invalid request"
                //};
                Request.CreateResponse(HttpStatusCode.BadRequest, errorResult);
            }

            //  var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            var userid = model.UserId;
            if (userid == null || userid <= 0)
                userid = CommonHelper.ReqUserId();

            var checkplayerorcoach = _userInfoService.GetUserById(CommonHelper.ReqUserId());
            var spInput = new PlayerEval_SpInput
            {
                UserId = Convert.ToInt32(userid),
                RequestingUserId = CommonHelper.ReqUserId(),
                IsOffered = false,
                TimeZone = model.UserTimezone,
                PageNumber = model.PageNumber ?? 1,
                PageSize = model.PageSize ?? 10,
                MsgType = "",
                MsgText = "",
                OrganizationId = model.OrgId ?? 0,
                SportsId = model.SportsId ?? 0,
                StartDate = model.StartDate,
                EndDate = model.EndDate,
                SearchText = model.SearchText ?? "",
                Field = model.Field ?? "",
                Dir = model.Dir ?? "",
                ShowAll = model.ShowAll ?? false,
                ShowDeleted = false
            };
            var data = _taskService.GetPlayerEvaluationList(ref spInput);

            // dev eventmetaid=817487            kelly live eventmetaid=87148				hamro LIVE eventmetaid = 90054

            PlayerLatestEvaluationModel itemToRemove = data.PlayerLatestEvaluationModel.SingleOrDefault(r => r.EventMetaId == 87148);
            if (itemToRemove != null && checkplayerorcoach.EditionCategoryId == 1)
            {
                // check if player has paid for this event, if not paid then remove
                string PaymentStatusName = string.Empty;
                _taskService.GetPaymentStatusOfEventByUserId(CommonHelper.ReqUserId(), 87148, ref PaymentStatusName);
                if(PaymentStatusName != "Paid")
                    data.PlayerLatestEvaluationModel.Remove(itemToRemove);
            }

            // var result = new GeneralResponseModel();
            var result = new CommonResponseModel();
            if (spInput.MsgType != "OK")
            {
                result.IsError = true;
                result.Message = new List<KeyValue> { new KeyValue { Value = spInput.MsgText } };
            }
            else
            {
                result.IsError = false;
                //result.Message = "Data available";
            }
            result.Data = data;
            return Request.CreateResponse(HttpStatusCode.OK, result);
        }

        [HttpGet]
        [Authorize]
        [Route("GetPlayerSurveyList")]
        public async Task<HttpResponseMessage> GetPlayerSurveyList([FromUri] PlayerSurveyListParamModel model)
        {
            if (!ModelState.IsValid)
            {
                var errorResult = new CommonResponseModel
                {
                    IsError = true,
                    Message = CommonHelper.GetModelStateError(ModelState)
                };
                Request.CreateResponse(HttpStatusCode.BadRequest, errorResult);
            }

            var result = new CommonResponseModel();
            var userid = model.UserId;
            if (userid == null || userid <= 0)
            {
                result.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Invalid Player." } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, result);
            }

            var spInput = new PlayerSurvey_SpInput
            {
                UserId = Convert.ToInt32(userid),
                TimeZone = model.UserTimezone,
                PageNumber = model.PageNumber ?? 1,
                PageSize = model.PageSize ?? 10,
                MsgType = "",
                MsgText = "",
                OrganizationId = model.OrgId ?? 0,
                SportsId = model.SportsId ?? 0,
                StartDate = model.StartDate,
                EndDate = model.EndDate,
                SearchText = model.SearchText ?? "",
                Field = model.Field ?? "",
                Dir = model.Dir ?? "",
                ShowAll = model.ShowAll ?? false
            };
            var data = _taskService.GetPlayerSurveyList(ref spInput);

            if (spInput.MsgType != "OK")
            {
                result.IsError = true;
                result.Message = new List<KeyValue> { new KeyValue { Value = spInput.MsgText } };
            }
            else
            {
                result.IsError = false;
                //result.Message = "Data available";
            }
            result.Data = data;
            return Request.CreateResponse(HttpStatusCode.OK, result);
        }

        [HttpGet]
        [AllowAnonymous]
        [Route("GetPlayerSurveyListByGuid")]
        public async Task<HttpResponseMessage> GetPlayerSurveyListByGuid([FromUri] PlayerSurveyListParamModel model)
        {
            var user = _userInfoService.Query(x => x.UserCode == model.Guid).Select().FirstOrDefault();

            if (user == null)
            {
                ModelState.AddModelError("", "Invalid User Code");
            }

            if (!ModelState.IsValid)
            {
                var errorResult = new CommonResponseModel
                {
                    IsError = true,
                    Message = CommonHelper.GetModelStateError(ModelState)
                };
                Request.CreateResponse(HttpStatusCode.BadRequest, errorResult);
            }

            var result = new CommonResponseModel();
            var userid = user.UserId;
            if (userid <= 0)
            {
                result.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Invalid Player." } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, result);
            }

            var spInput = new PlayerSurvey_SpInput
            {
                UserId = Convert.ToInt32(userid),
                TimeZone = model.UserTimezone,
                PageNumber = model.PageNumber ?? 1,
                PageSize = model.PageSize ?? 10,
                MsgType = "",
                MsgText = "",
                OrganizationId = model.OrgId ?? 0,
                SportsId = model.SportsId ?? 0,
                StartDate = model.StartDate,
                EndDate = model.EndDate,
                SearchText = model.SearchText ?? "",
                Field = model.Field ?? "",
                Dir = model.Dir ?? "",
                ShowAll = model.ShowAll ?? false
            };
            var data = _taskService.GetPlayerSurveyList(ref spInput);

            if (spInput.MsgType != "OK")
            {
                result.IsError = true;
                result.Message = new List<KeyValue> { new KeyValue { Value = spInput.MsgText } };
            }
            else
            {
                result.IsError = false;
                //result.Message = "Data available";
            }
            result.Data = data;
            return Request.CreateResponse(HttpStatusCode.OK, result);
        }

        [HttpGet]
        [Authorize]
        [Route("GetPlayerEvaluationListByUserName")]
        public async Task<HttpResponseMessage> GetPlayerEvaluationListByUserName([FromUri] EvaluationListByUserNameParamModel model)
        {
            var returnModel = new CommonResponseModel();
            if (model == null)
            {
                returnModel.IsError = true;
                ModelState.AddModelError("", "Invalid  Request");
                returnModel.Message = CommonHelper.GetModelStateError(ModelState);
                return Request.CreateResponse(HttpStatusCode.BadRequest, returnModel);
            }
            var username = model.UserName;
            var user = await _userManager.FindByNameAsync(username);
            if (user == null)
            {
                ModelState.AddModelError("", "Invalid  UserName");
            }

            if (!ModelState.IsValid)
            {
                returnModel.IsError = true;
                returnModel.Message = CommonHelper.GetModelStateError(ModelState);
                return Request.CreateResponse(HttpStatusCode.BadRequest, returnModel);
            }

            var reqUser = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);

            var spInput = new PlayerEval_SpInput
            {
                UserId = user.UserId,
                RequestingUserId = reqUser.UserId,
                IsOffered = false,
                TimeZone = model.UserTimezone,
                PageNumber = model.PageNumber ?? 1,
                PageSize = model.PageSize ?? 10,
                MsgType = "",
                MsgText = "",
                OrganizationId = model.OrgId ?? 0,
                SportsId = model.SportsId ?? 0,
                StartDate = model.StartDate,
                EndDate = model.EndDate,
                SearchText = model.SearchText ?? "",
                Field = model.Field ?? "",
                Dir = model.Dir ?? "",
                ShowAll = model.ShowAll ?? false,
                ShowDeleted = false
            };

            var data = _taskService.GetPlayerEvaluationList(ref spInput);
            if (spInput.MsgType != "OK")
            {
                returnModel.IsError = true;
                returnModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = spInput.MsgText } };
            }
            else
            {
                returnModel.IsError = false;
            }
            returnModel.Data = data;
            return Request.CreateResponse(HttpStatusCode.OK, returnModel);
        }

        [HttpGet]
        [AllowAnonymous]
        [Route("GetPlayerEvaluationListByGuid")]
        public async Task<HttpResponseMessage> GetPlayerEvaluationListByGuid([FromUri] EvaluationListByUserNameParamModel model)
        {
            var returnModel = new CommonResponseModel();
            if (model == null)
            {
                returnModel.IsError = true;
                ModelState.AddModelError("", "Invalid  Request");
                returnModel.Message = CommonHelper.GetModelStateError(ModelState);
                return Request.CreateResponse(HttpStatusCode.BadRequest, returnModel);
            }

            // Public access
            var user = _userInfoService.Query(x => x.UserCode == model.Guid).Select().FirstOrDefault();
            if (user == null)
            {
                ModelState.AddModelError("", "Invalid  User Code");
            }

            if (!ModelState.IsValid)
            {
                returnModel = new CommonResponseModel()
                {
                    IsError = true,
                    Message = CommonHelper.GetModelStateError(ModelState)
                };
                return Request.CreateResponse(HttpStatusCode.BadRequest, returnModel);
            }

            var spInput = new PlayerEval_SpInput
            {
                UserId = user.UserId,
                RequestingUserId = user.UserId,
                IsOffered = false,
                TimeZone = model.UserTimezone,
                PageNumber = model.PageNumber ?? 1,
                PageSize = model.PageSize ?? 10,
                MsgType = "",
                MsgText = "",
                OrganizationId = model.OrgId ?? 0,
                SportsId = model.SportsId ?? 0,
                StartDate = model.StartDate,
                EndDate = model.EndDate,
                SearchText = model.SearchText ?? "",
                Field = model.Field ?? "",
                Dir = model.Dir ?? "",
                ShowAll = model.ShowAll ?? false,
                ShowDeleted = false
            };

            var data = _taskService.GetPlayerEvaluationList(ref spInput);
            var result = new GeneralResponseModel();
            if (spInput.MsgType != "OK")
            {
                result.Error = true;
                result.Message = spInput.MsgText;
            }
            else
            {
                result.Error = false;
                result.Message = "Data available";
            }
            result.Data = data;
            return Request.CreateResponse(HttpStatusCode.OK, result);
        }

        [HttpGet]
        [Authorize]
        [Route("GetPlayerEvaluationListByPlayerId")]
        public async Task<HttpResponseMessage> GetPlayerEvaluationListByPlayerId([FromUri] EvaluationListByPlayerIdParamModel model)
        {
            if (!ModelState.IsValid)
            {
                var errorResult = new GeneralResponseModel()
                {
                    Error = true,
                    Message = "Invalid request"
                };
                Request.CreateResponse(HttpStatusCode.BadRequest, errorResult);
            }
            var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);

            var spInput = new PlayerEval_SpInput
            {
                UserId = model.PlayerId ?? 0,
                RequestingUserId = user.UserId,
                IsOffered = false,
                TimeZone = model.UserTimezone,
                PageNumber = model.PageNumber ?? 1,
                PageSize = model.PageSize ?? 10,
                MsgType = "",
                MsgText = "",
                OrganizationId = model.OrgId ?? 0,
                SportsId = model.SportsId ?? 0,
                StartDate = model.StartDate,
                EndDate = model.EndDate,
                SearchText = model.SearchText ?? "",
                Field = model.Field ?? "",
                Dir = model.Dir ?? "",
                ShowAll = model.ShowAll ?? false,
                ShowDeleted = false
            };

            var data = _taskService.GetPlayerEvaluationList(ref spInput);

            //var data = _taskService.GetPlayerEvaluationList(user.UserId, model.PlayerId ?? 0, true, model.UserTimezone, model.PageNumber ?? 1, model.PageSize ?? 10, ref  msgType, ref msgText, model.OrgId ?? 0, model.SportsId ?? 0);
            var result = new GeneralResponseModel();
            if (spInput.MsgType != "OK")
            {
                result.Error = true;
                result.Message = spInput.MsgText;
            }
            else
            {
                result.Error = false;
                result.Message = "Data available";
            }
            result.Data = data;
            return Request.CreateResponse(HttpStatusCode.OK, result);
        }

        [HttpPost]
        [Authorize]
        [Route("DeleteTryoutPlayer/{tryoutId}")]
        public async Task<HttpResponseMessage> DeleteTryoutPlayer(int tryoutId)
        {
            var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            string msgText = "";
            string msgType = "";
            try
            {
                _taskService.TryoutPlayerDelete(user.UserId, tryoutId, ref msgType, ref msgText);
                if (msgType == "OK")
                {
                    var result = new CommonResponseModel { IsError = false, Message = new List<KeyValue>() };
                    return Request.CreateResponse(HttpStatusCode.OK, result);
                }
                ModelState.AddModelError("", msgText);
                var errorResult = new CommonResponseModel
                {
                    IsError = true,
                    Message = new List<KeyValue> { new KeyValue() { Key = "InnerException", Value = msgText } }
                };
                ErrorSignal.FromCurrentContext().Raise(new Exception(msgText));
                return Request.CreateResponse(HttpStatusCode.BadRequest, errorResult);
            }
            catch (Exception ex)
            {
                var exceptionResult = new CommonResponseModel
                {
                    IsError = true,
                    Message = new List<KeyValue> { new KeyValue() { Key = "InnerException", Value = CommonHelper.ExceptionMessage() } }
                };
                ErrorSignal.FromCurrentContext().Raise(ex);
                return Request.CreateResponse(HttpStatusCode.BadRequest, exceptionResult);
            }

        }

        [HttpPost]
        [Authorize]
        [Route("SetEvaluationComplete/{tryoutId}/{isComplete}/{userId?}")]
        public async Task<HttpResponseMessage> SetEvaluationComplete(int tryoutId, bool isComplete, int? userId = 0)
        {
            var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            var requestingUserId = user.UserId;
            var _userId = user.UserId;
            if (userId != null && userId > 0)
            {
                _userId = userId ?? 0;
                user = _userInfoService.GetUserById(userId ?? 0);
            }
            var msgText = "";
            var msgType = "";
            try
            {
                var completedDate = _taskService.SetPlayerActivityMeasurementComplete(requestingUserId, tryoutId, isComplete, ref msgType, ref msgText, _userId);
                if (msgType == "OK")
                {
                    if (isComplete)
                    {
                        var eventInfo = _taskService.GetTryoutPlayerDataForNotification(tryoutId, _userId);
                        if (eventInfo != null)
                        {
                            _notificationViewModelService.SendProgramCompletedNotif(eventInfo, user);
                        }
                        else
                        {
                            ErrorSignal.FromCurrentContext().Raise(new Exception("EventInfo not found in program execution setting complete for tryoutId:" + tryoutId + " and requestingUserId:" + user.UserId));
                        }
                    }
                    var result = new CommonResponseModel
                    {
                        IsError = false,
                        Message = new List<KeyValue>(),
                        Data = completedDate
                    };
                    return Request.CreateResponse(HttpStatusCode.OK, result);
                }
                ModelState.AddModelError("", msgText);
                var errorResult = new CommonResponseModel
                {
                    IsError = true,
                    Message = new List<KeyValue> { new KeyValue() { Key = "InnerException", Value = msgText } }
                };
                ErrorSignal.FromCurrentContext().Raise(new Exception(msgText));
                return Request.CreateResponse(HttpStatusCode.BadRequest, errorResult);
            }
            catch (Exception ex)
            {
                var exceptionResult = new CommonResponseModel
                {
                    IsError = true,
                    Message = new List<KeyValue> { new KeyValue() { Key = "InnerException", Value = CommonHelper.ExceptionMessage() } }
                };
                ErrorSignal.FromCurrentContext().Raise(ex);
                return Request.CreateResponse(HttpStatusCode.BadRequest, exceptionResult);
            }

        }

        [HttpDelete]
        [Authorize]
        [Route("PlayerActivityMeasurementDelete/{tryoutId}/{pbTemplateActivityId}/{activitySetId}")]
        public async Task<HttpResponseMessage> PlayerActivityMeasurementDelete(int tryoutId, int pbTemplateActivityId, int activitySetId = 0)
        {
            var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            var msgText = "";
            var msgType = "";
            try
            {
                _taskService.PlayerActivityMeasurementDelete(user.UserId, tryoutId, pbTemplateActivityId, activitySetId, ref msgType, ref msgText);
                if (msgType == "OK")
                {
                    var result = new CommonResponseModel
                    {
                        IsError = false,
                        Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Success" } }
                    };
                    return Request.CreateResponse(HttpStatusCode.OK, result);
                }

                var errorResult = new CommonResponseModel
                {
                    IsError = true,
                    Message = new List<KeyValue> { new KeyValue() { Key = msgType, Value = msgText } }
                };
                ErrorSignal.FromCurrentContext().Raise(new Exception(msgText));
                return Request.CreateResponse(HttpStatusCode.BadRequest, errorResult);
            }
            catch (Exception ex)
            {
                var exceptionResult = new CommonResponseModel
                {
                    IsError = true,
                    Message = new List<KeyValue> { new KeyValue() { Key = "InnerException", Value = CommonHelper.ExceptionMessage() } }
                };
                ErrorSignal.FromCurrentContext().Raise(ex);
                return Request.CreateResponse(HttpStatusCode.BadRequest, exceptionResult);
            }

        }


        [HttpDelete]
        [Authorize]
        [Route("PlayerActivityMeasurementDeleteUseSetFalseCase/{tryoutId}/{pbTemplateActivityId}")]
        public async Task<HttpResponseMessage> PlayerActivityMeasurementDeleteUseSetFalseCase(int tryoutId, int pbTemplateActivityId)
        {
            var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            var msgText = "";
            var msgType = "";
            try
            {
                _taskService.PlayerActivityMeasurementDeleteUseSetFalse(user.UserId, tryoutId, pbTemplateActivityId, ref msgType, ref msgText);
                if (msgType == "OK")
                {
                    var result = new CommonResponseModel
                    {
                        IsError = false,
                        Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Success" } }
                    };
                    return Request.CreateResponse(HttpStatusCode.OK, result);
                }

                var errorResult = new CommonResponseModel
                {
                    IsError = true,
                    Message = new List<KeyValue> { new KeyValue() { Key = msgType, Value = msgText } }
                };
                ErrorSignal.FromCurrentContext().Raise(new Exception(msgText));
                return Request.CreateResponse(HttpStatusCode.BadRequest, errorResult);
            }
            catch (Exception ex)
            {
                var exceptionResult = new CommonResponseModel
                {
                    IsError = true,
                    Message = new List<KeyValue> { new KeyValue() { Key = "InnerException", Value = CommonHelper.ExceptionMessage() } }
                };
                ErrorSignal.FromCurrentContext().Raise(ex);
                return Request.CreateResponse(HttpStatusCode.BadRequest, exceptionResult);
            }

        }

        [HttpPost]
        [Authorize]
        [Route("SetProgramSkip/{tryoutId}/{skip}")]
        public async Task<HttpResponseMessage> SetProgramSkip(int tryoutId, bool skip)
        {
            var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            var msgText = "";
            var msgType = "";
            try
            {
                _taskService.SetPlayerProgramSkip(user.UserId, tryoutId, skip, ref msgType, ref msgText);
                if (msgType == "OK")
                {
                    var result = new CommonResponseModel
                    {
                        IsError = false,
                        Message = new List<KeyValue>()
                    };
                    return Request.CreateResponse(HttpStatusCode.OK, result);
                }
                ModelState.AddModelError("", msgText);
                var errorResult = new CommonResponseModel
                {
                    IsError = true,
                    Message = new List<KeyValue> { new KeyValue() { Key = "", Value = msgText } }
                };
                ErrorSignal.FromCurrentContext().Raise(new Exception(msgText));
                return Request.CreateResponse(HttpStatusCode.BadRequest, errorResult);
            }
            catch (Exception ex)
            {
                var exceptionResult = new CommonResponseModel
                {
                    IsError = true,
                    Message = new List<KeyValue> { new KeyValue() { Key = "", Value = CommonHelper.ExceptionMessage() } }
                };
                ErrorSignal.FromCurrentContext().Raise(ex);
                return Request.CreateResponse(HttpStatusCode.BadRequest, exceptionResult);
            }
        }

        [HttpPost]
        [Authorize]
        [Route("SetActivitySkip/{tryoutId}/{pbTemplateActivityId}/{skip}/{userId?}")]
        public async Task<HttpResponseMessage> SetActivitySkip(int tryoutId, int pbTemplateActivityId, bool skip, int? userId = 0)
        {
            var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            var _userId = user.UserId;

            if (userId != null && userId > 0)
            {
                _userId = userId ?? 0;
            }

            var msgText = "";
            var msgType = "";
            try
            {
                var actionType = "";
                if (skip == true)
                {
                    actionType = "ADD";
                }
                else
                {
                    actionType = "DELETE";
                }

                _taskService.SetPlayerActivitySkip(user.UserId, tryoutId, pbTemplateActivityId, actionType, ref msgType, ref msgText, _userId);
                if (msgType == "OK")
                {
                    var result = new CommonResponseModel
                    {
                        IsError = false,
                        Message = new List<KeyValue>()
                    };
                    return Request.CreateResponse(HttpStatusCode.OK, result);
                }
                ModelState.AddModelError("", msgText);
                var errorResult = new CommonResponseModel
                {
                    IsError = true,
                    Message = new List<KeyValue> { new KeyValue() { Key = "", Value = msgText } }
                };
                ErrorSignal.FromCurrentContext().Raise(new Exception(msgText));
                return Request.CreateResponse(HttpStatusCode.BadRequest, errorResult);
            }
            catch (Exception ex)
            {
                var exceptionResult = new CommonResponseModel
                {
                    IsError = true,
                    Message = new List<KeyValue> { new KeyValue() { Key = "", Value = CommonHelper.ExceptionMessage() } }
                };
                ErrorSignal.FromCurrentContext().Raise(ex);
                return Request.CreateResponse(HttpStatusCode.BadRequest, exceptionResult);
            }
        }

        [HttpPost]
        [Authorize]
        [Route("PlayerActivitySetAsComplete/{tryoutId}/{pbTemplateActivityId}/{isComplete}/{userId?}")]
        public async Task<HttpResponseMessage> PlayerActivitySetAsComplete(int tryoutId, int pbTemplateActivityId, bool isComplete, int? userId = 0)
        {
            var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            var requestingUserId = user.UserId;
            var _userId = user.UserId;
            if (userId != null && userId > 0)
            {
                _userId = userId ?? 0;
            }
            var msgText = "";
            var msgType = "";
            try
            {
                _taskService.PlayerActivitySetAsComplete(requestingUserId, tryoutId, pbTemplateActivityId, isComplete, ref msgType, ref msgText, _userId);
                if (msgType == "OK")
                {
                    var result = new CommonResponseModel
                    {
                        IsError = false,
                        Message = new List<KeyValue>()
                    };
                    return Request.CreateResponse(HttpStatusCode.OK, result);
                }
                ModelState.AddModelError("", msgText);
                var errorResult = new CommonResponseModel
                {
                    IsError = true,
                    Message = new List<KeyValue> { new KeyValue() { Key = "", Value = msgText } }
                };
                ErrorSignal.FromCurrentContext().Raise(new Exception(msgText));
                return Request.CreateResponse(HttpStatusCode.BadRequest, errorResult);
            }
            catch (Exception ex)
            {
                var exceptionResult = new CommonResponseModel
                {
                    IsError = true,
                    Message = new List<KeyValue> { new KeyValue() { Key = "", Value = CommonHelper.ExceptionMessage() } }
                };
                ErrorSignal.FromCurrentContext().Raise(ex);
                return Request.CreateResponse(HttpStatusCode.BadRequest, exceptionResult);
            }

        }

        [HttpPost]
        [Authorize]
        [Route("PlayerActivityGroupSetAsComplete/{tryoutId}/{activityGroupId}/{isComplete}/{userId?}")]
        public async Task<HttpResponseMessage> PlayerActivityGroupSetAsComplete(int tryoutId, int activityGroupId, bool isComplete, int? userId = 0)
        {
            var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            var requestingUserId = user.UserId;
            var _userId = user.UserId;
            if (userId != null && userId > 0)
            {
                _userId = userId ?? 0;
            }
            var msgText = "";
            var msgType = "";
            try
            {
                _taskService.PlayerActivityGroupSetAsComplete(requestingUserId, tryoutId, activityGroupId, isComplete, ref msgType, ref msgText, _userId);
                if (msgType == "OK")
                {
                    var result = new CommonResponseModel
                    {
                        IsError = false,
                        Message = new List<KeyValue>()
                    };
                    return Request.CreateResponse(HttpStatusCode.OK, result);
                }
                ModelState.AddModelError("", msgText);
                var errorResult = new CommonResponseModel
                {
                    IsError = true,
                    Message = new List<KeyValue> { new KeyValue() { Key = "", Value = msgText } }
                };
                ErrorSignal.FromCurrentContext().Raise(new Exception(msgText));
                return Request.CreateResponse(HttpStatusCode.BadRequest, errorResult);
            }
            catch (Exception ex)
            {
                var exceptionResult = new CommonResponseModel
                {
                    IsError = true,
                    Message = new List<KeyValue> { new KeyValue() { Key = "", Value = CommonHelper.ExceptionMessage() } }
                };
                ErrorSignal.FromCurrentContext().Raise(ex);
                return Request.CreateResponse(HttpStatusCode.BadRequest, exceptionResult);
            }

        }
        [HttpGet]
        [Authorize]
        [Route("GetPlayerEvaluationByPBTemplateActivityid")]
        public async Task<HttpResponseMessage> GetPlayerEvaluationByPBTemplateActivityid([FromUri] PlayerEvaluationByActivityIdInputViewModel model)
        {
            var result = new GeneralResponseModel();

            try
            {
                var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                var evaluationResult = "";
                var input = new PlayerEvaluationByActivityIdInputModel();
                input.ActivityId = model.ActivityId;
                input.TryoutId = model.TryoutId;
                input.PBTemplateActivityid = model.PBTemplateActivityid;
                input.RequestingUserId = user.UserId;
                input.RootUrl = CommonHelper.GetApiRootUrl();
                _taskService.GetPlayerEvaluationByActivityIdJson(ref input);
                if (!string.IsNullOrEmpty(input.EvaluationOutput))
                    evaluationResult = input.EvaluationOutput;
                if (!string.IsNullOrEmpty(evaluationResult))
                {
                    var jsonObject = JsonConvert.DeserializeObject(evaluationResult);
                    result.Error = false;
                    result.Message = "Data available";
                    result.Data = jsonObject;
                    return Request.CreateResponse(HttpStatusCode.OK, result);
                }
                result.Error = true;
                result.Message = "Input data is invalid or you don't have permission or Program Template is not linked to the event.";
                return Request.CreateResponse(HttpStatusCode.BadRequest, result);
            }
            catch (Exception ex)
            {
                var modelStateDictionary = new ModelStateDictionary();
                modelStateDictionary.AddModelError("InnerException", CommonHelper.ExceptionMessage());
                ErrorSignal.FromCurrentContext().Raise(ex);

                result.Error = true;
                result.Message = "Input data is invalid or you don't have permission or Program Template is not linked to the event.";
                return Request.CreateResponse(HttpStatusCode.BadRequest, result);
            }
        }


        [HttpGet]
        [Authorize]
        [Route("GetPlayerEvaluationByActivityId/{tryoutId}/{activityId?}/{pbTemplateActivityId?}/{userId?}")]
        public async Task<HttpResponseMessage> GetPlayerEvaluationByPBTemplateActivityId(int tryoutId, int activityId = 0, int pbTemplateActivityId = 0, int? userId = 0)
        {
            var result = new GeneralResponseModel();

            try
            {
                var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                var evaluationResult = "";
                var input = new PlayerEvaluationByActivityIdInputModel();
                input.ActivityId = activityId;
                input.PBTemplateActivityid = pbTemplateActivityId;
                input.TryoutId = tryoutId;
                input.RequestingUserId = (userId != null && userId > 0) ? userId : user.UserId;
                input.RootUrl = CommonHelper.GetApiRootUrl();
                _taskService.GetPlayerEvaluationByActivityIdJson(ref input);
                if (!string.IsNullOrEmpty(input.EvaluationOutput))
                    evaluationResult = input.EvaluationOutput;
                if (!string.IsNullOrEmpty(evaluationResult))
                {
                    var jsonObject = JsonConvert.DeserializeObject(evaluationResult);
                    result.Error = false;
                    result.Message = "Data available";
                    result.Data = jsonObject;
                    return Request.CreateResponse(HttpStatusCode.OK, result);
                }
                result.Error = true;
                result.Message = "Input data is invalid or you don't have permission or Program Template is not linked to the event.";
                return Request.CreateResponse(HttpStatusCode.BadRequest, result);
            }
            catch (Exception ex)
            {
                var modelStateDictionary = new ModelStateDictionary();
                modelStateDictionary.AddModelError("InnerException", CommonHelper.ExceptionMessage());
                ErrorSignal.FromCurrentContext().Raise(ex);

                result.Error = true;
                result.Message = "Input data is invalid or you don't have permission or Program Template is not linked to the event.";
                return Request.CreateResponse(HttpStatusCode.BadRequest, result);
            }
        }

        #endregion

        #region Delete Event Evaluations

        [HttpDelete]
        [Route("DeleteEventEvaluations/{id}/{sendNotify}/{unSubscribeFlage}/{deleteAllIndividualEvents}")]
        public async Task<HttpResponseMessage> DeleteEventEvaluations(Int64 id, bool sendNotify, bool unSubscribeFlage, bool deleteAllIndividualEvents)
        {
            //Use following to get the timezone
            //var timeZone = request.UserTimezone;
            const string actionType = "DELETE";
            var user = _userInfoService.GetUserByName(Thread.CurrentPrincipal.Identity.Name);
            var userId = user.UserId;
            string msgType = "", msgText = "", returnPrimaryId = "";
            try
            {
                var actualEvent = _taskService.GetEventDetailById(id, user.UserId, 0, "", false);
                if (actualEvent == null)
                {
                    ModelState.AddModelError("", "Event not found");
                    var errorresult = new CommonResponseModel
                    {
                        IsError = true,
                        Message = CommonHelper.GetModelStateError(ModelState)
                    };
                    return Request.CreateResponse(HttpStatusCode.BadRequest, errorresult);
                }
                var inviteesList = _taskService.GetEventInviteesDetails(id, user.UserId).ToList();
                var teamMembers = new List<TeamMemberModel>();

                var model = new EventSaveInputModel
                {
                    ActionType = actionType,
                    EventMetaId = actualEvent.EventMetaId,
                    RequestingUserId = userId,
                    UnSubscribeFlag = unSubscribeFlage,
                    DeleteAllIndividualEvents = deleteAllIndividualEvents
                };
                var returnGuid = string.Empty;
                _taskService.SaveProgramEvent(model, ref msgType, ref msgText, ref returnPrimaryId, ref returnGuid);

                var result = new CommonResponseModel();
                if (msgType == "OK")
                {
                    if (sendNotify)
                    {
                        // Send notification to all event attendees that event has been deleted. Code= CAL0011
                        _notificationViewModelService.SendEventDeletedNotification(actualEvent.EventTitle, user, inviteesList, teamMembers);
                        // Start: Event mail notification when event is deleted
                        var unsubscribedUsers = _emailUnsubscribedService.GetEmailUnsubscribedUsers(actualEvent.OwnerOrganizationId);
                        var inviteesListForEmail = inviteesList.Where(x => !unsubscribedUsers.Contains(x.UserId)).ToList();
                        var teamMembersForEmail = teamMembers.Where(x => !unsubscribedUsers.Contains(x.UserId)).ToList();
                        var organization = _orgInfoService.GetById(actualEvent.OwnerOrganizationId);
                        var orgName = string.Empty;
                        if (organization != null)
                        {
                            orgName = organization.OrganizationName;
                        }
                        _queuedEmailViewModelService.SendEmailForEventDeleted(actualEvent, user, orgName, inviteesListForEmail, teamMembersForEmail);
                    }

                    result.IsError = false;
                    result.Message = new List<KeyValue>();
                    return Request.CreateResponse(HttpStatusCode.OK, result);
                }
                result.IsError = true;
                result.Message = new List<KeyValue> { new KeyValue() { Key = "InnerException", Value = msgText } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, result);
            }
            catch (Exception ex)
            {
                var result = new CommonResponseModel
                {
                    IsError = true,
                    Message = new List<KeyValue> { new KeyValue() { Key = "InnerException", Value = CommonHelper.ExceptionMessage() } }
                };
                ErrorSignal.FromCurrentContext().Raise(ex);
                return Request.CreateResponse(HttpStatusCode.BadRequest, result);
            }
        }
        #endregion

        [Route("GetEventCoachCalendar")]
        [HttpGet]
        public async Task<HttpResponseMessage> GetEventCoachCalendar([FromUri]EventCoachCalendarViewModel model)
        {
            var _response = new CommonResponseModel();
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            try
            {
                _response = _coachViewModelService.GetEventCoachCalendar(model);
                if (!_response.IsError)
                    return Request.CreateResponse(HttpStatusCode.OK, _response.Data);
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                var errorModel = new CommonResponseModel();
                errorModel.IsError = true;
                errorModel.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = CommonHelper.ExceptionMessage() } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, errorModel);
            }
            return Request.CreateResponse(HttpStatusCode.BadRequest, _response);
        }

        [HttpGet]
        [Route("GetEventSignedUpCount/{eventMetaId}")]
        public async Task<HttpResponseMessage> GetEventSignedUpCount(Int64? eventMetaId)
        {
            var _response = new CommonResponseModel();
            if (eventMetaId == null)
            {
                _response.IsError = true;
                _response.Message.Add(new KeyValue() { Key = "", Value = "Value is null." });
                return Request.CreateResponse(HttpStatusCode.BadRequest, _response);
            }
            try
            {
                _response = _coachViewModelService.GetEventSignedUpCount(eventMetaId.Value);
                if (!_response.IsError)
                    return Request.CreateResponse(HttpStatusCode.OK, _response.Data);
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                var errorModel = new CommonResponseModel();
                errorModel.IsError = true;
                errorModel.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = CommonHelper.ExceptionMessage() } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, errorModel);
            }
            return Request.CreateResponse(HttpStatusCode.BadRequest, _response);
        }

        [Route("UnScheduleReservationFromEvent")]
        [HttpPost]
        public async Task<HttpResponseMessage> UnScheduleReservationFromEvent(UnscheduleReservationViewModel model)
        {
            var _response = new CommonResponseModel();
            if (model.EventMetaId == null || model.EventMetaId == 0)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            try
            {
                _response = _schedulerViewModelService.UnScheduleReservationFromEvent(model.EventMetaId.Value);
                if (!_response.IsError)
                    return Request.CreateResponse(HttpStatusCode.OK, _response);
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                var errorModel = new CommonResponseModel();
                errorModel.IsError = true;
                errorModel.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = CommonHelper.ExceptionMessage() } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, errorModel);
            }
            return Request.CreateResponse(HttpStatusCode.BadRequest, _response);
        }

        [HttpGet]
        [Route("GetEventRecurringDates")]
        public async Task<HttpResponseMessage> GetEventRecurringDates(DateTime startDate, DateTime? endDate, string rule)
        {
            var response = _schedulerViewModelService.GetEventRecurringDates(startDate, endDate, rule);
            if (response.IsError == true)
            {
                return Request.CreateResponse(HttpStatusCode.BadRequest, response);
            }
            return Request.CreateResponse(HttpStatusCode.OK, response);
        }

        [Route("SendEventReminder")]
        [HttpPost]
        [Authorize]
        public async Task<HttpResponseMessage> SendEventReminder(EventReminderViewModel model)
        {
            var _response = new CommonResponseModel();
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            try
            {
                //event information  get
                var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name ?? string.Empty);
                var userId = (user == null) ? 0 : user.UserId;
                var eventdetail = _taskService.GetEventDetailById(model.EventMetaId, userId, 0, "", true, null, CommonHelper.ReqUserId());

                var eventMetaReminderModel = new EventMetaReminderModel()
                {
                    EventMetaId = eventdetail.EventMetaId,
                    EventTitle = eventdetail.EventTitle,
                    EventTypeId = eventdetail.EventTypeId,
                    IsTeamEvent = eventdetail.IsTeamEvent,
                    StartDate = eventdetail.StartDate,
                    StartDateWithTimeZone = eventdetail.StartDateWithTimeZone.ToShortDateString(),
                };
                _response = _schedulerViewModelService.SendEventReminder(eventMetaReminderModel, model.EventMetaId, model.SendTo);
                if (!_response.IsError)
                    return Request.CreateResponse(HttpStatusCode.OK, _response);

            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                var errorModel = new CommonResponseModel();
                errorModel.IsError = true;
                errorModel.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = CommonHelper.ExceptionMessage() } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, errorModel);
            }
            return Request.CreateResponse(HttpStatusCode.BadRequest, _response);
        }

        // To get Overall Average Evaluation Score of any particular player i.e TryoutId
        [HttpGet]
        [Route("GetOverallAverageEvalScore")]
        public async Task<HttpResponseMessage> GetOverallAverageEvalScore([FromUri] int tryoutId=0)
        {
            var _response = new CommonResponseModel();
            try
            {
                _response = _schedulerViewModelService.GetOverallAverageEvalScore(tryoutId);
                if (!_response.IsError)
                    return Request.CreateResponse(HttpStatusCode.OK, _response);
            }
            catch(Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                var errorModel = new CommonResponseModel();
                errorModel.IsError = true;
                errorModel.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = CommonHelper.ExceptionMessage() } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, errorModel);
            }
            return Request.CreateResponse(HttpStatusCode.BadRequest, _response);
        }


    }
}
