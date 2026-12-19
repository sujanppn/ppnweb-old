using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
using System.Web.Configuration;
using System.Web.Http;
using System.Web.Http.ModelBinding;
using PPN.Entities.StoredProcedures.Notification;
using PPN.Service.Notification;
using PPN.Service.Organization;
using Repository.Pattern.UnitOfWork;
using PPN.API.Models.Organization;
using PPN.Service.User;
using PPN.API.Models;
using PPN.Entities.Models.Organization;
using PPN.Entities.Helper;
using PPN.Entities.Models.Notification;
using Elmah;
using PPN.Entities.StoredProcedures.Models;
using PPN.API.Helper;
using PPN.API.ViewModelService;
using PPN.Entities.Models.User;
using Newtonsoft.Json;
using System.Net.Http;
using PPN.Entities.Core;
using PPN.Entities.StoredProcedures.Models.Lookup;
using PPN.API.ViewModel;
using System.Net;
using System.Text;
using PPN.API.Models.Kendoui;
using AutoMapper;

namespace PPN.API.Controllers
{
    [Authorize]
    [RoutePrefix("api/Invitation")]
    public class InvitationController : ApiController
    {
        //private readonly IUserInfoService _userInfoService;
        private readonly IUnitOfWorkAsync _unitOfWorkAsync;
        private readonly CustomUserManager _userManager;
        private readonly IOrganizationInfoService _organizationInfoService;
        private readonly IOrgInvitationService _orgInvitationService;
        private readonly IOrgSeasonTeamService _orgSeasonTeamService;
        private readonly IMessageTemplateService _messageTemplateService;
        private readonly IEmailAccountService _emailAccountService;
        private readonly IQueuedEmailService _queuedEmailService;
        private readonly IInvitationNotifyViewService _invitationNotifyViewService;
        private readonly IUserInfoService _userInfoService;
        private readonly IEmailUnsubscribedService _emailUnsubscribedService;
        private readonly IQueuedEmailViewModelService _queuedEmailViewModelService;

        public InvitationController(IUnitOfWorkAsync unitOfWorkAsync, IOrgInvitationService orgInvitationService, IOrganizationInfoService organizationInfoService, IMessageTemplateService messageTemplateService,
                IEmailAccountService emailAccountService, IQueuedEmailService queuedEmailService, IOrgSeasonTeamService orgSeasonTeamService,
            IInvitationNotifyViewService invitationNotifyViewService, IUserInfoService userInfoService, IEmailUnsubscribedService emailUnsubscribedService,
            IQueuedEmailViewModelService queuedEmailViewModelService)
        //: base(noticeReceiverService, unitOfWorkAsync, notificationService)
        {
            //_userInfoService = userInfoService;
            _orgInvitationService = orgInvitationService;
            _userManager = Startup.UserManagerFactory();
            _unitOfWorkAsync = unitOfWorkAsync;
            _organizationInfoService = organizationInfoService;
            _messageTemplateService = messageTemplateService;
            _emailAccountService = emailAccountService;
            _queuedEmailService = queuedEmailService;
            _orgSeasonTeamService = orgSeasonTeamService;
            _invitationNotifyViewService = invitationNotifyViewService;
            _userInfoService = userInfoService;
            _emailUnsubscribedService = emailUnsubscribedService;
            _queuedEmailViewModelService = queuedEmailViewModelService;
        }

        #region OrgInvitation
        [HttpGet]
        [Route("GetOrgSeasonTeamsSelect/{organizationId}")]
        public List<MySelectModel> GetOrgSeasonTeamLookup(int organizationId = 0)
        {
            var year2 = DateTime.UtcNow.Year;
            var data = _organizationInfoService.GetOrganizationSeasonTeamSelectModel(organizationId, year2);
            return data;
            //  var year = DateTime.Now.Year;
            //  var data=_organizationInfoService
            //var teamList = _orgSeasonTeamService.Query(x => x.Team.OrganizationId == organizationId).Select(x => new SelectModel() { Id = x.SeasonTeamId, Value = x.TeamName + " - " + x.TeamCode }).ToList();
            // return teamList;
        }


