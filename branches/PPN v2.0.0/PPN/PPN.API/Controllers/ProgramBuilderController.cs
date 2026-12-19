using System.Collections.Generic;
using System.Linq;
using System.Net;
using System.Net.Http;
using System.Threading.Tasks;
using System.Web.Http;
using PPN.API.Helper;
using PPN.API.Models.ProgramBuilder;
using PPN.API.ViewModel;
using PPN.API.ViewModelService;
using PPN.Entities.StoredProcedures.Models.ProgramBuilder;
using System;
using Elmah;
using Newtonsoft.Json;

namespace PPN.API.Controllers
{
    [RoutePrefix("api/ProgramBuilder")]
    public class ProgramBuilderController : ApiController
    {
        private readonly IProgramBuilderViewModelService _programBuilderViewModelService;

        public ProgramBuilderController(IProgramBuilderViewModelService programBuilderViewModelService)
        {
            _programBuilderViewModelService = programBuilderViewModelService;
        }


        [HttpGet]
        [Route("GetPBInitLookups")]
        public IHttpActionResult GetPBInitLookups()
        {
            var result = _programBuilderViewModelService.GetInitLookups();
            return Ok(result);
        }

        [HttpGet]
        [Route("GetDetailForPlayer/{EventMetaId}/{fromExecute?}/{userId?}")]
        public async Task<IHttpActionResult> GetDetailForPlayer(Int64 EventMetaId, bool fromExecute = false, int? userId = 0)
        {
            var data = _programBuilderViewModelService.GetDetailForPlayer(EventMetaId, fromExecute, userId);
            var outputModel = new CommonResponseModel();
            outputModel.Message = new List<KeyValue>();
            if (data == null)
            {
                outputModel.IsError = true;
                outputModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Record doesn't exist or you do not have sufficient permission to view it." } };
            }
            outputModel.Data = data;
            return Ok(outputModel);
        }


        [HttpGet]
        [Route("GetDetails/{id}/{fromExecute?}/{userId?}/{eventMetaId?}")]
        public async Task<HttpResponseMessage> GetDetails(int id, bool fromExecute = false, int? userId = 0, int? eventMetaId = 0)
        {
            var data = _programBuilderViewModelService.GetDetails(id, fromExecute, userId, eventMetaId);


            var outputModel = new CommonResponseModel();
            outputModel.Message = new List<KeyValue>();
            if (data == null)
            {
                outputModel.IsError = true;
                outputModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Record doesn't exist or you do not have sufficient permission to view it." } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
            }
            outputModel.Data = data;
            return Request.CreateResponse(HttpStatusCode.OK, outputModel);
        }

        [HttpGet]
        [Route("Get")]
        public async Task<IHttpActionResult> Get([FromUri] ProgramTemplateSearchParamModel param)
        {
            var model = new ProgramTemplateSearchInputModel();
            model.OrganizationId = param.OrganizationId ?? 0;
            model.SearchText = param.SearchText;
            model.PageNumber = param.Page ?? 1;
            model.PageSize = param.PageSize ?? 10;
            model.Field = param.Field;
            model.Dir = param.Direction;
            //var filterParamDetails = ControllerContext.Request.GetQueryNameValuePairs();
            //var keyValuePairs = filterParamDetails as IList<KeyValuePair<string, string>> ?? filterParamDetails.ToList();
            //var orgId = 0 ;
            //int.TryParse(keyValuePairs.SingleOrDefault(x => x.Key == "OrganizationId").Value, out orgId);
            //model.OrganizationId = orgId;
            //model.SearchText = keyValuePairs.SingleOrDefault(x => x.Key == "SearchText").Value;
            //var page = keyValuePairs.SingleOrDefault(x => x.Key == "Page").Value;
            //var pageNumber = 1;
            //if (!string.IsNullOrEmpty(page))
            //    pageNumber = Convert.ToInt32(page);
            //var size = keyValuePairs.SingleOrDefault(x => x.Key == "PageSize").Value;
            //var pageSize = 10;
            //if (!string.IsNullOrEmpty(size))
            //    pageSize = Convert.ToInt32(size);
            //model.Field = keyValuePairs.SingleOrDefault(x => x.Key == "Field").Value;
            //model.Dir = keyValuePairs.SingleOrDefault(x => x.Key == "Direction").Value;
            //model.PageSize = pageSize;
            //model.PageNumber = pageNumber;
            var outputModel = new CommonResponseModel();
            outputModel.Data = _programBuilderViewModelService.ProgramTemplateSearch(model);
            outputModel.Message = new List<KeyValue>();
            return Ok(outputModel);
        }

