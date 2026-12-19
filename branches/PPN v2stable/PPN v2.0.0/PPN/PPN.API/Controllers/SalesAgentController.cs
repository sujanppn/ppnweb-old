using PPN.API.Helper;
using PPN.API.ViewModel;
using PPN.API.ViewModel.SalesAgent;
using PPN.API.ViewModelService;
using System;
using System.Collections.Generic;
using System.Net;
using System.Net.Http;
using System.Threading.Tasks;
using System.Web.Http;

namespace PPN.API.Controllers
{
    [Authorize]
    [RoutePrefix("api/salesAgent")]
    public class SalesAgentController : ApiController
    {
        private readonly ISalesAgentViewModelService _salesAgentViewModelService;
        public SalesAgentController(ISalesAgentViewModelService salesAgentViewModelService)
        {
            _salesAgentViewModelService = salesAgentViewModelService;
        }

        [HttpGet]
        [Route("GetAgentCommissionSummary")]
        public async Task<HttpResponseMessage> GetAgentCommissionSummary([FromUri] SalesAgentCommissionSummaryParamViewModel param)
        {
            var response = new CommonResponseModel();
            if (param == null)
            {
                response.IsError = true;
                response.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Invalid request" } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, response);
            }
            var tasks = _salesAgentViewModelService.GetSalesAgentTransactionSummary(CommonHelper.ReqUserId(), param.StartDate, param.EndDate);
            if (tasks.IsError)
            {
                return Request.CreateResponse(HttpStatusCode.BadRequest, tasks);
            }
            return Request.CreateResponse(HttpStatusCode.OK, tasks);
        }
        [HttpGet]
        [Route("GetAgentCommissionPaymentHistory")]
        public async Task<HttpResponseMessage> GetAgentCommissionPaymentHistory([FromUri] SalesAgentCommissionPaymentHistoryParamViewModel param)
        {
            var response = new CommonResponseModel();
            if (param == null)
            {
                response.IsError = true;
                response.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Invalid request" } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, response);
            }
            var model = new SalesAgentPaymentHistoryViewModel()
            {
                OrganizationId = param.OrgId??0,
                SalesAgentId = param.SalesAgentId??0,
                PageSize = 1,
                PageNumber = 1,
                ShowAll = true,
                Year = param.Year ?? DateTime.Today.Year
            };
            var history = _salesAgentViewModelService.GetPaymentHistory(model);
            if (history.IsError)
            {
                return Request.CreateResponse(HttpStatusCode.BadRequest, history);
            }
            return Request.CreateResponse(HttpStatusCode.OK, history);
        }


    }
}
