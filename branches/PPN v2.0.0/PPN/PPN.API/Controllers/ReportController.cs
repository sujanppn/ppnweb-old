using System.Net;
using System.Collections.Generic;
using System.Net.Http;
using System.Threading.Tasks;
using System.Web.Http;
using PPN.API.Helper;
using PPN.API.ViewModel;
using PPN.API.ViewModelService;
using System;
using System.Linq;
using System.ComponentModel.DataAnnotations;
using System.IO;
using System.Net.Http.Headers;
using System.Web;
using PPN.API.Models;
using ClosedXML.Extensions;
using PPN.Service.User;

namespace PPN.API.Controllers
{
    [Authorize]
    [RoutePrefix("api/report")]
    public class ReportController : ApiController
    {

        private readonly IReportViewModelService _reportViewModelService;
        private readonly IPaymentReportViewModelService _paymentReportViewModelService;
        private readonly IUserInfoService _userInfoService;

        public ReportController(IUserInfoService userInfoService, IReportViewModelService reportViewModelService,IPaymentReportViewModelService paymentReportViewModelService)
        {
            _reportViewModelService = reportViewModelService;
            _paymentReportViewModelService = paymentReportViewModelService;
            _userInfoService = userInfoService;
        }

        [HttpGet]
        [Route("ActivityPerformanceReportGet")]
        public async Task<HttpResponseMessage> ActivityPerformanceReportGet([FromUri] EventMetaIdUserIdInputViewModel model)
        {

            var context = new ValidationContext(model, null, null);
            var results = new List<ValidationResult>();
            Validator.TryValidateObject(model, context, results, true);
            if (results.Any())
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetValidationResultError(results), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);

            }
            var resultsdata = _reportViewModelService.ActivityPerformanceReportGet(model);