        [HttpGet]
        [Route("getorginvitationTypelookup")]
        public async Task<HttpResponseMessage> GetOrgInvitationTypeLookup()
        {
            try
            {
                var data = UtilityHelpers.GetDictionaryFromClass(typeof(InvitationMemberType)).Select(x => new StringSelectModel() { Id = x.Key, Value = x.Value }).ToList();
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

        [HttpGet]
        [Route("getorginvitations")]
        public async Task<HttpResponseMessage> GetOrgInvitations([FromUri] OrgInvitationParamModel param)
        {

            var data1 = _orgInvitationService.Query(x => x.DeletedDate == null && x.OrganizationId == param.organizationId).Select();
            var sort = new List<Sort>();

            var tempfield = "";
            switch (param.Field)
            {
                case "Email":
                    tempfield = "InviteeEmail";
                    break;
                case "Date":
                    tempfield = "InviteDate";
                    break;
                case "JoinType":
                    tempfield = "JoinType";
                    break;
                case "Status":
                    tempfield = "InviteStatus";
                    break;
                default:
                    break;
            }
            List<OrgInvitation> orgInvitations;
            if (param.SearchText == null)
            {
                sort.Add(new Sort { Field = tempfield == "" ? "InviteDate" : tempfield, Dir = param.Dir });
                orgInvitations = QueryableExtensions.Sort<OrgInvitation>(data1.AsQueryable(), sort).ToList();
            }
            else
            {
                var temporgInvitations = data1.ToList();
                orgInvitations = temporgInvitations.Where(t => t.InviteeEmail.Contains(param.SearchText)).ToList();
                if (orgInvitations.Any())
                {
                    sort.Add(new Sort { Field = tempfield == "" ? "InviteDate" : tempfield, Dir = param.Dir });
                    orgInvitations = QueryableExtensions.Sort<OrgInvitation>(orgInvitations.AsQueryable(), sort).ToList();
                }
            }
            var data = orgInvitations;
            var datalist = new List<OrgInvitationViewModel>();

            var currentUtcDate = DateTime.UtcNow;
            foreach (var item in data)
            {
                var myitem = new OrgInvitationViewModel
                {
                    Id = item.OrgInvitationId,
                    JoinType = UtilityHelpers.GetDictionaryFromClass(typeof(InvitationMemberType))
                            .FirstOrDefault(x => x.Key == item.JoinType).Value,
                    Status = UtilityHelpers.GetDictionaryFromClass(typeof(InvitationStatus))
                            .FirstOrDefault(x => x.Key == item.InviteStatus).Value,
                    Email = item.InviteeEmail
                };
                if (item.ValidTill < currentUtcDate && item.InviteStatus != "J")
                    myitem.Status = "EXPIRED";

                if (item.OrgSeasonTeam != null)
                    myitem.Team = item.OrgSeasonTeam.TeamName;
                myitem.Date = item.InviteDate;
                myitem.ReinviteDate = item.UpdatedDate;
                datalist.Add(myitem);
            }

            if (param.Page == null || param.Page == 0)
                param.Page = 0;
            else
                param.Page = param.Page - 1;

            var results = new PagedList<OrgInvitationViewModel>(datalist, param.Page ?? 0, param.PageSize ?? 10);
            var model = new OrgInvitationPaginationModel
            {
                OrgInvitations = results.Select(Mapper.Map<OrgInvitationViewModel>)
            };

            var pagination = new Pagination
            {
                PageNumber = results.PageIndex + 1,
                TotalRecords = results.TotalCount,
                TotalPages = results.TotalPages,
                PageSize = results.PageSize
            };
            model.Pagination = pagination;
            var outputModel = new CommonResponseModel { Data = model, Message = new List<KeyValue>() };
            return Request.CreateResponse(HttpStatusCode.OK, outputModel);
        }

        [HttpGet]
        [Route("GetAllPendingInvitations")]
        public async Task<List<OrgInvitationEntModel>> GetAllPendingInvitations()
        {
            var user = await Startup.UserManagerFactory().FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            var result = _orgInvitationService.GetOrgPendingInvitations(user.UserId, WebConfigurationManager.AppSettings["ApiURL"]);
            return result.ToList();
        }

        [HttpGet]
        [Route("getmyorganizations")]
        public async Task<HttpResponseMessage> GetMyOrganizations([FromUri] int? userId = 0)
        {
            try
            {
                var user = await Startup.UserManagerFactory().FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);

                var _userId = user.UserId;
                if (userId > 0)
                {
                    _userId = userId ?? 0;
                }
                var data = _organizationInfoService.GetOrganizationListModelSelectModelByUserId(_userId);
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

        [HttpPost]
        [Route("OrgAllowEditPlayerProfile")]
        public async Task<HttpResponseMessage> OrgAllowEditPlayerProfile(List<OrgAllowEditPlayerProfileModel> model)
        {
            var outputmodel = new CommonResponseModel();
            if (!ModelState.IsValid)
            {
                outputmodel = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, outputmodel);
            }
            var user = await Startup.UserManagerFactory().FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            var sb = new StringBuilder();
            sb.Append("<ArrayOfOrganization>");
            foreach (var item in model)
            {
                sb.Append("<Organizations>");
                sb.Append("<OrganizationId>");
                sb.Append(item.OrganizationId);
                sb.Append("</OrganizationId>");
                sb.Append("<AllowEdit>");
                sb.Append(item.AllowEdit);
                sb.Append("</AllowEdit>");
                sb.Append("</Organizations>");
            }
            sb.Append("</ArrayOfOrganization>");
            var inputmodel = new OrgAllowEditPlayerProfileInput
            {
                AllowPlayerProfileEditXML = sb.ToString(),
                RequestingUserId = user.UserId
            };

            _organizationInfoService.OrgAllowEditPlayerProfileUpdate(ref inputmodel);
            if (inputmodel.MsgType != "OK")
            {
                ModelState.AddModelError("", inputmodel.MsgText);
                outputmodel = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
            }
            if (!outputmodel.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, outputmodel);
            return Request.CreateResponse(HttpStatusCode.BadRequest, outputmodel);

        }


        [HttpGet]
        [Route("GetMyOrganizationsAddressList")]
        public async Task<HttpResponseMessage> GetMyOrganizationsAddressList()
        {
            try
            {
                var user = await Startup.UserManagerFactory().FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                var data = _organizationInfoService.GetOrganizationAddressList(user.UserId);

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

        [HttpGet]
        [Route("PlayerJoinedOrgAddressList/{userId}")]
        public async Task<HttpResponseMessage> PlayerJoinedOrgAddressList(int userId = 0)
        {
            try
            {

                var data = _organizationInfoService.GetOrganizationAddressList(userId);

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

        [HttpPost]
        [Route("orgsendinvitation")]
        public async Task<IHttpActionResult> OrgSendInvitation(OrgInvitationModel model)
        {
            if (!ModelState.IsValid || model == null) return BadRequest(ModelState);
            try
            {
                int? seasonTeamId = null;
                var modelStateDictionary = new ModelStateDictionary();
                if (!string.IsNullOrEmpty(model.TeamCode))
                {
                    var teamId = Convert.ToInt32(model.TeamCode);
                    var seasonTeamIdInner = _orgSeasonTeamService.Query(x => x.SeasonTeamId == teamId).Select(x => x.SeasonTeamId).ToList();
                    if (!seasonTeamIdInner.Any())
                    {
                        ModelState.AddModelError("InnerException", "Invalid Team Code");
                        return BadRequest(modelStateDictionary);
                    }
                    seasonTeamId = seasonTeamIdInner.FirstOrDefault();
                }
                var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                _unitOfWorkAsync.BeginTransaction();
                var orgInviteTemplate = _messageTemplateService.GetMessageTemplateByName("OrgInvitation");
                if (orgInviteTemplate == null)
                {
                    ModelState.AddModelError("", "Invitation template not found.");
                    return BadRequest(ModelState);
                };

                var org = _organizationInfoService.Query(x => x.OrganizationId == model.OrganizationId).Select().FirstOrDefault();
                if (org == null)
                {
                    ModelState.AddModelError("", "Organization not found.");
                    return BadRequest(ModelState);
                }

                var emailAccount = _emailAccountService.Query(x => x.Id == orgInviteTemplate.EmailAccountId).Select().FirstOrDefault();
                var existingUsers = _userInfoService.GetUsersByEmails(model.InviteeEmailList).Select().ToList();
                var conflictedJoinTypeEmails = new List<string>();
                var alreadyJoinedEmails = new List<string>();
                foreach (var email in model.InviteeEmailList)
                {
                    var inviteeUser = existingUsers.FirstOrDefault(x => x.UserEmail == email);
                    if (inviteeUser != null)
                    {
                        var joinTypeMatched = inviteeUser.EditionCategory.EditionCategoryName.ToLower().IndexOf(model.JoinType.ToLower(), StringComparison.Ordinal) > -1 ? true : false;
                        if (!joinTypeMatched)
                        {
                            // ReSharper disable once PossibleMultipleEnumeration
                            conflictedJoinTypeEmails.Add(email);
                            continue;
                        }
                    }

                    var data = new OrgInvitation
                    {
                        InvitationGuid = Guid.NewGuid(),
                        OrganizationId = model.OrganizationId,
                        CreatedBy = user.UserId,
                        CreatedDate = DateTime.UtcNow,
                        IsActive = true,
                        JoinType = model.JoinType,
                        InviteStatus = "P",
                        RegFeePaidBy = "S",
                        ValidTill = DateTime.UtcNow.AddDays(10),
                        InviteDate = DateTime.UtcNow,
                        InviteeEmail = email,
                        SeasonTeamId = seasonTeamId
                    };

                    var existingdata = _orgInvitationService.Queryable().FirstOrDefault(x => x.InviteeEmail == email && x.DeletedDate == null && x.OrganizationId == model.OrganizationId && x.JoinType == model.JoinType);
                    if (existingdata == null)
                        _orgInvitationService.Insert(data);
                    else if (existingdata.InviteStatus == "J")
                    {
                        alreadyJoinedEmails.Add(email);
                        continue;
                    }
                    else
                    {
                        existingdata.InviteStatus = "P";
                        existingdata.UpdatedBy = user.UserId;
                        existingdata.InvitationGuid = data.InvitationGuid;
                        existingdata.ValidTill = DateTime.UtcNow.AddDays(10);
                        existingdata.UpdatedDate = DateTime.UtcNow;
                        _orgInvitationService.Update(existingdata);
                    }

                    //  data.MemberTypeId = model.MemberTypeId;
                    //-- 'P' PENDING, 'A' ACCEPTED, 'C' CANCELLED
                    //'S' SELF, 'O' ORGANIZATION
                    //-- 'PL' PLAYER, 'CO' COACH, 'TM' TEAM MANAGER, 'SP' SPONSOR

                    if (_emailUnsubscribedService.CheckIfEmailIsUnsubscribed(email, model.OrganizationId)) continue;
                    var body = orgInviteTemplate.Body;
                    body = body.Replace("%WEBURL%", UtilityHelpers.GetAppSettings("WebURL"));
                    body = body.Replace("%FULLNAME%", user.FirstName);
                    body = body.Replace("%OrganizationName%", org.OrganizationName);


                    var orgAddress = _queuedEmailViewModelService.GetOrganizationAddressTemplate(org.OrganizationId);
                    body = body.Replace("%ORGADDRESSTEMPLATE%", orgAddress);

                    body = body.Replace("%TokenGuid%", data.InvitationGuid + "&&oid=" + model.OrganizationId);
                    body = EmailTagHelper.ReplaceAllEmailTags(body);
                    var queuedEmail = new QueuedEmail
                    {
                        AttachmentFileName = null,
                        AttachmentFilePath = null,
                        Bcc = orgInviteTemplate.BccEmailAddresses,
                        Body = body,
                        CC = null,
                        CreatedOnUtc = DateTime.UtcNow
                    };
                    if (emailAccount != null) queuedEmail.EmailAccountId = emailAccount.Id;
                    queuedEmail.From = user.UserEmail;
                    queuedEmail.FromName = string.IsNullOrEmpty(org.OrganizationName) ? emailAccount.DisplayName : org.OrganizationName;
                    queuedEmail.Priority = 10;
                    queuedEmail.ReplyTo = null;
                    queuedEmail.ReplyToName = null;
                    queuedEmail.OrganizationId = org.OrganizationId;
                    queuedEmail.CreatedBy = user.UserId;
                    //queuedEmail.SentOnUtc = null,
                    queuedEmail.SentTries = 0;
                    queuedEmail.Subject = orgInviteTemplate.Subject;
                    queuedEmail.To = email;
                    queuedEmail.ToName = "";
                    _queuedEmailService.InsertQueuedEmail(queuedEmail);
                }
                _unitOfWorkAsync.SaveChanges();
                _unitOfWorkAsync.Commit();
                var validInviteeEmailList = model.InviteeEmailList.Where(x => !conflictedJoinTypeEmails.Contains(x));
                var inviteesAndCount = _orgInvitationService.GetBulkPendingInvitationCount(string.Join(",", validInviteeEmailList)).ToDictionary(x => x.UserName, y => y.CountValue);
                _invitationNotifyViewService.PushInvitationsToClientsWithCount(inviteesAndCount);

                if (conflictedJoinTypeEmails.Any() || alreadyJoinedEmails.Any())
                {
                    var resultMessage = new SuccessMessage() { WarningMessage = new List<string>() };
                    if (conflictedJoinTypeEmails.Any())
                    {
                        resultMessage.WarningMessage.Add("Member type not matched for these email(s) : " + string.Join(",", conflictedJoinTypeEmails));
                    }
                    if (alreadyJoinedEmails.Any())
                    {
                        resultMessage.WarningMessage.Add("Already joined organization members : " + string.Join(",", alreadyJoinedEmails));
                    }
                    return Ok(resultMessage);
                }
                return Ok();
            }
            catch (Exception ex)
            {
                _unitOfWorkAsync.Rollback();
                var modelStateDictionary = new ModelStateDictionary();
                modelStateDictionary.AddModelError("InnerException", CommonHelper.ExceptionMessage());
                ErrorSignal.FromCurrentContext().Raise(ex);
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(model)));
                return BadRequest(modelStateDictionary);
            }
        }

        [HttpGet]
        [Route("GetOrgPendingInvitationsV2")]
        public async Task<HttpResponseMessage> GetOrgPendingInvitationsV2()
        {
            try
            {
                var user = await Startup.UserManagerFactory().FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                var result = _orgInvitationService.GetOrgPendingInvitations(user.UserId, WebConfigurationManager.AppSettings["ApiURL"]).Take(3);
                var resultModel = result.ToList();

                var outputModel = new CommonResponseModel();
                outputModel.Data = resultModel;
                outputModel.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Success" } };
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

        [HttpGet]
        [Route("GetOrgPendingInvitations")]
        public async Task<List<OrgInvitationEntModel>> GetOrgPendingInvitations()
        {
            var user = await Startup.UserManagerFactory().FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            var result = _orgInvitationService.GetOrgPendingInvitations(user.UserId, WebConfigurationManager.AppSettings["ApiURL"]).Take(3);
            return result.ToList();
        }


        [HttpGet]
        [Route("GetOrgInvitationCount")]
        public int GetOrgInvitationCount()
        {
            var countObject = _orgInvitationService.GetPendingInvitationCount(Thread.CurrentPrincipal.Identity.Name);
            return countObject.CountValue;
        }

        [HttpPost]
        [Route("MarkInvitationAsRead")]
        public IHttpActionResult MarkInvitationAsRead(object invitationGuids)
        {
            if (invitationGuids == null)
            {
                ModelState.AddModelError("", "Empty data");
                return BadRequest(ModelState);
            }

            var userName = Thread.CurrentPrincipal.Identity.Name;
            var countObject = _orgInvitationService.MarkInvitationAsAccepted(invitationGuids.ToString(), userName);
            var userCountDictionary = new Dictionary<string, int> { { countObject.UserName, countObject.CountValue } };
            _invitationNotifyViewService.PushInvitationsToClientsWithCount(userCountDictionary);

            return Ok();
        }

        [HttpPost]
        [Route("Reject")]
        public IHttpActionResult Reject(object invitationGuid)
        {
            if (invitationGuid == null)
            {
                ModelState.AddModelError("", "Empty data");
                return BadRequest(ModelState);
            }
            var invGuid = Guid.Parse(invitationGuid.ToString());
            var userName = Thread.CurrentPrincipal.Identity.Name;
            var countObject = _orgInvitationService.MarkInvitationAsRejected(invGuid, userName);
            var userCountDictionary = new Dictionary<string, int> { { countObject.UserName, countObject.CountValue } };
            _invitationNotifyViewService.PushInvitationsToClientsWithCount(userCountDictionary);

            return Ok();
        }

        [HttpPost]
        [Route("DelInvitation")]
        public IHttpActionResult DelInvitation(object invitationId)
        {
            if (invitationId == null)
            {
                ModelState.AddModelError("", "Empty data");
                return BadRequest(ModelState);
            }

            var invGuid = 0;
            string msgType = string.Empty, msgText = string.Empty;
            if (int.TryParse(invitationId.ToString(), out invGuid))
            {
                var userName = Thread.CurrentPrincipal.Identity.Name;
                _orgInvitationService.DelOrgInvitation(invGuid, userName, out msgType, out msgText);
            }
            else
            {
                msgText = "Invalid data";
            }
            if (msgType == "OK")
            {
                return Ok(msgText);
            }
            return BadRequest(msgText);
        }

        [HttpPost]
        [Route("OrgCoachesAllowEditPlayerProfile")]
        public async Task<HttpResponseMessage> OrgCoachesAllowEditPlayerProfile(List<OrgCoachAllowEditPlayerProfileModel> model)
        {
            var outputmodel = new CommonResponseModel();
            if (!ModelState.IsValid)
            {
                outputmodel = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, outputmodel);
            }
            var user = await Startup.UserManagerFactory().FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            var sb = new StringBuilder();
            sb.Append("<ArrayOfOrganizationCoaches>");
            foreach (var item in model)
            {
                sb.Append("<Organizations>");
                sb.Append("<OrganizationId>");
                sb.Append(item.OrganizationId);
                sb.Append("</OrganizationId>");

                sb.Append("<CoachUserId>");
                sb.Append(item.CoachUserId);
                sb.Append("</CoachUserId>");

                sb.Append("<PlayerUserId>");
                sb.Append(item.PlayerUserId);
                sb.Append("</PlayerUserId>");

                sb.Append("<CoachIsChecked>");
                sb.Append(item.CoachIsChecked);
                sb.Append("</CoachIsChecked>");
                sb.Append("</Organizations>");
            }
            sb.Append("</ArrayOfOrganizationCoaches>");
            var inputmodel = new OrgCoachAllowEditPlayerProfileInput
            {
                AllowPlayerProfileEditXML = sb.ToString(),
                RequestingUserId = user.UserId
            };

            _organizationInfoService.OrgCoachAllowEditPlayerProfileUpdate(ref inputmodel);
            if (inputmodel.MsgType != "OK")
            {
                ModelState.AddModelError("", inputmodel.MsgText);
                outputmodel = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
            }
            if (!outputmodel.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, outputmodel);
            return Request.CreateResponse(HttpStatusCode.BadRequest, outputmodel);

        }
    }
}
