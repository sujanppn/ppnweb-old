using Elmah;
using PPN.API.Helper;
using PPN.API.ViewModel;
using PPN.API.ViewModel.Reservation;
using PPN.API.ViewModelService;
using System;
using System.Collections.Generic;
using System.Net;
using System.Net.Http;
using System.Threading.Tasks;
using System.Web.Configuration;
using System.Web.Http;

namespace PPN.API.Controllers
{

    /// <summary>
    /// CRUD api for StationType and Station.
    /// </summary>
    ///
    [Authorize]
    [RoutePrefix("api/Station")]
    public class StationController : ApiController
    {
        private readonly IStationViewModelService _stationViewModelService;
        private CommonResponseModel _response;
        public StationController(IStationViewModelService stationViewModelService)
        {
            _stationViewModelService = stationViewModelService;
            _response = new CommonResponseModel();
        }

        [Route("GetStationTypeSelectList")]
        [HttpGet]
        public async Task<HttpResponseMessage> GetStationTypeSelectList(int stationTypeId = 0)
        {
            try
            {
                _response = _stationViewModelService.GetStationTypeSelectList(stationTypeId);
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

        [Route("StationTypeSubmit")]
        [HttpPost]
        public async Task<HttpResponseMessage> StationTypeSubmit(StationTypeViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            try
            {
                _response = _stationViewModelService.StationTypeUpdate(model);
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

        [AllowAnonymous]
        [Route("GetStationDetail")]
        [HttpGet]
        public async Task<HttpResponseMessage> GetStationDetail([FromUri]Int64 stationId)
        {
            try
            {
                _response = _stationViewModelService.GetStationDetail(stationId);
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

        [Route("GetStationList")]
        [AllowAnonymous]
        [HttpGet]
        public async Task<HttpResponseMessage> GetStationList([FromUri]StationParamViewModel model)
        {
            try
            {
                _response = _stationViewModelService.GetAllStationDetail(model);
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

        [Route("GetStationResourceList")]
        public async Task<HttpResponseMessage> GetStationResourceList([FromUri]StationParamViewModel model)
        {
            try
            {
                _response = _stationViewModelService.GetStationResourceList(model);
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

        [Route("StationSubmit")]
        [HttpPost]
        public async Task<HttpResponseMessage> StationSubmit(StationViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            try
            {
                _response = _stationViewModelService.StationUpdate(model);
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

        [Route("DeleteStation/{stationId}")]
        [HttpDelete]
        public async Task<HttpResponseMessage> DeleteStation(Int64 stationId)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            try
            {
                _response = _stationViewModelService.StationDelete(stationId);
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

        [Route("GetStationTypeByLocationId/{locationId}")]
        [HttpDelete]
        public async Task<HttpResponseMessage> GetStationTypeByLocationId(Int64 locationId) {
            try
            {
                _response = _stationViewModelService.GetStationTypeSelectList(locationId, SearchByFilter.Location.ToString());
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
