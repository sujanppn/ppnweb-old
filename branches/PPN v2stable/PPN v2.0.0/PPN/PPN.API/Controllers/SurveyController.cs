using System;
using System.Net;
using System.Net.Http;
using System.Threading.Tasks;
using System.Web.Http;
using PPN.API.Helper;
using PPN.API.ViewModel;
using PPN.API.ViewModelService;

namespace PPN.API.Controllers
{
    [RoutePrefix("api/Survey")]
    [Authorize]
    public class SurveyController : ApiController
    {
        private readonly ISurveyViewModelService _surveyViewModelService;
        public SurveyController(ISurveyViewModelService surveyViewModelService)
        {
            _surveyViewModelService = surveyViewModelService;
        }

        [HttpGet]
        [Route("GetSurveyListSelect/{organizationId}/{surveyId}/{showUsage?}")]
        public async Task<HttpResponseMessage> GetSurveyListSelect(int organizationId, int surveyId = 0, bool showUsage = false)
        {
            var results = _surveyViewModelService.GetSurveyListSelect(organizationId, surveyId, showUsage);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }

        [HttpGet]
        [Route("GetUserSurveyQuestion/{eventMetaId}/{surveyId}/{userId?}")]
        public async Task<HttpResponseMessage> GetUserSurveyQuestion(int eventMetaId, int surveyId, int? userId = 0)
        {
            var results = _surveyViewModelService.GetUserSurveyQuestion(eventMetaId, surveyId, Convert.ToInt32(userId));
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }

        [HttpGet]
        [Route("GetUserSurveyQuestionV2/{eventMetaId}/{surveyId}/{userId?}")]
        public async Task<HttpResponseMessage> GetUserSurveyQuestionV2(int eventMetaId, int surveyId, int? userId = 0)
        {
            var results = _surveyViewModelService.GetUserSurveyQuestionV2(eventMetaId, surveyId, Convert.ToInt32(userId));
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }

        [HttpGet]
        [Route("GetSurveyQuestion/{surveyId}/{userId?}")]
        public async Task<HttpResponseMessage> GetUserSurveyQuestion(int surveyId, int userId = 0)
        {
            var results = _surveyViewModelService.GetSurveyQuestion(surveyId, userId);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }



        [HttpPost]
        [Route("SurveyAnswersSubmit")]
        public async Task<HttpResponseMessage> SurveyAnswersSubmit(SurveyAnswersViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var results = _surveyViewModelService.UserSurveyAnswersUpdate(model);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }

        [HttpPost]
        [Route("UserSurveySkipUpdate")]
        public async Task<HttpResponseMessage> UserSurveySkipUpdate(SurveySkipUpdateInputViewModel model)
        {

            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var results = _surveyViewModelService.UserSurveySkipUpdate(model);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);

        }

        [HttpPost]
        [Route("SendReminder")]
        public async Task<HttpResponseMessage> SendReminder([FromBody]  Int64 eventMetaId)
        {

            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var results = _surveyViewModelService.PendingSendSurveyReminderUpdate(eventMetaId);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);

        }

        [HttpGet]
        [Route("GetEventMetaWithSurvey")]
        public async Task<HttpResponseMessage> GetEventMetaWithSurvey([FromUri]EventMetaWithSurveyGetViewModel model)
        {

            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var results = _surveyViewModelService.GetEventMetaWithSurvey(model);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }
        [HttpGet]
        [Route("GetSurveyUserList")]
        public async Task<HttpResponseMessage> GetSurveyUserList([FromUri]SurveyUserListGetViewModel model)
        {

            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var results = _surveyViewModelService.GetSurveyUserList(model);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }

        [HttpGet]
        [Route("GetUserSurveyAns/{userSurveyId}")]
        public async Task<HttpResponseMessage> GetUserSurveyAns(int userSurveyId)
        {

            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var results = _surveyViewModelService.GetUserSurveyAns(userSurveyId);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }


        [HttpGet]
        [Route("GetUserSurveyAnsV2/{userSurveyId}")]
        public async Task<HttpResponseMessage> GetUserSurveyAnsV2(int userSurveyId)
        {

            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var results = _surveyViewModelService.GetUserSurveyAnsV2(userSurveyId);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }



        [HttpGet]
        [Route("GetSurveyComplianceReport")]
        public async Task<HttpResponseMessage> GetSurveyComplianceReport([FromUri] SurveyComplianceReport_GetViewModel model)
        {

            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var results = _surveyViewModelService.GetSurveyComplianceReport(model);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }




    }
}
