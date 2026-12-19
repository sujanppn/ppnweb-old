using Elmah;
using Newtonsoft.Json;
using PPN.API.Helper;
using PPN.API.ViewModel;
using PPN.API.ViewModel.ModulePermission;
using PPN.API.ViewModelService.ModulePermission;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Net;
using System.Net.Http;
using System.Threading.Tasks;
using System.Web.Http;

namespace PPN.API.Controllers
{
    [RoutePrefix("api/OrgPermission")]
    [Authorize]
    public class PermissionGroupController : ApiController
    {
        private readonly IModulePermissionViewModelService _modulePermissionViewModelService;
        private CommonResponseModel _response;
        /// <summary>
        /// OrgRole constructor
        /// </summary>
        /// <param name="modulePermissionViewModelService"></param>
        public PermissionGroupController(IModulePermissionViewModelService modulePermissionViewModelService)
        {
            _modulePermissionViewModelService = modulePermissionViewModelService;
            _response = new CommonResponseModel();
        }

        [Route("GetPermissionGroupList/{orgId}/{roleId}")]
        [HttpGet]
        public async Task<HttpResponseMessage> GetPermissionGroupList(int orgId, int roleId = 0)
        {
            try
            {
                _response = _modulePermissionViewModelService.GetPermissionGroupList(orgId, roleId);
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

        [Route("SavePermissionGroup")]
        [HttpPost]
        public async Task<HttpResponseMessage> SavePermissionGroup(PermissionGroupViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            try
            {
                _response = _modulePermissionViewModelService.SavePermissionGroup(model);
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

        [Route("DeletePermissionGroup/{organizationId}/{roleId}")]
        [HttpDelete]
        public async Task<HttpResponseMessage> DeletePermissionGroup([FromUri] int organizationId, [FromUri] int roleId)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            try
            {
                _response = _modulePermissionViewModelService.DeletePermissionGroup(organizationId, roleId);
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
        [Route("GetModulePermissionLookupJSON/{groupId}")]
        public async Task<IHttpActionResult> GetModulePermissionLookupJSON([FromUri] int groupId)
        {
            string lookupJSON = "";
            _modulePermissionViewModelService.GetModulePermissionLookupJSON(ref lookupJSON, groupId);
            var JSONObj = JsonConvert.DeserializeObject(lookupJSON);
            return Ok(JSONObj);
        }

        [HttpPost]
        [Route("AssignPermissionToGroup")]
        public async Task<HttpResponseMessage> AssignPermissionToGroup(OrgGroupPermissionAssignModuleViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            try
            {
                _response = _modulePermissionViewModelService.AssignPermissionToGroup(model);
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
    }
}
