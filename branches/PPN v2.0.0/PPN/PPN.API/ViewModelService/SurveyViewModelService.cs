using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading;
using Microsoft.AspNet.Identity;
using PPN.API.Helper;
using PPN.API.ViewModel;
using PPN.Entities.StoredProcedures.Models.Survey;
using PPN.Service.Scheduler;
using PPN.Service.Survey;
using Newtonsoft.Json;
using PPN.Service.Common;

namespace PPN.API.ViewModelService
{
    public interface ISurveyViewModelService
    {
        CommonResponseModel GetSurveyListSelect(int organizationId, int surveyId = 0, bool showUsage = false);
        CommonResponseModel UserSurveyAnswersUpdate(SurveyAnswersViewModel model);

        CommonResponseModel UserSurveySkipUpdate(SurveySkipUpdateInputViewModel model);
        CommonResponseModel PendingSendSurveyReminderUpdate(Int64 eventMetaId);
        CommonResponseModel GetUserSurveyQuestion(int eventMetaId, int surveyId, int? userId = 0);
        CommonResponseModel GetSurveyQuestion(int surveyId, int? userId = 0);
        CommonResponseModel GetEventMetaWithSurvey(EventMetaWithSurveyGetViewModel model);

        CommonResponseModel GetSurveyUserList(SurveyUserListGetViewModel model);
        CommonResponseModel GetUserSurveyAns(int userSurveyId);

        CommonResponseModel GetSurveyComplianceReport(SurveyComplianceReport_GetViewModel model);

        CommonResponseModel GetUserSurveyQuestionV2(int eventMetaId, int surveyId, int? userId = 0);

        CommonResponseModel GetUserSurveyAnsV2(int userSurveyId);

    }
    public class SurveyViewModelService : ISurveyViewModelService
    {
        private readonly CustomUserManager _userManager;
        private readonly ISurveyService _surveyService;
        private readonly INotificationViewModelService _notificationViewModelService;
        private readonly ICommonSystemAndJobService _commonSystemAndJobService;

        public SurveyViewModelService(ISurveyService surveyService, INotificationViewModelService notificationViewModelService, ICommonSystemAndJobService commonSystemAndJobService)
        {
            _userManager = Startup.UserManagerFactory();
            _surveyService = surveyService;
            _notificationViewModelService = notificationViewModelService;
            _commonSystemAndJobService = commonSystemAndJobService;
        }

