using Elmah;
using PPN.API.Helper;
using PPN.API.ViewModel;
using PPN.API.ViewModelService;
using PPN.Entities.StoredProcedures.Models.Scheduler;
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
    [Authorize]
    [RoutePrefix("api/Location")]
    public class LocationController : ApiController
    {
        private readonly ILocationViewModelService _locationViewModelService;
        public LocationController(ILocationViewModelService locationViewModelService)
        {
            _locationViewModelService = locationViewModelService;
        }

        [AllowAnonymous]
        [HttpGet]
        [Route("GetLocations/{orgId}/{showAllLocation?}")]
        public async Task<HttpResponseMessage> GetLocations(long orgId, bool showAllLocation = true, [FromUri]string searchText = "")
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var results = _locationViewModelService.GetLocationsOfOrganization(orgId, searchText, showAllLocation);
            
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }

        [HttpGet]
        [Route("GetLocationByLocationId/{locationId}/{replaceFee?}")]
        public async Task<HttpResponseMessage> GetLocationByLocationId(long locationId, bool? replaceFee = false)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var results = _locationViewModelService.GetLocationByLocationId(locationId, replaceFee.Value);

            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }

        [HttpPost]
        [Route("SaveLocation")]
        public async Task<HttpResponseMessage> SaveLocation(LocationViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var results = _locationViewModelService.LocationUpdate(model);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }

        [HttpPost]
        [Route("DeleteLocation")]
        public async Task<HttpResponseMessage> DeleteLocation(object LocationId)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var results = _locationViewModelService.LocationDelete(Convert.ToInt32(LocationId));
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }

        [HttpGet]
        [Route("GetOrgEventLocationList/{organizationId}")]
        public async Task<HttpResponseMessage> GetOrgEventLocationList(int organizationId)
        {
            CommonResponseModel _response = new CommonResponseModel();
            try
            {
                _response = _locationViewModelService.GetOrgEventLocationList(organizationId);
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
