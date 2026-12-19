using Elmah;
using Newtonsoft.Json;
using PPN.API.Helper;
using PPN.API.ViewModel;
using PPN.API.ViewModel.Reservation;
using PPN.API.ViewModelService;
using PPN.Entities.StoredProcedures.Models.Scheduler;
using System;
using System.Collections.Generic;
using System.Net;
using System.Net.Http;
using System.Threading.Tasks;
using System.Web.Http;
using System.Linq;
using Microsoft.Ajax.Utilities;

namespace PPN.API.Controllers
{
    [RoutePrefix("api/Reservation")]
    [Authorize]
    public class ReservationController : ApiController
    {
        private readonly IReservationViewModelService _reservationViewModelService;
        private CommonResponseModel _response;
        public ReservationController(IReservationViewModelService reservationViewModelService)
        {
            _reservationViewModelService = reservationViewModelService;
            _response = new CommonResponseModel();
        }

        [Route("GetPPNSettings/{orgId}")]
        [HttpGet]
        public async Task<HttpResponseMessage> GetPPNSettings(int orgId)
        {
            _response = _reservationViewModelService.GetPPNSettings(orgId);
            if (!_response.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, _response);
            return Request.CreateResponse(HttpStatusCode.BadRequest, _response);
        }

        [Route("GetOrganizationSettingValue")]
        [HttpGet]
        public async Task<HttpResponseMessage> GetOrganizationSettingValue([FromUri]int organizationId, [FromUri]string settingName)
        {
            _response = _reservationViewModelService.GetOrganizationSettingValue(organizationId, settingName);
            if (!_response.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, _response);
            return Request.CreateResponse(HttpStatusCode.BadRequest, _response);
        }

