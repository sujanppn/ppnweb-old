using System;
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

namespace PPN.API.Controllers
{

    [Authorize]
    [RoutePrefix("api/kpm")]
    public class KpmController : ApiController
    {

        private readonly IKpmViewModelService _kpmViewModelService;
        public KpmController(IKpmViewModelService kpmViewModelService)
        {
            _kpmViewModelService = kpmViewModelService;
        }


        [HttpPost]
        [Route("SaveKpm")]
        public async Task<HttpResponseMessage> SaveKpm(KpmInputViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var results = _kpmViewModelService.SaveKpm(model);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }

        [HttpGet]
        [Route("GetKpmLookup/{lookupFor}")]
        public async Task<HttpResponseMessage> GetKpmLookup(string lookupFor = "ALL", [FromUri] GetKpmLookupParamModel param = null)
        {

            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            // var filterParamDetails = ControllerContext.Request.GetQueryNameValuePairs();
            // var keyValuePairs = filterParamDetails as IList<KeyValuePair<string, string>> ?? filterParamDetails.ToList();
            // var kpmTypeId = 0;
            // int.TryParse(keyValuePairs.SingleOrDefault(x => x.Key == "KpmTypeId").Value, out kpmTypeId);
            //var sportsId = 0;
            // int.TryParse(keyValuePairs.SingleOrDefault(x => x.Key == "SportsId").Value, out sportsId);
            //var kpmSubTypeId = 0;
            // int.TryParse(keyValuePairs.SingleOrDefault(x => x.Key == "KpmSubTypeId").Value, out kpmSubTypeId);
            var kpmTypeId = 0;
            var sportsId = 0;
            var kpmSubTypeId = 0;
            if (param != null)
            {
                kpmTypeId = param.KpmTypeId ?? 0;
                sportsId = param.SportsId ?? 0;
                kpmSubTypeId = param.KpmSubTypeId ?? 0;
            }

            var results = _kpmViewModelService.GetKpmLookup(kpmTypeId, kpmSubTypeId, sportsId, lookupFor);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);

        }

