using ClosedXML.Extensions;
using Elmah;
using PPN.API.Helper;
using PPN.API.ViewModel;
using PPN.API.ViewModel.HitterHandicap;
using PPN.API.ViewModelService.HitterHandicap;
using PPN.Service.User;
using System;
using System.Collections.Generic;
using System.Net;
using System.Net.Http;
using System.Threading.Tasks;
using System.Web.Http;
using WebApi.OutputCache.V2;
using System.Linq;

namespace PPN.API.Controllers
{
    [RoutePrefix("api/HitterHandicap")]
    [Authorize]
    public class HitterHandicapController : BaseApiController
    {
        private readonly IHitterHandicapViewModelService _hitterHandicapViewModelService;
        private readonly IUserInfoService _userInfoService;
        public HitterHandicapController(IHitterHandicapViewModelService hitterHandicapViewModelService, IUserInfoService userInfoService)
        {
            _userInfoService = userInfoService;
            _hitterHandicapViewModelService = hitterHandicapViewModelService;
        }
        [HttpPost]
        [Route("SingleDataSave")]
        public async Task<HttpResponseMessage> SingleDataSave(HHSingleDataSaveViewModel model)
        {
            if (model.Score > 125)
            {
                var data = new CommonResponseModel { Message = new List<KeyValue>() { new KeyValue() { Key = "Score", Value = "Velocity should be less than or equal to 125" } }, IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var results = await _hitterHandicapViewModelService.SingleDataSave(model);
            return Request.CreateResponse(!results.IsError ? HttpStatusCode.OK : HttpStatusCode.BadRequest, results);
        }


        [HttpGet]
        [Route("HitterHandicapGet")]
        public async Task<HttpResponseMessage> HitterHandicapGet([FromUri]HitterHandicapGet model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var results = await _hitterHandicapViewModelService.HitterHandicapGet(model);
            return Request.CreateResponse(!results.IsError ? HttpStatusCode.OK : HttpStatusCode.BadRequest, results);
        }

        [HttpGet]
        [AllowAnonymous]
        [Route("HitterHandicapGetByGuid")]
        public async Task<HttpResponseMessage> HitterHandicapGetByGuid([FromUri]HitterHandicapGet model)
        {
            var user = _userInfoService.Query(x => x.UserCode == model.Guid).Select().FirstOrDefault();

            if (user == null)
            {
                ModelState.AddModelError("", "Invalid User Code");
            }

            if (model.EventMetaId <= 0)
            {
                ModelState.AddModelError("", "Invalid request.");
            }

            model.UserId = user.UserId;

            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var results = await _hitterHandicapViewModelService.HitterHandicapGetPublic(model);
            return Request.CreateResponse(!results.IsError ? HttpStatusCode.OK : HttpStatusCode.BadRequest, results);
        }

        [HttpGet]
        [Route("DownloadExcel")]
        public async Task<HttpResponseMessage> DownloadExcel([FromUri]HitterHandicapGet model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            //HitterHandicapGet model = new HitterHandicapGet();
            //model.EventMetaId = 736099;
            //model.UserId = 1185;
            var results = await _hitterHandicapViewModelService.DownloadExcel(model);
            return results.Deliver("HitterHandicap.xlsx");
        }


        [HttpPost]
        [Route("HitterHandicapRetakeSave")]
        public async Task<HttpResponseMessage> HitterHandicapRetakeSave(HitterHandicapRetakeSave model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            try
            {
                var result = await _hitterHandicapViewModelService.HHNotCompletedUserList(model.EventMetaId);
                if (result.Data != null)
                {
                    var errorModel = new CommonResponseModel
                    {
                        IsError = true,
                        Message = new List<KeyValue>() { new KeyValue() { Key = "NotCompleteHH", Value = "Hitter Handicap Not Complete." } }
                    };
                    return Request.CreateResponse(HttpStatusCode.BadRequest, errorModel);
                }
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                var errorModel = new CommonResponseModel
                {
                    IsError = true,
                    Message = new List<KeyValue>() { new KeyValue() { Key = "Exception", Value = ex.Message } }
                };
                return Request.CreateResponse(HttpStatusCode.BadRequest, errorModel);
            }

            var results = await _hitterHandicapViewModelService.HitterHandicapRetakeSave(model);
            if (results.IsError)
            {
                return Request.CreateResponse(HttpStatusCode.BadRequest, results);
            }
            return Request.CreateResponse(HttpStatusCode.OK, results);
        }

        [HttpGet]
        [Route("HitterHandicapRetakeGet")]
        public async Task<HttpResponseMessage> HitterHandicapRetakeGet([FromUri] HitterHandicapRetakeGet model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var results = await _hitterHandicapViewModelService.HitterHandicapRetakeGet(model);
            return Request.CreateResponse(!results.IsError ? HttpStatusCode.OK : HttpStatusCode.BadRequest, results);
        }

        [HttpGet]
        [Route("HHNotCompletedUserListGet")]
        public async Task<HttpResponseMessage> HHNotCompletedUserListGet([FromUri] HHNotCompletedUserGetModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            try
            {
                var results = await _hitterHandicapViewModelService.HHNotCompletedUserList(model.EventMetaId);
                return Request.CreateResponse(!results.IsError ? HttpStatusCode.OK : HttpStatusCode.BadRequest, results);
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                var errorModel = new CommonResponseModel
                {
                    IsError = true,
                    Message = new List<KeyValue>() { new KeyValue() { Key = "Exception", Value = ex.Message } }
                };
                return Request.CreateResponse(HttpStatusCode.BadRequest, errorModel);
            }
        }

        [HttpPost]
        [Route("HitterHandicapBulkUpdate")]
        public async Task<HttpResponseMessage> HitterHandicapBulkUpdate(HHBulkUpdateViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            try
            {
                var data = new CommonResponseModel();
                var result = await _hitterHandicapViewModelService.HitterHandicapBulkUpdate(model);
                if (result.IsError == true)
                {
                    return Request.CreateResponse(HttpStatusCode.BadRequest, result);
                }
                return Request.CreateResponse(HttpStatusCode.OK, data);
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                var errorModel = new CommonResponseModel
                {
                    IsError = true,
                    Message = new List<KeyValue>() { new KeyValue() { Key = "Exception", Value = ex.Message } }
                };
                return Request.CreateResponse(HttpStatusCode.BadRequest, errorModel);
            }
        }

        [HttpGet]
        [Route("HitterHandicapEventListGet")]
        //[CacheOutput(ClientTimeSpan = 90)]
        public async Task<HttpResponseMessage> HitterHandicapEventListGet([FromUri]HHEventListViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var results = await _hitterHandicapViewModelService.HHEventList(model);
            return Request.CreateResponse(!results.IsError ? HttpStatusCode.OK : HttpStatusCode.BadRequest, results);
        }

        [HttpGet]
        [AllowAnonymous]
        [Route("HitterHandicapEventListByGuid")]
        public async Task<HttpResponseMessage> HitterHandicapEventListByGuid([FromUri]HHEventListViewModel model)
        {
            var user = _userInfoService.Query(x => x.UserCode == model.Guid).Select().FirstOrDefault();

            if (user == null)
            {
                ModelState.AddModelError("", "Invalid User Code");
            }

            if (model.OrganizationId == null || model.OrganizationId <= 0)
            {
                ModelState.AddModelError("", "Invalid request.");
            }

            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            model.UserId = user.UserId;

            var results = await _hitterHandicapViewModelService.HHEventListPublic(model);
            return Request.CreateResponse(!results.IsError ? HttpStatusCode.OK : HttpStatusCode.BadRequest, results);
        }

        [HttpGet]
        [Route("HitterHandicapPlayerListGet")]
        public async Task<HttpResponseMessage> HitterHandicapPlayerListGet([FromUri]HHPlayerListViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var results = await _hitterHandicapViewModelService.HitterHandicapPlayerListGet(model);
            return Request.CreateResponse(!results.IsError ? HttpStatusCode.OK : HttpStatusCode.BadRequest, results);
        }

        //[HttpGet]
        //[Route("HitterHandicapCanExecuteGet")]
        //public async Task<HttpResponseMessage> HitterHandicapCanExecuteGet([FromUri]HHCanExecuteGetModel model)
        //{
        //    if (!ModelState.IsValid)
        //    {
        //        var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
        //        return Request.CreateResponse(HttpStatusCode.BadRequest, data);
        //    }

        //    var results = await _hitterHandicapViewModelService.HitterHandicapCanExecuteGet(model.EventMetaId);
        //    return Request.CreateResponse(!results.IsError ? HttpStatusCode.OK : HttpStatusCode.BadRequest, results);
        //}
    }
}