        [Route("GetReservationTypeSelectList")]
        [HttpGet]
        public async Task<HttpResponseMessage> GetReservationTypeSelectList(int reservationTypeId = 0)
        {
            try
            {
                _response = _reservationViewModelService.GetReservationTypeSelectList(reservationTypeId);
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

        /// <summary>
        /// Get the detail of reservation specific reservation.
        /// </summary>
        /// <param name="reservationId">Unique Id of the reservation.</param>
        /// <returns>CommonResponseModel</returns>
        [Route("GetReservationDetail")]
        [HttpGet]
        public async Task<HttpResponseMessage> GetReservationDetail(int? reservationId)
        {
            if (!(reservationId > 0))
            {
                var errorModel = new CommonResponseModel()
                {
                    IsError = true,
                    Message = new List<KeyValue> { new KeyValue() { Key = "", Value = CommonHelper.ExceptionMessage() } }
                };
                return Request.CreateResponse(HttpStatusCode.BadRequest, errorModel);
            }
            try
            {
                _response = _reservationViewModelService.GetReservationDetail(reservationId.Value);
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

        /// <summary>
        /// Get all the list of reservation for the given parameters.
        /// </summary>
        /// <param name="model">Search filter as model.</param>
        /// <returns>CommonResponseModel</returns>
        [Route("GetReservationCalendarList")]
        [HttpGet]
        public async Task<HttpResponseMessage> GetReservationCalendarList([FromUri]ReservationParamViewModel model)
        {
            try
            {
                _response = _reservationViewModelService.GetReservationCalendarList(model);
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

        /// <summary>
        /// List of lookups for the given parameter.
        /// </summary>
        /// <param name="lookupFor">Look up Name</param>
        /// <returns>CommonResponseModel</returns>
        [HttpGet]
        [AllowAnonymous]
        [Route("GetReservationLookupJSON/{lookupFor}")]
        public async Task<IHttpActionResult> GetReservationLookupJSON(string lookupFor = "ALL")
        {
            string lookupJSON = "";
            _reservationViewModelService.GetReservationLookupJSON(lookupJSON: ref lookupJSON, lookupFor: lookupFor);
            var JSONObj = JsonConvert.DeserializeObject(lookupJSON);
            return Ok(JSONObj);
        }

        [Route("GetReservedByLookup/{organizationId}")]
        [HttpPost]
        public async Task<HttpResponseMessage> GetReservedByLookup(string searchText = "")
        {
            try
            {
                var organizationId = Convert.ToInt32(Request.GetRouteData().Values["organizationId"]);

                _response = _reservationViewModelService.GetReservedByLookup(organizationId, searchText);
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


        /// <summary>
        /// Booking as well as pay instantly  (i.e. Book and Pay)
        /// </summary>
        /// <param name="model">ReservationBookAndPayViewModel</param>
        /// <returns>CommonResponseModel</returns>
        //[Route("ReservationBookAndPay")]
        //[HttpPost]
        //public async Task<HttpResponseMessage> ReservationBookAndPay(ReservationBookAndPayViewModelV2 model)
        //{
        //    if (!ModelState.IsValid)
        //    {
        //        var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
        //        return Request.CreateResponse(HttpStatusCode.BadRequest, data);
        //    }
        //    try
        //    {
        //        _response = _reservationViewModelService.ReservationBookAndPayUpdate(model);
        //        if (!_response.IsError)
        //            return Request.CreateResponse(HttpStatusCode.OK, _response);
        //    }
        //    catch (Exception ex)
        //    {
        //        ErrorSignal.FromCurrentContext().Raise(ex);
        //        var errorModel = new CommonResponseModel();
        //        errorModel.IsError = true;
        //        errorModel.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = CommonHelper.ExceptionMessage() } };
        //        return Request.CreateResponse(HttpStatusCode.BadRequest, errorModel);
        //    }
        //    return Request.CreateResponse(HttpStatusCode.BadRequest, _response);
        //}

        /// <summary>
        /// Pay for the Booking done earlier (i.e. Book and Pay Later) the paying part.
        /// </summary>
        /// <param name="model">ReservationPayOnlyViewModel</param>
        /// <returns>CommonResponseModel</returns>
        [Route("ReservationPayOnly")]
        [HttpPost]
        public async Task<HttpResponseMessage> ReservationPayOnly(ReservationPayOnlyViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            try
            {
                _response = _reservationViewModelService.ReservationPayOnly(model);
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

        /// <summary>
        /// Get the fee structure for the reservation details specially for recurrence.
        /// Checks if the time slot provided in the reservation is available or not.
        /// </summary>
        /// <param name="model">ReservationAvailabilityViewModel</param>
        /// <returns>CommonResponseModel</returns>
        [HttpPost]
        [Route("GetReservationFeeDetail")]
        public async Task<HttpResponseMessage> GetReservationFeeDetail(ReservationAvailabilityViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            try
            {
                List<RecurringEventDates> recDateList = new List<RecurringEventDates>();
                if (!string.IsNullOrEmpty(model.RecurrenceRule))
                    recDateList = _reservationViewModelService.GetRecurrenceValues(model.RecurrenceRule, model.StartDate, model.EndDate);
                _response = _reservationViewModelService.GetFeeDetails(model, recDateList);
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

        [HttpPost]
        [Route("GetLocationReservationDetail")]
        public async Task<HttpResponseMessage> GetLocationReservationDetail(LocationAvailabilityViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                var errorString = data.Message.DistinctBy(m => m.Value).ToList();
                data.Message.Clear();
                data.Message = errorString;
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            try
            {
                if (model.ReservationDatesForLocation.Count > 0)
                {
                    foreach (var item in model.ReservationDatesForLocation)
                    {
                        if (!string.IsNullOrEmpty(item.RecurrenceRule))
                        {
                            item.RecurringDates = _reservationViewModelService.GetRecurrenceValues(item.RecurrenceRule, item.StartDate, item.EndDate);
                        }
                        else
                        {
                            item.RecurringDates.Clear();
                            item.RecurringDates.Add(new RecurringEventDates()
                            {
                                StartDate = item.StartDate,
                                EndDate = item.EndDate
                            });
                        }
                    }
                }
                _response = _reservationViewModelService.GetReservationDatesForLocation(model);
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
        [Route("GetLocationHavingStations/{organizationId}/{showAll?}")]
        public async Task<HttpResponseMessage> GetLocationHavingStations(int organizationId, bool showAll = false)
        {
            _response = _reservationViewModelService.GetLocationHavingStations(organizationId, showAll);
            if (!_response.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, _response);
            return Request.CreateResponse(HttpStatusCode.BadRequest, _response);
        }

        [HttpGet]
        [Route("GetMyReservations")]
        public async Task<IHttpActionResult> GetMyReservation([FromUri]MyReservationViewModel model)
        {
            string jsonOutput = "";
            _reservationViewModelService.GetMyReservations(jsonOutput: ref jsonOutput, model: model);
            var jsonObj = JsonConvert.DeserializeObject(jsonOutput);
            CommonResponseModel outputModel = new CommonResponseModel();

            outputModel.Data = jsonObj;
            outputModel.IsError = false;
            return Ok(outputModel);
        }

        [Route("ReservationUpdate_V3")]
        [HttpPost]
        public async Task<HttpResponseMessage> ReservationUpdate_V3(ReservationBookAndPayViewModelV3 model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            try
            {
                _response = _reservationViewModelService.ReservationUpdate_V3(model);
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

        /// <summary>
        /// Checks if there are available station on the organization for the given datetime. 
        /// </summary>
        /// <param name="model">AvailableStationParamViewModel</param>
        /// <returns>Common Response Model</returns>
        [Route("GetAvailableStations")]
        [HttpGet]
        public async Task<HttpResponseMessage> GetAvailableStations([FromUri]AvailableStationParamViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            try
            {
                _response = _reservationViewModelService.GetAvailableStations(model);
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

        [Route("ReservationCancel/{reservationId}")]
        [HttpDelete]
        public async Task<HttpResponseMessage> ReservationCancel(Int64 reservationId)
        {
            _response = _reservationViewModelService.CancelReservation(reservationId);
            if (!_response.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, _response);
            return Request.CreateResponse(HttpStatusCode.BadRequest, _response);
        }

        [Route("GetReservationReportMain")]
        [HttpGet]
        public async Task<HttpResponseMessage> GetReservationReportMain([FromUri]ReservationReportFilterViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            try
            {
                _response = _reservationViewModelService.GetReservationReportMain(model);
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

        [Route("SendReservationRequest")]
        [HttpPost]
        public async Task<HttpResponseMessage> SendReservationRequest(ReservationRequestViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            try
            {
                _response = _reservationViewModelService.SendReservationRequest(model);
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

        [Route("ReservationApproveReject")]
        [HttpPost]
        public async Task<HttpResponseMessage> ReservationApproveReject(ReservationApproveRejectViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            try
            {
                _response = _reservationViewModelService.ReservationApproveReject(model);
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

        [Route("GetReservationApprovalList/{organizationId}")]
        [HttpGet]
        public async Task<HttpResponseMessage> GetReservationApprovalList(int organizationId)
        {
            _response = _reservationViewModelService.GetReservationApprovalList(organizationId);
            if (!_response.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, _response);
            return Request.CreateResponse(HttpStatusCode.BadRequest, _response);
        }

        [Route("GetReservationRequestDetail/{requestId}")]
        [HttpGet]
        public async Task<HttpResponseMessage> GetReservationRequestDetail(int requestId)
        {
            _response = _reservationViewModelService.GetReservationRequestDetail(requestId);
            if (!_response.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, _response);
            return Request.CreateResponse(HttpStatusCode.BadRequest, _response);
        }

        [Route("ReservationSettingUpdate")]
        [HttpPost]
        public async Task<HttpResponseMessage> ReservationSettingUpdate(ReservationSettingViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            try
            {
                _response = _reservationViewModelService.ReservationSettingUpdate(model);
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

        /// <summary>
        /// Checks if there is any discount available for the given organization.
        /// </summary>
        /// <param name="organizationId"></param>
        /// <returns></returns>
        [HttpGet]
        [Route("GetReservationConfig/{organizationId}")]
        public async Task<IHttpActionResult> GetReservationConfig(int organizationId)
        {
            string configJson = "";
            _reservationViewModelService.GetReservationConfig(ref configJson, organizationId);
            var JSONObj = JsonConvert.DeserializeObject(configJson);
            return Ok(JSONObj);
        }

        /// <summary>
        /// Checks the coupon code is valid or not.
        /// </summary>
        /// <param name="model">input object</param>
        /// <returns>TotalAmount, DiscountAmount and Amount after discount</returns>
        [HttpGet]
        [Route("ApplyCouponCode")]
        public async Task<HttpResponseMessage> ApplyCouponCode([FromUri]ReservationDiscountViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            try
            {
                _response = _reservationViewModelService.ApplyCouponCode(model);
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

        [HttpPost]
        [Route("ModifyReservation")]
        public async Task<HttpResponseMessage> ModifyReservation(ReservationModificationViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            try
            {
                _response = _reservationViewModelService.ModifyReservation(model);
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
        [Route("GetReservationPaymentReport")]
        public async Task<HttpResponseMessage> GetReservationPaymentReport([FromUri]ReservationPaymentReport_InputViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            try
            {
                _response = _reservationViewModelService.GetReservationPaymentReport(model);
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

        [HttpPost]
        [Route("ReservePublicStation")]
        public async Task<HttpResponseMessage> ReservePublicStation(ReservePublicStationViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            try
            {
                _response = _reservationViewModelService.ReservePublicStation(model);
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

        //[HttpPost]
        //[Route("RefundReservation")]
        //public async Task<HttpResponseMessage> RefundReservation(ReservationRefundViewModel model)
        //{
        //    if (!ModelState.IsValid)
        //    {
        //        var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
        //        return Request.CreateResponse(HttpStatusCode.BadRequest, data);
        //    }
        //    try
        //    {
        //        _response = _reservationViewModelService.RefundReservation(model);
        //        if (!_response.IsError)
        //            return Request.CreateResponse(HttpStatusCode.OK, _response);
        //    }
        //    catch (Exception ex)
        //    {
        //        ErrorSignal.FromCurrentContext().Raise(ex);
        //        var errorModel = new CommonResponseModel();
        //        errorModel.IsError = true;
        //        errorModel.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = CommonHelper.ExceptionMessage() } };
        //        return Request.CreateResponse(HttpStatusCode.BadRequest, errorModel);
        //    }
        //    return Request.CreateResponse(HttpStatusCode.BadRequest, _response);
        //}
        
        [HttpPost]
        [Route("CancelAndRefundReservation")]
        public HttpResponseMessage CancelAndRefundReservation(ReservationRefundCancelViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            try
            {
                _response = _reservationViewModelService.CancelAndRefundReservation(model);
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
        [Route("ReservationRefundDetailCheck")]
        public HttpResponseMessage ReservationRefundDetailCheck([FromUri]ReservationRefundCheckViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            try
            {
                _response = _reservationViewModelService.ReservationRefundDetailCheck(model);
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