            if (!resultsdata.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, resultsdata);
            return Request.CreateResponse(HttpStatusCode.BadRequest, resultsdata);
        }

        [AllowAnonymous]
        [HttpPost]
        [Route("ActivityPerformanceReportDownload")]
        public HttpResponseMessage ActivityPerformanceReportDownload(ActivityPerformanceReportDownloadModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var results = _reportViewModelService.ActivityPerformanceReportDownload(model);
            return results;
          
        }




        [HttpGet]
        [Route("TryoutReportGet")]
        public async Task<HttpResponseMessage> TryoutReportGet([FromUri] TryoutReportInputViewModel model)
        {
            model.PageNumber = model.PageNumber ?? 1;
            model.PageSize = model.PageSize ?? 10;
            model.OrganizationId = model.OrganizationId ?? 0;

            var context = new ValidationContext(model, null, null);
            var results = new List<ValidationResult>();

            Validator.TryValidateObject(model, context, results, true);
            //ModelState.AddModelError("StartDate", "Hello world error ");
            if (results != null && results.Any())
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetValidationResultError(results), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var resultsdata = _reportViewModelService.TryoutReportGet(model);

            if (!resultsdata.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, resultsdata);
            return Request.CreateResponse(HttpStatusCode.BadRequest, resultsdata);
        }

        [HttpGet]
        [Route("TryoutReportPlayerGet")]
        public async Task<HttpResponseMessage> TryoutReportPlayerGet([FromUri] TryoutReportPlayerInputViewModel model)
        {
            model.PageNumber = model.PageNumber ?? 1;
            model.PageSize = model.PageSize ?? 10;
            model.EventMetaId = model.EventMetaId ?? 0;

            var context = new ValidationContext(model, null, null);
            var results = new List<ValidationResult>();

            Validator.TryValidateObject(model, context, results, true);
            if (results.Any())
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetValidationResultError(results), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var resultsdata = _reportViewModelService.TryoutReportPlayerGet(model);

            if (!resultsdata.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, resultsdata);
            return Request.CreateResponse(HttpStatusCode.BadRequest, resultsdata);
        }

        [HttpGet]
        [Route("PlayerRankingReportHeightAndWeight")]
        public async Task<HttpResponseMessage> PlayerRankingReportHeightAndWeight([FromUri] PlayerRankingInputViewModel model)
        {
            model.PageNumber = model.PageNumber ?? 1;
            model.PageSize = model.PageSize ?? 10;
            

            var context = new ValidationContext(model, null, null);
            var results = new List<ValidationResult>();

            Validator.TryValidateObject(model, context, results, true);
            if (results.Any())
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetValidationResultError(results), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var resultsdata = _reportViewModelService.PlayerRankingReportHeightAndWeightGet(model);

           if (!resultsdata.IsError)
               return Request.CreateResponse(HttpStatusCode.OK, resultsdata);
            return Request.CreateResponse(HttpStatusCode.BadRequest, resultsdata);
        }

        [HttpGet]
        [Route("PlayerRankingReportBiometrics")]
        public async Task<HttpResponseMessage> PlayerRankingReportBiometricsGet([FromUri] PlayerRankingInputViewModel model)
        {
            model.PageNumber = model.PageNumber ?? 1;
            model.PageSize = model.PageSize ?? 10;

            var context = new ValidationContext(model, null, null);
            var results = new List<ValidationResult>();

            Validator.TryValidateObject(model, context, results, true);
            if (results.Any())
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetValidationResultError(results), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);

            }

            var resultsdata = _reportViewModelService.PlayerRankingReportBiometricsGet(model);

            if (!resultsdata.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, resultsdata);
            return Request.CreateResponse(HttpStatusCode.BadRequest, resultsdata);
        }

        [HttpGet]
        [Route("PlayerRankingActivityReport")]
        public async Task<HttpResponseMessage> PlayerRankingctivityReportGet([FromUri] ActivityReportInputViewModel model)
        {
            model.PageNumber = model.PageNumber ?? 1;
            model.PageSize = model.PageSize ?? 10;

            var context = new ValidationContext(model, null, null);
            var results = new List<ValidationResult>();

            Validator.TryValidateObject(model, context, results, true);
            if (results.Any())
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetValidationResultError(results), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);

            }

            var resultsdata = _reportViewModelService.PlayerRankingReportActivityGet(model);

            if (!resultsdata.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, resultsdata);
            return Request.CreateResponse(HttpStatusCode.BadRequest, resultsdata);
        }



        [HttpGet]
        [Route("PlayerRankingActivityMeasurementReport")]
        public async Task<HttpResponseMessage> PlayerRankingctivityMeasurementReportGet([FromUri] ActivityReportMeasurementInputViewModel model)
        {
            

            var context = new ValidationContext(model, null, null);
            var results = new List<ValidationResult>();

            Validator.TryValidateObject(model, context, results, true);
            if (results.Any())
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetValidationResultError(results), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);

            }

            var resultsdata = _reportViewModelService.PlayerRankingReportActivityMeasurementGet(model);

            if (!resultsdata.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, resultsdata);
            return Request.CreateResponse(HttpStatusCode.BadRequest, resultsdata);
        }


        // Player Activity wise report comparison
        [HttpGet]
        [Route("ActivityReportComparison")]
        public async Task<HttpResponseMessage> ActivityReportComparison([FromUri] ActivityReportComparisonInputViewModel model)
        {
            var context = new ValidationContext(model, null, null);
            var results = new List<ValidationResult>();

            Validator.TryValidateObject(model, context, results, true);
            if (results.Any())
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetValidationResultError(results), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);

            }

            var resultsdata = await _reportViewModelService.ActivityReportComparison(model);

            if (!resultsdata.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, resultsdata);
            return Request.CreateResponse(HttpStatusCode.BadRequest, resultsdata);
        }

        // Download Comparison Report to Excel
        [HttpGet]
        [Route("DownloadExcel")]
        public async Task<HttpResponseMessage> DownloadExcel ([FromUri] ActivityReportComparisonInputViewModel model)
        {


            var context = new ValidationContext(model, null, null);
            var results = new List<ValidationResult>();

            Validator.TryValidateObject(model, context, results, true);
            if (results.Any())
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetValidationResultError(results), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);

            }

            var resultsdata = await _reportViewModelService.DownloadExcel(model);
            return resultsdata.Deliver("ActivityDataCompareTemplate.xlsx");
        }


        [HttpGet]
        [Route("EventListByFilter")]
        public async Task<HttpResponseMessage> EventListByFilter([FromUri] EventListByFilterViewModel model)
        {
           
            var context = new ValidationContext(model, null, null);
            var results = new List<ValidationResult>();

            Validator.TryValidateObject(model, context, results, true);
            if (results.Any())
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetValidationResultError(results), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);

            }
            var resultsdata = _reportViewModelService.EventListByFilterGet(model);

            if (!resultsdata.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, resultsdata);
            return Request.CreateResponse(HttpStatusCode.BadRequest, resultsdata);
        }

        [HttpGet]
        [Route("PlayerEventList")]
        public async Task<HttpResponseMessage> PlayerEventList([FromUri] PlayerEventListViewModel model)
        {

            var context = new ValidationContext(model, null, null);
            var results = new List<ValidationResult>();

            Validator.TryValidateObject(model, context, results, true);
            if (results.Any())
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetValidationResultError(results), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);

            }
            var resultsdata = _reportViewModelService.PlayerEventList(model);

            if (!resultsdata.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, resultsdata);
            return Request.CreateResponse(HttpStatusCode.BadRequest, resultsdata);
        }

        [HttpGet]
        [Route("PlayerEventListForComparisonReport")]
        public async Task<HttpResponseMessage> PlayerEventListForComparisonReport([FromUri] PlayerEventListViewModel model)
        {
            
            var context = new ValidationContext(model, null, null);
            var results = new List<ValidationResult>();

            Validator.TryValidateObject(model, context, results, true);
            if (results.Any())
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetValidationResultError(results), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);

            }
            var resultsdata = _reportViewModelService.PlayerEventListForComparisonReport(model);

            if (!resultsdata.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, resultsdata);
            return Request.CreateResponse(HttpStatusCode.BadRequest, resultsdata);
        }


        [HttpGet]
        [Route("SurveyEventListByFilter")]
        public async Task<HttpResponseMessage> SurveyEventListByFilter([FromUri] SurveyEventListByFilterViewModel model)
        {

            var context = new ValidationContext(model, null, null);
            var results = new List<ValidationResult>();

            Validator.TryValidateObject(model, context, results, true);
            if (results.Any())
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetValidationResultError(results), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);

            }
            var resultsdata = _reportViewModelService.SurveyEventListByFilterGet(model);
            if (!resultsdata.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, resultsdata);
            return Request.CreateResponse(HttpStatusCode.BadRequest, resultsdata);
        }

        [HttpGet]
        [Route("SurveyEventListByFilterV2")]
        public async Task<HttpResponseMessage> SurveyEventListByFilterV2([FromUri] SurveyEventListByFilterViewModel model)
        {

            var context = new ValidationContext(model, null, null);
            var results = new List<ValidationResult>();
            Validator.TryValidateObject(model, context, results, true);
            if (results.Any())
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetValidationResultError(results), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);

            }
            var resultsdata = _reportViewModelService.SurveyEventListByFilterGetV2(model);
            if (!resultsdata.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, resultsdata);
            return Request.CreateResponse(HttpStatusCode.BadRequest, resultsdata);
        }

        [HttpGet]
        [Route("GetSurveyReport")]
        public async Task<HttpResponseMessage> GetSurveyReport([FromUri] SurveyReportInputViewModel model)
        {
            var context = new ValidationContext(model, null, null);
            var results = new List<ValidationResult>();

            Validator.TryValidateObject(model, context, results, true);
            if (results.Any())
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetValidationResultError(results), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var resultsdata = _reportViewModelService.SurveyReportGet(model);
            return Request.CreateResponse(!resultsdata.IsError ? HttpStatusCode.OK : HttpStatusCode.BadRequest, resultsdata);
        }

        [HttpGet]
        [AllowAnonymous]
        [Route("GetIndividualSurveyReportByGuid")]
        public async Task<HttpResponseMessage> GetIndividualSurveyReportByGuid([FromUri] SurveyReportIndividualInputViewModel model)
        {
            var user = _userInfoService.Query(x => x.UserCode == model.Guid).Select().FirstOrDefault();

            if (user == null)
            {
                ModelState.AddModelError("", "Invalid User Code");
            }

            model.PlayerUserIds = user.UserId.ToString();
            var context = new ValidationContext(model, null, null);
            var results = new List<ValidationResult>();

            Validator.TryValidateObject(model, context, results, true);
            if (results.Any())
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetValidationResultError(results), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var resultsdata = _reportViewModelService.IndividualSurveyReportPublicGet(model);
            return Request.CreateResponse(!resultsdata.IsError ? HttpStatusCode.OK : HttpStatusCode.BadRequest, resultsdata);
        }

        [HttpGet]
        [Route("PlayerActivityHistoryReport")]
        public async Task<HttpResponseMessage> PlayerActivityHistoryReportGet([FromUri] PlayerActivityHistoryReportInputViewModel model)
        {
            var context = new ValidationContext(model, null, null);
            var results = new List<ValidationResult>();
            Validator.TryValidateObject(model, context, results, true);
            if (results.Any())
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetValidationResultError(results), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);

            }
            var resultsdata = _reportViewModelService.PlayerActivityHistoryReportGet(model);
            return Request.CreateResponse(!resultsdata.IsError ? HttpStatusCode.OK : HttpStatusCode.BadRequest, resultsdata);
        }

        [HttpGet]
        [Route("PlayerProgressReport")]
        public async Task<HttpResponseMessage> PlayerProgressReportGet([FromUri] PlayerProgressReportInputViewModel model)
        {
            var context = new ValidationContext(model, null, null);
            var results = new List<ValidationResult>();
            Validator.TryValidateObject(model, context, results, true);
            if (results.Any())
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetValidationResultError(results), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var resultsdata = _reportViewModelService.PlayerProgressReportGet(model);
            return Request.CreateResponse(!resultsdata.IsError ? HttpStatusCode.OK : HttpStatusCode.BadRequest, resultsdata);
        }
       
        [HttpGet]
        [Route("PlayerRankingActivityMeasurementReportForTryout")]
        public async Task<HttpResponseMessage> PlayerRankingctivityMeasurementReportGetForTryout([FromUri] ActivityReportMeasurementInputViewModel model)
        {
            var context = new ValidationContext(model, null, null);
            var results = new List<ValidationResult>();
            Validator.TryValidateObject(model, context, results, true);
            if (results.Any())
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetValidationResultError(results), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);

            }
            var resultsdata = _reportViewModelService.PlayerRankingctivityMeasurementReportGetForTryout(model);
            return Request.CreateResponse(!resultsdata.IsError ? HttpStatusCode.OK : HttpStatusCode.BadRequest, resultsdata);
        }

       
        [HttpGet]
        [Route("PaymentEventGet")]
        public async Task<HttpResponseMessage> PaymentEventGet([FromUri] PaymentEventViewModel model)
        {
            model.PageNumber = model.PageNumber ?? 1;
            model.PageSize = model.PageSize ?? 10;
            model.ShowAll = model.ShowAll ?? 0;
            var context = new ValidationContext(model, null, null);
            var results = new List<ValidationResult>();
            Validator.TryValidateObject(model, context, results, true);
            if (results.Any())
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetValidationResultError(results), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var resultsdata = _reportViewModelService.PaymentEventGet(model);

            return Request.CreateResponse(!resultsdata.IsError ? HttpStatusCode.OK : HttpStatusCode.BadRequest, resultsdata);
        }

        [HttpGet]
        [Route("PaymentEventPlayerListGet")]
        public async Task<HttpResponseMessage> PaymentEventPlayerListGet([FromUri] PaymentEventPlayerViewModel model)
        {
            model.PageNumber = model.PageNumber ?? 1;
            model.PageSize = model.PageSize ?? 10;

            var context = new ValidationContext(model, null, null);
            var results = new List<ValidationResult>();

            Validator.TryValidateObject(model, context, results, true);
            if (results.Any())
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetValidationResultError(results), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var resultsdata = _reportViewModelService.PaymentEventPlayerListGet(model);

            if (!resultsdata.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, resultsdata);
            return Request.CreateResponse(HttpStatusCode.BadRequest, resultsdata);
        }

        [HttpGet]
        [Route("OrgPaymentReport")]
        public async Task<HttpResponseMessage> OrgPaymentReport([FromUri] OrgPaymentReportInputModel model)
        {          
            var context = new ValidationContext(model, null, null);
            var results = new List<ValidationResult>();
            Validator.TryValidateObject(model, context, results, true);
            if (results.Any())
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetValidationResultError(results), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var resultsdata = _reportViewModelService.OrgPaymentReportGet(model);

            if (!resultsdata.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, resultsdata);
            return Request.CreateResponse(HttpStatusCode.BadRequest, resultsdata);
        }

        [HttpGet]
        [Route("OrgPaymentReportV2")]
        public async Task<HttpResponseMessage> OrgPaymentReportV2([FromUri] OrgPaymentReportInputModel model)
        {
            var context = new ValidationContext(model, null, null);
            var results = new List<ValidationResult>();
            Validator.TryValidateObject(model, context, results, true);
            if (results.Any())
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetValidationResultError(results), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var resultsdata = _reportViewModelService.OrgPaymentReportGet(model);

            if (!resultsdata.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, resultsdata);
            return Request.CreateResponse(HttpStatusCode.BadRequest, resultsdata);
        }
        [HttpGet]
        [Route("OrgPaymentDetailReport")]
        public async Task<HttpResponseMessage> OrgPaymentDetailReport([FromUri] OrgPaymentReportInputModel model)
        {
            var context = new ValidationContext(model, null, null);
            var results = new List<ValidationResult>();
            Validator.TryValidateObject(model, context, results, true);
            if (results.Any())
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetValidationResultError(results), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var resultsdata = _reportViewModelService.OrgPaymentDetailReportGet(model);

            if (!resultsdata.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, resultsdata);
            return Request.CreateResponse(HttpStatusCode.BadRequest, resultsdata);
        }
        [HttpGet]
        [Route("DownloadOrgPaymentReportFile")]
        public async Task<HttpResponseMessage> DownloadOrgPaymentReportFile([FromUri] OrgPaymentReportFileModel model)
        {
            var context = new ValidationContext(model, null, null);
            var results = new List<ValidationResult>();
            Validator.TryValidateObject(model, context, results, true);
            if (results.Any())
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetValidationResultError(results), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var resultsdata = _reportViewModelService.OrgPaymentByIdGet(Convert.ToInt32(model.OrgPaymentId));
            if (resultsdata != null && !string.IsNullOrEmpty(resultsdata.ReferenceFile) && resultsdata.ReferenceFileCode == model.ReferenceFileCode)
            {
                 var path = HttpContext.Current.Server.MapPath("~/" + resultsdata.ReferenceFile);
                    HttpResponseMessage result = new HttpResponseMessage(HttpStatusCode.OK);
                    var stream = new FileStream(path, FileMode.Open);
                    result.Content = new StreamContent(stream);
                    result.Content.Headers.ContentDisposition = new ContentDispositionHeaderValue("Attachment")
                    {
                        FileName = Path.GetFileName(path)
                    };
                    result.Content.Headers.ContentType =
                        new MediaTypeHeaderValue("application/octet-stream");
                    return result;
              }
              return this.Request.CreateResponse(HttpStatusCode.NotFound, "The document does not exist or you do not have sufficient permission to access it.");

        }

        [HttpGet]
        [Route("DailyEventPaymentCollectedDetail")]
        public async Task<HttpResponseMessage> DailyEventPaymentCollectedDetail([FromUri] OrgPaymentReportCommonInput model)
        {
            model.PageNumber = model.PageNumber ?? 1;
            model.PageSize = model.PageSize ?? 50;

            var context = new ValidationContext(model, null, null);
            var results = new List<ValidationResult>();

            Validator.TryValidateObject(model, context, results, true);
            if (results.Any())
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetValidationResultError(results), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var resultsdata = _paymentReportViewModelService.GetDailyEventPaymentCollectedDetail(model);

            if (!resultsdata.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, resultsdata);
            return Request.CreateResponse(HttpStatusCode.BadRequest, resultsdata);
        }

        [HttpGet]
        [Route("DailyEventPaymentCashCheckDetail")]
        public async Task<HttpResponseMessage> DailyEventPaymentCashCheckDetail([FromUri] OrgPaymentReportCommonInput model)
        {
            model.PageNumber = model.PageNumber ?? 1;
            model.PageSize = model.PageSize ?? 50;

            var context = new ValidationContext(model, null, null);
            var results = new List<ValidationResult>();

            Validator.TryValidateObject(model, context, results, true);
            if (results.Any())
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetValidationResultError(results), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var resultsdata = _paymentReportViewModelService.GetDailyEventPaymentCashChequeDetail(model);

            if (!resultsdata.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, resultsdata);
            return Request.CreateResponse(HttpStatusCode.BadRequest, resultsdata);
        }

        [HttpGet]
        [Route("PendingEventPaymentDetail")]
        public async Task<HttpResponseMessage> PendingEventPaymentDetail([FromUri] OrgPaymentReportCommonInput model)
        {
            model.PageNumber = model.PageNumber ?? 1;
            model.PageSize = model.PageSize ?? 50;

            var context = new ValidationContext(model, null, null);
            var results = new List<ValidationResult>();

            Validator.TryValidateObject(model, context, results, true);
            if (results.Any())
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetValidationResultError(results), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var resultsdata = _paymentReportViewModelService.GetPendingEventPaymentDetail(model);

            if (!resultsdata.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, resultsdata);
            return Request.CreateResponse(HttpStatusCode.BadRequest, resultsdata);
        }


        [HttpGet]
        [Route("DailyEventPaymentDetail")]
        public async Task<HttpResponseMessage> DailyEventPaymentDetail([FromUri] OrgPaymentReportCommonInput model)
        {
            model.PageNumber = model.PageNumber ?? 1;
            model.PageSize = model.PageSize ?? 50;

            var context = new ValidationContext(model, null, null);
            var results = new List<ValidationResult>();

            Validator.TryValidateObject(model, context, results, true);
            if (results.Any())
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetValidationResultError(results), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var resultsdata = _paymentReportViewModelService.GetDailyEventPaymentDetail(model);

            if (!resultsdata.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, resultsdata);
            return Request.CreateResponse(HttpStatusCode.BadRequest, resultsdata);
        }

        /// <summary>
        /// View report event payment report of a player by orgAdmin or player himself
        /// </summary>
        /// <param name="model">OrgPaymentReportCommonInput</param>
        /// <returns></returns>
        [HttpGet]
        [Route("EventPaymentReportByUser")]
        public async Task<HttpResponseMessage> EventPaymentReportByUser([FromUri] EventPaymentReportByUser_Input model)
        {
            model.PageNumber = model.PageNumber ?? 1;
            model.PageSize = model.PageSize ?? 50;

            var context = new ValidationContext(model, null, null);
            var results = new List<ValidationResult>();

            Validator.TryValidateObject(model, context, results, true);
            if (results.Any())
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetValidationResultError(results), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var resultsdata = _paymentReportViewModelService.GetEventPaymentReportOfUser(model);

            if (!resultsdata.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, resultsdata);
            return Request.CreateResponse(HttpStatusCode.BadRequest, resultsdata);
        }

        [HttpGet]
        [Route("DailyMembershipPaymentDetail")]
        public async Task<HttpResponseMessage> DailyMembershipPaymentDetail([FromUri] OrgPaymentReportCommonInput model)
        {
            model.PageNumber = model.PageNumber ?? 1;
            model.PageSize = model.PageSize ?? 50;

            var context = new ValidationContext(model, null, null);
            var results = new List<ValidationResult>();

            Validator.TryValidateObject(model, context, results, true);
            if (results.Any())
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetValidationResultError(results), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var resultsdata = _paymentReportViewModelService.GetDailyMembershipPaymentDetail(model);

            if (!resultsdata.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, resultsdata);
            return Request.CreateResponse(HttpStatusCode.BadRequest, resultsdata);
        }

        [HttpGet]
        [Route("AvailabilityReportGet")]
        public async Task<HttpResponseMessage> AvailabilityReportGet([FromUri] AvailabilityReportGetInputViewModel model)
        {
            model.PageNumber = model.PageNumber ?? 1;
            model.PageSize = model.PageSize ?? 50;

            var context = new ValidationContext(model, null, null);
            var results = new List<ValidationResult>();

            Validator.TryValidateObject(model, context, results, true);
            if (results.Any())
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetValidationResultError(results), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var resultsdata = _reportViewModelService.AvailabilityReportGet(model);
            if (!resultsdata.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, resultsdata);
            return Request.CreateResponse(HttpStatusCode.BadRequest, resultsdata);
        }

        [HttpGet]
        [Route("UserInjuredHistoryGet")]
        public async Task<HttpResponseMessage> UserInjuredHistoryGet([FromUri] AvailabilityReportGetInputViewModel model)
        {
            model.PageNumber = model.PageNumber ?? 1;
            model.PageSize = model.PageSize ?? 50;
            var context = new ValidationContext(model, null, null);
            var results = new List<ValidationResult>();
            if (model.UserId == null || model.UserId <= 0)
                ModelState.AddModelError("", "UserId is required.");
            Validator.TryValidateObject(model, context, results, true);
            if (results.Any())
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetValidationResultError(results), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var resultsdata = _reportViewModelService.UserInjuredHistoryGet(model);
            if (!resultsdata.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, resultsdata);
            return Request.CreateResponse(HttpStatusCode.BadRequest, resultsdata);
        }

        [HttpGet]
        [Route("PlayerActivityLogReport")]
        public async Task<HttpResponseMessage> PlayerActivityLogReport([FromUri] PlayerActivityLogReportInputViewModel model)
        {
            var context = new ValidationContext(model, null, null);
            var results = new List<ValidationResult>();
            Validator.TryValidateObject(model, context, results, true);
            if (results.Any())
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetValidationResultError(results), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var resultsdata = _reportViewModelService.PlayerActivityLogReport(model);

            if (!resultsdata.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, resultsdata);
            return Request.CreateResponse(HttpStatusCode.BadRequest, resultsdata);
        }

        [HttpGet]
        [AllowAnonymous]
        [Route("PlayerActivityLogReportByGuid")]
        // Used to get player activity log data (not events) using Player GUID by recruiting coaches
        public async Task<HttpResponseMessage> PlayerActivityLogReportByGuid([FromUri] PlayerActivityLogReportByGuid model)
        {
            var returnModel = new CommonResponseModel();
            if (model == null)
            {
                returnModel.IsError = true;
                ModelState.AddModelError("", "Invalid  Request");
                returnModel.Message = CommonHelper.GetModelStateError(ModelState);
                return Request.CreateResponse(HttpStatusCode.BadRequest, returnModel);
            }

            // Public access
            var user = _userInfoService.Query(x => x.UserCode == model.Guid).Select().FirstOrDefault();
            if (user == null)
            {
                ModelState.AddModelError("", "Invalid  User Code");
            }

            if (!ModelState.IsValid)
            {
                returnModel = new CommonResponseModel()
                {
                    IsError = true,
                    Message = CommonHelper.GetModelStateError(ModelState)
                };
                return Request.CreateResponse(HttpStatusCode.BadRequest, returnModel);
            }

            model.UserId = user.UserId;
            var resultsdata = _reportViewModelService.PlayerActivityLogReportByGuid(model);

            if (!resultsdata.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, resultsdata);
            return Request.CreateResponse(HttpStatusCode.BadRequest, resultsdata);
        }

        [HttpGet]
        [Authorize]
        [Route("PlayerActivityLogReportByUserId")]
        // Used to get player activity log data (not events) using Player UserId from Player public profile page (All Players, My Teams etc)
        public async Task<HttpResponseMessage> PlayerActivityLogReportByUserId([FromUri] PlayerActivityLogReportByGuid model)
        {
            var returnModel = new CommonResponseModel();
            if (model == null)
            {
                returnModel.IsError = true;
                ModelState.AddModelError("", "Invalid  Request");
                returnModel.Message = CommonHelper.GetModelStateError(ModelState);
                return Request.CreateResponse(HttpStatusCode.BadRequest, returnModel);
            }

            if (model.UserId == 0 || model.UserId == null)
            {
                returnModel.IsError = true;
                ModelState.AddModelError("", "Invalid Request.");
                returnModel.Message = CommonHelper.GetModelStateError(ModelState);
                return Request.CreateResponse(HttpStatusCode.BadRequest, returnModel);
            }

            var resultsdata = _reportViewModelService.PlayerActivityLogReportByGuid(model);

            if (!resultsdata.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, resultsdata);
            return Request.CreateResponse(HttpStatusCode.BadRequest, resultsdata);
        }


        [HttpGet]
        [Route("SeasonTeamGameAvailableReportGet")]
        public async Task<HttpResponseMessage> SeasonTeamGameAvailableReportGet([FromUri] SeasonTeamGameYearlyAvailableReportInputViewModel model)
        {

            var resultsdata = _reportViewModelService.SeasonTeamGameAvailableReportGet(model);
            if (!resultsdata.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, resultsdata);
            return Request.CreateResponse(HttpStatusCode.BadRequest, resultsdata);
        }

        [HttpGet]
        [Route("SeasonTeamGameYearlyAvailableReportGet")]
        public async Task<HttpResponseMessage> SeasonTeamGameYearlyAvailableReportGet([FromUri] SeasonTeamGameYearlyAvailableReportInputViewModel model)
        {
            var context = new ValidationContext(model, null, null);
            var results = new List<ValidationResult>();
            Validator.TryValidateObject(model, context, results, true);
            if (results.Any())
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetValidationResultError(results), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var resultsdata = _reportViewModelService.SeasonTeamGameYearlyAvailableReportGet(model);
            if (!resultsdata.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, resultsdata);
            return Request.CreateResponse(HttpStatusCode.BadRequest, resultsdata);
        }
    }
}
