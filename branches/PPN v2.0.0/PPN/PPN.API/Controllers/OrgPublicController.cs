using System;
using System.Collections.Generic;
using System.Net;
using System.Net.Http;
using System.Threading.Tasks;
using System.Web.Http;
using PPN.API.ViewModel;
using PPN.API.ViewModelService;

namespace PPN.API.Controllers
{
    [RoutePrefix("api/OrgPublic")]
    public class OrgPublicController : ApiController
    {
        private readonly IOrgPublicViewModelService _orgPublicViewModelService;

        public OrgPublicController(IOrgPublicViewModelService orgPublicViewModelService)
        {
            _orgPublicViewModelService = orgPublicViewModelService;
        }

        [HttpGet]
        [Route("GetInfo/{name}")]
        public async Task<HttpResponseMessage> GetInfo(string name)
        {
            var result = new CommonResponseModel();
            var model = _orgPublicViewModelService.GetOrgPublicInfo(name, null, null);
            if (model == null)
            {
                result.IsError = true;
                result.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Organization not found" } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, result);
            }
            result.Data = model;
            return Request.CreateResponse(HttpStatusCode.OK, result); ;
        }

        [HttpGet]
        [Route("GetOrgPublicProfile/{orgId}")]
        public async Task<HttpResponseMessage> GetOrgPublicProfile(int orgId)
        {
            var result = new CommonResponseModel();
            var model = _orgPublicViewModelService.GetOrgPublicInfo("", orgId, null);
            if (model == null)
            {
                result.IsError = true;
                result.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Organization not found" } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, result);
            }
            result.Data = model;
            return Request.CreateResponse(HttpStatusCode.OK, result); ;
        }

        [HttpGet]
        [Route("GetInfoByOrgId/{id}")]
        public async Task<HttpResponseMessage> GetInfoByOrgId(int id)
        {
            var result = new CommonResponseModel();
            var model = _orgPublicViewModelService.GetOrgPublicInfo(null, id, null);
            if (model == null)
            {
                result.IsError = true;
                result.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Organization not found" } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, result);
            }
            result.Data = model;
            return Request.CreateResponse(HttpStatusCode.OK, result); ;
        }

        [HttpGet]
        [Route("GetInfoByEventId/{id}")]
        public async Task<HttpResponseMessage> GetInfoByEventId(Int64 id)
        {
            var result = new CommonResponseModel();
            var model = _orgPublicViewModelService.GetOrgPublicInfo(null, null, id);
            if (model == null)
            {
                result.IsError = true;
                result.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Organization not found" } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, result);
            }
            result.Data = model;
            return Request.CreateResponse(HttpStatusCode.OK, result); ;
        }

        [HttpGet]
        [Route("GetEventList")]
        public async Task<HttpResponseMessage> GetEventList([FromUri] PublicEventListParamViewModel param)
        {
            var response = new CommonResponseModel();
            if (param == null)
            {
                response.IsError = true;
                response.Message = new List<KeyValue> {new KeyValue {Key = "", Value = "Invalid request"}};
                return Request.CreateResponse(HttpStatusCode.BadRequest, response);
            }
            var tasks = _orgPublicViewModelService.GetPublicEventList(param);
            if (tasks.IsError)
            {
                return Request.CreateResponse(HttpStatusCode.BadRequest, tasks);
            }
            return Request.CreateResponse(HttpStatusCode.OK, tasks);
        }
    }
}
