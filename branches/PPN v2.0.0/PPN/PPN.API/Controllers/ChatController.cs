
using PPN.API.Helper;
using PPN.API.ViewModel;
using PPN.API.ViewModel.Chat;
using PPN.API.ViewModelService.Chat;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Net;
using System.Net.Http;
using System.Threading.Tasks;
using System.Web.Http;

namespace PPN.API.Controllers
{
    [RoutePrefix("api/Chat")]
    [Authorize]
    public class ChatController : ApiController
    {
        private readonly IChatViewModelService _chatViewModelService;
        public ChatController(IChatViewModelService chatViewModelService)
        {
            _chatViewModelService = chatViewModelService;
        }

        [HttpPost]
        [Route("ChatUpdate")]
        public async Task<HttpResponseMessage> ChatUpdate(ChatUpdateInputViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            if(model.Message.Length >= 2000)
            {
                ModelState.AddModelError("Limit Reached", "Maximum 2000 characters allowed.");
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            if (model.ChatId == 1)     // ChatId = 1 is for displaying PPN System messages so don't take any action for ChatId=1
            {
                ModelState.AddModelError("SystemMessage", "Sending message to system chat is not allowed.");
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var results = await Task.Run(() => _chatViewModelService.SaveChat(model)); ;
            return Request.CreateResponse(!results.IsError ? HttpStatusCode.OK : HttpStatusCode.BadRequest, results);
        }

        //[HttpGet]
        //[Route("RecentChatGet")]
        //public async Task<HttpResponseMessage> RecentChatGet([FromUri]string msgType = "")
        //{
        //    var results = await _chatViewModelService.GetRecentChat(msgType);
        //    return  Request.CreateResponse(!results.IsError ? HttpStatusCode.OK : HttpStatusCode.BadRequest, results);
        //}

        [HttpGet]
        [Route("RecentChatGet")]
        public async Task<HttpResponseMessage> RecentChatGet([FromUri] RecentChatGetViewModel model)
        {
            
            var results = await _chatViewModelService.GetRecentChat(model);
            return Request.CreateResponse(!results.IsError ? HttpStatusCode.OK : HttpStatusCode.BadRequest, results);
        }


        [HttpPost]
        [Route("ChatGroupCreate")]
        public async Task<HttpResponseMessage> ChatGroupCreate(ChatGroupCreatetViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var results = await _chatViewModelService.ChatGroupCreate(model);
            return Request.CreateResponse(!results.IsError ? HttpStatusCode.OK : HttpStatusCode.BadRequest, results);
        }

        [HttpPost]
        [Route("DeleteChatMessage")]
        public async Task<HttpResponseMessage> DeleteChatMessage(ChatDeleteUpdateViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            if (model.ChatReplyId == 1)     // ChatReplyId = 1 is for displaying PPN System messages so don't take any action for ChatReplyId=1
            {
                ModelState.AddModelError("SystemMessage", "System messages cannot be deleted");
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var results = _chatViewModelService.DeleteChatMessage(model);
            return Request.CreateResponse(!results.IsError ? HttpStatusCode.OK : HttpStatusCode.BadRequest, results);
        }

        [HttpPost]
        [Route("ChatLastSeen")]
        public async Task<HttpResponseMessage> ChatLastSeenUpdate(ChatLastSeenUpdateViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var results = _chatViewModelService.ChatLastSeenUpdate(model);
            return Request.CreateResponse(!results.IsError ? HttpStatusCode.OK : HttpStatusCode.BadRequest, results);
        }

        [HttpPost]
        [Route("GroupChatAdminAdd")]
        public async Task<HttpResponseMessage> GroupChatAdminAdd(GroupChatAdminAddViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var results = _chatViewModelService.GroupChatAdminAdd(model);
            return Request.CreateResponse(!results.IsError ? HttpStatusCode.OK : HttpStatusCode.BadRequest, results);
        }

        [HttpGet]
        [Route("GroupChatMemberGet/{chatId}")]
        public async Task<HttpResponseMessage> GroupChatMemberGet(int chatId)
        {
            var results = await _chatViewModelService.GroupMemberListGet(chatId);
            return Request.CreateResponse(!results.IsError ? HttpStatusCode.OK : HttpStatusCode.BadRequest, results);
        }

        [HttpGet]
        [Route("ChatHistroyGet")]
        public async Task<HttpResponseMessage> ChatHistroyGet([FromUri]ChatHistroyGetViewModel parms)
        {
            if (!ModelState.IsValid)
            {
                var dataerror = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, dataerror);
            }

            var data = await _chatViewModelService.ChatHistroyGet(parms);
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }

        [HttpPost]
        [Route("ChatGroupMemberDelete")]
        public HttpResponseMessage ChatGroupMemberDelete(ChatMemberDelete_InputViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var results = _chatViewModelService.ChatGroupMemberDelete(model);
            return Request.CreateResponse(!results.IsError ? HttpStatusCode.OK : HttpStatusCode.BadRequest, results);
        }

        [HttpPost]
        [Route("DeleteChat/{chatId}")]
        public async Task<HttpResponseMessage> DeleteChat(int chatId)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            if (chatId == 1)     // ChatId = 1 is for displaying PPN System messages so don't take any action for ChatId=1
            {
                ModelState.AddModelError("SystemMessage", "System messages cannot be deleted");
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var results = _chatViewModelService.DeleteChat(chatId);
            return Request.CreateResponse(!results.IsError ? HttpStatusCode.OK : HttpStatusCode.BadRequest, results);
        }

        [HttpGet]
        [Route("GetChatDetailByGroupId")]
        public async Task<HttpResponseMessage> GetChatDetailByGroupId([FromUri]Int64 groupId, [FromUri]string groupType)
        {
            if (!ModelState.IsValid)
            {
                var dataerror = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, dataerror);
            }

            var data = await _chatViewModelService.GetChatDetailByGroupIdAsync(groupId, groupType);

            if (data.IsError)
            {
                return Request.CreateResponse(HttpStatusCode.BadRequest, data.Message);
            }

            return Request.CreateResponse(HttpStatusCode.OK, data);
        }
    }
}