        [HttpGet]
        [Route("GetLookup")]
        public async Task<IHttpActionResult> GetLookup([FromUri] ProgramTemplateLookupInputModel model, [FromUri] int? UserId = 0)
        {
            var outputModel = new CommonResponseModel();
            if (UserId > 0)
            {
                model.UserId = UserId;
            }
            outputModel.Data = _programBuilderViewModelService.ProgramTemplateLookup(model);
            outputModel.Message = new List<KeyValue>();
            return Ok(outputModel);
        }

        [HttpPost]
        [Route("Update")]
        public async Task<HttpResponseMessage> Update(PbProgramTemplateViewModel model)
        {
            if (!ModelState.IsValid)
            {
                if(CommonHelper.GetConfigSettingValue("ProgramBuilderUpdateLogCheck")=="true")
                {
                    ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(model)));
                }
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }


            var validSecurityType = new[] { "PR", "PU", "OR" };
            if (!validSecurityType.Contains(model.SecurityType))
            {
                var data = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "SecurityType", Value = "Invalid Security Type" } }, IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            if (model.SecurityType == "OR")
            {
                if ((model.OrganizationId ?? 0) == 0)
                {
                    var data = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "Organization", Value = "Invalid organization." } }, IsError = true };
                    return Request.CreateResponse(HttpStatusCode.BadRequest, data);
                }
            }

            foreach (var item in model.ActivityGroup)
            {
                bool isUnique = item.Situation.Select(x => x.SituationName).Distinct().Count() == item.SituationCount;
                if (!isUnique)
                {
                    int? sportsId = null;
                    if (model.SportsIds != null && model.SportsIds.Length > 0)
                    {
                        sportsId = model.SportsIds[0];
                    }

                    var groupName = _programBuilderViewModelService.GetActivityGroupNameById(item.ActivityGroupId);
                    var data = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "SectionName", Value = groupName + " contains duplicate section name. Section name must be unique for an activity group." } }, IsError = true };
                    return Request.CreateResponse(HttpStatusCode.BadRequest, data);
                }
            }

            var results = _programBuilderViewModelService.PbProgramTemplateUpdate(model);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);

        }
        [HttpDelete]
        [Route("Delete/{id}")]
        public async Task<HttpResponseMessage> Delete(int id)
        {
            var results = _programBuilderViewModelService.PbProgramTemplateDelete(id);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }

        [HttpPost]
        [Authorize]
        [Route("PlayerActivityMeasurementLog")]
        public async Task<HttpResponseMessage> PlayerActivityMeasurementLog(PlayerActivityMeasurementLogInputViewModel model)
        {
            if (model != null)
            {
                //if ((model.MeasuredValue == null) &&
                //(model.MeasuredValue2 == null) &&
                //(model.MeasuredValue3 == null))
                //{
                //    ModelState.AddModelError("", "The Measured Value is required");
                //}
            }

            //decimal measuredValue;
            //if (Decimal.TryParse(model.MeasuredValue ?? "", out measuredValue))

            if (model == null || !ModelState.IsValid)
            {
                var errorresult = new CommonResponseModel
                {
                    IsError = true,
                    Message = CommonHelper.GetModelStateError(ModelState)
                };
                return Request.CreateResponse(HttpStatusCode.BadRequest, errorresult);
            }

            var result = _programBuilderViewModelService.PlayerActivityMeasurementLog(model);
            return Request.CreateResponse(result.IsError ? HttpStatusCode.BadRequest : HttpStatusCode.OK, result);
        }

        [HttpPost]
        [Authorize]
        [Route("PlayerActivityMeasurementEvaluation")]
        public async Task<HttpResponseMessage> PlayerActivityMeasurementEvaluation(PlayerActivityMeasurementEvaluationInputViewModel model)
        {

            if (model == null || !ModelState.IsValid)
            {
                var errorresult = new CommonResponseModel
                {
                    IsError = true,
                    Message = CommonHelper.GetModelStateError(ModelState)
                };
                return Request.CreateResponse(HttpStatusCode.BadRequest, errorresult);
            }

            var result = _programBuilderViewModelService.PlayerActivityMeasurementEvaluationUpdate(model);
            return Request.CreateResponse(result.IsError ? HttpStatusCode.BadRequest : HttpStatusCode.OK, result);


        }

        [HttpPost]
        [Authorize]
        [Route("PlayerActivityGroupNoteUpdate")]
        public async Task<HttpResponseMessage> PlayerActivityGroupNoteUpdate(PlayerActivityGroupNoteInputModel model)
        {

            if (!ModelState.IsValid)
            {
                var errorresult = new CommonResponseModel
                {
                    IsError = true,
                    Message = CommonHelper.GetModelStateError(ModelState)
                };
                return Request.CreateResponse(HttpStatusCode.BadRequest, errorresult);
            }

            var result = _programBuilderViewModelService.PlayerActivityGroupNoteUpdate(model);
            return Request.CreateResponse(result.IsError ? HttpStatusCode.BadRequest : HttpStatusCode.OK, result);
        }

        [HttpPost]
        [Authorize]
        [Route("PlayerActivityNoteUpdate")]
        public async Task<HttpResponseMessage> PlayerActivityNoteUpdate(PlayerActivityNoteInputModel model)
        {
            if (!ModelState.IsValid)
            {
                var errorresult = new CommonResponseModel
                {
                    IsError = true,
                    Message = CommonHelper.GetModelStateError(ModelState)
                };
                return Request.CreateResponse(HttpStatusCode.BadRequest, errorresult);
            }

            var result = _programBuilderViewModelService.PlayerActivityNoteUpdate(model);
            return Request.CreateResponse(result.IsError ? HttpStatusCode.BadRequest : HttpStatusCode.OK, result);
        }

        [HttpGet]
        [Authorize]
        [Route("GetPlayerActivityNote/{tryoutId}/{pbTemplateActivityId}")]
        public async Task<IHttpActionResult> GetPlayerActivityNote(int tryoutId, int pbTemplateActivityId)
        {
            var outputModel = _programBuilderViewModelService.GetPlayerActivityNote(tryoutId, pbTemplateActivityId);

            return Ok(outputModel);
        }

        [HttpPost]
        [Authorize]
        [Route("PbTemplateCoachSummaryUpdate")]
        public async Task<HttpResponseMessage> PbTemplateCoachSummaryUpdate(PbTemplateSummaryInputModel model)
        {
            if (!ModelState.IsValid)
            {
                var errorresult = new CommonResponseModel
                {
                    IsError = true,
                    Message = CommonHelper.GetModelStateError(ModelState)
                };
                return Request.CreateResponse(HttpStatusCode.BadRequest, errorresult);
            }

            var result = _programBuilderViewModelService.PbTemplateCoachSummaryUpdate(model);
            return Request.CreateResponse(result.IsError ? HttpStatusCode.BadRequest : HttpStatusCode.OK, result);
        }

        [HttpGet]
        [Authorize]
        [Route("GetPbTemplateCoachSummary/{tryoutId}")]
        public async Task<IHttpActionResult> GetPbTemplateCoachSummary(int tryoutId)
        {
            var outputModel = _programBuilderViewModelService.GetPbTemplateCoachSummary(tryoutId);

            return Ok(outputModel);
        }


        [HttpPost]
        [Authorize]
        [Route("CopyProgramToOrganization")]
        public async Task<HttpResponseMessage> CopyProgramToOrganization(CopyProgramOrgModel model)
        {
            if (!ModelState.IsValid)
            {
                var errorresult = new CommonResponseModel
                {
                    IsError = true,
                    Message = CommonHelper.GetModelStateError(ModelState)
                };
                return Request.CreateResponse(HttpStatusCode.BadRequest, errorresult);
            }
            var result = _programBuilderViewModelService.CopyProgramToOrganization(model);
            return Request.CreateResponse(result.IsError ? HttpStatusCode.BadRequest : HttpStatusCode.OK, result);
        }

    }
}
