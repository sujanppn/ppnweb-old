using PPN.API.Helper;
using PPN.API.ViewModel;
using PPN.API.ViewModelService;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Net;
using System.Net.Http;
using System.Threading.Tasks;
using System.Web.Http;

namespace PPN.API.Controllers
{
    [Authorize]
    [RoutePrefix("api/orgoccasion")]
    public class OrgOccasionController : ApiController
    {
        private readonly IOrgOccasionViewModelService _orgOccasionViewModelService;
        public OrgOccasionController(IOrgOccasionViewModelService orgOccasionViewModelService)
        {
            this._orgOccasionViewModelService = orgOccasionViewModelService;
        }
        
        [HttpGet]
        [Route("GetOrgOccasionList")]
        public async Task<HttpResponseMessage> GetOrgOccasionList([FromUri] OrgOccasion_InputViewModel param)
        {
            if (param == null || param.OrganizationId <= 0)
            {
                ModelState.AddModelError("", "OrganizationId is required");
            }
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }           

            var results = _orgOccasionViewModelService.GerOrgOccasionList(param);
            return Request.CreateResponse(!results.IsError ? HttpStatusCode.OK : HttpStatusCode.BadRequest, results);

        }

        [HttpPost]
        [Route("OrgOccasionUpdate")]
        public async Task<HttpResponseMessage> OrgOccasionUpdate(OrgOccasion_UpdateViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var results = _orgOccasionViewModelService.UpdateOrgOccasion(model);
            return Request.CreateResponse(!results.IsError ? HttpStatusCode.OK : HttpStatusCode.BadRequest, results);
        }

        [HttpDelete]
        [Route("OrgOccasionDelete/{orgOccasionId}")]
        public async Task<HttpResponseMessage> OrgOccasionDelete(int orgOccasionId)
        {
            if (orgOccasionId == 0)
            {
                var data = new CommonResponseModel();
                data.IsError = true;
                data.Message.Add(new KeyValue() { Key = "", Value = "Data is not valid." });
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var results = _orgOccasionViewModelService.DeleteOrgOccasion(orgOccasionId);
            return Request.CreateResponse(!results.IsError ? HttpStatusCode.OK : HttpStatusCode.BadRequest, results);
        }
        
        [HttpPost]
        [Route("OrgOccasionCopy")]
        public async Task<HttpResponseMessage> OrgOccasionCopy(CopyOrgOccasion_InputViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var results = _orgOccasionViewModelService.CopyOrgOccasionCalendar(model);
            return Request.CreateResponse(!results.IsError ? HttpStatusCode.OK : HttpStatusCode.BadRequest, results);
        }
    }
}