        [HttpGet]
        [Route("GetKpm")]
        public async Task<HttpResponseMessage> GetKpm([FromUri] GetKpmParamModel param)
        {

            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var model = new KpmGetInputViewModel();
            model.OwnerOrganizationId = param.OwnerOrganizationId ?? 0;
            model.OwnerUserId = param.OwnerUserId ?? 0;
            model.KpmName = param.KpmName;
            model.SportsId = param.SportsId;
            model.PageNumber = param.Page ?? 1;
            model.PageSize = param.PageSize ?? 10;
            model.UserId = param.UserId;
            #region old
            //var filterParamDetails = ControllerContext.Request.GetQueryNameValuePairs();
            //var keyValuePairs = filterParamDetails as IList<KeyValuePair<string, string>> ?? filterParamDetails.ToList();
            //var orgId = 0;
            //int.TryParse(keyValuePairs.SingleOrDefault(x => x.Key == "OwnerOrganizationId").Value, out orgId);
            //model.OwnerOrganizationId = orgId;

            //var ownerUserId = 0;
            //int.TryParse(keyValuePairs.SingleOrDefault(x => x.Key == "OwnerUserId").Value, out ownerUserId);
            //model.OwnerUserId = ownerUserId;

            //model.KpmName = keyValuePairs.SingleOrDefault(x => x.Key == "KpmName").Value;
            //var page = keyValuePairs.SingleOrDefault(x => x.Key == "Page").Value;
            //var pageNumber = 1;
            //if (!string.IsNullOrEmpty(page))
            //    pageNumber = Convert.ToInt32(page);
            //var size = keyValuePairs.SingleOrDefault(x => x.Key == "PageSize").Value;
            //var pageSize = 10;
            //if (!string.IsNullOrEmpty(size))
            //    pageSize = Convert.ToInt32(size);
            //model.PageSize = pageSize;
            //model.PageNumber = pageNumber;
            #endregion

            var results = _kpmViewModelService.GetKpm(model);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);

        }

        [HttpDelete]
        [Route("DeleteKpm/{kpmId}/{userId?}")]
        public async Task<HttpResponseMessage> DeleteKpm(int kpmId,int? userId=0)
        {

            var results = _kpmViewModelService.DeleteKpm(kpmId, userId);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);

        }

        [HttpGet]
        [Route("GetBiometricsKpmReports/{kpmId}/{year}/{month}/{userId}")]
        public async Task<HttpResponseMessage> GetBiometricsKpmReports(int kpmId, int year = 0, int month = 0, int userId = 0)
        {
            if (year == 0)
                year = DateTime.UtcNow.Year;
            if (month < 0 || month > 12)
                month = 0;
            var results = _kpmViewModelService.BiometricsKpmReportGet(kpmId, userId, year, month);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }

        [HttpGet]
        [Route("GetActivityKpmReports/{kpmId}/{year}/{month}/{userId}")]
        public async Task<HttpResponseMessage> GetActivityKpmReports(int kpmId, int year = 0, int month = 0, int userId = 0)
        {
            if (year == 0)
                year = DateTime.UtcNow.Year;
            if (month < 0 || month > 12)
                month = 0;
            var results = _kpmViewModelService.ActivityKpmReportGet(kpmId, userId, year, month);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }

        [HttpGet]
        [Route("GetStatsKpmReports/{kpmId}/{year}/{month}/{userId}")]
        public async Task<HttpResponseMessage> GetStatsKpmReports(int kpmId, int year = 0, int month = 0, int userId = 0)
        {
            if (year == 0)
                year = DateTime.UtcNow.Year;
            if (month < 0 || month > 12)
                month = 0;
            var results = _kpmViewModelService.StatsKpmReportGet(kpmId, userId, year, month);


            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }

        [HttpPost]
        [Route("SaveOrgKpm")]
        public async Task<HttpResponseMessage> SaveOrgKpm(KpmInputViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var results = _kpmViewModelService.SaveOrgKpm(model);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }

        [HttpGet]
        [Route("GetOrgKpmDetail/{kpmId}")]
        public async Task<HttpResponseMessage> GetOrgKpmDetail(int kpmId)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var results = _kpmViewModelService.GetOrgKpmDetail(kpmId);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);

        }

        [HttpGet]
        [Route("GetOrgKpmList")]
        public async Task<HttpResponseMessage> GetOrgKpmList([FromUri] GetKpmParamModel param)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var model = new KpmGetInputViewModel();
            model.OwnerOrganizationId = param.OwnerOrganizationId ?? 0;
            model.OwnerUserId = param.OwnerUserId ?? 0;
            model.KpmName = param.KpmName;
            model.SportsId = param.SportsId;
            model.PageNumber = param.Page ?? 1;
            model.PageSize = param.PageSize ?? 10;

            var results = _kpmViewModelService.GetOrgKpmList(model);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);

        }

        [HttpGet]
        [Route("GetOrgKpmPlayerList")]
        public async Task<HttpResponseMessage> GetOrgKpmPlayerList([FromUri] GetKpmPlayerParams param)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            if (param.KpmId == 0)
            {
                var list = new List<KeyValue>();
                list.Add(new KeyValue { Key = "", Value = "Kpm is not valid" });
                var data = new CommonResponseModel { Message = list, IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            param.Page = param.Page ?? 1;
            param.PageSize = param.PageSize ?? 20;
            param.ShowAll = param.ShowAll ?? false;

            var results = _kpmViewModelService.GetOrgKpmPlayerList(param);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);

        }

        [HttpGet]
        [Route("GetAssignedOrgKpm")]
        public async Task<HttpResponseMessage> GetAssignedOrgKpm([FromUri] int orgId, [FromUri] int userId)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var results = _kpmViewModelService.GetAssignedOrgKpm(orgId, userId);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);

        }

    }
}
