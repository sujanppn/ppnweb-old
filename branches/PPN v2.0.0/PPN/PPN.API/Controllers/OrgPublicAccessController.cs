using Elmah;
using PPN.API.Helper;
using PPN.API.Models;
using PPN.API.Models.Organization;
using PPN.API.ViewModel;
using PPN.API.ViewModelService;
using PPN.Entities.StoredProcedures.Models;
using PPN.Entities.StoredProcedures.Models.Org;
using PPN.Entities.StoredProcedures.Models.Scheduler;
using PPN.Service.Organization;
using PPN.Service.Scheduler;
using PPN.Service.User;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Net;
using System.Net.Http;
using System.Threading.Tasks;
using System.Web.Configuration;
using System.Web.Http;

namespace PPN.API.Controllers
{
    [RoutePrefix("api/OrgPublicAccess")]
    public class OrgPublicAccessController : ApiController
    {
        private readonly IOrganizationInfoService _organizationInfoService;
        private readonly IOrganizationViewModelService _organizationViewModelService;
        private readonly IOrgSeasonTeamService _orgSeasonTeamService;
        private readonly ITaskService _taskService;

        public OrgPublicAccessController(IOrganizationInfoService organizationInfoService, IOrganizationViewModelService organizationViewModelService, IOrgSeasonTeamService orgSeasonTeamService,
            ITaskService taskService)
        {
            _organizationInfoService = organizationInfoService;
            _organizationViewModelService = organizationViewModelService;
            _orgSeasonTeamService = orgSeasonTeamService;
            _taskService = taskService;
    }

        [HttpGet]
        [Route("SeasonList")]
        public async Task<HttpResponseMessage> SeasonList([FromUri]string orgToken)
        {
            var outputModel = new CommonResponseModel();
            var org = _organizationViewModelService.ValidateOrgToken(orgToken);
            if (org == null)
            {
                outputModel.IsError = true;
                outputModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "No data found." } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
            }
            var serverName = System.Net.NetworkInformation.IPGlobalProperties.GetIPGlobalProperties().HostName;
            string seasonState = "CURRENT,FUTURE";
            outputModel.IsError = false;
            outputModel.Data = _organizationInfoService.GetOrgSeasonsBySeasonState(org.OrganizationId, org.OwnerUserId, seasonState);
            return Request.CreateResponse(HttpStatusCode.OK, outputModel);
        }

        [HttpGet]
        [Route("SeasonTeamList")]
        public async Task<HttpResponseMessage> SeasonTeamList([FromUri]string orgToken, [FromUri]int seasonId)
        {
            var org = _organizationViewModelService.ValidateOrgToken(orgToken);
            var outputModel = new CommonResponseModel();
            if (org == null)
            {
                outputModel.IsError = true;
                outputModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "No data found." } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
            }

            var model = new OrgSeasonTeamGetInput
            {
                OrganizationId = org.OrganizationId,
                RequestingUserId = org.OwnerUserId,
                RootUrl = WebConfigurationManager.AppSettings["ApiURL"],
                SeasonId = seasonId,
                ShowAll = 1,
                PageNumber = 1,
                PageSize = 20
            };

            var returnMessageModel = new ReturnMessageModel();
            var data = _orgSeasonTeamService.GetOrgSeasonTeamModels(ref returnMessageModel, model);

            if (returnMessageModel.MsgType == "OK")
            {
                outputModel.Data = data;
                outputModel.Message = new List<KeyValue>();
                return Request.CreateResponse(HttpStatusCode.OK, outputModel);
            }
            outputModel.Data = data;
            outputModel.IsError = true;
            outputModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = returnMessageModel.MsgText } };
            return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
        }

        [HttpGet]
        [Route("EventList")]
        public async Task<HttpResponseMessage> EventList([FromUri]string orgToken, [FromUri]EventInfoPublic param)
        {
            var org = _organizationViewModelService.ValidateOrgToken(orgToken);
            var outputModel = new CommonResponseModel();

            if (org == null)
            {
                outputModel.IsError = true;
                outputModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "No data found." } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
            }
            
            if (param == null)
            {
                return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
            }
            DateTime? filteringStartDate = null;
            DateTime? filteringEndDate = null;
            if (!string.IsNullOrEmpty(param.StartDate) && !string.IsNullOrEmpty(param.EndDate))
            {
                try
                {
                    filteringStartDate = Convert.ToDateTime(param.StartDate);
                    filteringEndDate = Convert.ToDateTime(param.EndDate).AddDays(1);
                }
                catch (Exception ex)
                {
                    outputModel.IsError = true;
                    return Request.CreateResponse(HttpStatusCode.BadRequest, ex);
                }
            }
            var model = new EventListFilterParametersModel {
                EventTypeId = 0,
                IsMyAgenda = false,
                EventStatusId = null,
                IsFeeRequired = null,
                IsSignUpRequired = null,
                IsPrivate = null,
                TimeZoneIdentifier = param.UserTimezone,
                SelectedTeam = param.SelectedTeamId,
                StartDate = filteringStartDate,
                EndDate = filteringEndDate,
                SeasonTeamIds=param.SeasonTeamIds,
                SportsId = null,
                PageNumber = 1,
                PageSize = 50,
                ShowAll = true,
                SignedupEventOnly = false,
                SeasonIds = param.SeasonIds,
                EventTitle = (param.EventTitle ?? string.Empty).Trim(),
                EventTypeName = string.Empty,
                IsEvaluation = false,
                ProgramType = string.Empty,
                OwnerOrganizationId = org.OrganizationId,
                UserId = org.OwnerUserId
            };
            

            try
            {
                outputModel.IsError = false;
                outputModel.Data = _taskService.GetEventList(model);
                return Request.CreateResponse(HttpStatusCode.OK, outputModel);
            }
            catch (Exception ex)
            {
                outputModel.IsError = true;
                return Request.CreateResponse(HttpStatusCode.BadRequest, ex);
            }

        }
    }
}
