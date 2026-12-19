using PPN.API.Helper;
using PPN.API.ViewModel;
using PPN.API.ViewModel.Parent;
using PPN.API.ViewModelService.Parent;
using PPN.Service.User;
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
    [RoutePrefix("api/Parent")]
    public class ParentController : ApiController
    {
        private readonly IUserInfoService _userInfoService;
        private readonly IParentViewModelService _parentViewModelServices;
        public ParentController(IParentViewModelService parentViewModelService, IUserInfoService userInfoService)
        {
            _parentViewModelServices = parentViewModelService;
            _userInfoService = userInfoService;
        }

        [Route("ParentPlayerMap")]
        [HttpPost]
        public async Task<HttpResponseMessage> ParentPlayerMap(ParentPlayerMapViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            else
            {
                var outputModel = new CommonResponseModel();
                outputModel.Message = new List<KeyValue>();
                var message = new List<KeyValue>();
                var existingUserEmail = _userInfoService.Query(x => x.UserEmail == model.UserEmail && x.DeletedDate == null).Select().Any();
                if (existingUserEmail)
                    message.Add(new KeyValue { Key = "UserEmail", Value = "Email already exists" });
                outputModel.Message = message;
                outputModel.Data = model;
                if (message.Any())
                {
                    outputModel.IsError = true;
                    return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
                }
                if (message.Any())
                {
                    outputModel.IsError = true;
                    return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
                }
                var data = _parentViewModelServices.ParentPlayerMap(model);

                if (data.IsError == true)
                {
                    return Request.CreateResponse(HttpStatusCode.BadRequest, data);
                }
                return Request.CreateResponse(HttpStatusCode.OK);
            }
        }

        [Route("GetListParentPlayerMaped")]
        [HttpGet]
        public async Task<HttpResponseMessage> GetListParentPlayerMaped()
        {
            var data = _parentViewModelServices.GetListParentPlayerMaped("parent");
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }

        [Route("GetListParentMaped")]
        [HttpGet]
        public async Task<HttpResponseMessage> GetListParentMaped()
        {
            var data = _parentViewModelServices.GetListParentPlayerMaped("player");
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }

        [Route("GetParentPlayersJson")]
        [HttpGet]
        public async Task<HttpResponseMessage> GetParentPlayersJson()
        {
            var data = _parentViewModelServices.ParentPlayersGetJsonGet();
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }

        [HttpDelete]
        [Route("ParentPlayerMapCancel/{id}")]
        public async Task<HttpResponseMessage> ParentPlayerMapCancel(int id)
        {
            var data = _parentViewModelServices.ParentPlayerMapCancel(Convert.ToInt32(id));
            if (data.MsgCode == "Ok")
            {
                return Request.CreateResponse(HttpStatusCode.OK, data);
            }
            else
            {
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
        }

        [HttpPost]
        [Route("SendRequestToParentByPlayer")]
        public async Task<HttpResponseMessage> SendRequestToParentByPlayer(RequestToParentByPlayerModel model)
        {
            // var existingUserEmail = _userInfoService.Query(x => x.UserEmail == model.Email && x.DeletedDate == null).Select().Any();
            var data = _parentViewModelServices.SendRequestToParentByPlayer(model);
            if (!data.IsError)
            {
                return Request.CreateResponse(HttpStatusCode.OK, data);
            }
            else
            {
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
        }


        [HttpGet]
        [AllowAnonymous]
        [Route("PlayerParentMapAccept/{guid}")]
        public async Task<HttpResponseMessage> PlayerParentMapAccept(string guid = "")
        {
            var data = _parentViewModelServices.PlayerParentMapAcceptVm(guid);
            if (!data.IsError)
            {
                return Request.CreateResponse(HttpStatusCode.OK, data);
            }
            else
            {
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
        }



        [HttpGet]
        [AllowAnonymous]
        [Route("RemoveParentMapped/{emailId}")]
        public async Task<HttpResponseMessage> RemoveParentMapped(string emailId = "")
        {
            var data = _parentViewModelServices.RemoveParentMappedByPlayer(emailId);
            if (!data.IsError)
            {
                return Request.CreateResponse(HttpStatusCode.OK, data);
            }
            else
            {
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
        }

    }
}