        public CommonResponseModel GetSurveyListSelect(int organizationId, int surveyId = 0, bool showUsage = false)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = _surveyService.GetSurveyListSelect(organizationId, user.UserId, surveyId, showUsage);
            var returnmodel = new CommonResponseModel();
            returnmodel.Data = data;
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "Ok", Value = "Success" } };
            return returnmodel;
        }

        public CommonResponseModel UserSurveyAnswersUpdate(SurveyAnswersViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var _userId = user.UserId;
            var _requestingUserId = user.UserId;
            if (model.UserId.HasValue && model.UserId > 0)
            {
                _userId = model.UserId ?? 0;
            }
            var data = new UserSurveyAnswersInputModel();
            data.RequestingUserId = _requestingUserId;
            data.SurveyId = model.SurveyId;
            data.SurveyUserId = model.SurveyUserId;
            data.IsSubmitted = model.IsSubmitted;
            data.EventMetaId = model.EventMetaId;
            data.UserId = _userId;
            // data.SurveyAnsXml = UtilityHelpers.Serialize(model.SurveyAnswers);

            // Handling illegal characters before XML submission
            foreach(var item in model.SurveyAnswers)
            {
                item.AnsText = item.AnsText.Replace("&", "&amp;");
                //item.AnsText.Replace("\"", "&quot;");
                //item.AnsText.Replace("'", "&apos;");
            }

            var bodyPartIds = "";

            var xmlSb = new StringBuilder();
            xmlSb.Append("<ArrayOfSurveyAns>");
            foreach (var item in model.SurveyAnswers)
            {
                xmlSb.Append("<SurveyAns>");
                xmlSb.Append("<QuestionId>" + item.QuestionId + "</QuestionId>");
                xmlSb.Append("<AnsOptionId> " + item.AnsOptionId + "</AnsOptionId>");
                xmlSb.Append("<AnsText>" + item.AnsText + " </AnsText>");
                xmlSb.Append("<Bodyparts>");
                if (item.BodypartIds != null && item.BodypartIds.Any())
                    foreach (var subitem in item.BodypartIds)
                    {
                        xmlSb.Append("<Bodypart>");
                        xmlSb.Append("<BodypartId> " + subitem.BodypartId + "</BodypartId>");
                        xmlSb.Append("<BodyPainTypeId> " + subitem.BodyPainTypeId + "</BodyPainTypeId>");
                        xmlSb.Append("<Severity> " + subitem.Severity + "</Severity>");
                        xmlSb.Append("</Bodypart>");
                        bodyPartIds += subitem.BodypartId.ToString() + ",";
                    }

                xmlSb.Append("</Bodyparts>");
                xmlSb.Append("</SurveyAns>");
            }

            xmlSb.Append("</ArrayOfSurveyAns>");
            data.SurveyAnsXml = xmlSb.ToString();
            _surveyService.UserSurveyAnswersUpdate(ref data);
            var returnmodel = new CommonResponseModel();
            if (data.MsgType != "OK")
            {
                returnmodel.IsError = true;
            }
            else
            {
                //Notification for org admin regarding injuries if any
                if (!string.IsNullOrEmpty(bodyPartIds))
                {
                    bodyPartIds = bodyPartIds.Trim(',');

                    var input = new SurveyAdminNotification_InputModel();
                    input.BodyPartIds = bodyPartIds;
                    input.EventMetaId = model.EventMetaId;
                    input.RequestingUserId = _requestingUserId;
                    input.UserSurveyId = model.SurveyUserId;

                    var surveyNotifModel = _surveyService.GetSurveyInjuryNotificationModel(input);
                    var adminUserIds = _commonSystemAndJobService.GetOrgAdmins(surveyNotifModel.OrganizationId);

                    _notificationViewModelService.SendSurveyInjuryNotification(surveyNotifModel, adminUserIds);
                }
            }
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = data.MsgText } };
            return returnmodel;
        }

        public CommonResponseModel UserSurveySkipUpdate(SurveySkipUpdateInputViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

            var userId = user.UserId;
            var requestingUserId = user.UserId;

            if (model.UserId.HasValue && model.UserId > 0)
            {
                userId = model.UserId ?? 0;
            }

            var data = new SurveySkipUpdateInputModel();
            data.RequestingUserId = requestingUserId;
            data.EventMetaId = model.EventMetaId;
            data.SkipFlag = model.SkipFlag;
            data.UserId = userId;
            _surveyService.UserSurveySkipUpdate(ref data);
            var returnmodel = new CommonResponseModel();
            if (data.MsgType != "OK")
                returnmodel.IsError = true;
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = data.MsgText } };
            return returnmodel;
        }

        public CommonResponseModel PendingSendSurveyReminderUpdate(long eventMetaId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = new PendingSurveyReminderGetInputModel();
            data.RequestingUserId = user.UserId;
            data.EventMetaId = eventMetaId;
            var dataoutput = _surveyService.SurveyPendingUsersGet(ref data);
            var returnmodel = new CommonResponseModel();
            if (data.MsgType != "OK")
                returnmodel.IsError = true;
            else
            {
                var model = new SurveyReminderEventsModel();
                model.SurveyId = data.SurveyId;
                model.EventMetaId = data.EventMetaId;
                model.EventTitle = data.EventTitle;
                model.EventDate = data.EventDate;
                model.StartDateUtc = data.EventStartDateUtc;
                model.EndDateUtc = data.EventEndDateUtc;
                _notificationViewModelService.SendSurveyIncompleteReminderNotification(model, dataoutput.Select(x => x.Id).ToList());
                //SendSurveyIncompleteReminderNotification
            }
            // returnmodel.Data = dataoutput;
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = data.MsgText } };
            return returnmodel;
        }

        public CommonResponseModel GetUserSurveyQuestion(int eventMetaId, int surveyId, int? userId = 0)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

            var _userId = user.UserId;

            if (userId != null && userId > 0)
            {
                _userId = userId ?? 0;
            }
            string msgType = string.Empty, msgText = string.Empty;
            var data = _surveyService.GetUserSurveyQuestion(eventMetaId, surveyId, _userId, ref msgType, ref msgText);
            var returnmodel = new CommonResponseModel();
            if (msgType != "OK")
                returnmodel.IsError = true;
            else
                returnmodel.Data = data;
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = msgText } };
            return returnmodel;
        }
        //GetUserSurveyQuestionV2--V2
        public CommonResponseModel GetUserSurveyQuestionV2(int eventMetaId, int surveyId, int? userId = 0)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

            var _userId = user.UserId;

            if (userId != null && userId > 0)
            {
                _userId = userId ?? 0;
            }
            string msgType = string.Empty, msgText = string.Empty;
            var data = _surveyService.GetUserSurveyQuestionV2(eventMetaId, surveyId, _userId, ref msgType, ref msgText);
            var returnmodel = new CommonResponseModel();
            if (msgType != "OK")
                returnmodel.IsError = true;
            else
                returnmodel.Data = data;
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = msgText } };
            return returnmodel;
        }

        public CommonResponseModel GetSurveyQuestion(int surveyId, int? userId = 0)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            if (userId > 0)
            {
                user.UserId = Convert.ToInt32(userId);
            }
            var data = _surveyService.GetSurveyQuestion(surveyId, user.UserId);
            var returnmodel = new CommonResponseModel();
            try
            {
                returnmodel.Data = JsonConvert.DeserializeObject(data);
            }
            catch (Exception ex)
            {

            }
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "" } };
            return returnmodel;
        }
        public CommonResponseModel GetEventMetaWithSurvey(EventMetaWithSurveyGetViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

            if (model.Field == null)
                model.Field = "";
            if (model.Dir == null)
                model.Dir = "";
            if (model.EventTitle == null)
                model.EventTitle = "";
            var input = new EventMetaWithSurveyGetInputModel
            {
                UserID = user.UserId,
                Dir = model.Dir,
                PageSize = model.PageSize,
                PageNumber = model.PageNumber,
                EndDate = model.EndDate,
                Field = model.Field,
                OrganizationId = model.OrganizationId,
                EventTitle = model.EventTitle,
                StartDate = model.StartDate,
                EventStatusId = model.EventStatusId,
                SeasonId = model.SeasonId,
                TimeZoneIdentifier = model.TimeZoneIdentifier
            };
            var data = _surveyService.GetEventMetaWithSurvey(input);
            var returnmodel = new CommonResponseModel();
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } };
            returnmodel.Data = data;
            return returnmodel;
        }

        public CommonResponseModel GetSurveyUserList(SurveyUserListGetViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

            if (model.Field == null)
                model.Field = "";
            if (model.Dir == null)
                model.Dir = "";

            var input = new SurveyUserListGetInputModel
            {

                Dir = model.Dir,
                PageSize = model.PageSize,
                PageNumber = model.PageNumber,
                Field = model.Field,
                EventMetaId = model.EventMetaId,
                RequestingUserId = user.UserId,
                RootUrl = UtilityHelpers.GetAppSettings("ApiURL"),
                SurveyId = model.SurveyId,
                ShowAll = model.ShowAll ?? 0
            };
            var data = _surveyService.GetSurveyUserList(input);
            var returnmodel = new CommonResponseModel();
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } };
            returnmodel.Data = data;
            return returnmodel;
        }

        public CommonResponseModel GetUserSurveyAns(int userSurveyId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var json = "";
            _surveyService.GetUserSurveyAns(userSurveyId, user.UserId, ref json);
            var jsonObj = JsonConvert.DeserializeObject(json);
            var returnmodel = new CommonResponseModel
            {
                Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } },
                Data = jsonObj
            };
            return returnmodel;
        }


        public CommonResponseModel GetUserSurveyAnsV2(int userSurveyId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var json = "";
            _surveyService.GetUserSurveyAnsV2(userSurveyId, user.UserId, ref json);
            var jsonObj = JsonConvert.DeserializeObject(json);
            var returnmodel = new CommonResponseModel
            {
                Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } },
                Data = jsonObj
            };
            return returnmodel;
        }

        public CommonResponseModel GetSurveyComplianceReport(SurveyComplianceReport_GetViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            TimeSpan time = new TimeSpan(23, 59, 59);
            var input = new SurveyComplianceReport_InputSpModel
            {
                OrganizationId = model.OrganizationId,
                SurveyId = model.SurveyId,
                RequestingUserId = user.UserId,
                FromDate = model.FromDate,
                ToDate = model.ToDate + time
            };

            var data = _surveyService.GetSurveyComplianceReport(input);
            var returnmodel = new CommonResponseModel
            {
                Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } },
                Data = data
            };
            return returnmodel;
        }
    }
}